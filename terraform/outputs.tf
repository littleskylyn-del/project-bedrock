output "region" {
  value = "us-east-1"
}

output "cluster_name" {
  value = aws_eks_cluster.bedrock.name
}

output "cluster_endpoint" {
  value = aws_eks_cluster.bedrock.endpoint
}

output "vpc_id" {
  value = aws_vpc.bedrock.id
}

output "ecr_repository_prefix" {
  value = trimsuffix(aws_ecr_repository.boutique["frontend"].repository_url, "/frontend")
}

output "redis_endpoint" {
  value = aws_elasticache_cluster.cart.cache_nodes[0].address
}

output "redis_secret_name" {
  value = aws_secretsmanager_secret.cart_redis.name
}

output "github_actions_role_arn" {
  value = aws_iam_role.github_actions.arn
}
