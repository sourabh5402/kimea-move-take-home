#!/usr/bin/env bash
# Vercel build: installs Flutter, builds every page from this repo, assembles public/.
#   /           clinician dashboard          lib/main.dart
#   /contrast/  dashboard, AA contrast       lib/main.dart  --dart-define=AA=true
#   /patient/   patient phone app            lib/main_phone.dart
#   /presentation  design walkthrough        presentation/
#   /research      competitor research       research/
set -euo pipefail
FLUTTER_VERSION=3.50.1
FLUTTER_HOME="${FLUTTER_HOME:-$HOME/flutter}"

if ! command -v flutter >/dev/null 2>&1; then
  if [ ! -x "$FLUTTER_HOME/bin/flutter" ]; then
    git clone --depth 1 --branch "$FLUTTER_VERSION" https://github.com/flutter/flutter.git "$FLUTTER_HOME"
  fi
  export PATH="$FLUTTER_HOME/bin:$PATH"
fi

flutter --disable-analytics >/dev/null 2>&1 || true
flutter --version
flutter pub get

flutter build web -t lib/main.dart -o build/out_root
flutter build web -t lib/main.dart --dart-define=AA=true --base-href /contrast/ -o build/out_contrast
flutter build web -t lib/main_phone.dart --base-href /patient/ -o build/out_patient

rm -rf public
mkdir -p public/contrast public/patient
cp -R build/out_root/. public/
cp -R build/out_contrast/. public/contrast/
cp -R build/out_patient/. public/patient/
# /presentation  static walkthrough; <base> lets it load with or without a trailing slash
cp -R presentation public/presentation
sed -i.bak 's|<meta charset="utf-8">|&<base href="/presentation/">|' public/presentation/index.html
rm public/presentation/index.html.bak
# /research  single self-contained page
cp -R research public/research
echo "Built: / /contrast/ /patient/ /presentation /research"
