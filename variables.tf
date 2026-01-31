variable "aws_region" {
  type    = string
}

variable "app_image" {
  description = "Container image URI for ECS"
  type        = string
  default     = "" 
}

variable "cloudfront_certificate" {
  description = "ACM Certificate ARN for CloudFront in us-east-1 region"
  type        = string
}

variable "vpc_name" {
  description = "VPC name where ECS app will be deployed"
  type        = string
}

variable "ELB_certificate" {
  description = "ACM certificate for ELB in the app's region"
  type        = string
}

variable "app_name" {
  description = "Name of the app"
  type        = string
}

variable "cpu" {
  description = "Define vCPU for the task"
  type        = string
}

variable "memory" {
  description = "Define memory for the task"
  type        = string
}

variable "container_name" {
  description = "Container name in task definitions"
  type        = string
}

variable "container_port" {
  description = "Container port for port mapping"
  type        = number
}

variable "task_count" {
  description = "Number of tasks for the service"
  type        = number
}

variable "email" {
  description = "Email address for alarm notitications"
  type        = string
}

variable "max_capacity" {
  description = "Maximum capacity for ECS task in service"
  type        = number
}

variable "min_capacity" {
  description = "Minimum capacity for ECS task in service"
  type        = number
}
