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
| `tool/` | `dart run tool/preview_exercises.dart [graine]` affiche un exercice de chaque type |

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

À chaque merge dans `main`, GitHub Actions compile l'APK et le publie dans les Releases.
