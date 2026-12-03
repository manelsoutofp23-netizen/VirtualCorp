#!/bin/sh
set -eu

mkdir -p /home/sysadmin/.ssh
chmod 700 /home/sysadmin/.ssh

cat /root/ssh-keys/personal.pub \
    /root/ssh-keys/sysadmin.pub \
    /root/ssh-keys/profesor.pub \
    > /home/sysadmin/.ssh/authorized_keys

chmod 600 /home/sysadmin/.ssh/authorized_keys
chown -R sysadmin:sysadmin /home/sysadmin/.ssh

printf 'sysadmin ALL=(ALL:ALL) ALL\n' > /etc/sudoers.d/sysadmin
chmod 440 /etc/sudoers.d/sysadmin
