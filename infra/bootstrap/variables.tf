variable "account_id" {
  description = "Target account (03 §1.1). A dedicated member account in o-tgrpltm4zn is preferred (Q-I1)."
  type        = string
  default     = "097610387654" # UNVERIFIED: operator confirms the account (changes if a dedicated member account is used)
}

variable "region" {
  type    = string
  default = "us-east-1"
}

variable "state_bucket_name" {
  description = "Defaults to shrincs-review-tofu-state-<account_id>. Must equal the bucket in envs/prod/backend.tf."
  type        = string
  default     = null
}

variable "trail_bucket_name" {
  description = "Defaults to shrincs-review-cloudtrail-<account_id>."
  type        = string
  default     = null
}

variable "trail_lock_days" {
  description = "CloudTrail bucket Object Lock in COMPLIANCE mode (03 §2.3 G: for example 90 days)."
  type        = number
  default     = 90
}

variable "monthly_budget_usd" {
  description = "Account budget (owner decision, session 3: $3,000/month, ADR 5080). Alerts only: no Budgets action is attached."
  type        = number
  default     = 3000
  validation {
    condition     = var.monthly_budget_usd > 0
    error_message = "monthly_budget_usd must be positive."
  }
}

variable "budget_alert_thresholds_usd" {
  description = "Email alerts on actual spend (owner decision, session 3: $500, $1,000, $2,000 and $3,000 a month; ADR 5080)."
  type        = list(number)
  default     = [500, 1000, 2000, 3000]
}

variable "alert_email" {
  description = "Budget alert address (03 §5.1 action 12). Mail to the domain is received by SES (ADR 5081)."
  type        = string
  default     = "ops+alerts@shrincs.review"
}

variable "backups_bucket_arn" {
  description = "ARN of the production backups bucket when using a custom name prefix. Defaults to the standard production bucket for this account."
  type        = string
  default     = null
}

variable "manage_protocol_signing_cmk" {
  description = "When true (after importing 18dcf996-1cc2-4651-9855-82f32974bc62), manages the dedicated KMS CMK for /shrincs/protocol-signing/* with an explicit EC2 coding-box role deny and MFA policy-change protection."
  type        = bool
  default     = false
}

variable "denied_protocol_signing_principal_arns" {
  description = "Principal ARN patterns explicitly denied crypto and policy-mutation rights on alias/shrincs-protocol-signing (never empty when manage_protocol_signing_cmk = true)."
  type        = list(string)
  default     = []
}

variable "enable_github_oidc_provider" {
  description = "Provision account-level token.actions.githubusercontent.com IAM OIDC provider for private org stacks (patron-swarm, shrincs-triage-box)."
  type        = bool
  default     = true
}
