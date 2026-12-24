#!/usr/bin/env python3
"""Składa stronę, aplikacje i paczkę na VPS. Uruchamia to GitHub po każdej zmianie.
buduj.py strona ADRES_STRONY  -> wynik/ (strona, wersja na iPhone'a, pliki dla VPS-a)  i  tmp/index.html (gra z adresem serwera)"""
import json, os, re, shutil, sys
strona = sys.argv[2].rstrip('/')
adres = ''.join(l.strip() for l in open('serwer.txt', encoding='utf-8-sig') if not l.lstrip().startswith('#'))
adres = re.sub(r'^\w+://', '', adres).split('/')[0].lower()
if re.fullmatch(r'(\d{1,3}\.){3}\d{1,3}', adres): adres = adres.replace('.', '-') + '.sslip.io'      # sam numer IP też działa
if adres and not re.fullmatch(r'[a-z0-9-]+(\.[a-z0-9-]+)+', adres): sys.exit('Zły adres w serwer.txt: ' + adres)
print('Serwer gry:', adres or '(jeszcze brak, gra działa bez kont)')
czytaj = lambda p: open(p, encoding='utf-8').read()
def zapisz(p, s): os.makedirs(os.path.dirname(p), exist_ok=True); open(p, 'w', encoding='utf-8', newline='\n').write(s)
def zamien(s, a, b): assert s.count(a) == 1, a; return s.replace(a, b)
gra = czytaj('gra/index.html'); STARY = '{"app":true,"server":""}'
wersja = int(czytaj('wersja.txt'))      # podnies o 1, gdy gracze maja pobrac nowa aplikacje
cfg = {'app': True, 'ver': wersja, 'server': adres, 'conf': strona + '/serwer.json'}
zapisz('tmp/index.html', zamien(gra, STARY, json.dumps(cfg)))
pwa = zamien(gra, STARY, json.dumps({**cfg, 'pwa': True}))
pwa = pwa.replace('<title>', '<link rel="manifest" href="manifest.json"><link rel="apple-touch-icon" href="ikona180.png"><meta name="apple-mobile-web-app-capable" content="yes"><meta name="apple-mobile-web-app-title" content="Misto Games"><meta name="theme-color" content="#141a6b"><title>', 1)
i = pwa.rindex('</body>'); zapisz('wynik/app/index.html', pwa[:i] + czytaj('gra/iphone.html') + pwa[i:])
for f in ('sw.js', 'manifest.json', 'ikona180.png', 'ikona512.png'): shutil.copy('gra/' + f, 'wynik/app/' + f)
zapisz('wynik/serwer.json', json.dumps({'server': adres, 'wersja': wersja}))
s = czytaj('strona/index.html')
mam = {k: os.path.exists('wynik/pobierz/' + f) for k, f in {'android': 'Misto.apk', 'windows': 'Misto-Windows.zip', 'linux': 'Misto-Linux.zip'}.items()}; mam['iphone'] = True
for f in ('prywatnosc.html', 'regulamin.html', 'licencje.txt'): zapisz('wynik/' + f, czytaj('strona/' + f))
s = s.replace('</main>', f'<p style="text-align:center;margin:14px 0 0;padding:10px 12px;border-radius:14px;background:#0b0d3a;font-weight:700"><a style="color:#fff" href="{strona}/prywatnosc.html">Polityka prywatności</a> · <a style="color:#fff" href="{strona}/regulamin.html">Regulamin</a></p></main>', 1)
glowa = f'<script>window.MISTO_SRV={json.dumps("https://" + adres if adres else "")};window.MISTO_PAGES={json.dumps(mam)}</script>'
zapisz('wynik/index.html', s.replace('</title>', '</title>' + glowa, 1)); zapisz('wynik/.nojekyll', '')
# pliki dla VPS-a
zapisz('wynik/vps/site.html', s); zapisz('wynik/vps/app.html', zamien(gra, STARY, '{}'))
shutil.copy('vps/server.js', 'wynik/vps/server.js')
for f in ('instaluj.sh', 'logowanie.sh'): zapisz('wynik/vps/' + f, czytaj('vps/' + f).replace('%%STRONA%%', strona))
print('Pliki do pobrania:', mam)
