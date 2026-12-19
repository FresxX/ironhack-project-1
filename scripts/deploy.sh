#!/bin/bash

set -euo pipefail

ROOT_DIR="$(cd "$(dirname "$0")/.." && pwd)"

# Load database credentials
set -a
source "$ROOT_DIR/.env"
set +a

: "${DB_PASSWORD:?Database password is missing}"

# Get current public IP
ADMIN_IP=$(curl -4fsS https://checkip.amazonaws.com)

# Provision infrastructure
terraform -chdir="$ROOT_DIR/terraform" init
terraform -chdir="$ROOT_DIR/terraform" apply \
    -var="admin_cidr=${ADMIN_IP}/32"

# Generate SSH configuration
"$ROOT_DIR/scripts/configure-ssh.sh"

# Get private IPs for Ansible
DB_PRIVATE_IP=$(terraform -chdir="$ROOT_DIR/terraform" output -raw database_private_ip)
BACKEND_PRIVATE_IP=$(terraform -chdir="$ROOT_DIR/terraform" output -raw backend_private_ip)

export DB_PRIVATE_IP BACKEND_PRIVATE_IP

# Wait for EC2 instances
cd "$ROOT_DIR/ansible"

ansible all -m wait_for_connection -a "timeout=180"

# Deploy the application
ansible-playbook site.yml

echo "Deployment completed successfully!"
