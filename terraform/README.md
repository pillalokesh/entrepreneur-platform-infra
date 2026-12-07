# Cloudflare Pages Terraform configuration

This Terraform root provisions the Cloudflare Pages project `entrepreneur-platform` with production branch `main` through `cloudflare_pages_project`. The official Cloudflare provider remains pinned to `~> 5.29.0`. No AWS resources are defined.

From the repository root, run:

```powershell
terraform -chdir=terraform init -backend=false
terraform -chdir=terraform validate
terraform -chdir=terraform plan
```

Before planning, provide `TF_VAR_cloudflare_api_token` and `TF_VAR_cloudflare_account_id` through a protected environment. Review and approve the plan before running `terraform -chdir=terraform apply`. Never apply or destroy without approval. The Jenkins application deployment should run only after the project exists.

Do not commit credentials, plans, or state. `.gitignore` excludes generated state and provider data. For shared use, configure reviewed remote state with encryption, access controls, locking, and recovery before applying.
