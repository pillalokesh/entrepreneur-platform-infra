# entrepreneur-platform infrastructure

This repository contains infrastructure and deployment configuration only. The frontend source is maintained separately in the GitHub repository `entrepreneur-platform`; Jenkins checks out that repository when a pipeline build runs.

## Provision then deploy

1. Run `terraform -chdir=terraform init -backend=false` and `terraform -chdir=terraform validate`.
2. Supply `TF_VAR_cloudflare_api_token` and `TF_VAR_cloudflare_account_id` through a secure environment, then run `terraform -chdir=terraform plan`.
3. Review the plan and obtain approval before running `terraform -chdir=terraform apply`. This creates the Cloudflare Pages project `entrepreneur-platform` with production branch `main`. It creates no AWS infrastructure.
4. Run the Jenkins pipeline after the project exists. Set the required `APP_REPOSITORY_URL`, verified `BUILD_AGENT_LABEL`, and verified `DEPLOY_AGENT_LABEL` parameters. `APP_BRANCH` defaults to `main`; set `APP_GIT_CREDENTIAL_ID` if the application repository is private.
5. Jenkins installs dependencies, runs available tests, builds and verifies `dist/`, then deploys it with Wrangler. The printed URL is `https://entrepreneur-platform.pages.dev`.

See [setup](docs/SETUP.md), [Jenkins pipeline](docs/JENKINS.md), and [security](docs/SECURITY.md) for details. The existing Jenkins controller and agents are reused; this repository does not create them. Never run Terraform apply or destroy without approval, and do not start a deployment until it is intended.
