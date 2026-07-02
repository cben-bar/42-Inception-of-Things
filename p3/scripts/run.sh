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

echo -e "${LIGHT_CYAN}[1/6] Creating k3d cluster...${NC}"
if ! k3d cluster list | grep -q "^${CLUSTER_NAME}"; then
  k3d cluster create "${CLUSTER_NAME}"
else
  echo -e "${YELLOW}Cluster ${CLUSTER_NAME} already exists.${NC}"
fi

echo -e "${LIGHT_CYAN}[2/6] Creating namespaces...${NC}"
kubectl create namespace argocd --dry-run=client -o yaml | kubectl apply -f -
kubectl create namespace dev --dry-run=client -o yaml | kubectl apply -f -

echo -e "${LIGHT_CYAN}[3/6] Installing Argo CD...${NC}"
if ! kubectl get deployment argocd-server -n argocd >/dev/null 2>&1; then
  kubectl apply --server-side --force-conflicts -n argocd \
    -f https://raw.githubusercontent.com/argoproj/argo-cd/stable/manifests/install.yaml
else
  echo -e "${YELLOW}Argo CD already installed.${NC}"
fi

echo -e "${LIGHT_CYAN}[4/6] Waiting for Argo CD...${NC}"
kubectl wait --for=condition=available deployment/argocd-server -n argocd --timeout=300s

echo -e "${LIGHT_CYAN}[5/6] Creating Argo CD Application...${NC}"
kubectl apply -f confs/application.yaml

echo -e "${GREEN}Infrastructure ready.${NC}"

echo -e "${LIGHT_CYAN}[6/6] Launching Argo CD server...${NC}"
pkill -f "kubectl port-forward.*argocd-server" || true
kubectl port-forward svc/argocd-server -n argocd --address 0.0.0.0 8080:443 >/tmp/argocd-port-forward.log 2>&1 &

until curl -sk https://localhost:8080 >/dev/null 2>&1; do
  sleep 1
done

ARGOCD_PASSWORD=$(kubectl get secret argocd-initial-admin-secret -n argocd -o jsonpath="{.data.password}" | base64 -d)

echo -e "${GREEN}Argo CD server is up.${NC}"
echo -e "${PURPLE}URL:      https://localhost:8080${NC}"
echo -e "${PURPLE}Login:    admin${NC}"
echo -e "${PURPLE}Password: ${ARGOCD_PASSWORD}${NC}"