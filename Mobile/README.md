# Application mobile étudiant (Flutter)

Application Flutter réservée aux étudiants : activer son compte, enrôler son visage, pointer sa présence, consulter son historique. L'enseignant n'utilise pas cette app, il passe par le dashboard web du backend.

L'API et le dashboard sont décrits dans `backend/README.md`.

> **Important — état du code actuel.** Ce document décrit surtout la cible fonctionnelle. Le code mobile livré réalise l'inscription/connexion, l'accueil, l'historique/statistiques, le scan QR et l'envoi de la position. Le vecteur visage est actuellement une image réduite en niveaux de gris (16 × 16), sans modèle de reconnaissance faciale ni défi de vivacité ; `vivacite_ok` est envoyé à `true`. Le jeton et le vecteur sont stockés dans `shared_preferences`, donc sans protection adaptée à des secrets. Ne pas considérer ces mécanismes comme une sécurité biométrique prête pour la production.

## 1. Rôle de l'app

- Activer le compte importé par l'enseignant (matricule, nom, mot de passe).
- Enrôler le visage une seule fois.
- Pointer : scan du QR de la salle, position, visage avec défi de vivacité.
- Afficher les cours du jour, l'historique et le taux d'absence.

L'app mesure et envoie. Le serveur décide. Rien de ce que dit l'app n'est cru sans vérification côté serveur.

Cible : Android d'abord (téléphones d'entrée de gamme, réseau irrégulier). iOS non testé, à confirmer.

## 2. Stack

Le tableau ci-dessous décrit la stack cible ; le code actuel utilise `material_ui`, `http`, `image`, `shared_preferences`, `camera`, `mobile_scanner` et `geolocator`. Les composants de sécurité et de reconnaissance faciale listés comme objectifs ne sont pas tous intégrés.

| Besoin | Paquet |
|---|---|
| Navigation et redirections selon le statut du compte | `go_router` |
| État | `provider` (simple, souvent enseigné en cours). `flutter_riverpod` est possible si ton cours le couvre |
| Appels API | `dio` |
| Stockage du jeton et de l'identifiant d'appareil | `flutter_secure_storage` |
| Identifiant d'appareil | `uuid` |
| Scan du QR | `mobile_scanner` |
| Position | `geolocator` |
| Empreinte | `local_auth` |
| Caméra | `camera` |
| Détection du visage et vivacité | `google_mlkit_face_detection` |
| Vecteur du visage | `tflite_flutter` et un modèle `.tflite` |
| Dates en français | `intl` |
| Icônes | `phosphor_flutter` |
| Police | Poppins, embarquée dans l'app (voir la section 11) |

Vérifie les versions compatibles entre elles au moment de l'installation, surtout `tflite_flutter`, `google_mlkit_face_detection` et `camera`.

## 3. Statut du compte et navigation

Au démarrage, l'app lit le jeton stocké puis appelle `GET /api/me`. Le statut du compte décide de l'écran affiché, via la redirection de `go_router`.

| Situation | Écran |
|---|---|
| Pas de jeton | Splash, connexion ou inscription |
| `visage_requis` | Enrôlement du visage |
| `en_attente` | Attente de validation |
| `refuse` ou `suspendu` | Message : voir avec l'enseignant |
| `actif` | Déverrouillage, puis Aujourd'hui |

## 4. Écrans

1. **Splash** : bouton Commencer.
2. **Inscription** : matricule, nom, mot de passe, confirmation. Active un compte importé.
3. **Connexion** : matricule et mot de passe.
4. **Enrôlement du visage** : explication, puis capture guidée de 3 poses.
5. **Attente de validation** : état du compte, bouton Actualiser.
6. **Déverrouillage** : empreinte, repli par le visage.
7. **Aujourd'hui** : salutation, badge du taux de présence, bande des jours, cours du jour avec l'état du pointage. Écran de référence du design.
8. **Pointage** : trois étapes (QR, position, visage), puis résultat.
9. **Historique** : liste des pointages groupée par date.
10. **Statistiques** : taux de présence par cours.
11. **Profil** : nom, matricule, téléphone lié, déconnexion.

