data "aws_caller_identity" "current" {}

locals {
  opencode_ergo_profile_arn = "arn:aws:bedrock:us-west-2:${data.aws_caller_identity.current.account_id}:inference-profile/us.amazon.ergo-1.0"
  opencode_ergo_actions     = ["bedrock:InvokeModel", "bedrock:InvokeModelWithResponseStream"]
}

resource "aws_iam_user" "opencode_ergo" {
  name          = "opencode-ergo"
  force_destroy = false

  tags = {
    ManagedBy = "Terraform"
    Purpose   = "opencode-ergo-inference"
  }
}

resource "aws_iam_user_policy" "opencode_ergo" {
  name = "opencode-ergo-us-inference"
  user = aws_iam_user.opencode_ergo.name

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid      = "InvokeUsErgoProfile"
        Effect   = "Allow"
        Action   = local.opencode_ergo_actions
        Resource = local.opencode_ergo_profile_arn
      },
      {
        Sid      = "AllowErgoDestinationOnlyThroughProfile"
        Effect   = "Allow"
        Action   = local.opencode_ergo_actions
        Resource = [
          "arn:aws:bedrock:us-east-1::foundation-model/amazon.ergo-1.0",
          "arn:aws:bedrock:us-east-2::foundation-model/amazon.ergo-1.0",
          "arn:aws:bedrock:us-west-1::foundation-model/amazon.ergo-1.0",
          "arn:aws:bedrock:us-west-2::foundation-model/amazon.ergo-1.0",
        ]
        Condition = {
          StringEquals = {
            "bedrock:InferenceProfileArn" = local.opencode_ergo_profile_arn
          }
        }
      }
    ]
  })
}
