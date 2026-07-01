# 💬 ChatApp — Application de Chat Flutter + Firebase

Application de messagerie instantanée basique développée avec **Flutter** et **Firebase**, permettant l'authentification, l'envoi de messages en temps réel et la gestion de conversations.

---

## 📋 Table des matières

- [Fonctionnalités](#-fonctionnalités)
- [Stack technique](#-stack-technique)
- [Contraintes & prérequis](#-contraintes--prérequis)
- [Architecture du projet](#-architecture-du-projet)
- [Configuration Firebase](#-configuration-firebase)
- [Installation](#-installation)
- [Structure Firestore](#-structure-firestore)
- [Règles de sécurité](#-règles-de-sécurité-firestore)
- [Dépendances (pubspec.yaml)](#-dépendances-pubspecyaml)
- [Limitations connues](#-limitations-connues)
- [Roadmap / Évolutions possibles](#-roadmap--évolutions-possibles)

---

## ✨ Fonctionnalités

- Authentification (email/mot de passe, et/ou téléphone)
- Liste des utilisateurs / contacts disponibles
- Conversations 1-to-1 en temps réel
- Envoi de messages texte
- Indicateur "en ligne / hors ligne"
- Horodatage des messages
- Affichage de l'avatar et du nom de l'utilisateur
- Notification du dernier message dans la liste des conversations

> Cette version est **basique** : pas d'appel audio/vidéo, pas de chiffrement de bout en bout, pas de messages vocaux ni de partage de fichiers (voir [Limitations](#-limitations-connues)).

---

## 🛠 Stack technique

| Composant         | Technologie                          |
|--------------------|---------------------------------------|
| Frontend mobile    | Flutter (Dart)                       |
| Backend / BaaS     | Firebase                             |
| Authentification   | Firebase Authentication              |
| Base de données    | Cloud Firestore (temps réel)         |
| Stockage médias    | Firebase Storage (avatars, images)   |
| Notifications      | Firebase Cloud Messaging (optionnel) |
| Gestion d'état     | Provider / Riverpod (au choix)       |

---

## ⚠️ Contraintes & prérequis

### Environnement de développement
- Flutter SDK **>= 3.19** (canal stable recommandé)
- Dart SDK **>= 3.3**
- Android Studio ou VS Code avec plugin Flutter
- Un compte Google pour créer un projet Firebase
- Xcode (si build iOS) — macOS obligatoire pour cette cible

### Comptes & accès
- Projet Firebase actif avec plan **Blaze** si vous utilisez Cloud Functions ou dépassez les quotas gratuits du plan Spark
- Accès console Firebase pour activer Authentication, Firestore et Storage

### Contraintes techniques à respecter
1. **Un seul provider d'authentification actif au minimum** doit être configuré avant le premier lancement (Email/Password recommandé pour la version basique)
2. **Firestore doit être en mode production** avec règles de sécurité explicites (jamais en mode test au-delà du développement)
3. Le fichier `google-services.json` (Android) et `GoogleService-Info.plist` (iOS) **ne doivent jamais être commités** sur un dépôt public → ajouter au `.gitignore`
4. Les messages doivent être triés par `timestamp` côté serveur (`FieldValue.serverTimestamp()`) pour éviter les décalages d'horloge client
5. La pagination des messages est obligatoire au-delà de 50 messages par conversation, pour limiter les coûts de lecture Firestore
6. Les images doivent être compressées avant upload (max ~500 Ko) pour limiter l'usage du Storage
7. Aucune donnée sensible (mot de passe, token) ne doit être stockée en clair dans Firestore

---

## 🏗 Architecture du projet

```
lib/
├── main.dart
├── core/
│   ├── constants/
│   ├── theme/
│   └── utils/
├── data/
│   ├── models/
│   │   ├── user_model.dart
│   │   └── message_model.dart
│   ├── repositories/
│   │   ├── auth_repository.dart
│   │   └── chat_repository.dart
│   └── services/
│       └── firebase_service.dart
├── presentation/
│   ├── screens/
│   │   ├── auth/
│   │   │   ├── login_screen.dart
│   │   │   └── register_screen.dart
│   │   ├── chat/
│   │   │   ├── chat_list_screen.dart
│   │   │   └── chat_detail_screen.dart
│   │   └── splash_screen.dart
│   └── widgets/
│       ├── message_bubble.dart
│       └── chat_tile.dart
└── providers/ (ou riverpod/)
    ├── auth_provider.dart
    └── chat_provider.dart
```

---

## 🔥 Configuration Firebase

### Étapes
1. Créer un projet sur [console.firebase.google.com](https://console.firebase.google.com)
2. Ajouter une application Android et/ou iOS
3. Télécharger `google-services.json` → placer dans `android/app/`
4. Télécharger `GoogleService-Info.plist` → placer dans `ios/Runner/`
5. Activer dans la console :
   - **Authentication** → méthode Email/Password
   - **Firestore Database** → créer en mode production
   - **Storage** → activer le bucket par défaut
6. Installer FlutterFire CLI et lier le projet :

```bash
dart pub global activate flutterfire_cli
flutterfire configure
```

Cette commande génère automatiquement le fichier `firebase_options.dart`.

---

## 🚀 Installation

```bash
# Cloner le projet
git clone <url-du-repo>
cd chat_app

# Installer les dépendances
flutter pub get

# Lancer l'application
flutter run
```

---

## 🗂 Structure Firestore

```
users (collection)
 └── {userId} (document)
      ├── uid: string
      ├── name: string
      ├── email: string
      ├── avatarUrl: string
      ├── isOnline: boolean
      └── lastSeen: timestamp

chats (collection)
 └── {chatId} (document)
      ├── participants: array<string>
      ├── lastMessage: string
      ├── lastMessageTimestamp: timestamp
      └── messages (sous-collection)
           └── {messageId} (document)
                ├── senderId: string
                ├── text: string
                ├── timestamp: timestamp
                └── isRead: boolean
```

> Convention : `chatId` = concaténation triée des deux `userId` (ex: `uid1_uid2`) pour garantir l'unicité des conversations 1-to-1.

---

## 🔐 Règles de sécurité Firestore

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {

    match /users/{userId} {
      allow read: if request.auth != null;
      allow write: if request.auth != null && request.auth.uid == userId;
    }

    match /chats/{chatId} {
      allow read, write: if request.auth != null &&
        request.auth.uid in resource.data.participants;

      match /messages/{messageId} {
        allow read: if request.auth != null;
        allow create: if request.auth != null &&
          request.auth.uid == request.resource.data.senderId;
      }
    }
  }
}
```

---

## 📦 Dépendances (pubspec.yaml)

```yaml
dependencies:
  flutter:
    sdk: flutter
  firebase_core: ^3.6.0
  firebase_auth: ^5.3.1
  cloud_firestore: ^5.4.4
  firebase_storage: ^12.3.4
  provider: ^6.1.2          # ou flutter_riverpod
  intl: ^0.19.0
  image_picker: ^1.1.2
  cached_network_image: ^3.4.1
```

> ⚠️ Vérifier la compatibilité des versions avec `flutter pub outdated` avant tout déploiement en production.

---

## 🚧 Limitations connues

- Pas de chiffrement de bout en bout des messages
- Pas de support des appels audio/vidéo
- Pas de messages vocaux ni de partage de fichiers (PDF, documents)
- Pas de groupes de discussion (1-to-1 uniquement)
- Pas de mode hors-ligne avancé (cache Firestore par défaut uniquement)
- Pas de modération de contenu automatique

---

## 🗺 Roadmap / Évolutions possibles

- [ ] Conversations de groupe
- [ ] Partage de fichiers et messages vocaux
- [ ] Notifications push (FCM)
- [ ] Indicateur "en train d'écrire..."
- [ ] Accusés de lecture détaillés
- [ ] Chiffrement des messages
- [ ] Migration vers Cloud Functions pour la logique métier sensible

---

## 📄 Licence

À définir selon le contexte du projet (MIT, propriétaire, etc.)
