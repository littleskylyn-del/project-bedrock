variable "budget_email" {
  description = "Email address for Bedrock budget alerts on AWS."
  type        = string
  default     = null
}

resource "aws_budgets_budget" "bedrock" {
  count = var.use_emulator ? 0 : 1

  name         = "bedrock-budget"
  budget_type  = "COST"
  limit_amount = "20"
  limit_unit   = "USD"
  time_unit    = "MONTHLY"

  cost_filter {
    name   = "TagKeyValue"
    values = ["Project$barakat-2026-capstone"]
  }

  notification {
    comparison_operator        = "GREATER_THAN"
    threshold                  = 80
    threshold_type             = "PERCENTAGE"
    notification_type          = "ACTUAL"
    subscriber_email_addresses = var.budget_email == null ? [] : [var.budget_email]
  }

  lifecycle {
    precondition {
      condition     = try(trimspace(var.budget_email) != "", false)
      error_message = "Set TF_VAR_budget_email to your alert email before planning on real AWS."
    }
  }
}
