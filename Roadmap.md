# Plateforme de gestion des présences

Feuille de route du projet Flutter de cours. Belmonde FIODEKANHOUN, ENEAM, décembre 2026.

## 1. Objectif

Permettre aux étudiants de pointer leur présence depuis leur téléphone, avec une heure d'arrivée fiable, sans que l'enseignant ait besoin d'être dans la salle à l'ouverture.

## 2. Décisions de cadrage

- Deux acteurs : l'enseignant (qui joue aussi le rôle d'admin) et l'étudiant.
- Backend Laravel avec le dashboard enseignant (web) dans le même projet. Profil étudiant exclusivement en Flutter.
- Une seule salle, dont la position est enregistrée par l'enseignant. Emploi du temps défini par l'enseignant.
- Les séances suivent les créneaux planifiés : elles s'ouvrent et se ferment toutes seules. L'heure d'arrivée est celle du serveur, jamais celle du téléphone.
- QR code unique et fixe, collé dans la salle (pas d'écrans). Il sert de déclencheur pratique, pas de preuve : une photo peut être partagée.
- Position acceptée si la précision est inférieure à 20 m et si la distance au point de la salle est inférieure au rayon. Zone intermédiaire proposée : précision entre 20 et 50 m, statut à vérifier. Seuils à calibrer dans la vraie salle.
- Visage : on stocke un vecteur, jamais la photo. Contrôle d'unicité côté serveur à l'inscription, validation du compte par l'enseignant.
- Au pointage : vérification faciale fraîche, à usage unique, avec défi de vivacité, après le contrôle de position. La session de déverrouillage de 2 minutes sert seulement à naviguer dans l'app.
- Empreinte digitale : déverrouillage de l'app, et appareil lié au compte.
- Le serveur revérifie tout ce que le téléphone envoie.

## 3. Tâches par étape

### Étape 1 : Mise en place

- Enseignant (dashboard) : crée son compte, enregistre la salle (latitude et longitude copiées depuis Google Maps, plus le rayon), crée le cours, saisit l'emploi du temps, importe la liste des étudiants (matricules, CSV), imprime le QR fixe et le colle dans la salle.
- Étudiant (Flutter) : crée son compte avec son matricule, enrôle son visage, lie son téléphone.

### Étape 2 : Validation

- Enseignant : valide ou refuse les comptes en attente, traite les visages bloqués par le contrôle d'unicité, réinitialise l'appareil d'un étudiant.
- Étudiant : attend la validation, le statut s'affiche à l'ouverture de l'app.

### Étape 3 : Séance (automatique)

- Enseignant : rien à faire, le créneau planifié ouvre et ferme la fenêtre tout seul. Il peut annuler ou modifier un créneau.
- Étudiant : déverrouille l'app (empreinte ou visage, session de 2 min) et voit la séance en cours.

### Étape 4 : Pointage

- Étudiant : scanne le QR de la salle, l'app lit la position (précision, distance, position non simulée), puis vérification faciale fraîche avec défi de vivacité, puis envoi.
- Serveur : horodate avec l'heure serveur, revérifie tout, rend un statut.

### Étape 5 : Suivi

- Enseignant : consulte à tout moment l'heure d'arrivée de chaque étudiant, tranche les cas à vérifier, ajoute un pointage manuel tracé comme tel.
- Étudiant : voit le statut de son pointage et son historique.

### Étape 6 : Analyse

- Enseignant : anomalies (même appareil sur deux comptes, positions identiques, scores faciaux en baisse), taux de présence, export CSV ou PDF.
- Étudiant : voit son taux d'absence.

## 4. Statuts et validations serveur

Statuts d'un pointage : à l'heure, en retard (par rapport à l'heure de début du créneau et à la tolérance), à vérifier, refusé, manuel (saisi par l'enseignant, tracé).

Contrôles faits par Laravel à chaque pointage :

- le créneau est ouvert (heure serveur, fuseau Africa/Porto-Novo) ;
- l'étudiant est inscrit au cours et son compte est validé ;
- l'appareil est celui lié au compte ;
- la distance est recalculée côté serveur (formule de Haversine), précision et rayon respectés ;
- pas de doublon pour le même étudiant sur le même créneau et la même date ;
- score de la vérification faciale suffisant.

## 5. Données principales

- users : rôle, matricule, nom, statut du compte, vecteur facial
- devices : utilisateur, identifiant de l'appareil, statut
- salles : nom, latitude, longitude, rayon
- cours : intitulé, enseignant, salle
- inscriptions : étudiant, cours
- creneaux : cours, jour de la semaine, heure de début, heure de fin, tolérance de retard
- pointages : créneau, date, étudiant, appareil, position, précision, distance, score facial, statut, heure serveur, source (app ou manuel). Contrainte d'unicité sur étudiant, créneau et date.
- anomalies : type, pointage ou étudiant concerné, date

## 6. Stack et paquets

- Laravel : Sanctum pour l'authentification de l'API, Blade pour le dashboard (Livewire si besoin), scheduler pour les tâches planifiées.
- Flutter : dio (API), geolocator (position), local\_auth (empreinte), mobile\_scanner (QR), camera et google\_mlkit\_face\_detection (détection du visage), tflite\_flutter (vecteur facial), flutter\_secure\_storage (token), Riverpod ou Provider (état), phosphor\_flutter (icônes).
- Dashboard : tableaux et formulaires sobres, pas de cards partout.

## 7. Roadmap

### Phase 0 : Cadrage

Dépôts Git (Laravel et Flutter), schéma de base, fuseau Africa/Porto-Novo dans Laravel, collection Postman pour l'API.

### Phase 1 : Laravel et dashboard

Authentification enseignant, CRUD des cours, de la salle et des créneaux, import des étudiants, liste des présences.

Fini quand : tu crées un cours et son emploi du temps depuis le navigateur.

### Phase 2 : API étudiant

Inscription, connexion avec Sanctum, liaison de l'appareil, statut du compte, endpoint de pointage avec toutes les validations serveur.

Fini quand : tu pointes avec Postman et obtiens les bons statuts, y compris les refus.

### Phase 3 : Flutter, socle

Navigation, écrans de connexion et d'inscription, client API, stockage sécurisé du token, écran d'historique. C'est ici que tu apprends vraiment Flutter : pas de visage avant d'avoir fini cette phase.

### Phase 4 : Pointage v1

Scan du QR, lecture de la position (précision, position simulée), envoi, affichage du statut. Test dans la vraie salle avec 3 ou 4 téléphones pour régler les seuils.

Fini quand : un étudiant pointe de bout en bout. C'est le niveau 1, déjà rendable.

### Phase 5 : Empreinte et appareil

Déverrouillage de l'app avec local\_auth, blocage d'un appareil non lié.

### Phase 6 : Visage

Capture et détection, calcul du vecteur, contrôle d'unicité côté serveur, validation par l'enseignant, vérification fraîche au pointage avec défi de vivacité, session de 2 minutes pour la navigation.

### Phase 7 : Analyse

Anomalies, taux de présence, export CSV ou PDF.

### Phase 8 : Tests et rapport

Scénarios d'attaque documentés et section sur les limites assumées.

### Ligne de coupe

Si le temps manque, on sacrifie de la phase 6 vers la phase 7, jamais avant la phase 4.

## 8. Scénarios de test

- Photo du QR envoyée à un ami : que se passe-t-il s'il est hors de la zone ?
- Position simulée (application de fausse position) : détectée et signalée ?
- Deux comptes pour un même visage : bloqué à l'inscription ?
- Téléphone prêté pendant la session de 2 minutes : la vérification fraîche au pointage l'arrête-t-elle ?
- Photo du visage devant la caméra : le défi de vivacité la refuse-t-il ?
- GPS faible en intérieur : l'étudiant présent finit-il en à vérifier et non en refusé ?
- Pointage hors fenêtre horaire : refusé par le serveur.

## 9. Limites assumées (à écrire dans le rapport)

- Le QR fixe n'est pas une preuve de présence : toute la preuve repose sur la position, le visage et l'appareil lié.
- Le GPS en intérieur ne distingue pas deux salles voisines : il prouve la proximité du bâtiment, pas la présence dans la salle.
- La vérification faciale est locale : elle peut être contournée sur un appareil modifié. Le serveur compense avec ses propres contrôles.
- Les vecteurs faciaux sont stockés côté serveur pour le contrôle d'unicité : ce sont des données sensibles, à protéger et à justifier.
- Un seuil d'unicité trop strict peut bloquer de vrais jumeaux ou sosies : validation manuelle par l'enseignant.

## 10. Questions ouvertes

- Date de rendu : à renseigner pour caler les phases.
- Exigences exactes du prof : nombre d'écrans minimum, éléments obligatoires du rapport.
