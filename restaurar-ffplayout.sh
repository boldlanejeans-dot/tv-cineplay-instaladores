#!/bin/bash
# RESTAURAR a TV CinePlay numa VPS nova, a partir do backup criptografado no GitHub.
# Antes: instale o ffplayout 2.10 na VPS nova. Depois cole este arquivo inteiro no terminal (como root).
(
set -e
[ "$(id -u)" = 0 ] || { echo "ERRO: rode como root"; exit 1; }
if ! command -v ffplayout >/dev/null && [ ! -d /usr/share/ffplayout ]; then
  echo "ERRO: instale primeiro o ffplayout 2.10 nesta VPS (mesma versao da antiga) e rode de novo."; exit 1
fi
export DEBIAN_FRONTEND=noninteractive
command -v git >/dev/null && command -v openssl >/dev/null && command -v python3 >/dev/null || \
  { apt-get update -qq && apt-get install -y -qq git openssl python3 >/dev/null; }

REPO="${REPO:-}"
until echo "$REPO" | grep -Eq '^git@github\.com:[A-Za-z0-9_.-]+/[A-Za-z0-9_.-]+\.git$'; do
  read -rp "Repositorio do backup (ex.: git@github.com:usuario/tv-cineplay-backup.git): " REPO < /dev/tty
done

# chave de acesso so leitura para esta VPS
CH=/root/.ssh/backup_github
mkdir -p /root/.ssh && chmod 700 /root/.ssh
[ -f "$CH" ] || ssh-keygen -q -t ed25519 -N "" -C "restaurar-$(hostname)" -f "$CH"
export GIT_SSH_COMMAND="ssh -i $CH -o IdentitiesOnly=yes -o StrictHostKeyChecking=accept-new"
until ssh -i "$CH" -o IdentitiesOnly=yes -o StrictHostKeyChecking=accept-new -T git@github.com 2>&1 | grep -q "successfully authenticated"; do
  echo
  echo "No GitHub: repositorio > Settings > Deploy keys > Add deploy key, cole esta chave e marque Allow write access (para esta VPS continuar fazendo backup):"
  echo; cat "$CH.pub"; echo
  read -rp "Depois de adicionar, aperte Enter..." _ < /dev/tty
done

W=$(mktemp -d); trap 'rm -rf "$W"' EXIT
git clone -q --depth 1 "$REPO" "$W/repo"
[ -f "$W/repo/backup.tar.gz.enc" ] || { echo "ERRO: o repositorio nao tem backup.tar.gz.enc"; exit 1; }
cat "$W/repo/LEIA-ME.md" 2>/dev/null | head -5 || true

until [ -s "$W/b.tgz" ] && tar -tzf "$W/b.tgz" >/dev/null 2>&1; do
  read -rsp "Senha do backup: " SENHA < /dev/tty; echo
  printf '%s' "$SENHA" | openssl enc -d -aes-256-cbc -pbkdf2 -iter 200000 -pass stdin -in "$W/repo/backup.tar.gz.enc" -out "$W/b.tgz" 2>/dev/null \
    || { echo "senha errada, tente de novo"; rm -f "$W/b.tgz"; }
done
unset SENHA

# para os servicos que vao ser substituidos
UNITS=$(tar -tzf "$W/b.tgz" | grep -E '^etc/systemd/system/[^/]+\.service$' | xargs -rn1 basename)
for u in ffplayout.service $UNITS; do systemctl stop "$u" 2>/dev/null || true; done

# arquivos
tar -xzf "$W/b.tgz" -C / --exclude=bancos --exclude=INFO.txt
# bancos SQLite (copias seguras)
mkdir -p "$W/x"; tar -xzf "$W/b.tgz" -C "$W/x" bancos INFO.txt 2>/dev/null || true
if [ -f "$W/x/bancos/ORIGEM.txt" ]; then
  while read -r db; do
    [ -n "$db" ] || continue
    mkdir -p "$(dirname "$db")"
    cp "$W/x/bancos/$(echo "$db" | tr '/' '_')" "$db" && rm -f "$db-wal" "$db-shm" && echo "banco restaurado: $db"
  done < "$W/x/bancos/ORIGEM.txt"
fi
id ffplayout >/dev/null 2>&1 && chown -R ffplayout:ffplayout /usr/share/ffplayout /var/lib/ffplayout /etc/ffplayout 2>/dev/null || true

# programas que os servicos usam
if echo "$UNITS" | grep -q cloudflared && ! command -v cloudflared >/dev/null; then
  case "$(dpkg --print-architecture)" in
    amd64|arm64) A=$(dpkg --print-architecture)
      curl -fsSL -o "$W/cf.deb" "https://github.com/cloudflare/cloudflared/releases/latest/download/cloudflared-linux-$A.deb"
      dpkg -i "$W/cf.deb" >/dev/null && echo "cloudflared instalado" ;;
    *) echo "AVISO: instale o cloudflared manualmente (arquitetura $(dpkg --print-architecture))" ;;
  esac
fi
if [ -d /etc/nginx/sites-enabled ] && ! command -v nginx >/dev/null; then
  apt-get install -y -qq nginx >/dev/null
fi

systemctl daemon-reload
for u in ffplayout.service $UNITS; do
  systemctl enable "$u" >/dev/null 2>&1 || true
  systemctl restart "$u" 2>/dev/null && echo "ligado: $u" || echo "AVISO: $u nao subiu (veja: journalctl -u $u -n 20)"
done
command -v nginx >/dev/null && nginx -t 2>/dev/null && systemctl restart nginx && echo "ligado: nginx"

# o backup automatico continua nesta VPS tambem
if [ -x /usr/local/bin/backup-github ]; then
  echo "0 4 * * * root /usr/local/bin/backup-github >> /var/log/backup-ffplayout.log 2>&1" > /etc/cron.d/backup-ffplayout
fi
echo
grep -m1 '^Backup:' "$W/x/INFO.txt" 2>/dev/null || true
echo "RESTAURADO. Confira o painel e o sinal."
echo "IMPORTANTE: o IP desta VPS mudou. No SITE, troque o IP em FONTE_URL do config.env"
echo "e na ponte (/opt/tv-ponte/ponte.env) confira o PONTE_IPS; depois: systemctl restart tv-ponte"
)
