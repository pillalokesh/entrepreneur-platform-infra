provider "cloudflare" {
  # Optional; supply later through TF_VAR_cloudflare_api_token or a Jenkins secret.
  api_token = var.cloudflare_api_token
}
