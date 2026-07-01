#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")/.."

echo "==> Dépendances..."
flutter pub get

echo ""
echo "==> Build web release..."
flutter build web --release

echo ""
echo "✅ Build web terminé : build/web/"
echo ""
echo "Pour tester en local :"
echo "  cd build/web && python3 -m http.server 8080"
echo "  → http://localhost:8080"
echo ""
echo "Pour publier sur Firebase Hosting :"
echo "  firebase deploy --only hosting"
