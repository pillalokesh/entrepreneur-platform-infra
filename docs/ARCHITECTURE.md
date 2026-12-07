# Architecture

The application and infrastructure live in separate GitHub repositories:

- `entrepreneur-platform-infra` contains Terraform, Jenkins deployment configuration, agent image definitions, and infrastructure documentation.
- `entrepreneur-platform` contains the frontend source, package manifest and lockfile, tests, and build configuration. Jenkins checks it out at build time; no application source is copied into this repository.

```mermaid
flowchart LR
  Infra[Infrastructure repository] --> TF[Terraform plan and approved apply]
  TF --> Pages[Cloudflare Pages project: entrepreneur-platform]
  App[GitHub: entrepreneur-platform] --> Jenkins[Jenkins controller]
  Jenkins --> Build[Existing build agent]
  Build --> Test[npm ci, available tests, npm run build]
  Test --> Dist[Verified dist artifact]
  Dist --> Deploy[Existing deployment agent with Wrangler]
  Deploy --> Pages
```

The Jenkins controller and both inbound agents already exist and are reused. `docker-compose.yml` intentionally defines no services, so Docker Compose cannot create replacement containers. The build and deployment Dockerfiles document the tools expected in each agent image; do not rebuild or replace the live agents as part of this workflow.

Terraform provisions only the Cloudflare Pages project. It does not create AWS or other cloud infrastructure. Application deployment is performed by Jenkins with Wrangler after the Pages project exists.
