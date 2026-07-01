# ChatApp — Guide de build & tests

## Prérequis Firebase (une seule fois)

1. Console [Firebase](https://console.firebase.google.com) → projet **chatapp-f668c**
2. Vérifier que ces services sont **activés** :
   - **Authentication** → Email / Mot de passe
   - **Firestore Database** → mode production
3. Déployer les règles et index Firestore :

```bash
npm install -g firebase-tools   # si pas encore installé
firebase login
firebase deploy --only firestore
```

---

## Build APK Android (pour envoyer aux testeurs)

```bash
cd /Users/techpastor/Documents/flutter/chat_app
flutter pub get
flutter build apk --release
```

**Fichier à envoyer :**
```
build/app/outputs/flutter-apk/app-release.apk
```

Ou utilisez le script :

```bash
chmod +x scripts/build_apk.sh
./scripts/build_apk.sh
```

### APK plus léger (une seule architecture)

```bash
# ARM64 — la plupart des téléphones récents
flutter build apk --release --target-platform android-arm64

# Fichier : build/app/outputs/flutter-apk/app-arm64-v8a-release.apk
```

---

## Installation chez les testeurs (Android)

1. Envoyer l'APK (WhatsApp, Drive, email, etc.)
2. Sur le téléphone : **Paramètres → Sécurité → Sources inconnues** (autoriser)
3. Ouvrir le fichier APK et installer
4. Chaque testeur **crée un compte** (email + mot de passe + emoji profil)
5. Les testeurs apparaissent dans l'onglet contacts des autres → ils peuvent discuter

---

## Version Web (Next.js)

Une application web **séparée** avec **Next.js + React** partage le même Firebase :

```
chatapp-web/   ← version web Next.js
lib/           ← app Flutter mobile
```

Voir le guide complet : [chatapp-web/README.md](chatapp-web/README.md)

```bash
cd chatapp-web
cp .env.example .env.local
npm install
npm run dev
```

→ http://localhost:3000

Les comptes mobile et web sont **interconnectés** (même Firestore).

---

## Version Web (Flutter — optionnel)

Firebase Web est déjà configuré dans `lib/firebase_options.dart`.

### Lancer en local (développement)

```bash
flutter run -d chrome
# ou
flutter run -d web-server --web-port=8080
```

### Build production

```bash
flutter build web --release
# ou
chmod +x scripts/build_web.sh && ./scripts/build_web.sh
```

Fichiers générés dans `build/web/`.

### Tester le build localement

```bash
cd build/web && python3 -m http.server 8080
```

Ouvrir http://localhost:8080

### Publier en ligne (Firebase Hosting)

1. Console Firebase → **Authentication** → **Settings** → **Authorized domains**
   - Ajouter `localhost` (déjà présent)
   - Ajouter `chatapp-f668c.web.app` et `chatapp-f668c.firebaseapp.com` après déploiement

2. Déployer :

```bash
firebase login
flutter build web --release
firebase deploy --only hosting
```

URL publique : **https://chatapp-f668c.web.app**

### Layout web

- **Desktop** (≥ 900px) : liste des conversations à gauche + chat à droite
- **Mobile web** : même interface que l'app mobile

---

## Build Web (optionnel — ancienne section)

```bash
flutter build web --release
# Fichiers dans build/web/ — héberger sur Firebase Hosting ou autre
```

---

## iOS (TestFlight — plus tard)

Nécessite un compte Apple Developer (99 $/an) + Mac + Xcode.

---

## Checklist avant envoi aux testeurs

- [ ] `firebase deploy --only firestore` exécuté
- [ ] Email/Password activé dans Firebase Auth
- [ ] `flutter build apk --release` réussi
- [ ] Test sur ton téléphone : inscription + envoi message
- [ ] Deux comptes minimum pour tester le chat

---

## Version de l'app

Modifiable dans `pubspec.yaml` :

```yaml
version: 1.0.0+1   # 1.0.0 = nom affiché, 1 = numéro de build Android
```

Après changement : rebuild l'APK.

---

## Play Store (production)

Pour publier sur le Play Store, créez un keystore release :

```bash
keytool -genkey -v -keystore ~/chatapp-release.jks -keyalg RSA -keysize 2048 -validity 10000 -alias chatapp
```

Puis configurez `android/key.properties` et le signing release dans Gradle.
Pour les tests internes, l'APK signé en debug suffit.
