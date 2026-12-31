# Myovia

**L'intelligence clinique au service du mouvement.**

Myovia est une application mobile Flutter (Android et web) d'orientation et de suivi des blessures sportives légères. L'utilisateur touche la zone douloureuse sur un modèle anatomique 3D, répond à un court entretien mené par une IA (Google Gemini), reçoit une orientation (hypothèse, stade, durée estimée) puis suit un programme de récupération jour après jour.

> ⚠️ **Myovia n'est pas un dispositif médical.** L'hypothèse produite par l'IA est une orientation, pas un diagnostic. En cas de douleur forte, de déformation ou d'impossibilité de bouger, consultez un professionnel de santé ou appelez le 141 (Allo SAMU).

Mini-projet du module **Développement Mobile (Dart / Flutter)** – Filière IA/DI S5 – Faculté des Sciences d'Oujda – 2026/2027.

---



## Fonctionnalités

- **Compte** : inscription, connexion, mot de passe oublié (e-mail Firebase), modification du profil, suppression complète du compte.
- **Modèle 3D** : sélection d'un muscle ou d'un os sur un corps anatomique interactif (Physio3D, WebView sur Android, iframe sur le web).
- **Entretien IA** : 5 questions adaptées à la zone choisie, puis hypothèse, stade (1 à 3), durée estimée (5 à 21 jours) et routine d'exercices. Aucun exercice n'est proposé en cas de signe d'alerte.
- **Suivi** : « Jour x sur N », bilan quotidien (Mauvais / Moyen / Bon), routine régénérée chaque jour, statistiques de fin de suivi.
- **Notifications locales** : rappel du bilan (20 h), des exercices (18 h) et article de la semaine (dimanche 11 h), activables dans Profil → Notifications.
- **Actualités** : 30 articles de prévention et de rééducation, catégories, recherche, favoris.
- **Mode hors-ligne partiel** : les données déjà chargées restent consultables sans connexion.

---

## Installation

### Prérequis
- Flutter **3.47** ou plus récent (Dart 3.13+) – vérifier avec `flutter --version`
- Android Studio avec un SDK Android récent, ou un téléphone Android en mode développeur
- Un fichier `.env` (voir ci-dessous) – **jamais envoyé sur GitHub**

### 1. Récupérer le projet
```bash
git clone https://github.com/aymanoxrh/MyOvia.git
cd MyOvia
flutter pub get
```

### 2. Créer le fichier `.env`
Copier `.env.example` en `.env` à la racine du projet et renseigner la clé :
```
GEMINI_API_KEY=votre_cle_google_ai_studio
PHYSIO3D_URL=https://physio-3d.vercel.app/
```
La clé se crée gratuitement sur Google AI Studio. Sans clé, l'application fonctionne mais l'entretien IA est indisponible.

### 3. Lancer l'application
La clé est transmise **à la compilation** (elle n'est pas copiée comme fichier dans l'application) :
```bash
flutter run --dart-define-from-file=.env
```
Dans VS Code, la configuration **« Myovia »** (`.vscode/launch.json`) ajoute cette option automatiquement : il suffit d'appuyer sur **F5**.

### 4. Générer l'APK
```bash
flutter build apk --release --dart-define-from-file=.env
```
L'APK se trouve ensuite dans `build/app/outputs/flutter-apk/app-release.apk`.

---

## Vérifications
```bash
flutter analyze
flutter test
```
Tests présents : modèles (aller-retour Firestore, identifiant patient, noms des zones), réglages par utilisateur, écran Traitements (widget), rendu des composants communs.

---

## Architecture

| Couche       | Dossiers |
|---           |---|
| presentation | `lib/features/` (écrans par module), `lib/shared/widgets/`, `lib/app/` (providers Riverpod), `lib/core/theme/` |
| domain       | `lib/core/models/` et le contrat `MyoviaRepository` |
| data         | `lib/core/services/` : `repository_firebase.dart`, `repository.dart` (mode local), `firebase_service.dart`, `ai_service.dart`, `physio3d_bridge.dart`, `settings_service.dart`, `notification_service.dart` |

- **État** : flutter_riverpod – **Navigation** : go_router (toutes les routes dans `lib/core/router/routes.dart`)
- **Backend** : Firebase Auth + Cloud Firestore (règles dans `firebase/firestore.rules`)
- **IA** : API Google Gemini (réponses JSON, règles de sécurité médicale dans la consigne)

Déployer les règles Firestore : `firebase deploy --only firestore:rules`

---

## Équipe

| Membre | Partie |
|---|---|
| Personne 1 – [Nom] | Base, design system, navigation et authentification |
| Personne 2 – [Nom] | Firebase, modèles, règles de sécurité, écrans Profil |
| Personne 3 – [Nom] | Modèle 3D anatomique et moteur IA Gemini |
| Personne 4 – [Nom] | Accueil, traitements, actualités, réglages, notifications et tests |

## Outils d'IA utilisés
Conformément au règlement du module : Google Stitch (maquettes), Claude (scripts Figma, relecture de code, aide à la rédaction du rapport) – voir la section 5.2 du rapport. Google Gemini est une fonctionnalité de l'application.

## Données
Toutes les données utilisées pendant le développement et les tests sont **fictives** (loi 09-08).
