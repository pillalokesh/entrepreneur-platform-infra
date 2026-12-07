output "pages_project_name" {
  description = "Cloudflare Pages project name."
  value       = cloudflare_pages_project.frontend.name
}

output "pages_project_url" {
  description = "Cloudflare Pages hostname after the project has been created."
  value       = "https://${cloudflare_pages_project.frontend.subdomain}"
}
