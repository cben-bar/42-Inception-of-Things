#!/bin/bash

YELLOW='\033[1;33m'
RED='\033[0;31m'
GREEN='\033[0;32m'
CYAN='\033[0;36m'
LIGHT_CYAN='\033[1;36m'
PURPLE='\033[0;35m'
PINK='\033[1;35m'
BLUE='\033[0;34m'
LIGHT_BLUE='\033[1;34m'
WHITE='\033[1;37m'
GRAY='\033[0;37m'
NC='\033[0m'

set -e

CLUSTER_NAME="IoT-p3-cben-bar"

echo -e "${PINK}Stopping ArgoCD tunnel...${NC}"
pkill -f "kubectl port-forward.*argocd-server" || true

echo -e "${PINK}Deleting k3d cluster...${NC}"
k3d cluster delete "$CLUSTER_NAME" || true

echo -e "${PURPLE}Done.${NC}"