Barre du bas : Aujourd'hui, Historique, Statistiques, Profil, avec un bouton rond central **Pointer**.

Le design est décrit dans `DESIGN.md`, destiné à Google Stitch.

## 5. Le pointage, côté téléphone

```
Pointer -> déverrouillage frais -> scan du QR -> position -> visage + vivacité -> envoi -> résultat
```

### Scan du QR

`mobile_scanner` lit le QR collé dans la salle. Le contenu est envoyé tel quel dans `salle_qr`, l'app ne l'interprète pas.

### Position

- Demander la permission de localisation à l'utilisation.
- Ouvrir un flux avec `Geolocator.getPositionStream` en précision maximale.
- Attendre une lecture dont `accuracy` est inférieure ou égale à 20 m, pendant 15 secondes au plus. Afficher « Recherche du signal ».
- Si le délai passe, envoyer la meilleure lecture obtenue : le serveur décidera (refus ou `a_verifier`).
- Envoyer `position.isMocked` dans `position_simulee`. Cette information n'existe que sur Android.

### Visage et vivacité

1. Flux de la caméra frontale.
2. ML Kit détecte le visage (activer la classification pour avoir la probabilité d'yeux ouverts).
3. Défi tiré au hasard : tourner la tête à gauche, à droite, ou cligner des yeux. Mesuré avec l'angle de la tête (`headEulerAngleY`) et la probabilité d'yeux ouverts.
4. Une fois le défi réussi, recadrer le visage, redimensionner à la taille attendue par le modèle, normaliser.
5. Le modèle `.tflite` produit un vecteur. Le normaliser (norme L2) et l'envoyer dans `vecteur_visage`, avec `vivacite_ok: true`.

La taille d'entrée (souvent 112 x 112) et la taille du vecteur (souvent 128 ou 192 valeurs) dépendent du modèle choisi. Vérifie aussi sa licence avant de l'embarquer dans `assets/models/`.

Convertir les images de la caméra en entrée pour ML Kit est la partie la plus pénible du projet. Prévois du temps, et teste sur un vrai téléphone, pas sur l'émulateur.

### Enrôlement

Même chaîne, avec 3 poses. Les vecteurs sont moyennés puis envoyés avec un selfie à `POST /api/me/visage`. Le selfie sert uniquement à la validation par l'enseignant, il est supprimé côté serveur ensuite.

### Déverrouillage

`local_auth` à l'ouverture de l'app. Une session de 2 minutes permet de naviguer sans redemander. Le pointage, lui, exige toujours un contrôle frais : la session ne sert pas à pointer.

## 6. Client API

- `dio` avec une URL de base injectée à la compilation.
- Un intercepteur ajoute `Accept: application/json` et `Authorization: Bearer <jeton>`.
- L'identifiant d'appareil est un UUID généré au premier lancement et stocké dans `flutter_secure_storage`. Il est envoyé à la connexion et au pointage. Réinstaller l'app en génère un nouveau : l'enseignant doit alors réinitialiser l'appareil.
- Les réponses `422`, `403` et `409` sont transformées en un objet `ApiError` (message, code, détails) pour que les écrans n'analysent jamais du JSON brut.
- Un `401` efface le jeton et renvoie à la connexion.

### Messages affichés selon le code

| Code | Message |
|---|---|
| `IDENTIFIANTS_INVALIDES` | Matricule, nom ou mot de passe incorrect. |
| `COMPTE_NON_ACTIF` | Ton compte n'est pas encore validé. |
| `APPAREIL_NON_LIE` | Ce téléphone n'est pas celui lié à ton compte. Vois avec ton enseignant. |
| `QR_INVALIDE` | Ce code ne correspond pas à ta salle. |
| `AUCUN_CRENEAU_OUVERT` | Aucun cours n'est ouvert au pointage pour le moment. |
| `DEJA_POINTE` | Tu as déjà pointé pour ce cours. |
| `POSITION_SIMULEE` | Une fausse position a été détectée. Désactive-la et réessaie. |
| `PRECISION_INSUFFISANTE` | Le signal GPS est trop faible. Rapproche-toi d'une fenêtre et réessaie. |
| `HORS_ZONE` | Tu es trop loin de la salle. |
| `VISAGE_NON_RECONNU` | Ton visage n'a pas été reconnu. Réessaie avec plus de lumière. |
| `VIVACITE_ECHOUEE` | Le contrôle de vivacité a échoué. Réessaie. |
| `429` | Trop de tentatives. Patiente une minute. |
| Réseau | Pas de connexion. Vérifie ton réseau et réessaie. |

Le pointage exige une connexion : pas de file d'attente hors ligne dans cette version.

## 7. Structure du projet

```
mobile/
  lib/
    main.dart
    app.dart                    MaterialApp.router et thème
    core/
      config/env.dart           URL de l'API
      network/                  api_client.dart, api_error.dart
      storage/                  secure_store.dart
      theme/                    tokens.dart, app_theme.dart
      router/                   app_router.dart
      widgets/                  en_tete_vague, barre_du_bas, bande_des_jours,
                                badge_pourcentage, pastille_statut
    features/
      auth/                     inscription, connexion, session, déverrouillage
      visage/                   face_service, vivacité, écrans d'enrôlement
      pointage/                 scan, position, étapes, résultat
      seances/                  écran Aujourd'hui
      historique/
      statistiques/
      profil/
  assets/
    fonts/                      Poppins
    models/                     modèle .tflite
  test/
```

## 8. Installation et lancement

Prérequis : Flutter, Android Studio (SDK Android et un émulateur ou un téléphone en débogage USB).

### Backend en ligne (par défaut)

L'app utilise le backend déployé sur Wasmer : `https://aloha-api.wasmer.app/api`. Rien à lancer côté PC.

```bash
cd Mobile
flutter pub get
flutter run -d android
```

### Backend local (développement)

Pour utiliser le backend Laravel du PC, lance-le sur toutes les interfaces :

```bash
cd backend
php artisan serve --host=0.0.0.0 --port=8000
```

Puis passe l'adresse à l'app avec `--dart-define=API_BASE_URL=...` :

- Émulateur Android : `--dart-define=API_BASE_URL=http://10.0.2.2:8000/api` (`10.0.2.2` désigne le PC hôte).
- Vrai téléphone sur le même Wi-Fi : `--dart-define=API_BASE_URL=http://ADRESSE_IP_DU_PC:8000/api` (par exemple `http://10.18.4.40:8000/api`). Vérifie l'IP avec `ip -4 addr`.
- Vrai téléphone connecté en USB : exécute `adb reverse tcp:8000 tcp:8000`, puis utilise `--dart-define=API_BASE_URL=http://127.0.0.1:8000/api`.
- En développement, le HTTP en clair demande `android:usesCleartextTraffic="true"` dans le manifeste. Il est déjà activé dans `android/app/src/main/AndroidManifest.xml`. Jamais en production.

### Appareil lié au compte

La connexion refuse un appareil non lié au compte (`APPAREIL_NON_LIE`). Un nouveau téléphone qui s'inscrit est lié automatiquement. Pour tester le compte de démonstration local sur un autre appareil, impose l'identifiant lié par le seeder :

```bash
flutter run -d android --dart-define=DEVICE_ID=aloha-6cd45ad5fba39763
```

Le pointage, la caméra et la position se testent sur un vrai téléphone.

## 9. Permissions et réglages

Android :

- Permissions : `CAMERA`, `ACCESS_FINE_LOCATION`, `INTERNET`, `USE_BIOMETRIC`.
- `local_auth` exige que `MainActivity` hérite de `FlutterFragmentActivity`.
- `minSdkVersion` : 23 recommandé. À ajuster selon les exigences des paquets.

iOS, si tu le cibles : `NSCameraUsageDescription`, `NSLocationWhenInUseUsageDescription` et `NSFaceIDUsageDescription` dans `Info.plist`.

## 10. Données et vie privée

- Dans le code actuel, le jeton et le vecteur sont stockés avec `shared_preferences` ; ce stockage n'est pas un coffre sécurisé. Remplacer cette implémentation par un stockage chiffré avant tout usage réel.
- Le vecteur actuel est une réduction de l'image, pas une empreinte faciale fiable. L'écran d'enrôlement envoie une photo au backend ; son traitement et sa suppression doivent être vérifiés avant un déploiement.
- Aucun journal de débogage ne contient de position, de vecteur ou de jeton.

## 11. Design

Le design vient de `DESIGN.md`, passé à Google Stitch. Dans le code :

- Les couleurs, rayons et espacements sont centralisés dans `core/theme/tokens.dart`. Aucune valeur de couleur écrite en dur dans un écran.
- Poppins est déclarée dans `pubspec.yaml` (dossier `assets/fonts/`) plutôt que téléchargée à l'exécution : l'app doit s'afficher correctement même avec un réseau faible.
- L'en-tête ondulé se dessine avec un `CustomPainter`. La barre du bas est un `Stack` : une barre noire arrondie et un bouton rond central qui dépasse du haut.
- Icônes : `phosphor_flutter`. Aucun emoji dans l'interface.
- Les exports de Stitch (HTML, images) servent de référence visuelle. Il n'y a pas d'export Flutter direct : les écrans sont reconstruits à la main.

## 12. Tests

- Tests unitaires : transformation des erreurs en `ApiError`, choix du message selon le code, règle d'attente de la précision GPS, normalisation du vecteur.
- Tests de widgets : redirections selon le statut du compte, affichage des états du pointage.
- Tests à la main sur au moins trois téléphones Android, dont un d'entrée de gamme :
  - GPS faible en intérieur
  - forte lumière et faible lumière pour le visage
  - photo d'un visage devant la caméra
  - faux GPS activé
  - réseau coupé pendant le pointage
  - téléphone différent de celui lié au compte

## 13. Limites

- Pas de mode hors ligne.
- La vivacité est mesurée sur le téléphone : un appareil modifié peut mentir. Le serveur compense avec ses autres contrôles.
- Sur un téléphone d'entrée de gamme, le calcul du vecteur peut être lent : mesurer le temps et le rapporter.
- `position.isMocked` n'existe que sur Android.

## 14. Feuille de route de l'app

- [ ] Socle : projet, thème, navigation, client API, stockage sécurisé
- [ ] Inscription, connexion, redirection selon le statut
- [ ] Écran Aujourd'hui et historique
- [ ] Pointage v1 : QR et position, test dans la vraie salle (niveau rendable)
- [ ] Déverrouillage par empreinte, appareil lié
- [ ] Visage : enrôlement, vérification, défi de vivacité
- [ ] Statistiques, profil, finitions du design
- [ ] Tests sur téléphones réels, rapport

## Captures disponibles

Captures réalisées sur le téléphone Android connecté avec un compte et des informations fictifs. Les écrans qui nécessitent une capture caméra réelle ne sont pas montrés.

| Splash | Inscription — matricule | Connexion — matricule |
|---|---|---|
| ![Splash mobile Aloha](../captures/mobile-splash.png) | ![Inscription par matricule](../captures/mobile-register-matricule.png) | ![Connexion par matricule](../captures/mobile-connexion.png) |

| Inscription — nom | Inscription — e-mail | Inscription — mot de passe |
|---|---|---|
| ![Saisie du nom](../captures/mobile-register-nom.png) | ![Saisie de l’adresse e-mail](../captures/mobile-register-email.png) | ![Saisie du mot de passe](../captures/mobile-register-password.png) |

| Connexion — mot de passe | Accueil et statistiques | Détail des cours |
|---|---|---|
| ![Saisie du mot de passe de connexion](../captures/mobile-connexion-password.png) | ![Accueil étudiant](../captures/mobile-accueil.png) | ![Cours et présences d’un jour](../captures/mobile-details-cours.png) |

| Scanner QR — sans lecture de code |
|---|
| ![Écran scanner QR, aucun code détecté](../captures/mobile-scan-qr.png) |
