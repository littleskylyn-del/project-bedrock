resource "aws_elasticache_subnet_group" "cart" {
  name       = "bedrock-cache-subnets"
  subnet_ids = [for subnet in aws_subnet.private : subnet.id]
}

resource "aws_security_group" "cart_cache" {
  name        = "bedrock-cache-sg"
  description = "Allow Redis connections from the Bedrock VPC"
  vpc_id      = aws_vpc.bedrock.id

  ingress {
    description = "Redis from the project VPC"
    from_port   = 6379
    to_port     = 6379
    protocol    = "tcp"
    cidr_blocks = [aws_vpc.bedrock.cidr_block]
  }

  tags = { Name = "bedrock-cache-sg" }
}

resource "aws_elasticache_cluster" "cart" {
  cluster_id                 = "bedrock-cart-redis"
  engine                     = "redis"
  node_type                  = "cache.t4g.micro"
  num_cache_nodes            = 1
  transit_encryption_enabled = false
  subnet_group_name          = aws_elasticache_subnet_group.cart.name
  security_group_ids         = [aws_security_group.cart_cache.id]
}
