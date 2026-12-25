#!/bin/bash
# Misto Games: instalacja i aktualizacja serwera na VPS (Ubuntu 24.04). Konta graczy i klucze zostają.
# Bez adresu wybiera darmowy adres z numeru IP. Z własną domeną: dopisz ją na końcu polecenia.
set -euo pipefail
STRONA="%%STRONA%%"; DST=/opt/misto
[ "$(id -u)" = 0 ] || { echo "Uruchom z sudo na początku."; exit 1; }
DOM="${1:-}"; DOM="${DOM#https://}"; DOM="${DOM%%/*}"
[ -z "$DOM" ] || [[ "$DOM" =~ ^[a-z0-9.-]+\.[a-z]{2,}$ ]] || { echo "Podaj domenę małymi literami, np. misto.pl"; exit 1; }
echo "[1/5] Instaluję programy (Node.js, Caddy)..."
export DEBIAN_FRONTEND=noninteractive
apt-get -o DPkg::Lock::Timeout=300 update -qq </dev/null
apt-get -o DPkg::Lock::Timeout=300 install -y -qq nodejs caddy ufw cron curl </dev/null >/dev/null
echo "[2/5] Pobieram serwer gry z $STRONA ..."
T="$(mktemp -d)"; trap 'rm -r "$T"' EXIT
for f in server.js site.html app.html logowanie.sh; do curl -fsSL --retry 3 "$STRONA/vps/$f" -o "$T/$f"; done
id misto >/dev/null 2>&1 || useradd --system --home "$DST" --shell /usr/sbin/nologin misto
mkdir -p "$DST/kopie"
if [ -s "$DST/data.json" ]; then cp -p "$DST/data.json" "$DST/kopie/data-przed-$(date +%Y%m%d-%H%M%S).json"; ls -1t "$DST"/kopie/data-przed-*.json | tail -n +11 | xargs -r rm --; echo "      Kopia kont zrobiona."; fi
cp "$T/server.js" "$T/site.html" "$T/app.html" "$DST/"
install -m 755 "$T/logowanie.sh" /usr/local/bin/misto-logowanie
[ -f "$DST/config.json" ] || echo "{}" > "$DST/config.json"
STARY="$(node -p 'try{(JSON.parse(require("fs").readFileSync(process.argv[1])).url||"").replace("https://","")}catch(e){""}' "$DST/config.json")"
ustaw() { node -e 'const f=require("fs"),[c,u,s]=process.argv.slice(1),j=JSON.parse(f.readFileSync(c));j.url=u;j.strona=s;f.writeFileSync(c,JSON.stringify(j,null,1))' "$DST/config.json" "https://$1" "$STRONA"; chown -R misto:misto "$DST"; chmod 750 "$DST"; chmod 600 "$DST/config.json"; }
echo "[3/5] Ustawiam, żeby serwer startował sam..."
cat > /etc/systemd/system/misto.service <<UNIT
[Unit]
Description=Misto Games
After=network.target
[Service]
User=misto
WorkingDirectory=$DST
Environment=MISTO_DIR=$DST PORT=3000 HOST=127.0.0.1
ExecStart=/usr/bin/node $DST/server.js
Restart=always
RestartSec=2
LimitNOFILE=65535
NoNewPrivileges=true
ProtectSystem=strict
ProtectHome=true
PrivateTmp=true
ReadWritePaths=$DST
[Install]
WantedBy=multi-user.target
UNIT
echo "0 4 * * * misto [ -f $DST/data.json ] && cp $DST/data.json $DST/kopie/data-\$(date +\\%u).json" > /etc/cron.d/misto-kopia
echo "[4/5] Zapora..."
ufw allow OpenSSH >/dev/null; ufw allow 80/tcp >/dev/null; ufw allow 443/tcp >/dev/null; ufw --force enable >/dev/null
systemctl daemon-reload; systemctl enable -q misto caddy
echo "[5/5] Uruchamiam i włączam szyfrowanie (do kilku minut)..."
IP="$(curl -4 -fsS -m 10 https://api.ipify.org || ip -4 route get 1.1.1.1 | sed -n 's/.*src \([0-9.]*\).*/\1/p')"
if [ -n "$DOM" ]; then LISTA="$DOM"; else N="${IP//./-}"; LISTA="$STARY $N.sslip.io $N.nip.io $(hostname -f 2>/dev/null || true)"; fi
BYLO=" "
for A in $LISTA; do
  [[ "$A" == *.*.* || -n "$DOM" || "$A" == "$STARY" ]] || continue
  [[ "$BYLO" != *" $A "* ]] || continue; BYLO="$BYLO$A "
  ustaw "$A"; printf '%s {\n\tencode gzip\n\treverse_proxy 127.0.0.1:3000\n}\n' "$A" > /etc/caddy/Caddyfile
  systemctl restart misto caddy; sleep 3
  [ "$(curl -s http://127.0.0.1:3000/health || true)" = ok ] || { echo "Serwer gry NIE wstał. Skopiuj mi wynik:  journalctl -u misto -n 30"; exit 1; }
  echo "      próbuję adres $A"
  for _ in $(seq 1 18); do
    if [ "$(curl -s -m 5 "https://$A/health" || true)" = ok ]; then
      echo; echo "=================================================="; echo " GOTOWE. Serwer gry działa."; echo; echo " Wpisz ten adres do pliku serwer.txt na GitHubie:"; echo; echo "     $A"; echo "=================================================="; exit 0
    fi; sleep 5
  done
done
echo "Serwer gry działa, ale nie udało się włączyć szyfrowania dla:$BYLO"
[ -z "$DOM" ] || echo "Sprawdź, czy domena ma rekord A z numerem $IP, odczekaj i uruchom to polecenie jeszcze raz."
echo "Skopiuj mi wynik:  journalctl -u caddy -n 30"; exit 1
