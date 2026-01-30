variable "sns_topic_arn" {
  description = "SNS topic ARN for notification"
  type        = string
}

variable "cluster_name" {
  description = "ECS cluster name"
  type        = string
}

variable "service_name" {
  description = "ECS service name"
  type        = string
}

variable "alb_name" {
  description = "ALB name for the application"
  type        = string
}

variable "aurora_cluster_id" {
  description = "RDS Aurora cluster id"
  type        = string
}
