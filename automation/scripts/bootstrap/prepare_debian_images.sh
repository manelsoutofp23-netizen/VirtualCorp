#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../../.." && pwd)"
cd "$ROOT"

BOOTSTRAP="$ROOT/automation/scripts/bootstrap"
ISO_DIR="$ROOT/artifacts/images/iso"

mkdir -p artifacts/boot-config
mkdir -p configs/unattended/ssh

cp "$HOME/.ssh/id_ed25519.pub" configs/unattended/ssh/personal.pub
cp configs/ssh/vcorp_sysadmin.pub configs/unattended/ssh/sysadmin.pub
cp configs/ssh/vcorp_auditor.pub configs/unattended/ssh/profesor.pub

bash "$BOOTSTRAP/download_debian_iso.sh"

rm -f artifacts/boot-config/grub-original.cfg

xorriso -osirrox on \
    -indev "${ISO_DIR}/${DEBIAN_ISO_FILENAME}" \
    -extract /boot/grub/grub.cfg artifacts/boot-config/grub-original.cfg

cat > artifacts/boot-config/grub.cfg <<'GRUB'
set default=0
set timeout=3

menuentry 'VirtualCorp - Debian Automatico' {
    linux /install.amd/vmlinuz auto=true priority=critical preseed/file=/cdrom/preseed.cfg locale=es_ES.UTF-8 keyboard-configuration/xkb-keymap=es --- quiet
    initrd /install.amd/initrd.gz
}
GRUB

bash "$BOOTSTRAP/prepare_debian_preseed.sh"
bash "$BOOTSTRAP/prepare_debian_desktop_preseed.sh"

rm -f "$ISO_DIR/debian-server-auto.iso"
rm -f "$ISO_DIR/debian-desktop-auto.iso"

bash "$BOOTSTRAP/create_debian_server_iso.sh"
bash "$BOOTSTRAP/create_debian_desktop_iso.sh"

echo "[OK] Imagenes Debian preparadas"
