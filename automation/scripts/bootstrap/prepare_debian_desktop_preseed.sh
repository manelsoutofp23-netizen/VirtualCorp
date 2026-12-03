#!/usr/bin/env bash

set -euo pipefail

PROJECT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../../.." && pwd)"

SOURCE="$PROJECT_ROOT/configs/unattended/debian-desktop.preseed"
DEST="$PROJECT_ROOT/artifacts/debian-desktop.preseed"

HASH_FILE="$HOME/.config/virtualcorp/sysadmin-password.hash"

if [[ ! -f "$SOURCE" ]]; then
    echo "[ERROR] No existe el archivo preseed."
    exit 1
fi

if [[ ! -s "$HASH_FILE" ]]; then
    echo "[ERROR] No existe el hash de contraseña."
    exit 1
fi

mkdir -p "$PROJECT_ROOT/artifacts"

HASH="$(cat "$HASH_FILE")"

if [[ ! "$HASH" =~ ^\$6\$ ]]; then
    echo "[ERROR] El hash no tiene formato SHA-512."
    exit 1
fi

cp "$SOURCE" "$DEST"

# Evitar duplicar la configuración si se ejecuta varias veces.
sed -i '/^d-i passwd\/user-password-crypted /d' "$DEST"

printf '\nd-i passwd/user-password-crypted password %s\n' "$HASH" >> "$DEST"

chmod 600 "$DEST"

echo "[OK] Archivo preseed preparado correctamente."
