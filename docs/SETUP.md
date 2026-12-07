# Infrastructure and deployment workflow

The Jenkins controller and build/deployment agents already exist. This repository does not create or modify them. `docker-compose.yml` contains no services and must not be used to provision replacement Jenkins infrastructure.

## Provision Cloudflare Pages first

From the repository root, with Terraform installed and network access to the Terraform registry:

```powershell
terraform -chdir=terraform init -backend=false
terraform -chdir=terraform validate
```

Set `TF_VAR_cloudflare_api_token` and `TF_VAR_cloudflare_account_id` in the current shell (or provide them via an approved secure Terraform execution environment), then inspect the plan:

```powershell
terraform -chdir=terraform plan
```

Review the plan and obtain approval before running `terraform -chdir=terraform apply`. The configuration creates the Cloudflare Pages project `entrepreneur-platform` with production branch `main`. It creates no AWS infrastructure. Do not run apply or destroy without approval.

## Build and deploy from Jenkins second

After Terraform has provisioned the project, run the root `Jenkinsfile` as a Jenkins pipeline. Supply:

- `APP_REPOSITORY_URL`: HTTPS clone URL of the separate `entrepreneur-platform` GitHub repository.
- `APP_GIT_CREDENTIAL_ID`: optional Jenkins Git credential ID if that repository is private.
- `APP_BRANCH`: branch to build and deploy, normally `main`.
- `BUILD_AGENT_LABEL` and `DEPLOY_AGENT_LABEL`: exact labels verified in the live Jenkins node configuration.

Jenkins checks out the application repo, runs `npm ci`, runs available tests, builds with `npm run build`, verifies `dist/`, and deploys it to Pages with Wrangler. See [Jenkins pipeline](JENKINS.md) for credentials and agent requirements.
