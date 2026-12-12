output "db_endpoint" {
  value = aws_db_instance.main.address
}
output "db_port" {
  value = aws_db_instance.main.port
}
output "master_secret_arn" {
  description = "RDS-managed master credentials secret ARN."
  value       = aws_db_instance.main.master_user_secret[0].secret_arn
}
