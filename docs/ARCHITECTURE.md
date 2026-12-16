# Architecture

## Couches

```
lib/
  core/            Dart pur, sans interface (testable sans Flutter)
    pedagogy/      référentiel, banque de contenus, modèle de l'élève, moteur adaptatif, générateurs
    audio/         AudioManager : file de paroles, voix pré-générées, voix système en secours
    speech/        reconnaissance à ensemble fermé
    storage/       LocalStore (SharedPreferences, documents JSON préfixés « rk. »)
    settings/      réglages audio et parents
    rewards/       étoiles, boutique, trophées
    dialogue/      répliques de Luna
  app/             AppController (état global, Riverpod), thèmes, routes GoRouter
  games/           catalogue des activités, hôte de jeu (GameScreen), mécaniques
  screens/         écrans enfant et espace parents
  features/        tracé, rapports (PDF, CSV)
  ui/              décors, personnages, composants communs
```

## Flux d'une activité

1. `AppController.startActivity` demande au moteur une compétence (`AdaptiveEngine.pick` : acquisition 60 %, révision 25 %, découverte 15 %, en tenant compte des révisions dues, des difficultés et des cibles du parent) et une difficulté.
2. L'activité génère ses exercices (`lib/core/pedagogy/generators/`). Une compétence pour laquelle les contenus ne suffisent pas est écartée (sondage en cache, `candidatesFor`).
3. `GameScreen` présente chaque exercice via `buildMechanic`, lit la consigne, gère indices, erreurs (deux essais, puis correction sans pénalité), micro et pause.
4. Chaque réponse est enregistrée (`recordAnswer`) dans le `LearnerModel` : niveau d'entraînement (moyenne exponentielle) qui pilote l'adaptation, et preuves de maîtrise sur contenus validés seulement.
5. Fin d'activité : étoiles, trophées, sauvegarde.

## Décisions

- **ADR-1 Flutter sans moteur de jeu** : les mécaniques sont des widgets ; animations natives Flutter.
- **ADR-2 Local d'abord** : aucune donnée ne quitte l'appareil ; INTERNET retiré du manifeste Android release.
- **ADR-3 Voix pré-générées** : Piper (6 voix) rendu hors ligne en MP3 et embarqué ; la voix système ne sert qu'aux textes imprévus.
- **ADR-4 Moteur déterministe** : pas d'apprentissage automatique ; chaque décision est journalisée et lisible par le parent.
- **ADR-5 Maîtrise sur contenus validés** : distinction entre « entraîné » (fait avancer) et « acquis » (preuve).
- **ADR-6 Une seule monnaie** : les étoiles.
