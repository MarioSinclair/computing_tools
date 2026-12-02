# CI/CD Pipeline: Secure Web App (Nginx + Flask)

A GitHub Actions pipeline that builds a Flask Docker image, deploys it with Terraform, and tests it automatically on every push to `main`.

It builds on my Terraform assignment (Option 1 – Secure Web Application):

- **nginx**: reverse proxy, the only container exposed to the host (`127.0.0.1:8080`)
- **flask**: Python app with `/` and `/health`, with no host ports (private)
- Both containers are on the custom network `secure-web-net`. Nginx reaches Flask by container name, and the Nginx config is bind-mounted from `nginx/default.conf`.

## Pipeline (`.github/workflows/ci-cd.yml`)

**Deployment environment:** local Docker (Option A). The workflow runs on a GitHub-hosted Ubuntu runner, which has Docker preinstalled, so Terraform's Docker provider deploys to the runner's own Docker. No secrets or extra setup are needed.

Trigger: every push to `main` (or run it manually from the Actions tab).

1. Check out the repo
2. Build the Flask image: `docker build -t flask-app:latest ./app`
3. `terraform init`, `terraform fmt -check`, `terraform validate`
4. `terraform apply` deploys the network and both containers
5. `docker ps` and `docker network inspect` show what was created
6. `./test.sh` tests the running app and fails the pipeline if any test fails
7. `terraform plan -detailed-exitcode` fails if the deployment doesn't match the config
8. `terraform destroy` cleans up (always runs)

## Files

| File | Purpose |
|------|---------|
| `.github/workflows/ci-cd.yml` | GitHub Actions workflow |
| `main.tf` | Terraform config: network, images, containers |
| `app/` | Flask app and Dockerfile |
| `nginx/default.conf` | Reverse proxy config (bind-mounted into Nginx) |
| `test.sh` | Automated tests, exits with 1 if any test fails |

## Run locally

```bash
docker build -t flask-app:latest ./app
terraform init
terraform apply
./test.sh          # exit code 0 = all tests passed
terraform plan     # should report: No changes
terraform destroy
```

> **macOS (Docker Desktop):** create a `terraform.tfvars` file (it is git-ignored) with:
> `docker_host = "unix:///Users/<your-username>/.docker/run/docker.sock"`
