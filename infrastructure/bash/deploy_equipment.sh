#!/usr/bin/env bash
set -euo pipefail

clone_equipment() {
    local name="$1"
    local template="$2"
    local network="$3"
    local ram="$4"
    local cpus="$5"

    if ! VBoxManage showvminfo "$name" >/dev/null 2>&1; then
        VBoxManage clonevm "$template" \
            --snapshot base \
            --options link \
            --name "$name" \
            --register
    fi

    VBoxManage modifyvm "$name" \
        --memory "$ram" \
        --cpus "$cpus" \
        --nic1 intnet \
        --intnet1 "$network" \
        --cableconnected1 on \
        --nic2 none \
        --boot1 disk \
        --boot2 none

    echo "[OK] $name desplegado en $network"
}

# Servidores CPD
clone_equipment dbsrv template-debian-server privada 2048 2
clone_equipment infosrv template-debian-server privada 2048 2
clone_equipment websrv template-debian-server dmz 2048 2

# Servidores de impresion
for n in {0..3}; do
    clone_equipment "printer$n" template-debian-server "pl$n" 1024 1
done

# Expositores
for n in {1..4}; do
    clone_equipment "expo$n" template-debian-desktop pl0 2048 2
done


# Conserjeria
for n in {1..2}; do
    clone_equipment "conserge$n" template-debian-desktop pl0 2048 2
done

# Servidores de proyectos
for n in {1..3}; do
    network=pl1
    if [[ "$n" == 3 ]]; then
        network=pl2
    fi
    clone_equipment "projecte$n-web" template-debian-server "$network" 1024 1
    clone_equipment "projecte$n-db" template-debian-server "$network" 1024 1
done

# Desarrolladores: equipos representativos
clone_equipment dev1 template-debian-desktop pl1 2048 2
clone_equipment dev2 template-debian-desktop pl2 2048 2

# Departamentos corporativos
for name in comercial1 gestio1 marketing1; do
    clone_equipment "$name" template-debian-desktop pl3 2048 2
done

# Direccion
for n in {1..3}; do
    clone_equipment "direccio$n" template-debian-desktop pl3_direccio 2048 2
done

echo "[OK] Despliegue completado"
