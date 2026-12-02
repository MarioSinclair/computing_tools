# Terraform & Docker: Secure Web Application

**Selected option:** Option 1 – Secure Web Application (Nginx + Flask)

Terraform creates a custom Docker network with two containers:

- **nginx**: reverse proxy, the only container exposed to the host (`127.0.0.1:8080`)
- **flask**: Python app with `/` and `/health` endpoints, with no host ports (private)

Nginx forwards requests to Flask using the container name `flask` (not an IP). The Nginx config is bind-mounted from `nginx/default.conf`.

**Why it matters:** Production web apps are usually set up this way. A reverse proxy is the single public entry point and the app server is never exposed directly, which reduces the attack surface.

## Files

| File | Purpose |
|------|---------|
| `main.tf` | Terraform config: network, images, containers |
| `app/` | Flask app and Dockerfile |
| `nginx/default.conf` | Reverse proxy config (bind-mounted into Nginx) |
| `test.sh` | Automated tests, exits with 1 if any test fails |

## Deploy

```bash
terraform init
terraform fmt
terraform validate
terraform plan
terraform apply
```

> The provider uses Docker Desktop's macOS socket (`~/.docker/run/docker.sock`). On Linux, change `host` in `main.tf` to `unix:///var/run/docker.sock`.

## Test

```bash
docker ps
docker network inspect secure-web-net

curl http://localhost:8080/health                       # Flask reached through Nginx
docker exec nginx wget -qO- http://flask:5000/health    # container-to-container by name
docker exec nginx cat /etc/nginx/conf.d/default.conf    # bind-mounted config
./test.sh                                               # all tests, exit code 0 = pass

terraform plan    # should report: No changes
```

## Destroy

```bash
terraform destroy
```
