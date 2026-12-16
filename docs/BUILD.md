# Construire et distribuer « Le Royaume Magique de Kenza »

Ce document explique comment produire l'application Android (APK / AAB) et
la version web, en local ou avec GitHub Actions, et comment l'installer.

## 1. Prérequis

| Outil | Version |
|---|---|
| Flutter | **3.50.3** (canal stable), la version épinglée dans la CI |
| Java (JDK) | 17 (Temurin conseillé) |
| Android SDK | via Android Studio (SDK Platform récente + Build-Tools + Platform-Tools) |
| Python 3 | pour `tools/check_content.py` et `tools/icons/make_icons.py` (Pillow) |

```bash
flutter --version      # doit afficher 3.50.3
flutter doctor         # vérifie Android SDK, licences, Java
flutter doctor --android-licenses
flutter pub get
```

Configuration Android :

- applicationId : `fr.royaumekenza.royaume_kenza`, nom affiché : « Royaume de Kenza » ;
- minSdk **24** (Android 7.0), parce que `flutter_tts` et `shared_preferences_android`
  l'exigent ; targetSdk et compileSdk : ceux de Flutter ;
- orientation libre (portrait et paysage) ;
- R8 / minification **désactivés**, pour ne pas casser les plugins. Le poids
  vient de toute façon des fichiers audio.

## 2. Construire en local

### Android

```bash
flutter build apk --release                  # APK universel (toutes architectures)
flutter build apk --release --split-per-abi  # un APK par architecture (plus léger)
flutter build appbundle --release            # AAB pour le Play Store
```

Les fichiers se trouvent dans :

- `build/app/outputs/flutter-apk/app-release.apk` (universel) ;
- `build/app/outputs/flutter-apk/app-arm64-v8a-release.apk` (presque tous les téléphones récents),
  `app-armeabi-v7a-release.apk` (vieux téléphones 32 bits), `app-x86_64-release.apk` (émulateurs, Chromebooks) ;
- `build/app/outputs/bundle/release/app-release.aab`.

Pour tester sur un téléphone branché en USB (débogage USB activé) : `flutter run --release`.

### Web

```bash
flutter build web --release
# servir localement :
cd build/web && python3 -m http.server 8080
# puis ouvrir http://localhost:8080
```

Le message « Wasm dry run findings » (à cause de `flutter_tts` web) n'est qu'un
avertissement : le build JavaScript classique fonctionne. On peut le masquer
avec `--no-wasm-dry-run`.

### Icônes

Les icônes (Android et web) sont dessinées par un script, sans image externe :

```bash
python3 -m pip install Pillow   # si besoin
python3 tools/icons/make_icons.py
```

Le script produit :

- `android/app/src/main/res/mipmap-*/ic_launcher*.png` : icônes classiques, rondes, et
  avant-plan et arrière-plan de l'icône adaptative ;
- `mipmap-anydpi-v26/*.xml` ;
- `web/icons/*.png` et `web/favicon.png`.

## 3. Intégration continue (GitHub Actions)

| Workflow | Déclencheur | Ce qu'il fait |
|---|---|---|
| `ci.yml` | push / PR sur `main` | `flutter analyze`, `flutter test`, `tools/check_content.py`, build web : artefact **web-build** |
| `android.yml` | push sur `main`, tags `v*`, lancement manuel | APK par architecture, APK universel et AAB : artefacts **apk-universel**, **apk-split** et **aab**. Sur un tag `v*`, il crée aussi une **Release GitHub** avec tous les fichiers |
| `pages.yml` | manuel uniquement | build web avec `--base-href "/royaume-magique-kenza/"` et déploiement sur GitHub Pages |

### Télécharger les fichiers produits

