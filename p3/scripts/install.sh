#!/bin/bash

YELLOW='\033[1;33m'
RED='\033[0;31m'
GREEN='\033[0;32m'
CYAN='\033[0;36m'
LIGHT_BLUE='\033[1;34m'
PURPLE='\033[0;35m'
PINK='\033[1;35m'
BLUE='\033[0;34m'
CYAN='\033[1;34m'
WHITE='\033[1;37m'
GRAY='\033[0;37m'
NC='\033[0m'

set -e

echo -e "${CYAN}[1/4] Installing Docker...${NC}"
sudo apt update
sudo apt install -y docker.io curl

sudo systemctl enable --now docker
sudo usermod -aG docker "$USER"

echo -e "${CYAN}[2/4] Installing kubectl...${NC}"
if ! command -v kubectl >/dev/null 2>&1; then
  curl -LO "https://dl.k8s.io/release/$(curl -L -s https://dl.k8s.io/release/stable.txt)/bin/linux/amd64/kubectl"
  chmod +x kubectl
  sudo mv kubectl /usr/local/bin/kubectl
fi

echo -e "${CYAN}[3/4] Installing k3d...${NC}"
if ! command -v k3d >/dev/null 2>&1; then
  curl -s https://raw.githubusercontent.com/k3d-io/k3d/main/install.sh | bash
fi

echo -e "${CYAN}[4/4] Checking versions...${NC}"
docker --version || sudo docker --version
kubectl version --client
k3d version

echo -e "${GREEN}Install done. You may need to logout/login for Docker group permissions.${NC}\n${PURPLE}Please run run.sh first.${NC}"