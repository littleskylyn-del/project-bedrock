locals {
  network_zones = {
    "us-east-1a" = {
      public_cidr  = "10.0.0.0/24"
      private_cidr = "10.0.10.0/24"
    }
    "us-east-1b" = {
      public_cidr  = "10.0.1.0/24"
      private_cidr = "10.0.11.0/24"
    }
  }
}

resource "aws_vpc" "bedrock" {
  cidr_block           = "10.0.0.0/16"
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = { Name = "project-bedrock-vpc" }
}

resource "aws_subnet" "public" {
  for_each          = local.network_zones
  vpc_id            = aws_vpc.bedrock.id
  availability_zone = each.key
  cidr_block        = each.value.public_cidr

  tags = {
    Name                     = "bedrock-public-${each.key}"
    "kubernetes.io/role/elb" = "1"
  }
}

resource "aws_subnet" "private" {
  for_each          = local.network_zones
  vpc_id            = aws_vpc.bedrock.id
  availability_zone = each.key
  cidr_block        = each.value.private_cidr

  tags = {
    Name                              = "bedrock-private-${each.key}"
    "kubernetes.io/role/internal-elb" = "1"
  }
}

resource "aws_internet_gateway" "bedrock" {
  vpc_id = aws_vpc.bedrock.id
  tags   = { Name = "bedrock-igw" }
}

resource "aws_eip" "nat" {
  domain = "vpc"
  tags   = { Name = "bedrock-nat-eip" }
}

resource "aws_nat_gateway" "bedrock" {
  allocation_id = aws_eip.nat.id
  subnet_id     = aws_subnet.public["us-east-1a"].id
  depends_on    = [aws_internet_gateway.bedrock]

  tags = { Name = "bedrock-nat" }
}

resource "aws_route_table" "public" {
  vpc_id = aws_vpc.bedrock.id
  tags   = { Name = "bedrock-public-routes" }
}

resource "aws_route" "public_internet" {
  route_table_id         = aws_route_table.public.id
  destination_cidr_block = "0.0.0.0/0"
  gateway_id             = aws_internet_gateway.bedrock.id
}

resource "aws_route_table" "private" {
  vpc_id = aws_vpc.bedrock.id
  tags   = { Name = "bedrock-private-routes" }
}

resource "aws_route" "private_internet" {
  route_table_id         = aws_route_table.private.id
  destination_cidr_block = "0.0.0.0/0"
  nat_gateway_id         = aws_nat_gateway.bedrock.id
}

resource "aws_route_table_association" "public" {
  for_each       = aws_subnet.public
  subnet_id      = each.value.id
  route_table_id = aws_route_table.public.id
}

resource "aws_route_table_association" "private" {
  for_each       = aws_subnet.private
  subnet_id      = each.value.id
  route_table_id = aws_route_table.private.id
}
