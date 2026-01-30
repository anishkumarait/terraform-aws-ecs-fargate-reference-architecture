locals {
  rds_connection_string = jsonencode({
    USERNAME = aws_rds_cluster.cluster.master_username
    PASSWORD = random_password.rds_password.result
    HOST     = aws_rds_cluster.cluster.endpoint
    DATABASE = aws_rds_cluster.cluster.database_name
  })
}

resource "random_password" "rds_password" {
  length           = 16
  special          = true
}


resource "aws_db_subnet_group" "rds_subnets" {
  name       = "${var.app_name}-rds-subnet-group"
  subnet_ids = data.aws_subnets.private.ids
}

resource "aws_rds_cluster" "cluster" {
  cluster_identifier      = "${var.app_name}-${var.environment}-cluster"
  engine                  = "aurora-postgresql"
  engine_version          = "17.6" 
  database_name           = "mydb"
  master_username         = "solveai"
  master_password         = random_password.rds_password.result
  db_subnet_group_name    = aws_db_subnet_group.rds_subnets.name
  backup_retention_period = 7
  preferred_backup_window = "07:00-09:00"
  storage_encrypted       = true
  vpc_security_group_ids = [aws_security_group.rds_sg.id]
  kms_key_id              = aws_kms_key.cmk.arn
}

resource "aws_rds_cluster_instance" "writer" {
  identifier         = "${var.app_name}-${var.environment}-writer"
  cluster_identifier = aws_rds_cluster.cluster.id
  instance_class     = "db.r5.large"
  engine             = aws_rds_cluster.cluster.engine
  engine_version     = aws_rds_cluster.cluster.engine_version
  publicly_accessible = false
  db_subnet_group_name = aws_db_subnet_group.rds_subnets.name
}

resource "aws_rds_cluster_instance" "reader" {
  identifier         = "${var.app_name}-${var.environment}-reader"
  cluster_identifier = aws_rds_cluster.cluster.id
  instance_class     = "db.r6g.large"
  engine             = aws_rds_cluster.cluster.engine
  engine_version     = aws_rds_cluster.cluster.engine_version
  publicly_accessible = false
  db_subnet_group_name = aws_db_subnet_group.rds_subnets.name
}
