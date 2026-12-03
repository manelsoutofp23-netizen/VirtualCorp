#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
cd "$ROOT"

BOOTSTRAP="$ROOT/automation/scripts/bootstrap"
ISO_DIR="$ROOT/artifacts/images/iso"

create_template() {
    local name="template-debian-$1"
    local ram="$2"
    local iso="$ISO_DIR/debian-$1-auto.iso"
    local disk="$ROOT/artifacts/images/$name.vdi"

    if VBoxManage showvminfo "$name" >/dev/null 2>&1; then
        if VBoxManage snapshot "$name" list --machinereadable | grep -q '="base"'; then
            echo "[OK] $name ya preparado"
            return
        fi
        echo "[ERROR] $name existe sin snapshot base"
        return 1
    fi

    VBoxManage createvm --name "$name" --ostype Debian_64 --register

    VBoxManage modifyvm "$name" \
        --memory "$ram" --cpus 2 \
        --firmware efi --nic1 nat \
        --graphicscontroller vmsvga --vram 128 \
        --boot1 disk --boot2 dvd

    VBoxManage createmedium disk \
        --filename "$disk" --size 20480 --format VDI

    VBoxManage storagectl "$name" \
        --name SATA --add sata --controller IntelAhci

    VBoxManage storageattach "$name" \
        --storagectl SATA --port 0 --device 0 \
        --type hdd --medium "$disk"

    VBoxManage storageattach "$name" \
        --storagectl SATA --port 1 --device 0 \
        --type dvddrive --medium "$iso"

    VBoxManage startvm "$name" --type headless

    echo "[INFO] Instalando $name"

    local deadline=$((SECONDS + 7200))
    until VBoxManage showvminfo "$name" --machinereadable | grep -q '^VMState="poweroff"'; do
        if (( SECONDS >= deadline )); then
            echo "[ERROR] Tiempo de instalacion agotado"
            return 1
        fi
        sleep 15
    done

    sleep 5

    VBoxManage storageattach "$name" \
        --storagectl SATA --port 1 --device 0 \
        --type dvddrive --medium none

    VBoxManage modifyvm "$name" \
        --nic1 none --boot1 disk --boot2 none

    VBoxManage snapshot "$name" take base

    echo "[OK] $name preparado"
}

if ! VBoxManage showvminfo template-debian-server >/dev/null 2>&1 ||
   ! VBoxManage showvminfo template-debian-desktop >/dev/null 2>&1; then
    bash "$BOOTSTRAP/prepare_debian_images.sh"
fi

create_template server 2048
create_template desktop 4096
