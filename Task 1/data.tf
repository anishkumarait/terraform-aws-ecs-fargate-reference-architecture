data "aws_caller_identity" "current" {}
data "aws_region" "current" {}

# data "aws_secretsmanager_secret_version" "openai_secret_value" {
#   secret_id = aws_secretsmanager_secret.openai_secret.id
# }

data "aws_vpc" "app_vpc" {
  filter {
    name   = "tag:Name"
    values = ["app-vpc"]
  }
}


data "aws_subnets" "private" {
  filter {
    name   = "tag:Name"
    values = ["*private*"]
  }
}

data "aws_subnets" "public" {
  filter {
    name   = "tag:Name"
    values = ["*public*"]
  }
}

# data "aws_acm_certificate" "ssl_cert" {
#   domain   = "my-app.com"       
#   statuses = ["ISSUED"]            
# }


data "aws_iam_policy_document" "ecs_task_assume_role" {
  statement {
    actions = ["sts:AssumeRole"]
    principals {
      type        = "Service"
      identifiers = ["ecs-tasks.amazonaws.com"]
    }
  }
}

data "aws_iam_policy_document" "ecs_task_policy" {

  statement {
    sid     = "SecretsManagerAccess"
    effect  = "Allow"
    actions = [
      "secretsmanager:GetSecretValue",
      "secretsmanager:DescribeSecret"
    ]

    resources = [
      aws_secretsmanager_secret.openai_secret.arn,
      aws_secretsmanager_secret.rds_secret.arn
    ]
  }

  statement {
    sid     = "S3ListBucketAccess"
    effect  = "Allow"
    actions = [
      "s3:ListBucket"
    ]

    resources = [
      aws_s3_bucket.document_bucket.arn
    ]
  }

  statement {
    sid     = "S3AccessForDocuments"
    effect  = "Allow"
    actions = [
      "s3:PutObject",
      "s3:GetObject"
    ]

    resources = [
      "${aws_s3_bucket.document_bucket.arn}/*"
    ]
  }

  statement {
    sid     = "CloudWatchLogs"
    effect  = "Allow"
    actions = [
      "logs:CreateLogStream",
      "logs:PutLogEvents",
      "logs:CreateLogGroup"
    ]

    resources = [
        "arn:aws:logs:${data.aws_region.current.region}:${data.aws_caller_identity.current.account_id}:log-group:/ecs/app:*"
    ]
  }

  statement {
    sid     = "RDSAccess"
    effect  = "Allow"
    actions = [
      "rds-db:connect"
    ]

    resources = [
        aws_rds_cluster.cluster.arn
    ]  
  }

  statement {
    sid     = "KMSDecrypt"
    effect  = "Allow"
    actions = [
      "kms:Decrypt",
      "kms:GenerateDataKey"
    ]

    resources = [
      aws_kms_key.cmk.arn
    ]
  }
}

data "aws_iam_policy_document" "kms_policy" {
  statement {
    sid    = "Enable IAM User Permissions"
    effect = "Allow"

    principals {
      type        = "AWS"
      identifiers = [data.aws_caller_identity.current.account_id]
    }

    actions   = ["kms:*"]
    resources = ["*"]
  }

  statement {
    sid    = "AllowECSDecryptSecrets"
    effect = "Allow"

    principals {
      type        = "AWS"
      identifiers = [
            aws_iam_role.ecs_task_execution_role.arn,
            aws_iam_role.ecs_task_role.arn
        ]
    }

    actions = [
        "kms:Encrypt",
        "kms:Decrypt",
        "kms:ReEncrypt*",
        "kms:GenerateDataKey*",
        "kms:DescribeKey"
    ]

    resources = ["*"]
  }
}

data "aws_iam_policy_document" "document_bucket_policy" {
  statement {
    effect = "Allow"

    principals {
      type        = "AWS"
      identifiers = [aws_iam_role.ecs_task_role.arn]
    }

    actions = [
      "s3:GetObject",
      "s3:PutObject"
    ]

    resources = ["${aws_s3_bucket.document_bucket.arn}/*"]
  }

  statement {
    effect = "Allow"

    principals {
      type        = "AWS"
      identifiers = [aws_iam_role.ecs_task_role.arn]
    }

    actions = [
      "s3:ListBucket"
    ]

    resources = [aws_s3_bucket.document_bucket.arn]
  }
}

