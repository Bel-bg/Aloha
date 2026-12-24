# Backend : API REST et dashboard enseignant

Projet Laravel unique qui sert deux clients : l'application mobile Flutter des étudiants (API REST) et le dashboard web de l'enseignant, qui joue aussi le rôle d'admin.

> **État et sécurité.** Le backend et son dashboard/API sont présents dans le dépôt, mais les sections de conception ci-dessous décrivent aussi des objectifs : leur présence dans ce document ne garantit pas qu'ils sont tous implémentés. Le vecteur mobile actuel est une image 16 × 16 en niveaux de gris, pas une empreinte issue d'un modèle facial ; le client transmet `vivacite_ok: true` sans défi réel. Le jeton et le vecteur restent dans `shared_preferences` sur le téléphone. Ces contrôles biométriques ne constituent pas un niveau de sécurité prêt pour la production ; consulter aussi le README racine pour l'état réel du MVP.

## 1. Rôle du backend

- Authentifier les étudiants (mobile) et l'enseignant (web).
- Gérer les comptes : import des étudiants, inscription, validation, appareil lié.
- Recevoir les pointages et les valider côté serveur. Le téléphone n'est jamais cru sur parole.
- Fournir à l'enseignant les heures d'arrivée, les statuts, les anomalies et les exports.

Le serveur horodate tout. Aucune heure envoyée par le téléphone n'est utilisée.

## 2. Stack

| Élément | Choix |
|---|---|
| Langage et framework actuels | PHP 8.5, Laravel 13 |
| Base de données | SQLite par défaut en local (`.env.example`), MySQL configurable |
| Authentification web | Laravel Breeze, stack Blade (sessions) |
| Authentification mobile | Laravel Sanctum, jetons personnels |
| Dashboard | Blade, Tailwind CSS, Alpine (fournis par Breeze), Vite |
| Icônes | Phosphor (`@phosphor-icons/web`) |
| QR de la salle | `simplesoftwareio/simple-qrcode` |
| Fuseau horaire | `Africa/Porto-Novo` |

Le projet utilise déjà Breeze, Sanctum, Blade et Vite ; ne recrée pas un nouveau projet Laravel dans ce dossier.

## 3. Deux entrées, deux authentifications

| | Dashboard enseignant | API étudiant |
|---|---|---|
| Fichier de routes | `routes/web.php` | `routes/api.php` |
| Authentification | Breeze, session et cookie | Sanctum, jeton Bearer |
| Identifiant de connexion | email et mot de passe | matricule et mot de passe |
| Rôle exigé | `enseignant` | `etudiant` |
| Réponses | pages Blade | JSON |

Point important : la stack « API » de Breeze est conçue pour un frontend séparé qui utilise des cookies (une SPA). Elle ne convient pas à une app mobile. On utilise donc Breeze en Blade pour le web, et pour le mobile on écrit nous-mêmes un `AuthController` qui émet des jetons Sanctum, en gardant l'organisation de Breeze (Form Requests, contrôleurs fins).

Les deux mondes ne se mélangent pas : un étudiant ne peut pas ouvrir le dashboard, l'enseignant n'a pas de jeton d'API.

## 4. Installation locale du dépôt existant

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

La configuration fournie utilise SQLite et le fuseau `Africa/Porto-Novo`. Pour le développement du frontend avec rechargement à chaud, lance `npm run dev` dans un second terminal.

### Ajustements de Breeze

- Supprimer l'inscription web (routes et vue `register`) : l'enseignant est créé par le seeder, personne ne s'inscrit sur le web.
- Garder la connexion, la déconnexion et la page de profil (changement de mot de passe). Laisser la réinitialisation par mail désactivée tant que le mail n'est pas configuré.
- Dans la connexion web, refuser tout utilisateur dont le rôle n'est pas `enseignant`.
- Retirer le style par défaut de Breeze (voir la section 11) : chercher `indigo-`, `gray-` et `rounded-md` dans les vues.

### Seeder

Le `DatabaseSeeder` crée l'enseignant (valeurs lues depuis le `.env`) et la salle unique. Il appelle aussi `EtudiantDemoSeeder`, qui crée un jeu de démonstration local : étudiant actif, appareil lié, cinq cours, emploi du temps et historiques de pointage. Ces identifiants sont réservés au développement ; ne pas les réutiliser en production. Ce seeder peut être relancé seul : `php artisan db:seed --class=EtudiantDemoSeeder`.

