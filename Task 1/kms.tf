resource "aws_kms_key" "cmk" {
  description             = "${var.app_name}-${var.environment}"
  deletion_window_in_days = 30
  policy = data.aws_iam_policy_document.kms_policy.json
}
