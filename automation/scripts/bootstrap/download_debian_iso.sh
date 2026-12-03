#!/usr/bin/env bash

set -euo pipefail

: "${DEBIAN_ISO_URL:?Falta DEBIAN_ISO_URL}"
: "${DEBIAN_ISO_FILENAME:?Falta DEBIAN_ISO_FILENAME}"
: "${ISO_DIR:?Falta ISO_DIR}"

mkdir -p "$ISO_DIR"

ISO_PATH="${ISO_DIR}/${DEBIAN_ISO_FILENAME}"
CHECKSUM_URL="${DEBIAN_ISO_URL%/*}/SHA256SUMS"

MANIFEST=$(mktemp)
TEMP_ISO="${ISO_PATH}.part"

trap 'rm -f "$MANIFEST" "$TEMP_ISO"' EXIT

echo "[INFO] Descargando sumas SHA256 oficiales..."

curl -fLsS --retry 3 "$CHECKSUM_URL" -o "$MANIFEST"

EXPECTED=$(awk -v filename="$DEBIAN_ISO_FILENAME" \
    '$2 == filename || $2 == "*" filename {print $1; exit}' \
    "$MANIFEST")

if [[ ! "$EXPECTED" =~ ^[a-fA-F0-9]{64}$ ]]; then
    echo "[ERROR] No se encontró el checksum de Debian." >&2
    exit 1
fi

if [[ -f "$ISO_PATH" ]]; then
    if printf '%s  %s\n' "$EXPECTED" "$ISO_PATH" | sha256sum -c --status; then
        echo "[OK] La ISO ya existe y es correcta."
        exit 0
    fi
    echo "[ERROR] La ISO existente no supera la verificación." >&2
    exit 1
fi

echo "[INFO] Descargando Debian..."

curl -fL --retry 3 "$DEBIAN_ISO_URL" -o "$TEMP_ISO"

echo "[INFO] Verificando integridad..."

printf '%s  %s\n' "$EXPECTED" "$TEMP_ISO" | sha256sum -c

mv "$TEMP_ISO" "$ISO_PATH"

echo "[OK] Debian descargado y verificado correctamente."
