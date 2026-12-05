#!/bin/bash
# BACKUP NO GITHUB (criptografado) -> rode na VPS do FFPLAYOUT depois do instalar-backup-ffplayout.sh. Pode colar inteiro.
(
set -e
[ -x /usr/local/bin/backup-ffplayout ] || { echo "ERRO: rode antes o instalar-backup-ffplayout.sh"; exit 1; }
command -v git >/dev/null && command -v openssl >/dev/null || { apt-get update -qq && DEBIAN_FRONTEND=noninteractive apt-get install -y -qq git openssl >/dev/null; }

# o backup passa a incluir tambem as pecas do envio ao GitHub
grep -q 'backup-github' /usr/local/bin/backup-ffplayout ||   sed -i 's#/etc/nginx/sites-enabled /etc/cloudflared"#/etc/nginx/sites-enabled /etc/cloudflared\n/usr/local/bin/backup-ffplayout /usr/local/bin/backup-github /usr/local/share/ffplayout-backup /root/.backup-github /root/.backup-senha"#' /usr/local/bin/backup-ffplayout

# restaurador guardado junto (vai para o repositorio)
mkdir -p /usr/local/share/ffplayout-backup
base64 -d > /usr/local/share/ffplayout-backup/restaurar.sh <<'B64FIM'
IyEvYmluL2Jhc2gKIyBSRVNUQVVSQVIgYSBUViBDaW5lUGxheSBudW1hIFZQUyBub3ZhLCBhIHBh
cnRpciBkbyBiYWNrdXAgY3JpcHRvZ3JhZmFkbyBubyBHaXRIdWIuCiMgQW50ZXM6IGluc3RhbGUg
byBmZnBsYXlvdXQgMi4xMCBuYSBWUFMgbm92YS4gRGVwb2lzIGNvbGUgZXN0ZSBhcnF1aXZvIGlu
dGVpcm8gbm8gdGVybWluYWwgKGNvbW8gcm9vdCkuCigKc2V0IC1lClsgIiQoaWQgLXUpIiA9IDAg
XSB8fCB7IGVjaG8gIkVSUk86IHJvZGUgY29tbyByb290IjsgZXhpdCAxOyB9CmlmICEgY29tbWFu
ZCAtdiBmZnBsYXlvdXQgPi9kZXYvbnVsbCAmJiBbICEgLWQgL3Vzci9zaGFyZS9mZnBsYXlvdXQg
XTsgdGhlbgogIGVjaG8gIkVSUk86IGluc3RhbGUgcHJpbWVpcm8gbyBmZnBsYXlvdXQgMi4xMCBu
ZXN0YSBWUFMgKG1lc21hIHZlcnNhbyBkYSBhbnRpZ2EpIGUgcm9kZSBkZSBub3ZvLiI7IGV4aXQg
MQpmaQpleHBvcnQgREVCSUFOX0ZST05URU5EPW5vbmludGVyYWN0aXZlCmNvbW1hbmQgLXYgZ2l0
ID4vZGV2L251bGwgJiYgY29tbWFuZCAtdiBvcGVuc3NsID4vZGV2L251bGwgJiYgY29tbWFuZCAt
diBweXRob24zID4vZGV2L251bGwgfHwgXAogIHsgYXB0LWdldCB1cGRhdGUgLXFxICYmIGFwdC1n
ZXQgaW5zdGFsbCAteSAtcXEgZ2l0IG9wZW5zc2wgcHl0aG9uMyA+L2Rldi9udWxsOyB9CgpSRVBP
PSIke1JFUE86LX0iCnVudGlsIGVjaG8gIiRSRVBPIiB8IGdyZXAgLUVxICdeZ2l0QGdpdGh1Ylwu
Y29tOltBLVphLXowLTlfLi1dKy9bQS1aYS16MC05Xy4tXStcLmdpdCQnOyBkbwogIHJlYWQgLXJw
ICJSZXBvc2l0b3JpbyBkbyBiYWNrdXAgKGV4LjogZ2l0QGdpdGh1Yi5jb206dXN1YXJpby90di1j
aW5lcGxheS1iYWNrdXAuZ2l0KTogIiBSRVBPIDwgL2Rldi90dHkKZG9uZQoKIyBjaGF2ZSBkZSBh
Y2Vzc28gc28gbGVpdHVyYSBwYXJhIGVzdGEgVlBTCkNIPS9yb290Ly5zc2gvYmFja3VwX2dpdGh1
Ygpta2RpciAtcCAvcm9vdC8uc3NoICYmIGNobW9kIDcwMCAvcm9vdC8uc3NoClsgLWYgIiRDSCIg
XSB8fCBzc2gta2V5Z2VuIC1xIC10IGVkMjU1MTkgLU4gIiIgLUMgInJlc3RhdXJhci0kKGhvc3Ru
YW1lKSIgLWYgIiRDSCIKZXhwb3J0IEdJVF9TU0hfQ09NTUFORD0ic3NoIC1pICRDSCAtbyBJZGVu
dGl0aWVzT25seT15ZXMgLW8gU3RyaWN0SG9zdEtleUNoZWNraW5nPWFjY2VwdC1uZXciCnVudGls
IHNzaCAtaSAiJENIIiAtbyBJZGVudGl0aWVzT25seT15ZXMgLW8gU3RyaWN0SG9zdEtleUNoZWNr
aW5nPWFjY2VwdC1uZXcgLVQgZ2l0QGdpdGh1Yi5jb20gMj4mMSB8IGdyZXAgLXEgInN1Y2Nlc3Nm
dWxseSBhdXRoZW50aWNhdGVkIjsgZG8KICBlY2hvCiAgZWNobyAiTm8gR2l0SHViOiByZXBvc2l0
b3JpbyA+IFNldHRpbmdzID4gRGVwbG95IGtleXMgPiBBZGQgZGVwbG95IGtleSwgY29sZSBlc3Rh
IGNoYXZlIGUgbWFycXVlIEFsbG93IHdyaXRlIGFjY2VzcyAocGFyYSBlc3RhIFZQUyBjb250aW51
YXIgZmF6ZW5kbyBiYWNrdXApOiIKICBlY2hvOyBjYXQgIiRDSC5wdWIiOyBlY2hvCiAgcmVhZCAt
cnAgIkRlcG9pcyBkZSBhZGljaW9uYXIsIGFwZXJ0ZSBFbnRlci4uLiIgXyA8IC9kZXYvdHR5CmRv
bmUKClc9JChta3RlbXAgLWQpOyB0cmFwICdybSAtcmYgIiRXIicgRVhJVApnaXQgY2xvbmUgLXEg
LS1kZXB0aCAxICIkUkVQTyIgIiRXL3JlcG8iClsgLWYgIiRXL3JlcG8vYmFja3VwLnRhci5nei5l
bmMiIF0gfHwgeyBlY2hvICJFUlJPOiBvIHJlcG9zaXRvcmlvIG5hbyB0ZW0gYmFja3VwLnRhci5n
ei5lbmMiOyBleGl0IDE7IH0KY2F0ICIkVy9yZXBvL0xFSUEtTUUubWQiIDI+L2Rldi9udWxsIHwg
aGVhZCAtNSB8fCB0cnVlCgp1bnRpbCBbIC1zICIkVy9iLnRneiIgXSAmJiB0YXIgLXR6ZiAiJFcv
Yi50Z3oiID4vZGV2L251bGwgMj4mMTsgZG8KICByZWFkIC1yc3AgIlNlbmhhIGRvIGJhY2t1cDog
IiBTRU5IQSA8IC9kZXYvdHR5OyBlY2hvCiAgcHJpbnRmICclcycgIiRTRU5IQSIgfCBvcGVuc3Ns
IGVuYyAtZCAtYWVzLTI1Ni1jYmMgLXBia2RmMiAtaXRlciAyMDAwMDAgLXBhc3Mgc3RkaW4gLWlu
ICIkVy9yZXBvL2JhY2t1cC50YXIuZ3ouZW5jIiAtb3V0ICIkVy9iLnRneiIgMj4vZGV2L251bGwg
XAogICAgfHwgeyBlY2hvICJzZW5oYSBlcnJhZGEsIHRlbnRlIGRlIG5vdm8iOyBybSAtZiAiJFcv
Yi50Z3oiOyB9CmRvbmUKdW5zZXQgU0VOSEEKCiMgcGFyYSBvcyBzZXJ2aWNvcyBxdWUgdmFvIHNl
ciBzdWJzdGl0dWlkb3MKVU5JVFM9JCh0YXIgLXR6ZiAiJFcvYi50Z3oiIHwgZ3JlcCAtRSAnXmV0
Yy9zeXN0ZW1kL3N5c3RlbS9bXi9dK1wuc2VydmljZSQnIHwgeGFyZ3MgLXJuMSBiYXNlbmFtZSkK
Zm9yIHUgaW4gZmZwbGF5b3V0LnNlcnZpY2UgJFVOSVRTOyBkbyBzeXN0ZW1jdGwgc3RvcCAiJHUi
IDI+L2Rldi9udWxsIHx8IHRydWU7IGRvbmUKCiMgYXJxdWl2b3MKdGFyIC14emYgIiRXL2IudGd6
IiAtQyAvIC0tZXhjbHVkZT1iYW5jb3MgLS1leGNsdWRlPUlORk8udHh0CiMgYmFuY29zIFNRTGl0
ZSAoY29waWFzIHNlZ3VyYXMpCm1rZGlyIC1wICIkVy94IjsgdGFyIC14emYgIiRXL2IudGd6IiAt
QyAiJFcveCIgYmFuY29zIElORk8udHh0IDI+L2Rldi9udWxsIHx8IHRydWUKaWYgWyAtZiAiJFcv
eC9iYW5jb3MvT1JJR0VNLnR4dCIgXTsgdGhlbgogIHdoaWxlIHJlYWQgLXIgZGI7IGRvCiAgICBb
IC1uICIkZGIiIF0gfHwgY29udGludWUKICAgIG1rZGlyIC1wICIkKGRpcm5hbWUgIiRkYiIpIgog
ICAgY3AgIiRXL3gvYmFuY29zLyQoZWNobyAiJGRiIiB8IHRyICcvJyAnXycpIiAiJGRiIiAmJiBy
bSAtZiAiJGRiLXdhbCIgIiRkYi1zaG0iICYmIGVjaG8gImJhbmNvIHJlc3RhdXJhZG86ICRkYiIK
ICBkb25lIDwgIiRXL3gvYmFuY29zL09SSUdFTS50eHQiCmZpCmlkIGZmcGxheW91dCA+L2Rldi9u
dWxsIDI+JjEgJiYgY2hvd24gLVIgZmZwbGF5b3V0OmZmcGxheW91dCAvdXNyL3NoYXJlL2ZmcGxh
eW91dCAvdmFyL2xpYi9mZnBsYXlvdXQgL2V0Yy9mZnBsYXlvdXQgMj4vZGV2L251bGwgfHwgdHJ1
ZQoKIyBwcm9ncmFtYXMgcXVlIG9zIHNlcnZpY29zIHVzYW0KaWYgZWNobyAiJFVOSVRTIiB8IGdy
ZXAgLXEgY2xvdWRmbGFyZWQgJiYgISBjb21tYW5kIC12IGNsb3VkZmxhcmVkID4vZGV2L251bGw7
IHRoZW4KICBjYXNlICIkKGRwa2cgLS1wcmludC1hcmNoaXRlY3R1cmUpIiBpbgogICAgYW1kNjR8
YXJtNjQpIEE9JChkcGtnIC0tcHJpbnQtYXJjaGl0ZWN0dXJlKQogICAgICBjdXJsIC1mc1NMIC1v
ICIkVy9jZi5kZWIiICJodHRwczovL2dpdGh1Yi5jb20vY2xvdWRmbGFyZS9jbG91ZGZsYXJlZC9y
ZWxlYXNlcy9sYXRlc3QvZG93bmxvYWQvY2xvdWRmbGFyZWQtbGludXgtJEEuZGViIgogICAgICBk
cGtnIC1pICIkVy9jZi5kZWIiID4vZGV2L251bGwgJiYgZWNobyAiY2xvdWRmbGFyZWQgaW5zdGFs
YWRvIiA7OwogICAgKikgZWNobyAiQVZJU086IGluc3RhbGUgbyBjbG91ZGZsYXJlZCBtYW51YWxt
ZW50ZSAoYXJxdWl0ZXR1cmEgJChkcGtnIC0tcHJpbnQtYXJjaGl0ZWN0dXJlKSkiIDs7CiAgZXNh
YwpmaQppZiBbIC1kIC9ldGMvbmdpbngvc2l0ZXMtZW5hYmxlZCBdICYmICEgY29tbWFuZCAtdiBu
Z2lueCA+L2Rldi9udWxsOyB0aGVuCiAgYXB0LWdldCBpbnN0YWxsIC15IC1xcSBuZ2lueCA+L2Rl
di9udWxsCmZpCgpzeXN0ZW1jdGwgZGFlbW9uLXJlbG9hZApmb3IgdSBpbiBmZnBsYXlvdXQuc2Vy
dmljZSAkVU5JVFM7IGRvCiAgc3lzdGVtY3RsIGVuYWJsZSAiJHUiID4vZGV2L251bGwgMj4mMSB8
fCB0cnVlCiAgc3lzdGVtY3RsIHJlc3RhcnQgIiR1IiAyPi9kZXYvbnVsbCAmJiBlY2hvICJsaWdh
ZG86ICR1IiB8fCBlY2hvICJBVklTTzogJHUgbmFvIHN1Yml1ICh2ZWphOiBqb3VybmFsY3RsIC11
ICR1IC1uIDIwKSIKZG9uZQpjb21tYW5kIC12IG5naW54ID4vZGV2L251bGwgJiYgbmdpbnggLXQg
Mj4vZGV2L251bGwgJiYgc3lzdGVtY3RsIHJlc3RhcnQgbmdpbnggJiYgZWNobyAibGlnYWRvOiBu
Z2lueCIKCiMgbyBiYWNrdXAgYXV0b21hdGljbyBjb250aW51YSBuZXN0YSBWUFMgdGFtYmVtCmlm
IFsgLXggL3Vzci9sb2NhbC9iaW4vYmFja3VwLWdpdGh1YiBdOyB0aGVuCiAgZWNobyAiMCA0ICog
KiAqIHJvb3QgL3Vzci9sb2NhbC9iaW4vYmFja3VwLWdpdGh1YiA+PiAvdmFyL2xvZy9iYWNrdXAt
ZmZwbGF5b3V0LmxvZyAyPiYxIiA+IC9ldGMvY3Jvbi5kL2JhY2t1cC1mZnBsYXlvdXQKZmkKZWNo
bwpncmVwIC1tMSAnXkJhY2t1cDonICIkVy94L0lORk8udHh0IiAyPi9kZXYvbnVsbCB8fCB0cnVl
CmVjaG8gIlJFU1RBVVJBRE8uIENvbmZpcmEgbyBwYWluZWwgZSBvIHNpbmFsLiIKZWNobyAiSU1Q
T1JUQU5URTogbyBJUCBkZXN0YSBWUFMgbXVkb3UuIE5vIFNJVEUsIHRyb3F1ZSBvIElQIGVtIEZP
TlRFX1VSTCBkbyBjb25maWcuZW52IgplY2hvICJlIG5hIHBvbnRlICgvb3B0L3R2LXBvbnRlL3Bv
bnRlLmVudikgY29uZmlyYSBvIFBPTlRFX0lQUzsgZGVwb2lzOiBzeXN0ZW1jdGwgcmVzdGFydCB0
di1wb250ZSIKKQo=
B64FIM

REPO=$( [ -f /root/.backup-github ] && grep '^REPO=' /root/.backup-github | cut -d= -f2- || true )
until echo "$REPO" | grep -Eq '^git@github\.com:[A-Za-z0-9_.-]+/[A-Za-z0-9_.-]+\.git$'; do
  read -rp "Repositorio PRIVADO do backup (ex.: git@github.com:usuario/tv-cineplay-backup.git): " REPO < /dev/tty
done
echo "REPO=$REPO" > /root/.backup-github; chmod 600 /root/.backup-github

if [ ! -s /root/.backup-senha ]; then
  while :; do
    read -rsp "Crie uma senha para o backup (minimo 12 caracteres): " S1 < /dev/tty; echo
    read -rsp "Repita a senha: " S2 < /dev/tty; echo
    [ "${#S1}" -ge 12 ] && [ "$S1" = "$S2" ] && break
    echo "senhas diferentes ou curtas demais, tente de novo"
  done
  printf '%s' "$S1" > /root/.backup-senha; chmod 600 /root/.backup-senha; unset S1 S2
  echo ">> GUARDE ESSA SENHA (gerenciador de senhas). Sem ela o backup NAO abre em outra maquina."
fi

CH=/root/.ssh/backup_github
mkdir -p /root/.ssh && chmod 700 /root/.ssh
[ -f "$CH" ] || ssh-keygen -q -t ed25519 -N "" -C "backup-$(hostname)" -f "$CH"
until ssh -i "$CH" -o IdentitiesOnly=yes -o StrictHostKeyChecking=accept-new -T git@github.com 2>&1 | grep -q "successfully authenticated"; do
  echo
  echo "No GitHub: repositorio > Settings > Deploy keys > Add deploy key"
  echo "Title: ffplayout   |   marque: Allow write access   |   cole esta chave:"
  echo; cat "$CH.pub"; echo
  read -rp "Depois de adicionar, aperte Enter..." _ < /dev/tty
done

cat > /usr/local/bin/backup-github <<'SCRIPT'
#!/bin/bash
# faz o backup e envia a versao mais nova, criptografada, para o GitHub (o repositorio guarda so a ultima)
set -e
. /root/.backup-github
/usr/local/bin/backup-ffplayout
ULT=$(ls -1t /root/backups/ffplayout-*.tar.gz | head -1)
W=$(mktemp -d); trap 'rm -rf "$W"' EXIT
openssl enc -aes-256-cbc -pbkdf2 -iter 200000 -salt -pass file:/root/.backup-senha -in "$ULT" -out "$W/backup.tar.gz.enc"
T=$(stat -c %s "$W/backup.tar.gz.enc")
if [ "$T" -gt 95000000 ]; then echo "ERRO: backup com $((T/1000000)) MB passa do limite do GitHub (100 MB). Nao enviado."; exit 1; fi
cp /usr/local/share/ffplayout-backup/restaurar.sh "$W/restaurar.sh"
printf '# Backup da TV CinePlay\n\nUltimo backup: %s (%s)\n\nPara restaurar numa VPS nova: instale o ffplayout 2.10 e cole o restaurar.sh inteiro no terminal.\nO arquivo backup.tar.gz.enc so abre com a senha do backup.\n' "$(basename "$ULT")" "$(du -h "$ULT" | cut -f1)" > "$W/LEIA-ME.md"
cd "$W"
git init -q && git checkout -q -b main
git -c user.name="backup-ffplayout" -c user.email="backup@localhost" add -A
git -c user.name="backup-ffplayout" -c user.email="backup@localhost" commit -qm "backup $(date +%F_%H%M)"
GIT_SSH_COMMAND="ssh -i /root/.ssh/backup_github -o IdentitiesOnly=yes -o StrictHostKeyChecking=accept-new" git push -qf "$REPO" main
echo "OK: enviado para o GitHub ($((T/1000)) KB)"
SCRIPT
chmod 700 /usr/local/bin/backup-github

echo "0 4 * * * root /usr/local/bin/backup-github >> /var/log/backup-ffplayout.log 2>&1" > /etc/cron.d/backup-ffplayout
echo "Enviando o primeiro backup..."
/usr/local/bin/backup-github
echo
echo "Pronto. Todo dia as 04:00 o backup vai para o GitHub. Na hora:  backup-github"
)