1. Sur GitHub, onglet **Actions**, choisir le workflow (par exemple « Android »), puis l'exécution voulue.
2. En bas de la page, section **Artifacts** : télécharger `apk-universel` (un zip qui contient l'APK).
3. Pour une version officielle, créer un tag (`git tag v1.0.0 && git push origin v1.0.0`).
   Les fichiers apparaissent alors dans l'onglet **Releases**.

Les artefacts sont gardés **7 jours** (Android) et **3 jours** (web). Les Releases sont permanentes.

### Publier une nouvelle version

Augmenter `version:` dans `pubspec.yaml` (par exemple `1.0.1+2`). Le nombre après
`+` est le versionCode Android : il doit toujours **augmenter**. Sinon, Android
refuse d'installer la mise à jour par-dessus l'ancienne version.

## 4. Signature des APK

`android/app/build.gradle.kts` cherche la clé de signature dans cet ordre :

1. les variables d'environnement `KEYSTORE_PATH`, `KEYSTORE_PASSWORD`, `KEY_ALIAS` et `KEY_PASSWORD` ;
2. le fichier `android/key.properties` (ignoré par git), avec ce contenu :
   ```properties
   storeFile=/chemin/absolu/royaume.jks
   storePassword=...
   keyAlias=royaume
   keyPassword=...
   ```
3. **à défaut, la clé de debug.** L'APK s'installe normalement en dehors du Play
   Store, ce qui suffit pour un usage familial. Il est en revanche **refusé par
   le Play Store**. Attention : on ne peut pas mettre à jour un APK signé avec
   une clé par un APK signé avec une autre clé. Il faut alors désinstaller
   l'application, ce qui efface la progression. Pensez à faire un export
   depuis l'espace parents avant.

La clé de debug de la CI change d'une machine à l'autre. Pour pouvoir mettre
à jour l'application sans la désinstaller, il vaut mieux configurer une vraie
clé, même pour un usage familial.

### Créer une clé et configurer les secrets GitHub

```bash
keytool -genkey -v -keystore royaume.jks -keyalg RSA -keysize 4096 \
        -validity 10000 -alias royaume
base64 -w0 royaume.jks > royaume.jks.b64     # macOS : base64 -i royaume.jks
```

Ensuite, dans le dépôt GitHub, aller dans **Settings > Secrets and variables > Actions > New repository secret** et créer :

| Secret | Valeur |
|---|---|
| `ANDROID_KEYSTORE_BASE64` | contenu de `royaume.jks.b64` |
| `ANDROID_KEYSTORE_PASSWORD` | mot de passe du keystore |
| `ANDROID_KEY_ALIAS` | `royaume` |
| `ANDROID_KEY_PASSWORD` | mot de passe de la clé |

Si l'un des quatre secrets manque, la CI signe avec la clé de debug et affiche
un avertissement. **Sauvegardez `royaume.jks` et ses mots de passe hors du
dépôt** : sans eux, plus aucune mise à jour n'est possible.

## 5. Installer l'APK sur Android (installation manuelle)

1. Copier l'APK sur le téléphone ou la tablette (câble USB, Google Drive,
   e-mail…). En cas de doute, prendre l'APK **universel**. Sinon, `arm64-v8a`
   convient à presque tous les appareils récents.
2. Ouvrir le fichier depuis l'application **Fichiers**.
3. Android demande d'autoriser l'installation d'applications de **sources
   inconnues** pour l'application qui ouvre l'APK (Fichiers, Chrome…).
   Accepter (**Paramètres > Applications > Accès spécial > Installer des applis
   inconnues**). Vous pouvez retirer cette autorisation après l'installation.
4. Play Protect peut afficher « Application inconnue » : choisir **Installer quand même**.
5. Au premier usage du micro (lecture à voix haute), l'application demande la
   permission **Micro**.

Permissions de l'application :

- **seule permission demandée : `RECORD_AUDIO`** (micro), demandée au moment où
  le micro sert pour la première fois ;
- **aucune permission Internet** dans la version release : elle est retirée par
  `android/app/src/release/AndroidManifest.xml`. Aucun plugin n'en a besoin :
  - la musique et les sons sont des fichiers locaux ;
  - la synthèse vocale passe par le moteur TTS d'Android ;
  - la reconnaissance vocale passe par le service de reconnaissance du système.
  
  Ces deux derniers services tournent dans leur propre application. Selon le
  téléphone, la reconnaissance vocale peut demander une connexion, qui passe
  alors par le service Google et non par notre application. Pour qu'elle
  marche hors ligne, installer la langue française hors connexion
  (**Paramètres > Google > Saisie vocale**). Les versions debug et profile
  gardent INTERNET, dont l'outil Flutter a besoin pour le hot reload.
- La déclaration `<queries>` (RecognitionService, TTS_SERVICE) permet à
  l'application de trouver ces services sous Android 11 et plus.

## 6. Héberger la version web

Le dossier `build/web` est un site **100 % statique**. On peut l'héberger :

- **en local** : `cd build/web && python3 -m http.server 8080`. La tablette doit
  être sur le même Wi-Fi et ouvrir `http://IP-du-PC:8080` ;
