variable "aws_region" {
  type    = string
  default = "eu-north-1"
}

variable "environment" {
  type    = string
  default = "prod"
}

variable "app_name" {
  type    = string
  default = "solve-ai"
}

variable "app_image" {
  description = "Container image URI for ECS"
  type        = string
  default     = "" 
}