# VirtualCorp - Activitat 2

## Delegació 26

La infraestructura utilitza VirtualBox i scripts Bash
per automatitzar el desplegament dels equips.

## Templates Debian

- Debian 13.7.0 amd64.
- Debian Server amb SSH i instal·lació mínima.
- Debian Desktop amb LXQt i Falkon.
- Configuració IP mitjançant DHCP.
- Usuari administratiu sysadmin.
- Claus públiques SSH per a l'administració.
- Clonació enllaçada mitjançant snapshots.

## Proxmox VE

- Hostname: pve01.
- ISO: proxmox-ve_9.2-1.iso.
- Processadors: 4 vCPU.
- Memòria RAM: 8192 MB.
- Disc virtual: 64 GB.
- Virtualització anidada habilitada.
- Xarxa interna: privada.
- IP: 10.26.0.133/26.
- Passarel·la: 10.26.0.129.

## Adreçament

| Xarxa | Subxarxa | Passarel·la |
|---|---|---|
| pl0 | 10.26.0.0/25 | 10.26.0.1 |
| privada | 10.26.0.128/26 | 10.26.0.129 |
| dmz | 10.26.0.192/27 | 10.26.0.193 |
| pl1 | 10.26.1.0/24 | 10.26.1.1 |
| pl2 | 10.26.2.0/24 | 10.26.2.1 |
| pl3 | 10.26.3.0/25 | 10.26.3.1 |
| pl3_direccio | 10.26.3.128/25 | 10.26.3.129 |
| rt0_1 | 10.26.0.224/30 | - |
| rt1_2 | 10.26.0.228/30 | - |
| rt2_3 | 10.26.0.232/30 | - |

## Automatització

- make create_templates: preparació dels templates Debian.
- make deploy_equipment: desplegament dels equips i Proxmox.
- make deploy-routers: desplegament dels routers.

Les ISO es descarreguen i es verifiquen mitjançant SHA256.
Les contrasenyes i les claus privades es mantenen fora
del repositori.

## Inventari

Consultar el fitxer inventari.md.

## Comprovacions realitzades

- Instal·lació dels dos templates Debian.
- Accés SSH als templates.
- Instal·lació de Proxmox VE.
- Disponibilitat del dispositiu /dev/kvm.
- Connectivitat de Proxmox amb els quatre routers.
- Creació de 27 clons enllaçats.

## Incidències i tasques pendents

- Connectivitat amb Internet verificada mitjançant HTTPS a 1.1.1.1. Els pings externs presenten pèrdua de paquets.
- Validació del desplegament complet des de zero.
- Identificació individual dels sistemes clonats.
- Revisió del nombre definitiu d'equips d'usuari.
- Actualització dels diagrames físic i lògic.

Els serveis DHCP i DNS definitius es desplegaran
en activitats posteriors.

## Validació del desplegament

- 13 clons enllaçats de Debian Server verificats.
- 14 clons enllaçats de Debian Desktop verificats.
- Arrencada correcta dels 27 equips.
- Proxmox instal·lat amb virtualització imbricada i KVM.
- Connectivitat amb els quatre routers amb un 0% de pèrdua.
- Connectivitat amb Internet verificada mitjançant HTTPS.
- Incidència: pèrdua de paquets ICMP cap a Internet.
- MikroTik0 és l'únic router amb adaptador NAT.
