#!/bin/bash
# BACKUP completo da TV CinePlay -> rode na VPS do FFPLAYOUT. Pode colar inteiro.
# Instala o comando "backup-ffplayout" (faz o backup na hora) e um backup automatico todo dia as 04:00.
(
set -e
cat > /usr/local/bin/backup-ffplayout <<'SCRIPT'
#!/bin/bash
# backup-ffplayout            -> backup sem os videos (rapido, pequeno)
# backup-ffplayout --midia    -> inclui tambem /var/lib/ffplayout/tv-media (comerciais, vinhetas, chamadas)
set -e
DEST=/root/backups
GUARDAR=7
mkdir -p "$DEST"; chmod 700 "$DEST"
NOME="ffplayout-$(date +%F_%H%M)"
TMP=$(mktemp -d); trap 'rm -rf "$TMP"' EXIT

# bancos SQLite copiados com seguranca (mesmo com o ffplayout rodando)
mkdir -p "$TMP/bancos"
for db in $(find /usr/share/ffplayout /var/lib/ffplayout /opt/tv-ponte -maxdepth 3 -name '*.db' 2>/dev/null); do
  python3 -c "import sqlite3,sys;a=sqlite3.connect(sys.argv[1]);b=sqlite3.connect(sys.argv[2]);a.backup(b);b.close()" \
    "$db" "$TMP/bancos/$(echo "$db" | tr '/' '_')" && echo "$db" >> "$TMP/bancos/ORIGEM.txt"
done

# informacoes para restaurar
{
  echo "Backup: $NOME  em $(hostname)"
  dpkg -l 2>/dev/null | grep -iE 'ffplayout|ffmpeg|cloudflared|nginx' || true
  echo; systemctl list-unit-files 2>/dev/null | grep -iE 'ffplayout|resolver|painel|tv-ponte|cloudflared|fecha-ffplayout|nginx' || true
  echo; crontab -l 2>/dev/null || true
} > "$TMP/INFO.txt"

LISTA="/etc/ffplayout /var/lib/ffplayout /opt/ffplayout-resolver /opt/tv-ponte /etc/ffplayout-resolver.env
/etc/cron.d/ffplayout-auto-amanha /etc/nginx/sites-available /etc/nginx/sites-enabled /etc/cloudflared
/usr/local/bin/backup-ffplayout /usr/local/bin/backup-github /usr/local/share/ffplayout-backup /root/.backup-github /root/.backup-senha"
for u in /etc/systemd/system/*ffplayout* /etc/systemd/system/*resolver* /etc/systemd/system/*painel* \
         /etc/systemd/system/tv-ponte.service /etc/systemd/system/fecha-ffplayout.service /etc/systemd/system/cloudflared*.service; do
  [ -e "$u" ] && LISTA="$LISTA $u"
done
EXISTE=""; for x in $LISTA; do [ -e "$x" ] && EXISTE="$EXISTE $x"; done

FORA="--exclude=var/lib/ffplayout/tv-media"
[ "$1" = "--midia" ] && FORA=""
tar -czf "$DEST/$NOME.tar.gz" $FORA --exclude='*.bak*' --exclude='opt/tv-ponte/dados' \
    -C / $(echo $EXISTE | sed 's#^/##; s# /# #g') -C "$TMP" bancos INFO.txt 2>/dev/null || [ $? -eq 1 ]
chmod 600 "$DEST/$NOME.tar.gz"

# guarda so os ultimos $GUARDAR
ls -1t "$DEST"/ffplayout-*.tar.gz 2>/dev/null | tail -n +$((GUARDAR + 1)) | xargs -r rm -f
echo "OK: $DEST/$NOME.tar.gz ($(du -h "$DEST/$NOME.tar.gz" | cut -f1))"
SCRIPT
chmod 700 /usr/local/bin/backup-ffplayout

echo "0 4 * * * root /usr/local/bin/backup-ffplayout >> /var/log/backup-ffplayout.log 2>&1" > /etc/cron.d/backup-ffplayout
chmod 644 /etc/cron.d/backup-ffplayout

echo "Tamanho das midias (tv-media): $(du -sh /var/lib/ffplayout/tv-media 2>/dev/null | cut -f1)"
echo "Fazendo o primeiro backup agora (sem os videos)..."
/usr/local/bin/backup-ffplayout
echo
echo "Pronto. Backup automatico todo dia as 04:00 em /root/backups (guarda os 7 ultimos)."
echo "Na hora:  backup-ffplayout          |  com os videos:  backup-ffplayout --midia"
)
