#!/bin/bash

# Color definitions
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[0;33m'
NC='\033[0m' # No Color

# Function to display a message
display_message() {
    local type="$1"
    local message="$2"
    case "$type" in
        "error")
            echo -e "${RED}Error: ${message}${NC}"
            ;;
        "warning")
            echo -e "${YELLOW}Warning: ${message}${NC}"
            ;;
        "info")
            echo -e "${GREEN}${message}${NC}"
            ;;
        *)
            echo "${message}"
            ;;
    esac
}

show_menu() {
    echo -e "\n${GREEN}Docker Management Menu:${NC}"
    echo "1. Sıfırdan Kurulum (Kurulum yoksa yapar, varsa atlar)"
    echo "2. Yeniden Deploy (Mevcut servisleri günceller veya başlatır)"
    echo "3. Her Şeyi Sil (DANGER! Tüm servisler ve volumeler silinir)"
    echo "4. Çıkış"
    echo -e "Please enter your choice (1-4): ${NC}"
}

# Check if the .env file exists and load it
ENV_FILE=".env"
if [ ! -f "$ENV_FILE" ]; then
    display_message "error" "$ENV_FILE file not found! Please create it and define the necessary variables."
    exit 1
fi

# Load the .env file
if ! source "$ENV_FILE"; then
    display_message "error" "Failed to load $ENV_FILE.  Check for syntax errors."
    exit 1
fi

# Basic variables to check
REQUIRED_VARIABLES=(
    COMPOSE_DIR
)

# Function to check if a variable is defined
check_variable() {
    local var="$1"
    if [ -z "${!var}" ]; then
        display_message "error" "The $var variable is not defined in the .env file!"
        exit 1
    fi
}

# Check if all required variables are defined
display_message "info" "Checking required environment variables..."
for var in "${REQUIRED_VARIABLES[@]}"; do
    check_variable "$var"
done
display_message "info" "All required environment variables are defined."

# Function to ensure Docker is running and handle Docker group
ensure_docker_running() {
    if ! systemctl is-active docker &> /dev/null; then
        display_message "info" "Docker service is not running, checking Docker group..."
        if ! grep -q "^docker:" /etc/group; then
            display_message "warning" "Docker group not found, creating it..."
            sudo groupadd docker
            if [ $? -ne 0 ]; then
                display_message "error" "Failed to create Docker group!"
                return 1
            fi
            display_message "info" "Docker group created."
            display_message "warning" "Please ensure your user is added to the 'docker' group. You may need to log out and back in."
        fi

        display_message "info" "Starting Docker service..."
        sudo systemctl start docker.socket || {
            display_message "error" "Failed to start docker.socket!"
            return 1
        }
        sudo systemctl start docker || {
            display_message "error" "Failed to start Docker service!"
            echo "Details: systemctl status docker.service"
            echo "And: journalctl -xeu docker.service"
            return 1
        }

        sleep 2   # Wait for the service to start
        if ! systemctl is-active docker &> /dev/null; then
            display_message "error" "Docker service is still not running!"
            return 1
        fi
    fi
    return 0
}

# Function to check if the Docker Compose file exists
COMPOSE_FILE="$COMPOSE_DIR/docker-compose.yml"
check_compose_file() {
    if [ ! -f "$COMPOSE_FILE" ]; then
        display_message "error" "$COMPOSE_FILE file not found!  Please create a docker-compose.yml file in the $COMPOSE_DIR directory."
        exit 1
    fi
}

# Function to handle user choice
handle_choice() {
    local error=0
    check_compose_file
    cd "$COMPOSE_DIR" || {
        display_message "error" "Failed to change directory to $COMPOSE_DIR."
        return 1
    }
    case $1 in
        1)
            ensure_docker_running || return 1
            docker-compose up -d || {
                display_message "error" "Failed to start/create services with docker-compose."
                error=1
            }
            if [ $error -eq 0 ]; then
                display_message "info" "Services started/created!"
            fi
            ;;
        2)
            ensure_docker_running || return 1
            docker-compose up -d --force-recreate || {
                display_message "error" "Failed to redeploy services with docker-compose."
                error=1
            }
            if [ $error -eq 0 ]; then
                display_message "info" "Services redeployed!"
            fi
            ;;
        3)
            echo -e "${RED}All services and volumes will be stopped and deleted! Be extremely careful!${NC}"
            read -p "Are you absolutely sure you want to continue? [y/N]: " confirm
            if [[ "$confirm" == "y" || "$confirm" == "Y" ]]; then
                ensure_docker_running || return 1
                docker-compose down -v || {
                    display_message "error" "Failed to stop services and delete volumes."
                    error=1
                }
                if [ $error -eq 0 ]; then
                    display_message "info" "All services stopped and volumes deleted."
                fi
            else
                echo "Operation cancelled."
            fi
            ;;
        4)
            echo "Exiting..."
            exit 0
            ;;
        *)
            display_message "error" "Invalid selection! Please enter a number between 1 and 4."
            return 1
            ;;
    esac
    if [ $error -eq 0 ]; then
        display_message "info" "Operation completed!"
        return 0
    else
        return 1
    fi
}

# Main loop
while true; do
    show_menu
    read choice
    if handle_choice "$choice"; then
        sleep 2
        exit 0
    else
        echo "Press any key to try again or 'q' to quit..."
        read -n 1 input
        if [[ "$input" == "q" || "$input" == "Q" ]]; then
            exit 0
        fi
    fi
done
