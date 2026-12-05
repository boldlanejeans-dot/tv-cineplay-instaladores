#!/bin/bash
# PONTE da TV CinePlay -> rode na VPS do FFPLAYOUT. Entrega a programacao para o site (outra VPS).
# Pode colar inteiro no terminal: tudo fica dentro de ( ) e so roda depois de colado.
(
set -e
DEST=/opt/tv-ponte
python3 -c 'import zoneinfo' 2>/dev/null || { echo "ERRO: precisa de Python 3.9 ou mais novo"; exit 1; }
mkdir -p "$DEST/dados"
[ -f "$DEST/ponte.py" ] && cp "$DEST/ponte.py" "$DEST/ponte.py.bak" && cp "$DEST/tvdados.py" "$DEST/tvdados.py.bak"
TMP=$(mktemp -d)
base64 -d > "$TMP/p.tgz" <<'B64FIM'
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
6qmnnnrqqaeeeuqpp89E/waOx5jQAFAAAA==
B64FIM
tar -xzf "$TMP/p.tgz" -C "$DEST"; rm -rf "$TMP"
if ! python3 -m py_compile "$DEST/ponte.py" "$DEST/tvdados.py"; then
  echo "ERRO de compilacao"; [ -f "$DEST/ponte.py.bak" ] && cp "$DEST/ponte.py.bak" "$DEST/ponte.py" && cp "$DEST/tvdados.py.bak" "$DEST/tvdados.py"; exit 1
fi
ENV="$DEST/ponte.env"
pega() { [ -f "$ENV" ] && grep "^$1=" "$ENV" | head -1 | cut -d= -f2- || true; }
TOKEN=$(pega PONTE_TOKEN); IPSITE=$(pega PONTE_IPS)
echo "$TOKEN" | grep -Eq '^[A-Za-z0-9]{16,}$' || TOKEN=$(head -c 32 /dev/urandom | base64 | tr -dc 'A-Za-z0-9' | head -c 40)
IPOK='^[0-9]{1,3}(\.[0-9]{1,3}){3}$'
if ! echo "$IPSITE" | grep -Eq "$IPOK" || [ "${REFAZER_IP:-}" = 1 ]; then
  IPSITE=""
  until echo "$IPSITE" | grep -Eq "$IPOK"; do
    read -rp "IP da VPS do SITE (ex.: 203.0.113.10): " IPSITE < /dev/tty
    IPSITE=$(echo "$IPSITE" | tr -d ' ')
  done
fi
printf 'PONTE_TOKEN=%s\nPONTE_PORTA=8091\nPONTE_IPS=%s\n' "$TOKEN" "$IPSITE" > "$ENV"
chmod 600 "$ENV"
if command -v ufw >/dev/null && ufw status | grep -q "Status: active"; then
  ufw allow from "$IPSITE" to any port 8091 proto tcp >/dev/null && echo "firewall (ufw): porta 8091 liberada so para $IPSITE"
else
  echo "Lembrete: se esta VPS tiver firewall do provedor ou do aaPanel, libere a porta 8091 (TCP) so para $IPSITE"
fi
cat > /etc/systemd/system/tv-ponte.service <<'UNIT'
[Unit]
Description=Ponte da TV CinePlay (programacao para o site)
After=network.target
[Service]
ExecStart=/usr/bin/python3 /opt/tv-ponte/ponte.py
Restart=always
RestartSec=3
[Install]
WantedBy=multi-user.target
UNIT
systemctl daemon-reload
systemctl enable tv-ponte >/dev/null 2>&1
systemctl restart tv-ponte
sleep 2
if curl -fsS -H "X-Ponte-Token: $TOKEN" http://127.0.0.1:8091/programacao | python3 -c 'import json,sys;d=json.load(sys.stdin)["dias"];print("OK: ponte funcionando -", sum(len(x["filmes"]) for x in d), "filmes de ontem/hoje/amanha")'; then
  IPV=$(curl -fsS4 --max-time 5 https://ifconfig.me 2>/dev/null || hostname -I | awk '{print $1}')
  echo
  echo "Liberado para o IP do site: $IPSITE"
  echo "No instalador do SITE, use:"
  echo "  FONTE_URL   = http://$IPV:8091"
  echo "  FONTE_TOKEN = $TOKEN"
else
  echo "ERRO: a ponte nao respondeu. Veja: journalctl -u tv-ponte -n 30"
fi
)
