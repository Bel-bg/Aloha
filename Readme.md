# Plateforme de gestion des présences

Projet de cours Flutter, ENEAM. Les étudiants pointent leur présence depuis leur téléphone, avec une heure d'arrivée fiable, sans que l'enseignant ait besoin d'être dans la salle à l'ouverture.

- **Étudiant** : application mobile Flutter (exclusivement).
- **Enseignant** : dashboard web, dans le même projet Laravel que l'API. L'enseignant joue aussi le rôle d'admin.

> **État réel du dépôt — 24 décembre 2026.** Les fonctionnalités décrites ci-dessous mélangent le MVP présent dans le code et les objectifs de la feuille de route. Le backend Laravel contient l'API Sanctum et le dashboard enseignant. L'app mobile comprend l'inscription/connexion, l'accueil, l'historique/statistiques et le scan QR avec position GPS. En revanche, le « vecteur visage » mobile actuel est une image 16 × 16 en niveaux de gris, pas un modèle de reconnaissance faciale ; aucun défi de vivacité n'est exécuté (l'app envoie `vivacite_ok: true`). Le jeton et le vecteur sont stockés avec `shared_preferences`, pas dans un stockage sécurisé. Ces contrôles ne constituent donc pas une authentification biométrique de production. Les fonctions avancées ci-dessous restent à développer ou à renforcer.

## Fonctionnalités

### Enseignant (dashboard Laravel)

- Enregistre la salle (latitude, longitude, rayon) et imprime le QR fixe à coller dans la salle.
- Crée les cours, saisit l'emploi du temps (créneaux), importe la liste des étudiants (CSV de matricules).
- Valide ou refuse les comptes en attente, réinitialise l'appareil d'un étudiant.
- Consulte l'heure d'arrivée de chaque étudiant, même après la séance.
- Tranche les pointages à vérifier, ajoute un pointage manuel (tracé comme tel).
- Consulte les anomalies et les taux de présence, exporte en CSV ou PDF.

### Étudiant (app Flutter)

- Crée son compte avec son matricule, enrôle son visage, lie son téléphone.
- Déverrouille l'app (empreinte ou visage, session de 2 minutes).
- Voit les cours du jour et pointe sa présence.
- Consulte son historique et son taux d'absence.

## Fonctionnement du pointage

Les séances suivent les créneaux planifiés : elles s'ouvrent et se ferment toutes seules. L'heure d'arrivée est celle du serveur, jamais celle du téléphone.

1. L'étudiant scanne le QR fixe de la salle.
2. L'app lit la position : précision inférieure à 20 m, distance au point de la salle inférieure au rayon, position non simulée.
3. Vérification faciale fraîche, à usage unique, avec défi de vivacité.
4. Envoi au serveur : QR, position, appareil, score facial.
5. Laravel revérifie tout et attribue un statut : à l'heure, en retard, à vérifier, refusé (ou manuel si saisi par l'enseignant).

Contrôles côté serveur à chaque pointage : créneau ouvert, étudiant inscrit et compte validé, appareil lié au compte, distance recalculée (Haversine), pas de doublon (étudiant, créneau, date), score facial suffisant.

Les seuils (20 m, rayon, zone à vérifier entre 20 et 50 m) sont à calibrer dans la vraie salle avec plusieurs téléphones.

## Architecture

```
Flutter (étudiant)  --HTTPS / JSON-->  Laravel (API + dashboard enseignant)  -->  Base de données
```

### Données principales

- `users` : rôle, matricule, nom, statut du compte, vecteur facial
- `devices` : utilisateur, identifiant de l'appareil, statut
- `salles` : nom, latitude, longitude, rayon
- `cours` : intitulé, enseignant, salle
- `inscriptions` : étudiant, cours
- `creneaux` : cours, jour, heure de début, heure de fin, tolérance de retard
- `pointages` : créneau, date, étudiant, appareil, position, précision, distance, score facial, statut, heure serveur, source (app ou manuel), unicité sur (étudiant, créneau, date)
- `anomalies` : type, pointage ou étudiant concerné, date

## Sécurité et limites assumées

- Le QR fixe n'est pas une preuve de présence : une photo peut être partagée. Il sert de déclencheur. La preuve repose sur la position, le visage et l'appareil lié.
- Le GPS en intérieur ne distingue pas deux salles voisines : il prouve la proximité du bâtiment, pas la présence dans la salle.
- La vérification faciale est locale et peut être contournée sur un appareil modifié. Le serveur compense avec ses propres contrôles.
- On conserve un vecteur facial, pas la photo. Le selfie d'enrôlement n'est gardé que le temps de la validation par l'enseignant, puis supprimé. Les vecteurs sont conservés côté serveur pour le contrôle d'unicité : données sensibles, à protéger.
- Un seuil d'unicité trop strict peut bloquer de vrais jumeaux ou sosies : validation manuelle par l'enseignant.

