#!/bin/bash
# RESTAURAR a TV CinePlay numa VPS nova direto do backup no GitHub (com o ffplayout 2.10 ja instalado)
(
set -e
apt-get update -qq && DEBIAN_FRONTEND=noninteractive apt-get install -y -qq git openssl >/dev/null
read -rp "Repositorio do backup (git@github.com:usuario/tv-cineplay-backup.git): " REPO < /dev/tty; export REPO
mkdir -p /root/.ssh && chmod 700 /root/.ssh
[ -f /root/.ssh/backup_github ] || ssh-keygen -q -t ed25519 -N "" -C "restaurar-$(hostname)" -f /root/.ssh/backup_github
echo; echo "Cole esta chave no GitHub > repositorio do backup > Settings > Deploy keys (marque Allow write access):"; echo
cat /root/.ssh/backup_github.pub; echo
read -rp "Depois de adicionar, aperte Enter..." _ < /dev/tty
rm -rf /root/restaurar-tmp
GIT_SSH_COMMAND="ssh -i /root/.ssh/backup_github -o IdentitiesOnly=yes -o StrictHostKeyChecking=accept-new" git clone -q --depth 1 "$REPO" /root/restaurar-tmp
bash /root/restaurar-tmp/restaurar.sh
rm -rf /root/restaurar-tmp
)
