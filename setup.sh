#!/usr/bin/env bash
set -e
cd "$(dirname "$0")"
# Generate platform scaffolding in a temporary directory, preserving project sources.
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
flutter create --platforms=android,ios,web --project-name rick_morty "$tmp/rick_morty"
for p in android ios web; do
  if [ ! -d "$p" ]; then cp -R "$tmp/rick_morty/$p" "$p"; fi
done
python3 - <<'PY'
from pathlib import Path
p=Path('android/app/src/main/AndroidManifest.xml')
s=p.read_text()
if 'android.permission.INTERNET' not in s:
    s=s.replace('<manifest xmlns:android="http://schemas.android.com/apk/res/android">','<manifest xmlns:android="http://schemas.android.com/apk/res/android">\n    <uses-permission android:name="android.permission.INTERNET" />')
p.write_text(s)
PY
flutter pub get
