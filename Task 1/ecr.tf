resource "aws_ecr_repository" "app_repo" {
  name                 = "solve-intelligence-app"
  image_tag_mutability = "IMMUTABLE"
  force_delete = true

  encryption_configuration {
    encryption_type = "KMS"
    kms_key         = aws_kms_key.cmk.arn
  }

  image_scanning_configuration {
    scan_on_push = true
  }
}

