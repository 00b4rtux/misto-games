#!/bin/bash
# Buduje podpisany plik APK. Potrzebuje: ANDROID_HOME, KLUCZ (plik klucza), KLUCZ_HASLO, NUMER (numer wersji).
set -euo pipefail
cd "$(dirname "$0")/.."; T="$ANDROID_HOME/build-tools/34.0.0"; J="$ANDROID_HOME/platforms/android-34/android.jar"; B=tmp/android; WYNIK="$PWD/wynik/pobierz"
mkdir -p $B/assets $B/klasy $B/dex $B/gen "$WYNIK"; cp tmp/index.html $B/assets/index.html
sed "s/versionCode=\"[0-9]*\"/versionCode=\"$NUMER\"/" android/AndroidManifest.xml > $B/AndroidManifest.xml
"$T/aapt2" compile --dir android/res -o $B/res.zip
"$T/aapt2" link -o $B/a.apk -I "$J" --manifest $B/AndroidManifest.xml -A $B/assets --java $B/gen $B/res.zip
javac -nowarn --release 8 -cp "$J" -d $B/klasy $(find android/src $B/gen -name '*.java')
"$T/d8" --lib "$J" --min-api 23 --output $B/dex $(find $B/klasy -name '*.class')
(cd $B/dex && zip -q ../a.apk classes.dex); "$T/zipalign" -f 4 $B/a.apk $B/b.apk
"$T/apksigner" sign --ks "$KLUCZ" --ks-key-alias misto --ks-pass env:KLUCZ_HASLO --key-pass env:KLUCZ_HASLO --v4-signing-enabled false --out "$WYNIK/Misto.apk" $B/b.apk
"$T/apksigner" verify "$WYNIK/Misto.apk"; echo "APK gotowe"