## 5. Comptes, rôles et statuts

Colonnes ajoutées à `users` : `matricule`, `role`, `statut`, `visage_vecteur`, `visage_enrole_le`, `photo_enrolement`. L'`email` et le `password` deviennent nullables.

Rôles : `enseignant`, `etudiant`.

Statuts d'un compte étudiant :

| Statut | Signification |
|---|---|
| `importe` | Créé par l'import CSV, mot de passe vide, personne ne s'est encore inscrit |
| `visage_requis` | L'étudiant a créé son mot de passe, le visage n'est pas encore enrôlé |
| `en_attente` | Visage enrôlé, l'enseignant doit valider |
| `actif` | Peut pointer |
| `refuse` | Refusé par l'enseignant |
| `suspendu` | Bloqué, par exemple après une anomalie grave |

Middlewares : `role:etudiant` ou `role:enseignant`, `statut:actif` (exige le statut `actif`).

## 6. Création du compte étudiant

L'étudiant ne crée pas son compte de zéro : il **active** un compte que l'enseignant a importé.

### Étape 1 : import par l'enseignant

L'enseignant dépose un CSV (`matricule`, `nom`) dans le dashboard. Pour chaque ligne, Laravel crée un utilisateur `etudiant` au statut `importe`, sans mot de passe, et l'inscrit au cours choisi. Les doublons de matricule sont signalés, pas écrasés.

### Étape 2 : inscription depuis l'app

`POST /api/register` avec : `matricule`, `nom`, `password`, `password_confirmation`, `device_id`, `device_name`.

Règles :

- Le matricule doit exister avec le statut `importe`.
- Le nom doit correspondre à celui importé, comparé sans accents, sans casse, sans espaces en trop.
- Mot de passe : 8 caractères minimum, confirmé.
- Si le matricule est inconnu ou le nom ne correspond pas, la réponse est la même dans les deux cas : un message générique, pour ne pas révéler quels matricules existent.
- Limite de débit : 6 requêtes par minute.

En cas de succès : le mot de passe est enregistré (haché), l'appareil est lié au compte, le statut passe à `visage_requis`, un jeton Sanctum est émis.

### Étape 3 : enrôlement du visage

`POST /api/me/visage` (multipart) avec : `vecteur` (la liste de nombres calculée par l'app), `photo` (un selfie).

- Le serveur compare le vecteur à celui de tous les autres comptes (similarité cosinus). S'il est trop proche de l'un d'eux, le compte passe quand même en `en_attente` mais il est **signalé** à l'enseignant avec le nom de l'étudiant concerné. Rien n'est bloqué automatiquement : deux vrais jumeaux existent.
- Le statut passe à `en_attente`.
- La photo est stockée sur un disque privé. Elle sert uniquement à la validation et est **supprimée dès la décision** de l'enseignant. On conserve le vecteur, jamais la photo.

### Étape 4 : validation par l'enseignant

Dans le dashboard, la page « Comptes » liste les comptes `en_attente` avec la photo, le nom, le matricule et les alertes de doublon de visage. Trois actions :

- **Valider** : statut `actif`, photo supprimée.
- **Refuser** : statut `refuse`, photo supprimée, jetons révoqués.
- **Réinitialiser** : retour à `importe`, mot de passe vidé, appareils supprimés, jetons révoqués, vecteur effacé. À utiliser quand quelqu'un a usurpé un matricule.

Limite à connaître : le matricule et le nom ne sont pas des secrets. Un étudiant malveillant peut s'inscrire avec le matricule d'un autre avant lui. C'est la validation du visage par l'enseignant qui l'arrête, d'où l'importance de comparer la photo à une source fiable.

### Étape 5 : connexion

`POST /api/login` avec : `matricule`, `password`, `device_id`, `device_name`.

- Un compte `visage_requis`, `en_attente` ou `actif` reçoit un jeton, pour que l'app affiche l'état du compte. Seul `actif` peut pointer.
- L'`device_id` doit être celui lié au compte, sinon 403 `APPAREIL_NON_LIE`.
- Un jeton par appareil : les anciens sont révoqués à la connexion.

```php
$token = $user->createToken($request->device_id)->plainTextToken;
```

## 7. Le pointage

`POST /api/pointages`. Le téléphone envoie ce qu'il mesure, le serveur décide.

```json
{
  "salle_qr": "chaîne lue dans le QR de la salle",
  "latitude": 6.3703,
  "longitude": 2.3912,
  "precision_m": 14.5,
  "position_simulee": false,
  "vecteur_visage": [0.012, -0.087, 0.143],
  "vivacite_ok": true,
  "device_id": "a1b2c3d4"
}
```

### Ordre des vérifications

Du moins cher au plus cher, on s'arrête à la première qui échoue :

1. Compte `actif`.
2. Appareil lié au compte.
3. QR valide et correspondant à la salle.
4. Un créneau est ouvert pour un cours de l'étudiant (jour de la semaine et heure du serveur, entre l'ouverture avant le début et la fin).
5. Pas de doublon pour (étudiant, créneau, date).
6. Position non simulée.
7. Précision et distance : précision inférieure ou égale à 20 m et distance inférieure ou égale au rayon. Entre 20 et 50 m de précision, le pointage est accepté mais marqué `a_verifier`.
8. Visage : similarité cosinus entre `vecteur_visage` et le vecteur enrôlé, **calculée par le serveur**. Score limite : `a_verifier`. Score insuffisant : refus.
9. Vivacité : déclarée par l'app, non vérifiable côté serveur. Limite assumée.

