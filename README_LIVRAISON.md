# Permis Tunisie — Application Flutter

Application de préparation à l’examen tunisien du permis de conduire. L’interface est en français, tandis que les questions et propositions de démonstration sont en arabe tunisien. Chaque examen comporte 30 questions et la réussite est fixée à 24 réponses correctes.

## Lancer le projet

```bash
flutter pub get
flutter run
```

## Générer l’APK

```bash
flutter build apk --debug
```

Le parcours candidat permet de choisir un examen, consulter une illustration routière, écouter l’audio de démonstration et répondre aux trois propositions. Le mode administrateur permet de créer un examen de 30 questions de base et d’accéder aux commandes de média prévues pour les extensions futures.
