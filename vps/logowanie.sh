#!/bin/bash
# Włącza logowanie przez Google albo Discorda:  sudo misto-logowanie google   albo   sudo misto-logowanie discord
set -euo pipefail
P="${1:-}"; C=/opt/misto/config.json
[ "$(id -u)" = 0 ] || { echo "Uruchom z sudo na początku."; exit 1; }
[ "$P" = google ] || [ "$P" = discord ] || { echo "Napisz: sudo misto-logowanie google   albo   sudo misto-logowanie discord"; exit 1; }
[ -f "$C" ] || { echo "Najpierw zainstaluj serwer."; exit 1; }
URL=$(node -p "require('$C').url")
echo "Adres przekierowania, który wklejasz w panelu $P:   $URL/auth/$P"
read -rp "Client ID: " ID
read -rsp "Client Secret (nie będzie widoczny): " SEC; echo
ID="$ID" SEC="$SEC" P="$P" node -e 'const f=require("fs"),c="'"$C"'",j=JSON.parse(f.readFileSync(c));j[process.env.P]={id:process.env.ID.trim(),secret:process.env.SEC.trim()};f.writeFileSync(c,JSON.stringify(j,null,1))'
chown misto:misto "$C"; chmod 600 "$C"; systemctl restart misto
echo "Gotowe. Logowanie przez $P włączone."
