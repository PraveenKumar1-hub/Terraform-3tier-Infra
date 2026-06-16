# 1. Network banao taaki saare containers aapas mein baat kar sakein
resource "docker_network" "qkart_net" {
  name = "${terraform.workspace}-qkart-network"
}

# 2. Database Volume (Taaki container delete hone par bhi data safe rahe)
resource "docker_volume" "db_data" {
  name = "${terraform.workspace}-db-volume"
}

# 3. DATABASE TIER (MongoDB)
resource "docker_container" "database" {
  name  = "${terraform.workspace}-qkart-db"
  image = "mongo:latest"
  
  networks_advanced { name = docker_network.qkart_net.name }

  env = [
    "MONGO_INITDB_ROOT_USERNAME=admin",
    "MONGO_INITDB_ROOT_PASSWORD=${var.db_password}"
  ]

  # DATABASE TIER ke andar DB_HOST ki zaroorat nahi hoti, 
  # kyunki MongoDB apne aap 'localhost' par hi chalta hai.
  
  volumes {
    volume_name    = docker_volume.db_data.name
    container_path = "/data/db"
  }
}

# 4. BACKEND API TIER (QEats / QKart Backend Service)
resource "docker_container" "backend" {
  name       = "${terraform.workspace}-qkart-backend"
  image      = "node:18-alpine"
  # 🔥 YEH COMMAND YAHAN LIKHNI HAI (Image ke thik niche) 🔥
  command    = ["tail", "-f", "/dev/null"]
  depends_on = [docker_container.database]
  
  networks_advanced { name = docker_network.qkart_net.name }

  env = [
    # Yahan hum reference de sakte hain kyunki Database container pehle ban chuka hoga
    "DB_HOST=${terraform.workspace}-qkart-db", 
    "DB_PASSWORD=${var.db_password}"
  ]
}

# 5. FRONTEND TIER (Nginx Web Server)
resource "docker_container" "frontend" {
  name  = "${terraform.workspace}-qkart-frontend"
  image = "nginx:latest"
  networks_advanced { name = docker_network.qkart_net.name }

  ports {
    internal = 80
    # Workspace check: Dev hai toh 8085, Prod hai toh 9095
    external = terraform.workspace == "prod" ? 9095 : 8085
  }
}

# 6. MONITORING TIER (Count Wala Jugad )
# Yeh container sirf tabhi banega jab workspace 'prod' ho AUR variable true ho!
resource "docker_container" "metrics" {
  count = (terraform.workspace == "prod" && var.enable_monitoring) ? 1 : 0

  name  = "prod-qkart-metrics"
  image = "grafana/grafana:latest"
  ports {
    internal = 3000
    external = 3000
  }
}