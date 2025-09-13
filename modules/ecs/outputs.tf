output "iam_openid_connect_provider_arn" {
  description = "The ARN of the IAM OIDC provider"
  value = try(aws_iam_openid_connect_provider.this[0].arn, null)
}

output "iam_role_arn" {
  description = "The ARN of the IAM role for this Push Work Pool"
  value = aws_iam_role.this.arn
}

output "prefect_base_job_template" {
  description = "Values that can be merged into the Work Pool Base Job Template"
  value = {
    variables = {
      aws_credentials = {
        default = {
          role_arn = aws_iam_role.this.arn
          region_name = data.aws_region.this.region
        }
      }
      execution_role_arn = {
        default = aws_iam_role.task_execution.arn
      }
    }
  }
}