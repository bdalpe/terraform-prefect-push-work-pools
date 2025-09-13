variable "aws_ecs_cluster_name" {
  default = ""
}

variable "aws_iam_openid_connect_provider_arn" {
  description = "Use an existing OIDC provider"
  type = string
  default = null
}

variable "aws_iam_roles_allowed_for_ecs_tasks" {
  type = set(string)
  default = ["*"]
}

variable "prefect_account_id" {
  description = "The Prefect Account ID allowed to assume this role"
  type = string
}

variable "aws_cloudwatch_log_group_retention_in_days" {
  type = number
  default = 30
}

variable "aws_ecs_task_execution_policy_permitted_ecr_repos" {
  type = set(string)
  default = ["*"]
}