# Jenkins pipeline

Jenkins reuses the existing controller and its two existing agents. Do not create a controller, agents, containers, volumes, or networks from this repository. The Compose file has no services.

The pipeline in the repository root checks out the separate `entrepreneur-platform` repository using `APP_REPOSITORY_URL` and `APP_BRANCH` parameters. For a private repo, set optional `APP_GIT_CREDENTIAL_ID` to the Jenkins Git username/password credential ID. Enter the verified existing build and deployment node labels as `BUILD_AGENT_LABEL` and `DEPLOY_AGENT_LABEL`; the pipeline does not assume labels. The build agent needs Git, Node.js/npm compatible with the app, and Java remoting. The deployment agent needs Wrangler and Java remoting.

The pipeline runs `npm ci`, runs `npm test` when the checked-out package defines a test script, runs `npm run build`, verifies that `dist/` exists and contains a file, then transfers that artifact to the deployment agent. It deploys to Pages project `entrepreneur-platform` using Wrangler and prints `https://entrepreneur-platform.pages.dev`.

Required Jenkins Credentials:

- Secret text ID `cloudflare-pages-api-token`: a Cloudflare API token scoped to the account and permissions needed to deploy to Pages.
- Secret text ID `cloudflare-account-id`: the Cloudflare account ID containing the project.
- If the GitHub repository is private, configure a Jenkins Git username/password credential containing the GitHub username and token, then pass its ID as `APP_GIT_CREDENTIAL_ID`. Do not put a personal access token in the repository URL or Jenkinsfile.

The Pages project must be provisioned first through the reviewed Terraform workflow. The pipeline does not provision Cloudflare resources. Starting a Jenkins build can deploy the selected application branch; do not run it until deployment is intended.
