resource "aws_secretsmanager_secret" "openai_secret" {
  name       = "${var.app_name}-openai"
  description = "OpenAI API key for backend use"
  kms_key_id = aws_kms_key.cmk.arn
}

resource "aws_secretsmanager_secret" "rds_secret" {
  name       = "${var.app_name}-rds"
  description = "RDS credentials"
  kms_key_id = aws_kms_key.cmk.arn
}

resource "aws_secretsmanager_secret_version" "rds_secret_value" {
  secret_id     = aws_secretsmanager_secret.rds_secret.id
  secret_string = local.rds_connection_string
}
