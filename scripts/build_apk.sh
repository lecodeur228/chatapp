#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")/.."

echo "==> Vérification Flutter..."
flutter doctor -v | head -20

echo ""
echo "==> Installation des dépendances..."
flutter pub get

echo ""
echo "==> Build APK release (toutes architectures)..."
flutter build apk --release

APK="build/app/outputs/flutter-apk/app-release.apk"
if [ -f "$APK" ]; then
  echo ""
  echo "✅ APK prêt : $APK"
  ls -lh "$APK"
else
  echo "❌ APK introuvable"
  exit 1
fi
