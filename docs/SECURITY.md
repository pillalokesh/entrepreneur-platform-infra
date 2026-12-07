# Security

- Keep the app source in its separate `entrepreneur-platform` repository. Do not copy it or credentials into this infrastructure repository.
- Store Cloudflare values in Jenkins Credentials: secret text `cloudflare-pages-api-token` and `cloudflare-account-id`. Scope the API token to the required Cloudflare account and Pages permissions.
- Supply Terraform credentials through protected environment variables or a secure CI credential binding. Never commit API tokens, `.env` files, Terraform state/plans, or Jenkins home data.
- Use the optional `APP_GIT_CREDENTIAL_ID` Jenkins credential parameter for private GitHub repositories. Never place a token in `APP_REPOSITORY_URL`.
- Review and approve Terraform plans before apply. Never run apply or destroy without approval.
- Existing Jenkins services are managed outside this repository. Do not use Compose commands that create, remove, or recreate Jenkins resources.
