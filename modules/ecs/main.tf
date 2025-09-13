resource "aws_iam_openid_connect_provider" "this" {
  count = var.aws_iam_openid_connect_provider_arn == null ? 1 : 0

  url = "api.prefect.cloud/oidc-provider"
  client_id_list = ["prefect-cloud"]

  lifecycle {
    prevent_destroy = true  # this breaks stuff if there are other roles, proceed with caution
  }
}

data "aws_region" "this" {}

data "aws_ecs_cluster" "this" {
  cluster_name = var.aws_ecs_cluster_name
}

data "aws_iam_policy_document" "this" {
  statement {
    sid    = "AccountLevelOperations"
    effect = "Allow"
    actions = [
      # Prefect needs to be able to discover the default VPC/Subnet(s) if not defined in the base job template 
      "ec2:DescribeSubnets",
      "ec2:DescribeVpcs",

      # Prefect needs to be able to maintain tasks
      "ecs:RegisterTaskDefinition",
      "ecs:DeregisterTaskDefintion",
      "ecs:DescribeTaskDefinition",

      "ecs:TagResource",

    ]
  }

  statement {
    sid    = "ClusterOperations"
    effect = "Allow"
    actions = [
      "ecs:DescribeTasks",
      "ecs:RunTask",
      "ecs:StopTask",
    ]

    condition {
      test     = "ArnEquals"
      values   = [data.aws_ecs_cluster.this.arn]
      variable = "ecs:cluster"
    }
  }

  # Restrict which roles can be passed to ECS tasks created by Prefect
  # This check is performed when Prefect calls the ECS RunTask endpoint
  statement {
    sid    = "IAMPassRole"
    effect = "Allow"
    actions = [
      "iam:PassRole"
    ]
    resources = var.aws_iam_roles_allowed_for_ecs_tasks

    condition {
      test     = "StringEquals"
      values   = ["ecs-tasks.amazonaws.com"]
      variable = "iam:PassedToService"
    }
  }
}

data "aws_iam_policy_document" "assume_role_policy" {
  statement {
    effect = "Allow"
    actions = ["sts:AssumeRoleWithWebIdentity"]
    principals {
      identifiers = [
          var.aws_iam_openid_connect_provider_arn == null ? aws_iam_openid_connect_provider.this.arn :
          var.aws_iam_openid_connect_provider_arn
      ]
      type = "Federated"
    }

    condition {
      test     = "StringEquals"
      values = ["prefect-cloud"]
      variable = "api.prefect.cloud/oidc-provider:aud"
    }

    condition {
      test     = "StringEquals"
      values = ["prefect:account:${var.prefect_account_id}"]
      variable = "api.prefect.cloud/oidc-provider:sub"
    }
  }
}

resource "aws_iam_role" "this" {
  name_prefix = ""
  assume_role_policy = data.aws_iam_policy_document.assume_role_policy.json
}

# Inline policy
resource "aws_iam_role_policy" "this" {
  role   = aws_iam_role.this.name
  policy = data.aws_iam_policy_document.this.json
}



resource "aws_cloudwatch_log_group" "this" {
  name_prefix = ""
  retention_in_days = var.aws_cloudwatch_log_group_retention_in_days
}

# ECS Task Execution Policy


data "aws_iam_policy_document" "task_execution_policy" {
  statement {
    sid = "Get ECR authorization token"
    effect = "Allow"
    actions = [
      "ecr:GetAuthorizationToken"
    ]
  }
  
  statement {
    sid = "Pull ECR images"
    effect = "Allow"
    actions = [
      "ecr:BatchCheckLayerAvailability",
      "ecr:GetDownloadUrlForLayer",
      "ecr:BatchGetImage"
    ]
    
    # defaults to all in account
    resources = var.aws_ecs_task_execution_policy_permitted_ecr_repos
  }
  
  statement {
    sid = "Allow writing logs"
    effect = "Allow"
    actions = [
      "logs:CreateLogStream",
      "logs:PutLogEvents"
    ]
    
    resources = ["${aws_cloudwatch_log_group.this.arn}:*"]
  }
}

data "aws_iam_policy_document" "task_execution_assume_role_policy" {
  statement {
    effect = "Allow"
    principals {
      identifiers = ["ecs-tasks.amazonaws.com"]
      type = "Service"
    }
    actions = ["sts:AssumeRole"]
  }
}

resource "aws_iam_role" "task_execution" {
  name_prefix = ""
  assume_role_policy = data.aws_iam_policy_document.task_execution_assume_role_policy.json
}

resource "aws_iam_role_policy_attachment" "task_execution_public_ecr" {
  role       = aws_iam_role.task_execution.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonElasticContainerRegistryPublicReadOnly"
}

resource "aws_iam_role_policy" "task_execution" {
  role       = aws_iam_role.this.name
  policy     = data.aws_iam_policy_document.task_execution_policy.json
}