La distance est recalculée côté serveur (Haversine) :

```php
public function distanceMetres(float $lat1, float $lng1, float $lat2, float $lng2): float
{
    $r = 6371000;
    $dLat = deg2rad($lat2 - $lat1);
    $dLng = deg2rad($lng2 - $lng1);
    $a = sin($dLat / 2) ** 2
       + cos(deg2rad($lat1)) * cos(deg2rad($lat2)) * sin($dLng / 2) ** 2;

    return 2 * $r * asin(sqrt($a));
}
```

### Statut attribué

- `a_l_heure` : heure du serveur inférieure ou égale au début du créneau plus la tolérance de retard.
- `en_retard` : après la tolérance, avant la fin.
- `a_verifier` : précision ou score limites. L'enseignant tranche.
- `refuse` : posé par l'enseignant sur un pointage `a_verifier`.
- La source est `app` ou `manuel` (pointage saisi par l'enseignant, tracé).

### Tentatives

Chaque tentative, réussie ou non, est enregistrée dans `pointage_tentatives`. La table `pointages` ne garde que le résultat retenu, avec une contrainte d'unicité sur (étudiant, créneau, date). Un étudiant refusé pour un GPS faible peut donc réessayer. Les anomalies se calculent à partir des tentatives.

### Réponses

Pointage retenu : `201`.

```json
{
  "data": {
    "id": 412,
    "statut": "a_l_heure",
    "heure_arrivee": "2026-12-15T08:07:12+01:00",
    "creneau": { "id": 7, "cours": "Flutter", "debut": "08:00", "fin": "10:00" },
    "controles": { "position": "ok", "visage": "ok", "appareil": "ok" }
  }
}
```

Pointage refusé : `422`, avec un code lisible par la machine.

```json
{
  "message": "Vous êtes trop loin de la salle.",
  "code": "HORS_ZONE",
  "details": { "distance_m": 142, "rayon_m": 40 }
}
```

## 8. Format des réponses de l'API

Conventions :

- L'app envoie toujours `Accept: application/json` et `Authorization: Bearer <jeton>`.
- Succès : le contenu est dans `data`. Les listes paginées ajoutent `links` et `meta` (format natif des API Resources de Laravel).
- Erreur de validation : `422` au format Laravel, `{ "message": "...", "errors": { "champ": ["..."] } }`.
- Erreur métier : `{ "message": "...", "code": "CODE", "details": { } }`.
- Dates en ISO 8601 avec le décalage `+01:00`. Les heures de créneaux en `HH:MM`.
- Les réponses sont fabriquées par des API Resources, jamais en renvoyant les modèles bruts. Le vecteur facial et le mot de passe ne sortent jamais.

Codes HTTP utilisés : `200`, `201`, `401` (jeton absent ou invalide), `403` (compte ou appareil non autorisé), `404`, `409` (doublon), `422` (validation ou refus métier), `429` (trop de requêtes).

Codes métier :

| Code | HTTP | Sens |
|---|---|---|
| `IDENTIFIANTS_INVALIDES` | 422 | Matricule, nom ou mot de passe incorrect |
| `COMPTE_NON_ACTIF` | 403 | Compte pas encore validé, refusé ou suspendu |
| `APPAREIL_NON_LIE` | 403 | Appareil différent de celui lié au compte |
| `QR_INVALIDE` | 422 | QR inconnu ou d'une autre salle |
| `AUCUN_CRENEAU_OUVERT` | 422 | Pas de cours ouvert maintenant |
| `DEJA_POINTE` | 409 | Pointage déjà enregistré pour ce créneau |
| `POSITION_SIMULEE` | 422 | Fausse position détectée |
| `PRECISION_INSUFFISANTE` | 422 | Précision GPS au-delà de la limite |
| `HORS_ZONE` | 422 | Trop loin de la salle |
| `VISAGE_NON_RECONNU` | 422 | Score facial insuffisant |
| `VIVACITE_ECHOUEE` | 422 | Défi de vivacité raté |

## 9. Endpoints de l'API

Toutes les routes sauf `register` et `login` exigent un jeton.

| Méthode | Route | Accès | Rôle |
|---|---|---|---|
| POST | `/api/register` | public, limité | Activer son compte importé |
| POST | `/api/login` | public, limité | Connexion, émission du jeton |
| POST | `/api/logout` | jeton | Révoque le jeton courant |
| GET | `/api/me` | jeton | Profil, statut du compte |
| POST | `/api/me/visage` | jeton, statut `visage_requis` | Enrôlement du visage |
| GET | `/api/seances/aujourdhui` | statut `actif` | Créneaux du jour et état du pointage |
| POST | `/api/pointages` | statut `actif`, limité | Pointer |
| GET | `/api/me/historique` | statut `actif` | Historique paginé |
| GET | `/api/me/statistiques` | statut `actif` | Taux de présence et d'absence |

```php
Route::post('/register', [AuthController::class, 'register'])->middleware('throttle:6,1');
Route::post('/login', [AuthController::class, 'login'])->middleware('throttle:6,1');

Route::middleware(['auth:sanctum', 'role:etudiant'])->group(function () {
    Route::post('/logout', [AuthController::class, 'logout']);
    Route::get('/me', [MeController::class, 'show']);
    Route::post('/me/visage', [VisageController::class, 'store']);

    Route::middleware('statut:actif')->group(function () {
        Route::get('/seances/aujourdhui', [SeanceController::class, 'aujourdhui']);
        Route::post('/pointages', [PointageController::class, 'store'])->middleware('throttle:10,1');
        Route::get('/me/historique', [HistoriqueController::class, 'index']);
        Route::get('/me/statistiques', [HistoriqueController::class, 'statistiques']);
    });
});
```

Exemple, `GET /api/seances/aujourdhui` :

```json
{
  "data": [
    {
      "creneau_id": 7,
      "cours": "Flutter",
      "debut": "08:00",
      "fin": "10:00",
      "salle": "Salle A",
      "pointage": { "statut": "a_l_heure", "heure_arrivee": "2026-12-15T08:07:12+01:00" }
    }
  ]
}
```

`pointage` vaut `null` tant que l'étudiant n'a pas pointé.

## 10. Dashboard enseignant

Routes web protégées par `auth` et `role:enseignant`.

| Page | Contenu |
|---|---|
| Tableau de bord | Pointages du jour, comptes en attente, pointages à vérifier |
| Comptes | Validation, refus, réinitialisation, alertes de doublon de visage |
| Étudiants | Import CSV, liste, état de chaque compte |
| Cours | Création, inscription des étudiants |
| Salle | Latitude, longitude, rayon, QR à imprimer et régénérer |
| Emploi du temps | Créneaux hebdomadaires de chaque cours |
| Présences | Par créneau et par date : heure d'arrivée de chaque étudiant, statut |
| À vérifier | Pointages à trancher, avec position et score |
| Pointage manuel | Saisie de secours, tracée comme `manuel` |
| Anomalies | Liste à traiter |
| Exports | CSV et PDF |

Pour enregistrer la salle, le plus simple : clic droit sur le point voulu dans Google Maps, copier les coordonnées, les coller dans le formulaire. Les valeurs sont plus fiables qu'une mesure GPS prise en intérieur.

Le QR est fixe : il encode un jeton de la salle. Il ne prouve pas la présence (une photo se partage), il sert à identifier la salle.

Aucune séance n'est générée à l'avance. Les créneaux sont hebdomadaires, et un pointage se rattache à (créneau, date).

## 11. Données

| Table | Colonnes principales |
|---|---|
| `users` | matricule (unique, nullable), nom, email (unique, nullable), password (nullable), role, statut, visage_vecteur (json), visage_enrole_le, photo_enrolement |
| `devices` | user_id, device_id (unique), nom, lie_le, actif |
| `salles` | nom, latitude, longitude, rayon_m, qr_token (unique) |
| `cours` | intitule, enseignant_id, salle_id |
| `inscriptions` | cours_id, user_id (unique ensemble) |
| `creneaux` | cours_id, jour_semaine (1 à 7), debut, fin, tolerance_retard_min, actif |
| `pointages` | creneau_id, date, user_id, device_id, latitude, longitude, precision_m, distance_m, score_visage, statut, source, saisi_par, heure_arrivee. Unique (user_id, creneau_id, date) |
| `pointage_tentatives` | user_id, creneau_id, device_id, latitude, longitude, precision_m, resultat, created_at |
| `anomalies` | type, user_id, pointage_id, detail (json), created_at, traitee_le |

Types d'anomalies : `TENTATIVE_APPAREIL_DEJA_LIE`, `POSITIONS_IDENTIQUES`, `SCORE_VISAGE_EN_BAISSE`, `TENTATIVES_REPETEES`, `POSITION_SIMULEE`.

Le scheduler lance chaque nuit une commande de détection des anomalies, et supprime toute photo d'enrôlement restée plus de 7 jours sans décision.

## 12. Configuration

Seuils regroupés dans `config/presence.php`, alimentés par le `.env`. Les valeurs sont des points de départ à calibrer dans la vraie salle.

```
APP_TIMEZONE=Africa/Porto-Novo
APP_LOCALE=fr

PRESENCE_PRECISION_MAX_M=20
PRESENCE_PRECISION_LIMITE_M=50
PRESENCE_OUVERTURE_AVANT_MIN=15
PRESENCE_SEUIL_VISAGE=0.60
PRESENCE_SEUIL_VISAGE_LIMITE=0.50
PRESENCE_SEUIL_UNICITE=0.80
```

## 13. Sécurité

- Mots de passe hachés (bcrypt, par défaut de Laravel). Jetons Sanctum stockés hachés, révocables.
- Limite de débit sur l'inscription, la connexion et le pointage.
- HTTPS obligatoire en production.
- Photos d'enrôlement sur un disque privé, servies uniquement par une route authentifiée de l'enseignant, supprimées à la décision.
- Les vecteurs faciaux sont des données sensibles : jamais dans les logs, jamais dans les réponses de l'API.
- Toute vérification est refaite côté serveur. Un téléphone modifié peut mentir sur le score de vivacité : c'est une limite assumée, compensée par les autres contrôles.

## 14. Règles de style du dashboard

Cette section s'applique à toute vue Blade. Elle reprend le langage visuel de l'app mobile (maquette de référence) pour que les deux interfaces forment un seul produit.

### Intention

Un design maximaliste : dense, coloré, avec une typographie forte et des aplats de couleur qui structurent la page. Maximaliste ne veut pas dire décoratif : chaque élément porte une information ou organise la page.

### Palette

Valeurs approximatives relevées sur la maquette, à affiner à la pipette sur le fichier source.

```css
:root {
  --creme: #FFFAE3;        /* fond des pages */
  --bleu-acier: #4F7496;   /* bandeaux, boutons, colonne de navigation */
  --bleu-clair: #A0C8EC;   /* panneaux, lignes de tableau, minuteur */
  --bleu-teinte: #D9E8F6;  /* bleu clair éclairci, alternance des lignes */
  --beige: #E6E3D8;        /* fonds secondaires */
  --jaune-pale: #F7EFC0;   /* sélection, élément actif */
  --encre: #111111;        /* texte, barre d'actions, bordures */
}
```

Aucune autre couleur. Pas de rouge ni de vert : les statuts se distinguent dans la palette.

| Statut | Rendu |
|---|---|
| à l'heure | fond bleu acier, texte crème |
| en retard | fond jaune pâle, texte encre |
| à vérifier | fond bleu clair, bordure encre |
| refusé | fond encre, texte crème |

Une couleur ne porte jamais seule l'information : chaque pastille de statut porte aussi son libellé.

### Typographie

- Interface : Poppins (400, 500, 600, 700), avec repli sans-serif.
- Logo : le lettrage du projet, en image ou SVG. Jamais en texte stylisé improvisé.
- Échelle : 12, 14, 16, 20, 28, 40, 72 px. Les grands chiffres (totaux, pourcentages) en 72 px semi-gras.
- Titres de page en 40 px, crème sur bandeau bleu acier.

### Formes et bordures

- Trois rayons seulement : 0 (tableaux), 16 px (panneaux), 999 px (boutons, pastilles, badges).
- Bordure : aucune, ou 1,5 px pleine en `--encre`. Jamais de dégradé, de pointillé, de double trait, de lueur ni de bordure colorée par-dessus un fond coloré.
- Pas d'ombres. La profondeur vient des aplats de couleur superposés.
- Focus visible : contour plein de 2 px en `--encre`, avec un décalage de 2 px.

### Composition

- Colonne de navigation à gauche, bleu acier, 240 px. L'entrée active est une pastille jaune pâle, comme le jour sélectionné dans l'app.
- En-tête de page : bandeau pleine largeur bleu acier, titre en crème, séparé du contenu crème par une ligne ondulée (SVG), reprise de l'app.
- Le contenu privilégie les tableaux denses, bord à bord, avec alternance `--bleu-teinte`. Les grilles de cartes identiques sont interdites.
- Les pourcentages s'affichent dans un badge circulaire, comme en haut à droite de l'app.
- Actions de page : une barre noire arrondie avec icônes et un bouton rond bleu acier, comme la barre inférieure de l'app.
- Champs de formulaire : trait inférieur seulement, comme le champ « Enter your name » de la maquette. Boutons : pastille pleine, texte crème sur bleu acier.
- Icônes : Phosphor, toujours. Aucun emoji.

### Ce qui est interdit

- Emojis, partout : interface, messages, commentaires, commits.
- Tirets cadratins et demi-cadratins dans les textes. On utilise le deux-points, la virgule ou le point.
- Dégradés (surtout violet ou indigo), texte en dégradé, verre dépoli, lueurs, ombres colorées.
- Style par défaut de Breeze : gris, indigo, coins `rounded-md`.
- Page d'accueil « bienvenue » avec un titre centré et trois cartes.
- Icônes d'étincelles ou de robot, formules du genre « boostez votre productivité ».
- Texte factice (lorem ipsum). Les libellés sont concrets, courts, en français : « Pointages du jour », « Comptes à valider », « Heure d'arrivée ».

### Mise en œuvre

- Variables CSS ci-dessus dans `resources/css/app.css`, reprises dans la configuration Tailwind.
- Composants Blade réutilisables dans `resources/views/components` : `bandeau-titre`, `tableau`, `pastille-statut`, `badge-pourcentage`, `barre-actions`, `champ`.
- Un seul fichier de gabarit (`layouts/app.blade.php`) pour la navigation et le bandeau.

## 15. Tests

`php artisan test`. Tests de fonctionnalité à écrire :

- Inscription : matricule inconnu, nom différent, matricule déjà activé, mot de passe trop court.
- Connexion : mauvais appareil, statut `refuse`, limite de débit.
- Pointage : un test par code métier de la section 8, plus `a_l_heure`, `en_retard`, `a_verifier`.
- Doublon : second pointage sur le même créneau et la même date.
- Rôles : un étudiant ne peut pas ouvrir le dashboard, un jeton étudiant ne peut pas appeler une route enseignant.
- Test unitaire de la distance (deux points à distance connue).

## 16. Feuille de route du backend

- [ ] Projet Laravel, Breeze Blade, Sanctum, fuseau horaire, seeder
- [ ] Migrations et modèles
- [ ] Dashboard : salle, cours, emploi du temps, import CSV
- [ ] Style du dashboard (palette, composants, gabarit)
- [ ] Inscription, connexion et appareil lié
- [ ] Endpoint de pointage et validations serveur, tests
- [ ] Enrôlement du visage, contrôle d'unicité, page de validation
- [ ] Historique, statistiques, anomalies, exports
