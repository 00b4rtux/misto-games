#!/bin/bash
# Buduje program na Windows i Linux z Node.js. NODE_WIN = gotowy node.exe (gdy go nie ma, pobiera tę samą wersję co lokalna).
set -euo pipefail
cd "$(dirname "$0")/.."; B=tmp/komputer; W="$PWD/wynik/pobierz"; mkdir -p $B/w $B/l "$W"
cp komputer/client.js tmp/index.html $B/; echo '{"main":"client.js","output":"gra.blob","disableExperimentalSEAWarning":true,"assets":{"index.html":"index.html"}}' > $B/sea.json
(cd $B && node --experimental-sea-config sea.json)
if [ -n "${NODE_WIN:-}" ]; then cp "$NODE_WIN" $B/w/Misto.exe; else V="$(node -v)"; curl -fsSL "https://nodejs.org/dist/$V/win-x64/node.exe" -o $B/node.exe
  curl -fsSL "https://nodejs.org/dist/$V/SHASUMS256.txt" | grep ' win-x64/node.exe$' | sed "s# win-x64/node.exe# $B/node.exe#" | sha256sum -c -; python3 komputer/strip.py $B/node.exe $B/w/Misto.exe; fi
cp "$(node -p process.execPath)" $B/l/Misto-linux; chmod +x $B/l/Misto-linux; strip $B/l/Misto-linux || true
for f in w/Misto.exe l/Misto-linux; do npx -y postject@1.0.0-alpha.6 $B/$f NODE_SEA_BLOB $B/gra.blob --sentinel-fuse NODE_SEA_FUSE_fce680ab2cc467b6e072b8b5df1996b2 >/dev/null; done
cp komputer/CZYTAJ-windows.txt $B/w/CZYTAJ.txt; cp komputer/CZYTAJ-linux.txt $B/l/CZYTAJ.txt
(cd $B/w && zip -q "$W/Misto-Windows.zip" *); (cd $B/l && zip -q "$W/Misto-Linux.zip" *); echo "Windows i Linux gotowe"
