# Activitat 3 - Ansible i VPN WireGuard

## Automatització amb Ansible

S'ha configurat Ansible a l'ordinador Ubuntu com a node de control.

S'han creat els rols start_vm i stop_vm per iniciar i aturar
els quatre routers MikroTik mitjançant VBoxManage.

## Execució dels playbooks

- ansible-playbook playbooks/start_routers.yml
- ansible-playbook playbooks/stop_routers.yml
- ansible-playbook playbooks/configure_wireguard.yml

## Configuració WireGuard

- Delegació: 26
- Servidor: mikrotik0
- Interfície: wireguard-vpn
- Xarxa VPN: 10.26.10.0/24
- IP servidor: 10.26.10.1/24
- IP client: 10.26.10.2/32
- Port: 51820/UDP
- Endpoint: 127.0.0.1:51820
- Xarxa privada autoritzada: 10.26.0.128/26
- AllowedIPs: 10.26.10.0/24, 10.26.0.128/26
- PersistentKeepalive: 25 segons

## Encaminament i tallafoc

VirtualBox redirigeix el port UDP 51820 cap a mikrotik0.

El tallafoc permet el trànsit WireGuard, el ping a
l'adreça del túnel i l'accés a la xarxa privada.
La resta del trànsit entrant des del túnel queda bloquejat
per les regles de filtratge configurades.

La xarxa privada està connectada directament a mikrotik0.
No s'ha afegit NAT entre el túnel i la xarxa privada.
S'ha mantingut la configuració RIP existent.

## Seguretat

Les claus privades i la configuració del client es desen
a artifacts/vpn amb permisos restrictius i fora de Git.

Les tasques que manipulen claus privades utilitzen no_log.

## Validació

- Handshake WireGuard correcte.
- Ping al servidor VPN amb un 0% de pèrdua.
- Ping a Proxmox amb un 0% de pèrdua.
- Accés SSH a Proxmox mitjançant la VPN.
- Accés directe a Internet mitjançant túnel dividit.
- Una interfície WireGuard, un peer i una adreça IP.
- Cinc regles de tallafoc sense duplicats.
- Reenviament UDP verificat.
- Connexió VPN recuperada després de desactivar-la i activar-la.

La VPN s'ha provat localment al node de control.
No s'ha validat l'accés des d'un ordinador extern.
