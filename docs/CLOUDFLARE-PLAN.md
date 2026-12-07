# Cloudflare Pages provisioning

Terraform uses the existing pinned official `cloudflare/cloudflare` provider version (`~> 5.29.0`) to create one Pages project named `entrepreneur-platform` with production branch `main`. The account ID and API token are supplied outside source control. Terraform creates no AWS infrastructure.

Run `terraform init -backend=false`, `terraform validate`, and `terraform plan`; review the plan and obtain approval before `terraform apply`. Never run apply or destroy without approval. The Jenkins deploy pipeline is intended to run only after the project exists.

Jenkins deploys the separately maintained `entrepreneur-platform` app repository using Wrangler Direct Upload. It uses `https://entrepreneur-platform.pages.dev` as the project URL. DNS/custom domains, databases, object storage, Workers, and WAF resources are outside this configuration.
