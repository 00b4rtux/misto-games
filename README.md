# Misto Games

Z tych plików GitHub sam robi stronę, aplikację na Androida, Windows i Linux, wersję na iPhone'a oraz paczkę dla serwera VPS.

`NAZWA` w instrukcji to Twoja nazwa użytkownika na GitHubie.

## 1. GitHub (strona i aplikacje)

1. Załóż konto na github.com. Kliknij **New repository**, nazwa `misto-games`, **Public**, zaznacz **Add README**, **Create repository**.
2. **Settings > Pages > Source**: wybierz **GitHub Actions**.
3. **Settings > Secrets and variables > Actions > New repository secret**. Dodaj dwa sekrety z pliku `KLUCZ-ANDROID.txt`: `MISTO_KLUCZ` i `MISTO_HASLO`. Tego pliku nie wrzucaj do repozytorium.
4. **Code > Add file > Upload files**. Przeciągnij całą zawartość folderu `misto-games` (także folder `.github`) i kliknij **Commit changes**.
5. W zakładce **Actions** poczekaj na zielony znaczek przy „Strona, Android, Windows, Linux”. Strona: `https://NAZWA.github.io/misto-games/`

Jeśli w **Actions** nic się nie pojawia, nie wgrał się folder `.github`. Kliknij **Add file > Create new file**, wpisz nazwę `.github/workflows/buduj.yml` i wklej zawartość tego pliku.

## 2. VPS w OVHcloud (konta, znajomi, gra przez internet)

1. Kup VPS-1 z systemem **Ubuntu 24.04**. Numer IP, użytkownik (`ubuntu`) i hasło przyjdą mailem.
2. Na Windowsie otwórz **PowerShell** i wpisz `ssh ubuntu@NUMER_IP`. Przy pierwszym logowaniu system może kazać zmienić hasło.
3. Wklej jedną linijkę:

```
sudo bash -c "$(curl -fsSL https://NAZWA.github.io/misto-games/vps/instaluj.sh)"
```

4. Na końcu pojawi się adres serwera. Na GitHubie otwórz plik `serwer.txt`, kliknij ołówek, wpisz ten adres i **Commit changes**. Po kilku minutach strona i aplikacje znają serwer.

Własna domena później: ustaw w niej rekord A na numer IP, a potem

```
sudo bash -c "$(curl -fsSL https://NAZWA.github.io/misto-games/vps/instaluj.sh)" misto twojadomena.pl
```

i wpisz domenę do `serwer.txt`. Zainstalowane aplikacje same przejdą na nowy adres.

Aktualizacja serwera: ta sama linijka. Konta zostają. Kopia kont robi się codziennie o 4:00 w `/opt/misto/kopie`.

## 3. Logowanie przez Discorda i Google

- Discord: https://discord.com/developers/applications > New Application > OAuth2. Potem na serwerze `sudo misto-logowanie discord`.
- Google: https://console.cloud.google.com > APIs & Services > Credentials > OAuth client ID > Web application. Potem na serwerze `sudo misto-logowanie google`.

Skrypt pokaże adres przekierowania do wklejenia i zapyta o Client ID oraz Client Secret. Sekretów nikomu nie wysyłaj.

## 4. iPhone

- Bez opłat: na iPhonie otwórz stronę gry w Safari, **iPhone > Zainstaluj**, potem **Udostępnij > Do ekranu początkowego**.
- App Store: w **Actions** każde budowanie zostawia plik `Misto-iPhone-bez-podpisu`. Żeby trafił do App Store, potrzebne jest płatne konto Apple Developer i podpis.
