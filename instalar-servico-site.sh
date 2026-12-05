#!/bin/bash
# SITE da TV CinePlay como servico (gunicorn na porta 5000) -> rode na VPS do SITE depois do instalar-site.sh
(
set -e
D=/www/wwwroot/tvcineplay-site
[ -f "$D/app.py" ] || { echo "ERRO: rode antes o instalar-site.sh"; exit 1; }
command -v python3 >/dev/null && python3 -c 'import venv, ensurepip' 2>/dev/null || \
  { apt-get update -qq && DEBIAN_FRONTEND=noninteractive apt-get install -y -qq python3-venv python3-pip >/dev/null; }
[ -x "$D/venv/bin/python" ] || python3 -m venv "$D/venv"
"$D/venv/bin/pip" install -q --upgrade pip
"$D/venv/bin/pip" install -q -r "$D/requirements.txt"
id www >/dev/null 2>&1 && U=www || U=root
chown -R $U:$U "$D"
cat > /etc/systemd/system/tvcineplay-site.service <<UNIT
[Unit]
Description=Site da TV CinePlay
After=network.target
[Service]
User=$U
Group=$U
WorkingDirectory=$D
ExecStart=$D/venv/bin/gunicorn -w 1 -k gthread --threads 8 -b 127.0.0.1:5000 app:app
Restart=always
RestartSec=3
[Install]
WantedBy=multi-user.target
UNIT
systemctl daemon-reload
systemctl enable tvcineplay-site >/dev/null 2>&1
systemctl restart tvcineplay-site
sleep 3
if curl -fsS http://127.0.0.1:5000/api/config >/dev/null; then echo "OK: site rodando em 127.0.0.1:5000 (no aaPanel: site com Reverse proxy para http://127.0.0.1:5000)"
else echo "ERRO:"; journalctl -u tvcineplay-site -n 20 --no-pager; fi
)
