terraform {
  required_providers {
    docker = {
      source  = "kreuzwerker/docker"
      version = "~> 3.0"
    }
  }
}

provider "docker" {
  # Docker Desktop on macOS keeps its socket in the home folder
  host = "unix://${pathexpand("~/.docker/run/docker.sock")}"
}

# Custom network so the containers can find each other by name
resource "docker_network" "app_net" {
  name = "secure-web-net"
}

# Flask image built from ./app
resource "docker_image" "flask" {
  name = "flask-app:latest"
  build {
    context = "${path.module}/app"
  }
}

resource "docker_image" "nginx" {
  name = "nginx:alpine"
}

# Flask container: no ports block, so it is NOT reachable from the host
resource "docker_container" "flask" {
  name  = "flask"
  image = docker_image.flask.image_id

  networks_advanced {
    name = docker_network.app_net.name
  }
}

# Nginx container: the only one exposed, and only on localhost:8080
resource "docker_container" "nginx" {
  name  = "nginx"
  image = docker_image.nginx.image_id

  ports {
    internal = 80
    external = 8080
    ip       = "127.0.0.1"
  }

  # Bind-mount our reverse proxy config into the container
  volumes {
    host_path      = abspath("${path.module}/nginx/default.conf")
    container_path = "/etc/nginx/conf.d/default.conf"
    read_only      = true
  }

  networks_advanced {
    name = docker_network.app_net.name
  }

  # Start Flask first so Nginx can resolve "flask" on startup
  depends_on = [docker_container.flask]
}
