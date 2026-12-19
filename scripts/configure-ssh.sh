#!/bin/bash

set -euo pipefail

ROOT_DIR="$(cd "$(dirname "$0")/.." && pwd)"

FRONTEND_IP=$(terraform -chdir="$ROOT_DIR/terraform" output -raw frontend_public_ip)
BACKEND_IP=$(terraform -chdir="$ROOT_DIR/terraform" output -raw backend_private_ip)
DB_IP=$(terraform -chdir="$ROOT_DIR/terraform" output -raw database_private_ip)

umask 077

cat > "$ROOT_DIR/ansible/ssh_config" <<EOF
Host frontend-instance-1
    HostName $FRONTEND_IP

Host backend-instance-1
    HostName $BACKEND_IP
    ProxyJump frontend-instance-1

Host db-instance-1
    HostName $DB_IP
    ProxyJump frontend-instance-1

Host *
    User ubuntu
    IdentityFile ~/.ssh/ironhack-project1
    IdentitiesOnly yes
    StrictHostKeyChecking accept-new
EOF

echo "SSH configuration generated successfully."