## Design

### Référence

L'interface de l'app étudiant reprend la direction visuelle de la maquette « Loop » (application de suivi d'habitudes) : fond crème, en-tête ondulé, bleus doux, barre d'actions noire avec bouton flottant central, personnage rond en illustration.

La maquette traite des habitudes, pas des présences : on reprend le langage visuel et les composants, pas les écrans tels quels. Le nom, le logo et la mascotte de la maquette appartiennent à son auteur et ne sont pas réutilisés : l'app a son propre nom, son propre logo et sa propre illustration.

### Palette

Valeurs approximatives relevées sur la capture, à affiner à la pipette sur le fichier source.

| Rôle | Valeur approx. |
|---|---|
| Fond des écrans | `#FFFAE3` (crème) |
| Bleu principal (bouton, badge, splash) | `#4F7496` |
| Bleu clair (cartes de tâches, panneau, minuteur, écran du nom) | `#A0C8EC` |
| Beige (partie basse du splash) | `#E6E3D8` |
| Barre d'actions | `#111111` |
| Jour sélectionné | fond jaune pâle, fine bordure |

### Typographie

- Titres et textes d'interface : sans-serif géométrique arrondie, proche de Poppins (à confirmer).
- Logo : lettrage script manuscrit, à dessiner ou remplacer par le logo du projet.
- Texte des tâches : trait fin, aspect manuscrit (police à identifier).

### Composants à reproduire

- **En-tête ondulé** : ligne ondulée sous le logo (`CustomPainter` ou `ClipPath`).
- **Salutation** : petite ligne d'accroche, prénom en gras dessous.
- **Badge de progression circulaire** en haut à droite, avec un pourcentage.
- **Bande des jours** : une semaine, jour sélectionné dans une pastille arrondie.
- **Lignes de tâches** : fond bleu clair translucide, coins arrondis, case ronde à gauche. Version terminée : coche et texte barré.
- **Panneau inférieur** avec poignée (feuille modale) pour la liste des éléments terminés.
- **Barre d'actions** : bande noire arrondie avec quatre icônes et un bouton rond bleu flottant au centre, qui déborde au-dessus de la barre.
- **Contrôle segmenté** (deux options) et grand affichage numérique dans une carte bleu clair.
- **États vides** : phrase d'accroche centrée, lien souligné, mascotte.
- **Splash** : haut bleu, vague, bas beige, bouton pleine largeur arrondi.

Icônes : `phosphor_flutter`. Pas d'emojis dans l'interface.

### Correspondance avec les écrans de l'app

| Écran de la maquette | Écran de l'app |
|---|---|
| Splash « Let's Get Started » | Splash avec bouton Commencer |
| Saisie du nom | Inscription (matricule, nom, mot de passe) |
| Accueil vide | Aujourd'hui, sans cours |
| Liste des tâches | Cours du jour, avec état du pointage |
| Panneau des tâches terminées | Historique des présences |
| Bouton « + » flottant | Pointer (ouvre le scan du QR) |
| Minuteur | Compte à rebours de la fenêtre de pointage |
| Écran de notes | Non retenu, ou justificatif d'absence plus tard |

## Stack

- **Backend actuel** : PHP 8.5+, Laravel 13, Sanctum, Blade, Vite. SQLite est configuré par défaut pour le développement local ; MySQL reste une option à configurer. Fuseau `Africa/Porto-Novo`.
- **Mobile actuel** : Flutter/Dart, `material_ui`, `http`, `image`, `shared_preferences`, `camera`, `mobile_scanner`, `geolocator`. Les paquets prévus mais absents de `Mobile/pubspec.yaml` comprennent notamment `local_auth`, `flutter_secure_storage`, ML Kit, TFLite, Riverpod/Provider et Phosphor.

## Structure du dépôt

```
presences/
  backend/     Laravel (API + dashboard enseignant)
  Mobile/      Flutter (app étudiant)
  docs/        Feuille de route, rapport
```

## Installation

### Backend

```bash
cd backend
composer install
cp .env.example .env
php artisan key:generate
php artisan migrate --seed
npm install
npm run build
php artisan serve --host=0.0.0.0 --port=8000
```

La configuration fournie utilise SQLite en local. Pour connecter un téléphone au PC via ADB, exécuter `adb reverse tcp:8000 tcp:8000`, puis compiler l'app avec `--dart-define=API_BASE_URL=http://127.0.0.1:8000/api`.

### Mobile

```bash
cd Mobile
flutter pub get
flutter run
```

Renseigner l'URL de l'API dans la configuration de l'app. Les tests de position et de caméra se font sur un vrai téléphone, pas sur l'émulateur.

## API mobile présente dans le code

| Méthode | Route | Rôle |
|---|---|---|
| POST | `/api/register` | Inscription étudiant (matricule, visage, appareil) |
| POST | `/api/login` | Connexion, jeton Sanctum |
| POST | `/api/me/visage` | Envoi du vecteur et de la photo d'enrôlement |
| GET | `/api/me` | Profil et statut du compte |
| GET | `/api/seances/aujourdhui` | Créneaux du jour |
| POST | `/api/pointages` | Pointage (QR, position, score facial) |
| GET | `/api/me/historique` | Historique et taux d'absence |
| GET | `/api/me/statistiques` | Statistiques de présence |

## Captures d'écran

Captures des interfaces exécutées avec les données locales de démonstration. Les écrans prévus mais non encore implémentés ne sont pas représentés.

### Application mobile

| Splash | Inscription — matricule | Connexion — matricule |
|---|---|---|
| <img src="captures/mobile-splash.png" alt="Splash mobile Aloha" width="220"> | <img src="captures/mobile-register-matricule.png" alt="Inscription par matricule" width="220"> | <img src="captures/mobile-connexion.png" alt="Connexion par matricule" width="220"> |

| Inscription — nom | Inscription — e-mail | Inscription — mot de passe |
|---|---|---|
| <img src="captures/mobile-register-nom.png" alt="Saisie du nom" width="220"> | <img src="captures/mobile-register-email.png" alt="Saisie de l’adresse e-mail" width="220"> | <img src="captures/mobile-register-password.png" alt="Saisie du mot de passe" width="220"> |

| Connexion — mot de passe | Accueil et statistiques | Détail des cours |
|---|---|---|
| <img src="captures/mobile-connexion-password.png" alt="Saisie du mot de passe de connexion" width="220"> | <img src="captures/mobile-accueil.png" alt="Accueil étudiant" width="220"> | <img src="captures/mobile-details-cours.png" alt="Cours et présences d’un jour" width="220"> |

| Scanner QR — sans lecture de code |
|---|
| <img src="captures/mobile-scan-qr.png" alt="Écran scanner QR, aucun code détecté" width="220"> |

Les informations visibles sont fictives. Aucun pointage réel n’a été effectué ; l’enrôlement facial et la validation du compte ne sont pas capturés.

### Dashboard enseignant

| Tableau de bord | Comptes | Étudiants |
|---|---|---|
| <img src="captures/web-dashboard.png" alt="Tableau de bord" width="300"> | <img src="captures/web-comptes.png" alt="Comptes à valider" width="300"> | <img src="captures/web-etudiants.png" alt="Gestion des étudiants" width="300"> |

| Cours | Salle et QR | Emploi du temps |
|---|---|---|
| <img src="captures/web-cours.png" alt="Gestion des cours" width="300"> | <img src="captures/web-salle.png" alt="Configuration de la salle" width="300"> | <img src="captures/web-emploi-du-temps.png" alt="Emploi du temps" width="300"> |

| Présences | À vérifier | Pointage manuel |
|---|---|---|
| <img src="captures/web-presences.png" alt="Suivi des présences" width="300"> | <img src="captures/web-a-verifier.png" alt="Pointages à vérifier" width="300"> | <img src="captures/web-pointage-manuel.png" alt="Pointage manuel" width="300"> |

| Anomalies | Exports | Profil enseignant |
|---|---|---|
| <img src="captures/web-anomalies.png" alt="Anomalies" width="300"> | <img src="captures/web-exports.png" alt="Exports" width="300"> | <img src="captures/web-profile.png" alt="Profil" width="300"> |

## Roadmap

- [ ] Phase 0 : dépôts Git, schéma de base, fuseau horaire, collection Postman
- [ ] Phase 1 : Laravel et dashboard (cours, salle, créneaux, import des étudiants)
- [ ] Phase 2 : API étudiant et validations serveur
- [ ] Phase 3 : Flutter, socle (navigation, connexion, client API, historique)
- [ ] Phase 4 : pointage v1 (QR + position), test dans la vraie salle. Niveau rendable.
- [ ] Phase 5 : empreinte et appareil lié
- [ ] Phase 6 : visage (enrôlement, unicité, vérification avec vivacité)
- [ ] Phase 7 : anomalies, taux de présence, export
- [ ] Phase 8 : tests et rapport

Ligne de coupe : si le temps manque, on sacrifie de la phase 6 vers la phase 7, jamais avant la phase 4.

## Scénarios de test

- Photo du QR envoyée à un ami hors de la zone
- Position simulée par une application de fausse position
- Deux comptes pour un même visage
- Téléphone prêté pendant la session de 2 minutes
- Photo d'un visage devant la caméra
- GPS faible en intérieur : l'étudiant présent doit finir en « à vérifier », pas en « refusé »
- Pointage hors de la fenêtre horaire

## Crédits

Design de référence : « Loop », application de suivi d'habitudes (auteur à renseigner). Les illustrations et le logo de la maquette ne sont pas repris.

Auteur : Belmonde FIODEKANHOUN, ENEAM, Université d'Abomey-Calavi.
