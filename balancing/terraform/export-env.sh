#!/usr/bin/env bash
set -euo pipefail

# Run this file with: source ./export-env.sh
# Running it with ./export-env.sh cannot change the parent shell environment.

if [[ -n "${BASH_SOURCE:-}" ]]; then
  terraform_dir="$(cd "$(dirname "$BASH_SOURCE")" && pwd)"
else
  # zsh does not define BASH_SOURCE when this file is sourced.
  terraform_dir="$PWD"
fi
ansible_dir="${terraform_dir}/../ansible"

cd "$terraform_dir"

export NGINX_IP="$(terraform output -raw nginx_public_ip)"
export NAT_IP="$(terraform output -raw nat_public_ip)"
export BACKEND1_IP="$(terraform output -raw backend_1_private_ip)"
export BACKEND2_IP="$(terraform output -raw backend_2_private_ip)"
export CLICKHOUSE_IP="$(terraform output -raw clickhouse_private_ip)"
export ANSIBLE_DIR="$ansible_dir"
export ANSIBLE_INVENTORY="$ansible_dir/inventory/hosts.yml"
export ANSIBLE_FORCE_COLOR=1
export ANSIBLE_LOCAL_TEMP=/tmp/ansible-tmp
export ANSIBLE_HOST_KEY_CHECKING=False

mkdir -p /tmp/ansible-cp "$ansible_dir/inventory"

cat > "$ANSIBLE_INVENTORY" <<EOF
all:
  vars:
    ansible_user: ubuntu
    ansible_ssh_private_key_file: ~/.ssh/id_rsa
    ansible_ssh_common_args: "-o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null -o ConnectTimeout=15 -o ServerAliveInterval=10 -o ProxyJump=ubuntu@${NAT_IP}"
    clickhouse_private_ip: ${CLICKHOUSE_IP}
  children:
    nginx_nodes:
      hosts:
        nginx:
          ansible_host: ${NGINX_IP}
          ansible_ssh_common_args: "-o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null -o ConnectTimeout=15"
    backends:
      hosts:
        backend1:
          ansible_host: ${BACKEND1_IP}
        backend2:
          ansible_host: ${BACKEND2_IP}
    clickhouse_nodes:
      hosts:
        clickhouse:
          ansible_host: ${CLICKHOUSE_IP}
EOF

printf 'IP variables loaded and Ansible inventory refreshed:\n'
printf '  NGINX_IP=%s\n' "$NGINX_IP"
printf '  NAT_IP=%s\n' "$NAT_IP"
printf '  BACKEND1_IP=%s\n' "$BACKEND1_IP"
printf '  BACKEND2_IP=%s\n' "$BACKEND2_IP"
printf '  CLICKHOUSE_IP=%s\n' "$CLICKHOUSE_IP"
printf '  ANSIBLE_INVENTORY=%s\n' "$ANSIBLE_INVENTORY"
