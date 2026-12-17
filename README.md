# Le Royaume Magique de Kenza

Application éducative familiale (Flutter, Android et web) pour une enfant de grande section qui entre au CP : lecture et phonologie, écriture, mathématiques jusqu'au CE1, compréhension. Luna, une licorne qui parle, accompagne chaque activité. Tout fonctionne hors ligne sur Android, sans compte, sans publicité, sans collecte de données.

- **État réel des fonctionnalités** : [IMPLEMENTATION_STATUS.md](IMPLEMENTATION_STATUS.md)
- **Installer et compiler** : [docs/BUILD.md](docs/BUILD.md)
- **Guide des parents** : [docs/GUIDE_PARENTS.md](docs/GUIDE_PARENTS.md)
- **Architecture** : [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md)
- **Ajouter ou corriger des contenus** : [docs/CONTENT_SPEC.md](docs/CONTENT_SPEC.md)
- **Voix et sons** : [docs/AUDIO.md](docs/AUDIO.md)

## En bref

- 28 activités sur 10 mécaniques de jeu.
- 942 mots, 188 pseudo-mots, 176 phrases, 15 histoires, 30 modèles de calcul, 299 répliques de Luna.
- Moteur adaptatif déterministe : ordre d'apprentissage des sons de la note CSEN n° 14, révisions espacées, détection des confusions, décisions expliquées aux parents.
- La maîtrise n'est accordée que sur des contenus validés par un adulte, au premier essai et sans aide, sur au moins deux mécaniques et deux séances (et au moins un pseudo-mot pour la lecture).
- Espace parents protégé : tableau de bord, compétences, historique, validation des contenus, temps de jeu, audio, affichage, exports PDF/CSV, sauvegarde et restauration.

## Démarrage rapide (développeur)

```bash
flutter pub get
flutter analyze
flutter test
flutter run -d chrome      # ou un appareil Android
```

L'APK est produit par GitHub Actions (workflow « Android ») : APK universel à chaque push sur `main`, jeu complet et Release GitHub sur un tag `v*`.

## Licences des ressources

- Pictogrammes : OpenMoji (CC BY-SA 4.0), voir `assets/images/words/LICENSE_OpenMoji_CC-BY-SA-4.0.txt`.
- Polices : Andika, Playwrite FR Moderne (SIL OFL 1.1).
- Voix : modèles Piper, licences résumées dans `assets/audio/tts/CREDITS_VOIX.md` (siwis CC BY 4.0 par défaut).
- Musiques, effets, décors et personnages : générés pour le projet.
