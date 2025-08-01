# Narcolepsy Initial Docker Setup

This repository provides a script (`launcher.sh`) and configuration files (`.env`, `docker-compose.yml`) to facilitate the setup of a Docker environment with various services.

## Prerequisites

Before proceeding, ensure you have the following:

* **A server running a Linux distribution** (e.g., Ubuntu).
* **A GitHub account** with a Personal Access Token.

## Setup Steps

### 1. Connect to Your Server
Use SSH to connect to your server. Replace `user` and `server_ip_address` with your server credentials:

```bash
ssh user@server_ip_address
```

### 2. Install Git (If Necessary)
If Git is not already installed on your server, install it using your distribution's package manager. For Debian/Ubuntu-based systems:

```bash
sudo apt update
sudo apt install git
```

### 3. Clone the Repository (Using a GitHub Token)
To clone the private repository, you'll need a GitHub Personal Access Token.

## Generate a GitHub Personal Access Token
- Go to your GitHub account.
- Click on your profile picture in the top right corner and select Settings.
- In the left sidebar, click on Developer settings. 4. In the left sidebar, click on Personal access tokens.   
- Click on Generate new token (or Generate new token (classic) if you're using the older version).   
- Give your token a descriptive name (e.g., "Server Setup").
- Select the necessary scopes. For cloning a private repository, you'll typically need the repo scope.
- Click on Generate token.
- Copy the generated token. You won't be able to see it again, so store it securely.

## Clone the Repository
Replace YOUR_GITHUB_TOKEN with your generated token and adjust the repository URL if necessary:

```bash
git clone [https://YOUR_GITHUB_TOKEN@github.com/searoversoftware/windrover_docker_launcher.git](https://YOUR_GITHUB_TOKEN@github.com/searoversoftware/windrover_docker_launcher.git)
```

This will create a docker_launcher directory containing the repository's files.

### 4. Navigate to the Repository Directory
```bash
cd windrover_docker_launcher
```

### 5. Configure the .env File
The .env file contains environment variables required by the docker-compose.yml file.

## Verify the .env File
Ensure that the .env file is present in the docker_launcher directory. If it's missing, you may need to obtain it from the repository or create it manually.

## Edit the .env File
Open the .env file with a text editor (e.g., nano, vim):
```bash
nano .env
```

Important: Fill in the values for all the variables in this file. These are crucial for the script to work correctly.

## Example .env Content:
```bash
DOMAIN="narcolepsy.com.tr"
PORTAINER_ADMIN_NAME="narcolepsy_portainer" # not in use
PORTAINER_PASSWORD="&%X6xiD3[81" # not in use
HASHED_PASSWORD="$2y$05$82jQMjWxbIrhJyAoaZNUg.ngfY0NrbjsjiyGA3CFZXtZOl6VX8Qqm" # real password: LCAFWDlCrW50iz4
NETWORK_NAME="narcolepsy_network"
NPM_ADMIN_NAME="admin@narcolepsy.com"
NPM_ADMIN_PASS="&%X6xiD3[81"
COMPOSE_DIR="./"
DB_MYSQL_USER="narcolepsy_mariadb"
DB_MYSQL_PASSWORD="&%X6xiD3[81"
DB_MYSQL_NAME="narcolepsy_magazine"
MINIO_ROOT_USER="narcolepsy_minio"
MINIO_ROOT_PASSWORD="&%X6xiD3[81"
REDIS_PASSWORD="&%X6xiD3[81"
RABBITMQ_ROOT_USER="narcolepsy_rabbitmq"
RABBITMQ_ROOT_PASSWORD="&%X6xiD3[81"
CLOUDFLARE_TUNNEL_TOKEN="your_cloudflare_tunnel_token"
```

Replace the placeholder values with your actual desired configuration.

## For generating a hashed password: (replace the superpassword)
```bash
docker run --rm httpd:2.4-alpine htpasswd -nbB admin 'superpassword' | cut -d ":" -f 2
```

### 6. Run the launcher.sh Script
Make the script executable:
```bash
chmod +x launcher.sh
```
Run the script:
```bash
./launcher.sh
```

The script will guide you through the setup process. Follow the on-screen instructions and choose the appropriate options.

## Script Options
The launcher.sh script provides the following options:

- New Installation (docker-compose up -d): Installs Docker (if needed) and starts the services defined in docker-compose.yml.
- Repair (docker-compose down && docker-compose up -d): Stops and removes existing containers and starts them again.
- Restart Portainer (docker-compose restart portainer): Restarts the Portainer service.
- Check and Update (docker-compose pull && docker-compose up -d): Pulls the latest images and updates the services.
- Stop and Delete Everything (docker-compose down -v): Stops and removes all containers and volumes. Use with extreme caution! This will delete your data.
- Exit: Exits the script.

## Important Notes
- .env Configuration: Ensure that all variables in the .env file are correctly configured before running the script.
- Disk Space: Make sure your server has enough free disk space, especially if you're installing Docker for the first time.
- Security: Keep your GitHub Personal Access Token and other sensitive information (passwords, tokens) secure. Do not share them.
- Docker Compose: The docker-compose.yml file defines the services to be deployed. Review and modify it as needed.

This README provides a general guide. Adapt the instructions as necessary for your specific environment and requirements.

### This README.md file covers the installation process, explains the use of a GitHub token, and details the script's options. Remember to adjust the content to match any specific requirements or details of your repository.
