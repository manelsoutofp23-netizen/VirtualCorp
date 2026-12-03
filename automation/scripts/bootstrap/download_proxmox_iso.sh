#!/usr/bin/env bash
set -euo pipefail

PROJECT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../../.." && pwd)"
ISO_DIR="$PROJECT_ROOT/artifacts/images/iso"
ISO="${PROXMOX_ISO_FILENAME:?Falta PROXMOX_ISO_FILENAME}"
URL="${PROXMOX_ISO_URL:?Falta PROXMOX_ISO_URL}"
SHA256="4e88fe416df9b527624a175f24c9aa07c714d3332afb1ee3dbf3879573ef2c6c"

mkdir -p "$ISO_DIR"
cd "$ISO_DIR"

if ! echo "$SHA256  $ISO" | sha256sum -c --status; then
    wget -c "$URL" -O "$ISO"
fi

echo "$SHA256  $ISO" | sha256sum -c

echo "[OK] ISO Proxmox descargada y verificada."
