#!/usr/bin/env bash
set -euo pipefail
umask 077

PROJECT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../../.." && pwd)"
ISO_DIR="$PROJECT_ROOT/artifacts/images/iso"
ANSWER="$PROJECT_ROOT/artifacts/proxmox-answer.toml"

HASH="$(cat "$HOME/.config/virtualcorp/proxmox-password.hash")"
PERSONAL="$(cat "$PROJECT_ROOT/configs/unattended/ssh/personal.pub")"
PROFESOR="$(cat "$PROJECT_ROOT/configs/unattended/ssh/profesor.pub")"

cat > "$ANSWER" <<TOML
[global]
keyboard = "es"
country = "es"
fqdn = "pve01.virtualcorp.local"
mailto = "admin@example.com"
timezone = "Europe/Madrid"
root-password-hashed = "$HASH"
root-ssh-keys = ["$PERSONAL", "$PROFESOR"]
reboot-on-error = false

[network]
source = "from-answer"
cidr = "10.26.0.133/26"
gateway = "10.26.0.129"
dns = "1.1.1.1"
filter.ID_NET_NAME_PATH = "enp0s3"

[disk-setup]
filesystem = "ext4"
disk-list = ["sda"]
TOML

proxmox-auto-install-assistant validate-answer "$ANSWER"

proxmox-auto-install-assistant prepare-iso \
    "${ISO_DIR}/${PROXMOX_ISO_FILENAME}" \
    --fetch-from iso \
    --answer-file "$ANSWER" \
    --output "$ISO_DIR/proxmox-ve-auto.iso"

echo "[OK] ISO automatica de Proxmox creada."
