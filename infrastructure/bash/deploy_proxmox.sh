#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
cd "$ROOT"

if VBoxManage showvminfo pve01 >/dev/null 2>&1; then
    echo "[OK] pve01 ya existe"
    exit 0
fi

BOOTSTRAP="$ROOT/automation/scripts/bootstrap"
ISO_DIR="$ROOT/artifacts/images/iso"

mkdir -p configs/unattended/ssh
cp "$HOME/.ssh/id_ed25519.pub" configs/unattended/ssh/personal.pub
cp configs/ssh/vcorp_auditor.pub configs/unattended/ssh/profesor.pub

bash "$BOOTSTRAP/download_proxmox_iso.sh"

rm -f "$ISO_DIR/proxmox-ve-auto.iso"

bash "$BOOTSTRAP/create_proxmox_iso.sh"

VBoxManage createvm --name pve01 --ostype Debian_64 --register

VBoxManage modifyvm pve01 \
    --memory 8192 \
    --cpus 4 \
    --nested-hw-virt on \
    --firmware efi \
    --nic1 intnet \
    --intnet1 privada \
    --cableconnected1 on \
    --nic2 none \
    --boot1 disk \
    --boot2 dvd

VBoxManage createmedium disk \
    --filename "$ROOT/artifacts/images/pve01.vdi" \
    --size 65536 --format VDI --variant Standard

VBoxManage storagectl pve01 \
    --name SATA --add sata --controller IntelAhci

VBoxManage storageattach pve01 \
    --storagectl SATA --port 0 --device 0 \
    --type hdd --medium "$ROOT/artifacts/images/pve01.vdi"

VBoxManage storageattach pve01 \
    --storagectl SATA --port 1 --device 0 \
    --type dvddrive --medium "$ISO_DIR/proxmox-ve-auto.iso"

VBoxManage startvm pve01 --type headless

echo "[OK] Instalacion desatendida de Proxmox iniciada"
