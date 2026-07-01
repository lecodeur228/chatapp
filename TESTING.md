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

## Build Web (optionnel)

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
