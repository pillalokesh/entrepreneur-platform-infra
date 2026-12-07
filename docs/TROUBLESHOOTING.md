# Troubleshooting

## Terraform init or validate

Run `terraform -chdir=terraform init -backend=false` and then `terraform -chdir=terraform validate`. Init requires access to the Terraform registry. Planning requires the Cloudflare account ID and a suitably scoped API token. Apply only after reviewing the plan and receiving approval.

## Jenkins agent label

The pipeline needs the exact existing Jenkins labels supplied as `BUILD_AGENT_LABEL` and `DEPLOY_AGENT_LABEL`. Read them from **Manage Jenkins → Nodes** before running. If a stage remains queued, confirm the selected node is online and has that exact label.

## Application checkout

Set `APP_REPOSITORY_URL` to the clone URL of the separate `entrepreneur-platform` repository. For a private repository, configure Jenkins Git credentials and pass its ID as `APP_GIT_CREDENTIAL_ID`; never embed credentials in the URL.

## Build and deploy

Confirm the app has a committed `package-lock.json` for `npm ci`, a build script for `npm run build`, and produces a non-empty `dist/` directory. If the deploy stage fails, confirm the Pages project exists and the Jenkins credentials IDs `cloudflare-pages-api-token` and `cloudflare-account-id` are configured with valid values.
