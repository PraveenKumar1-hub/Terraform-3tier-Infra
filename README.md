# QKart Infrastructure as Code (Terraform)

Multi-environment (Dev/Prod) infrastructure for QKart e-commerce application using Terraform and Docker.

## Key Features
- **Multi-Environment Isolation:** Separate states using Terraform Workspaces.
- **Security:** Secrets managed via `.tfvars` (Git-ignored).
- **Compliance:** Policy as Code implemented using OPA.
- **Resilience:** Persistent Docker volumes for database data.

## Deployment
1. `terraform workspace new dev`
2. `terraform apply`
