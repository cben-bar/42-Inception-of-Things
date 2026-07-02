#!/bin/bash

set -e

SERVER_IP=$1

apt-get update
apt-get install -y curl net-tools

curl -sfL https://get.k3s.io | sh -s - --node-ip="${SERVER_IP}" --bind-address="${SERVER_IP}" --advertise-address="${SERVER_IP}" --write-kubeconfig-mode="644"

mkdir -p /home/vagrant/.kube
cp /etc/rancher/k3s/k3s.yaml /home/vagrant/.kube/config
chown -R vagrant:vagrant /home/vagrant/.kube

echo 'alias k=kubectl' >> /home/vagrant/.bashrc

kubectl apply -f /vagrant/confs/app1/

kubectl apply -f /vagrant/confs/app2/

kubectl apply -f /vagrant/confs/app3/

kubectl apply -f /vagrant/confs