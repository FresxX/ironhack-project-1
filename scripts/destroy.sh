#!/bin/bash

set -euo pipefail

ROOT_DIR="$(cd "$(dirname "$0")/.." && pwd)"

ADMIN_IP=$(curl -4fsS https://checkip.amazonaws.com)

# Destroy application infrastructure
terraform -chdir="$ROOT_DIR/terraform" destroy \
    -var="admin_cidr=${ADMIN_IP}/32"

# Remove generated SSH configuration
rm -f "$ROOT_DIR/ansible/ssh_config"

echo "Infrastructure destroyed successfully!"
