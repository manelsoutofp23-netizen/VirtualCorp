#!/usr/bin/env bash

set -euo pipefail

PROJECT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../../.." && pwd)"

ORIGINAL="${ISO_DIR}/${DEBIAN_ISO_FILENAME}"
OUTPUT="$PROJECT_ROOT/artifacts/images/iso/debian-desktop-auto.iso"

PRESEED="$PROJECT_ROOT/artifacts/debian-desktop.preseed"
SSH_DIR="$PROJECT_ROOT/configs/unattended/ssh"
SCRIPT="$PROJECT_ROOT/configs/unattended/scripts/configure-ssh.sh"

for file in "$ORIGINAL" "$PRESEED" "$SCRIPT" \
            "$SSH_DIR/personal.pub" "$SSH_DIR/sysadmin.pub"; do
    if [[ ! -s "$file" ]]; then
        echo "[ERROR] Falta el archivo: $file"
        exit 1
    fi
done

echo "[INFO] Creando ISO personalizada..."

xorriso \
    -indev "$ORIGINAL" \
    -outdev "$OUTPUT" \
    -boot_image any replay \
    -map "$PRESEED" /preseed.cfg \
    -map "$PROJECT_ROOT/artifacts/boot-config/grub.cfg" /boot/grub/grub.cfg \
    -map "$SSH_DIR" /ssh \
    -map "$SCRIPT" /scripts/configure-ssh.sh \
    -commit

echo "[OK] ISO personalizada creada:"
echo "$OUTPUT"