- **sur n'importe quel hébergeur statique** (Netlify, Cloudflare Pages, un serveur
  nginx…) : copier le contenu de `build/web`. Si le site n'est pas à la racine du
  domaine, construire avec `--base-href "/sous-dossier/"` ;
- **sur GitHub Pages** : lancer le workflow « Pages (manuel) ». Sur un dépôt **privé**,
  Pages demande une **offre GitHub payante** (Pro, Team ou Enterprise), et le site
  publié est **public**. Il faut d'abord régler **Settings > Pages > Source** sur
  « GitHub Actions ».

Ce qui est en place pour la version web :

- elle est installable comme application (PWA) : bouton « Installer » ou
  « Ajouter à l'écran d'accueil ». Icônes et couleurs viennent de `web/manifest.json` ;
- au premier chargement, la page demande au navigateur un **stockage persistant**
  (`navigator.storage.persist()`), pour éviter qu'il efface la progression,
  enregistrée dans le `localStorage`. La demande ne bloque rien. Certains
  navigateurs l'accordent sans rien demander, surtout si le site est installé ;
- pendant le chargement, un écran violet affiche « Chargement du royaume… ».

**Fonctionnement hors ligne.** Avec Flutter 3.50, le service worker par
défaut (`flutter_service_worker.js`) **ne met rien en cache** : il se
désinscrit tout seul. La version web n'est donc **pas garantie hors ligne**.
Le premier chargement demande le réseau. Ensuite, le cache HTTP du navigateur
évite souvent de tout retélécharger, mais le navigateur peut vider ce cache à
tout moment. Pour une utilisation sans réseau, l'**APK Android** est la bonne
solution. La progression enregistrée, elle, reste toujours sur l'appareil.

## 7. Tailles

| Élément | Taille approximative |
|---|---|
| Assets audio (`assets/audio`) | ~137 Mo |
| Build web complet (`build/web`) | ~186 Mo, dont 146 Mo d'assets et 37 Mo de CanvasKit (toutes variantes ; le navigateur n'en charge qu'une, ~7 Mo) |
| APK universel | environ 160 à 200 Mo |
| APK par architecture | environ 150 à 170 Mo chacun |

Limites GitHub :

- un fichier de Release peut faire jusqu'à 2 Go, et il n'y a pas de limite par artefact ;
- en revanche, le **quota de stockage des artefacts** d'un dépôt privé est de
  500 Mo en offre Free et de 2 Go en Pro. Chaque exécution d'`android.yml`
  produit environ 700 à 800 Mo d'artefacts. C'est pour cette raison que la
  rétention est courte.

Si le quota est atteint, l'envoi des artefacts échoue. Il faut alors supprimer
les anciens artefacts (onglet Actions), ou ne lancer `android.yml` qu'à la
main ou sur un tag. Les Releases ne comptent pas dans ce quota.

Le premier lancement web télécharge environ 10 Mo (moteur et code), puis les
sons au fur et à mesure qu'ils sont joués.

## 8. Dépannage

| Problème | Solution |
|---|---|
| `flutter.sdk not set in local.properties` | lancer une commande `flutter` (par exemple `flutter pub get`) depuis la racine : elle crée `android/local.properties` |
| Erreur Java / « Unsupported class file major version » | utiliser le JDK 17 (`flutter config --jdk-dir <chemin>`) |
| Gradle manque de mémoire (OOM) | `org.gradle.jvmargs` dans `android/gradle.properties` (4 Go par défaut) |
| « Application non installée » | une version signée avec une autre clé est déjà installée : faire un export depuis l'espace parents, désinstaller, réinstaller, puis importer. Autre cause possible : le versionCode n'a pas augmenté |
| La lecture à voix haute ne réagit pas | vérifier la permission Micro (**Paramètres > Applications > Royaume de Kenza > Autorisations**) et qu'un service de reconnaissance vocale est installé (application Google) |
| Luna ne parle pas (voix système) | installer ou activer un moteur de synthèse vocale avec la voix française (**Paramètres > Accessibilité > Synthèse vocale**) |
| Web : page blanche sur un sous-dossier | reconstruire avec `--base-href "/sous-dossier/"` |
| Web : progression perdue | navigation privée, ou données du site effacées. Installer la PWA et faire des exports réguliers depuis l'espace parents |
| CI : `flutter analyze` échoue sur des « info » | corriger le code. `flutter analyze` échoue aussi sur les infos |
| CI : quota d'artefacts atteint | voir la section 7 |
