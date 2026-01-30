# Alarms
- ECS CPU > 80% for 10 minutes → trigger SNS alert
- ECS Memory > 80% for 10 minutes → trigger SNS alert
- ALB 5XX errors > 10 in 5 minutes → trigger SNS alert
- ALB latency > 2 seconds average → trigger SNS alert
- Aurora high CPU usage → trigger SNS alert
- Aurora high number of connections → trigger SNS alert

---

# Logging
- **CloudWatch Logs:**
    - All ECS tasks send stdout/stderr to CloudWatch Logs for structured logging.
    - Log retention: 30-90 days based on compliance.
    - Centralized logging: Optionally push logs to OpenSearch or S3 for analytics.

- **Security:**
    - ECS task roles with least privilege IAM permissions.
    - Secrets injected via Secrets Manager, encrypted with KMS.
    - S3 buckets encrypted with KMS, versioning enabled.
    - CloudFront integrated with AWS WAF to filter malicious traffic.
    - CloudTrail enabled for all API activity.

---

# Incident Response
- CloudWatch alarms trigger SNS to send notifications.
- Runbooks for common failures: CPU spike, memory spike, high latency, ALB 5XX errors.
- ECS supports automatic rollback if deployment fails health checks.
- Manual rollback possible via previous task definitions.
- Regular audit via CloudTrail + Config ensures compliance (SOC 2).
