# CloudWatch alarm for high CPU usage on ECS Service
resource "aws_cloudwatch_metric_alarm" "ecs_high_cpu" {
  alarm_name          = "ECSHighCPU"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = 2
  metric_name         = "CPUUtilization"
  namespace           = "AWS/ECS"
  period              = 300
  statistic           = "Average"
  threshold           = 80
  alarm_description   = "Alarm if ECS service CPU > 80% for 10 minutes"
  dimensions = {
    ClusterName = var.app_name
    ServiceName = var.app_name
  }

  alarm_actions       = [aws_sns_topic.alarm_notifications.arn]
}

# CloudWatch alarm for high memory usage
resource "aws_cloudwatch_metric_alarm" "ecs_high_memory" {
  alarm_name          = "ECSHighMemory"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = 2
  metric_name         = "MemoryUtilization"
  namespace           = "AWS/ECS"
  period              = 300
  statistic           = "Average"
  threshold           = 80
  alarm_description   = "Alarm if ECS service Memory > 80% for 10 minutes"
  dimensions = {
    ClusterName = var.app_name
    ServiceName = var.app_name
  }

  alarm_actions       = [aws_sns_topic.alarm_notifications.arn]
}

# CloudWatch alarm for high 5xx errors on ALB
resource "aws_cloudwatch_metric_alarm" "alb_5xx" {
  alarm_name          = "ALBHigh5xx"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = 1
  metric_name         = "HTTPCode_Target_5XX_Count"
  namespace           = "AWS/ApplicationELB"
  period              = 300
  statistic           = "Sum"
  threshold           = 10
  alarm_description   = "Alarm if ALB sees more than 10 5XX errors in 5 minutes"
  dimensions = {
    LoadBalancer = var.app_name
  }

  alarm_actions       = [aws_sns_topic.alarm_notifications.arn]
}

# CloudWatch alarm for high latency (ALB TargetResponseTime)
resource "aws_cloudwatch_metric_alarm" "alb_high_latency" {
  alarm_name          = "ALBHighLatency"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = 2
  metric_name         = "TargetResponseTime"
  namespace           = "AWS/ApplicationELB"
  period              = 300
  statistic           = "Average"
  threshold           = 2
  alarm_description   = "Alarm if average response time > 2 seconds for 10 minutes"
  dimensions = {
    LoadBalancer = var.app_name
  }

  alarm_actions       = [aws_sns_topic.alarm_notifications.arn]
}

# Aurora CPU Utilization Alarm
resource "aws_cloudwatch_metric_alarm" "aurora_high_cpu" {
  alarm_name          = "AuroraHighCPU"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = 2
  metric_name         = "CPUUtilization"
  namespace           = "AWS/RDS"
  period              = 300
  statistic           = "Average"
  threshold           = 80
  alarm_description   = "Alarm if Aurora cluster CPU exceeds 80% for 10 minutes"
  dimensions = {
    DBClusterIdentifier = var.app_name
  }

  alarm_actions = [aws_sns_topic.alarm_notifications.arn]
}

# Aurora Database Connections Alarm
resource "aws_cloudwatch_metric_alarm" "aurora_high_connections" {
  alarm_name          = "AuroraHighConnections"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = 2
  metric_name         = "DatabaseConnections"
  namespace           = "AWS/RDS"
  period              = 300
  statistic           = "Maximum"
  threshold           = 80
  alarm_description   = "Alarm if Aurora cluster connections exceed 80 for 10 minutes"
  dimensions = {
    DBClusterIdentifier = var.app_name
  }

  alarm_actions = [aws_sns_topic.alarm_notifications.arn]
}
