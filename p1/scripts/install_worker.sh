#!/bin/bash

set -e

SERVER_IP=$1
WORKER_IP=$2

apt-get update
apt-get install -y curl netcat-openbsd

while [ ! -f /vagrant/token ]; do
  echo "Waiting for K3s token from server..."
  sleep 2
done

TOKEN=$(cat /vagrant/token)

while ! nc -z "${SERVER_IP}" 6443; do
  echo "Waiting for K3s server API..."
  sleep 2
done

curl -sfL https://get.k3s.io | K3S_URL="https://${SERVER_IP}:6443" K3S_TOKEN="${TOKEN}" INSTALL_K3S_EXEC="agent --node-ip=${WORKER_IP}" sh -