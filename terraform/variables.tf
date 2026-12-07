variable "cloudflare_api_token" {
  description = "Cloudflare API token supplied through TF_VAR_cloudflare_api_token or Jenkins Credentials."
  type        = string
  sensitive   = true
  default     = null
}

variable "cloudflare_account_id" {
  description = "Cloudflare account ID that owns the Pages project. Supply outside source control."
  type        = string
  sensitive   = true
}

variable "pages_project_name" {
  description = "Name of the Cloudflare Pages project."
  type        = string
  default     = "entrepreneur-platform"

  validation {
    condition     = can(regex("^[a-z0-9][a-z0-9-]*$", var.pages_project_name))
    error_message = "The Pages project name must use lowercase letters, digits, and hyphens."
  }
}

variable "production_branch" {
  description = "Git branch used as the Pages production branch."
  type        = string
  default     = "main"
}
