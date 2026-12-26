# Trading café – révision

Application Android de révision du cours de trading café (préparation au poste
FP&A Coffee EMEA à Kampala) : fiches, quiz et exercices de calcul générés
aléatoirement, avec répétition espacée et diagnostic des erreurs typiques.

## Organisation

| Dossier | Contenu |
| --- | --- |
| `lib/app/` | Application, onglets et providers Riverpod (injection des dépendances) |
| `lib/features/` | Écrans : accueil (objectif du jour, compte à rebours), séance, entraînement libre, simulateurs, progression, réglages |
| `lib/data/` | Fiches embarquées, stockage local (progression, réglages), rappel quotidien, fichiers de sauvegarde |
| `lib/core/session/` | Planification des séances (éléments dus, puis nouveaux) |
| `lib/core/progress/` | Historique de révision, statistiques par leçon et par type d'erreur |
| `lib/core/exercises/` | Générateurs d'exercices (Dart pur), vérification des réponses, diagnostic d'erreurs |
| `lib/core/srs/` | Répétition espacée (algorithme SM-2) |
| `lib/core/content/` | Modèle et lecture des fiches et quiz |
| `assets/content/` | Fiches et quiz, un fichier JSON par leçon |
| `assets/course/` | Texte du cours (`lecon_N.md`) et exercices avec correction (`exercices_N.md`), exportés du doc du cours |
| `lib/core/market/` | Conversions de prix du café (UGX/kg, USD/t, cts/lb, kiboko et FAQ) |
| `lib/core/course/` | Découpage du cours en sections et recherche tolérante aux accents |
| `tool/` | `dart run tool/preview_exercises.dart [graine]` affiche un exercice de chaque type ; `flutter test tool/render/render_visuals_test.dart` dessine les visuels du cours dans `build/visuals/` |

## Tableau de bord café

L'écran lit `data/tableau_de_bord.json` sur la branche `main` du dépôt privé `fpa-toolkit`, avec un jeton GitHub en lecture seule que tu saisis dans l'appli. Le jeton est chiffré sur le téléphone ; il n'est ni dans ce dépôt, ni dans l'APK, ni dans la sauvegarde. Les dernières données reçues restent lisibles hors ligne.

## Ajouter une leçon

1. Créer `assets/content/lecon_N.json` sur le modèle des autres. Ne jamais renommer un `id` : il porte l'historique de révision.
2. Ajouter les générateurs de calcul de la leçon dans `lib/core/exercises/generators/` et les déclarer dans `exercise_catalog.dart`.
3. Les tests vérifient le format des fiches et les invariants de chaque générateur.

## Vérifications

```bash
dart format --set-exit-if-changed lib test tool
dart analyze --fatal-infos
flutter test
```

À chaque merge dans `main`, GitHub Actions compile l'APK et le publie dans les Releases. Ce lien donne toujours la dernière version, à ouvrir depuis le téléphone : <https://github.com/Briz99/trading-cafe-revision/releases/latest/download/app-release.apk>. Le numéro du build installé est affiché en bas des Réglages.

Chaque PR garde aussi des captures des écrans : onglet Actions, dernier passage, artefact `captures`.

## Clé de signature

Chaque APK publié est signé avec la même clé, pour que chaque nouvelle version s'installe par-dessus la précédente en gardant la progression. La clé vit dans trois secrets du dépôt (Settings > Secrets and variables > Actions) :

| Secret | Contenu |
| --- | --- |
| `ANDROID_KEYSTORE_BASE64` | Le fichier `upload-keystore.jks`, encodé en base64 |
| `ANDROID_KEYSTORE_PASSWORD` | Son mot de passe |
| `ANDROID_KEY_ALIAS` | L'alias de la clé (`upload`) |

Créer la clé une seule fois (`keytool` est fourni avec le JDK d'Android Studio) :

```bash
keytool -genkeypair -v -keystore upload-keystore.jks -storetype PKCS12 \
  -keyalg RSA -keysize 2048 -validity 10000 -alias upload
```

Encoder le fichier pour le secret :

```bash
# macOS / Linux
base64 -i upload-keystore.jks | tr -d '\n'
# Windows (PowerShell) : copie le résultat dans le presse-papiers
[Convert]::ToBase64String([IO.File]::ReadAllBytes("upload-keystore.jks")) | Set-Clipboard
```

Garde le fichier et son mot de passe en lieu sûr (gestionnaire de mots de passe) : sans eux, une mise à jour imposera de désinstaller l'appli et de perdre la progression. Ne les committe jamais (`.jks` et `key.properties` sont ignorés par git).

Sans ces secrets, les APK des PR sont signés avec une clé de test, et la publication d'une release échoue volontairement.
