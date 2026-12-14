# DESIGN.md : Présence, application mobile étudiant

Consignes de design pour Google Stitch. Le nom « Présence » est un nom de travail : remplace-le partout par le nom définitif.

## Comment utiliser ce fichier

1. Dans Stitch, crée un projet et choisis le format **application mobile**.
2. Ajoute la capture de la maquette « Loop » comme **image de référence**.
3. Dans le panneau du système de design du projet, importe ce fichier. Si l'import n'est pas proposé, colle le contenu des parties 1 à 9 dans le premier prompt.
4. Génère d'abord l'écran **Aujourd'hui** (partie 11, écran 7). Valide-le. Les autres écrans le citent comme référence pour l'en-tête et la barre du bas.
5. Une seule modification par prompt de retouche. Les générations ont une limite quotidienne : ne les gaspille pas.

Les parties 1 à 9 sont des **règles**. Les parties 10 à 12 sont des **prompts à coller**, pas des règles. Si les résultats sont mauvais en français, traduis les consignes en anglais mais garde les textes de l'interface en français.

## 1. Vue d'ensemble

- Produit : application mobile de pointage de présence pour les étudiants d'une université au Bénin.
- Utilisateurs : étudiants sur des téléphones Android, souvent en plein soleil, parfois avec un réseau faible. Ils pointent en quelques secondes à l'entrée d'une salle.
- Ambiance : propre, doux, élégant, rassurant. Pas administratif, pas puéril, pas technologique.
- Référence visuelle : la capture « Loop » fournie (fond crème, en-tête ondulé, bleus doux, barre d'actions noire avec bouton rond flottant). On reprend le **langage visuel**, pas les écrans.
- Ne pas reproduire : la mascotte, le logo, le nom « Loop », ni aucune illustration de la maquette.
- Densité : aérée. Un écran, une idée, une action principale. Beaucoup d'espace autour des éléments.

## 2. Couleurs

Valeurs approximatives, à affiner à la pipette sur la capture.

| Rôle | Hex | Usage |
|---|---|---|
| Fond | `#FFFAE3` | Fond de presque tous les écrans |
| Primaire | `#4F7496` | Boutons, badges, bandeaux, élément actif |
| Secondaire | `#A0C8EC` | Lignes de liste, panneau inférieur, carte du compte à rebours, fond de l'inscription |
| Teinte | `#D9E8F6` | Bleu clair éclairci : pistes de barres de progression, alternance de lignes |
| Beige | `#E6E3D8` | Fonds secondaires, partie basse du splash |
| Surbrillance | `#F7EFC0` | Jour sélectionné, entrée active, messages d'avertissement |
| Bordure de surbrillance | `#D4C26A` | Fine bordure du jour sélectionné |
| Encre | `#111111` | Texte, barre du bas, bordures |
| Texte sur primaire | `#FFFAE3` | Texte posé sur le bleu acier |

Règles :

- Aucune autre couleur. **Pas de rouge, pas de vert**, y compris pour les erreurs et les réussites.
- Statuts de pointage, toujours avec leur libellé en texte :
  - à l'heure : fond primaire, texte crème
  - en retard : fond surbrillance, texte encre
  - à vérifier : fond secondaire, bordure encre
  - refusé ou échec : fond encre, texte crème
- Contraste minimal 4,5 pour 1 pour tout texte.
- Pas de dégradés, ni sur les fonds, ni sur les boutons, ni sur les textes.

## 3. Typographie

- Police : **Poppins** partout (400, 500, 600, 700).
- Échelle : 12, 14, 16, 20, 28, 40 px. Chiffres d'affichage (pourcentage, heure) : 56 px, semi-gras.
- Titre d'écran : 28 px semi-gras. Salutation : 14 px normal, prénom en dessous en 20 px gras.
- Texte courant : 14 ou 16 px. Jamais en dessous de 12 px.
- Nom de l'app : mot simple en Poppins semi-gras, sans effet, sans mascotte, sans lettrage script.

## 4. Formes, bordures, espacement

- Trois rayons seulement : **16 px** (lignes, panneaux, champs), **28 px** (coins hauts du panneau inférieur), **pleine pastille** (boutons, badges, barre du bas).
- Bordure : aucune, ou 1,5 px pleine en encre. Jamais de dégradé, de pointillé, de double trait, de lueur.
- Pas d'ombres. La profondeur vient de la superposition d'aplats de couleur.
- Marges latérales de 20 px. Échelle d'espacement : 4, 8, 12, 16, 20, 24, 32, 48.
- Zone tactile minimale de 48 px.

## 5. Structure d'écran

### En-tête

Le nom de l'app centré en haut. En dessous, une **ligne ondulée** fine (deux ou trois vagues douces, trait bleu acier) sur toute la largeur. Puis, sous la vague : à gauche la salutation (petite ligne, prénom en gras dessous), à droite un **badge circulaire** avec un pourcentage.

### Bande des jours

Sept jours en ligne, lettre au-dessus du numéro, défilable. Le jour sélectionné est dans une pastille arrondie fond surbrillance avec une fine bordure.

### Barre du bas

Une barre **noire**, aux extrémités arrondies, flottant à 16 px du bord inférieur. Quatre icônes : deux à gauche, deux à droite (Aujourd'hui, Historique, Statistiques, Profil). Au centre, un **bouton rond bleu acier de 56 px** qui dépasse au-dessus de la barre, avec l'icône de pointage en crème. L'icône active est pleine, les autres en trait.

### Panneau inférieur

Pour les listes longues : un panneau fond secondaire qui monte sur 70 % de l'écran, coins hauts à 28 px, avec une petite poignée centrée.

## 6. Composants

- **Bouton principal** : pastille pleine largeur, fond primaire, texte crème, 16 px semi-gras.
- **Bouton secondaire** : pastille, fond transparent, bordure encre de 1,5 px.
- **Bouton rond suivant** : cercle noir avec une flèche crème, pour avancer dans un formulaire.
- **Champ de formulaire** : un trait inférieur seulement, libellé gris au repos, pas de boîte autour.
- **Ligne de cours** : fond secondaire, rayon 16 px, pastille de statut à droite, nom du cours en gras, heure et salle en dessous.
- **Pastille de statut** : pleine pastille, libellé en texte, couleurs de la partie 2.
- **Badge de pourcentage** : cercle, chiffre au centre, anneau de progression bleu acier sur piste teinte.
- **Étapes du pointage** : trois cercles reliés par un trait, l'étape en cours en primaire.
- **Message d'information ou d'erreur** : bandeau fond surbrillance, texte encre, icône à gauche. Jamais rouge.
- **Contrôle segmenté** : deux ou trois options dans une piste teinte, l'option choisie en pastille primaire.
- **Cadre de caméra** : masque circulaire centré, anneau bleu acier, texte d'instruction sous le cercle.

Icônes : jeu **Phosphor**, trait régulier, 24 px. Aucun emoji nulle part.

## 7. Illustration et imagerie

- Formes géométriques simples dans la palette : cercles, vagues, aplats. Pas de personnage, pas de mascotte.
- Pas de photos de banque d'images, pas d'illustrations 3D, pas d'icônes d'étincelles ou de robot.
- Les états vides combinent une forme abstraite et une phrase courte.

## 8. Ton rédactionnel

- Français, tutoiement, phrases courtes, calmes.
- Concret : « Présence enregistrée », « Tu es trop loin de la salle », « Recherche du signal ».
- Pas de point d'exclamation sauf nécessité, pas d'emoji, pas de jargon technique, pas de formule marketing.
- **Aucun tiret cadratin ni demi-cadratin** dans les textes. On utilise le deux-points, la virgule ou le point.
- Pas de texte factice : toujours des libellés réels.

## 9. Interdits

- Emojis.
- Tirets longs dans les textes.
- Dégradés, texte en dégradé, verre dépoli, lueurs, ombres colorées, bordures décoratives.
- Violet, indigo, néon, rouge, vert.
- Grilles de cartes identiques, titre centré avec trois cartes, tableau de bord générique.
- Mascotte, logo ou nom copiés de la maquette de référence.
- Mise en page identique d'un écran à l'autre sans raison : chaque écran sert un seul objectif.

## 10. Prompt de démarrage

À coller dans le premier prompt du projet.

> Conçois une application mobile de pointage de présence pour les étudiants d'une université au Bénin, nommée « Présence ». Ambiance : propre, douce, élégante, rassurante. Utilise le système de design fourni : fond crème, bleu acier pour les actions, bleu clair pour les lignes et les panneaux, une barre du bas noire arrondie avec quatre icônes et un bouton rond central bleu acier qui dépasse, un en-tête avec une ligne ondulée sous le nom de l'app. Poppins partout. Trois rayons seulement, aucune ombre, aucun dégradé, aucun emoji, aucun tiret long, ni rouge ni vert. Tous les textes en français, au tutoiement. Inspire-toi de l'image de référence pour le langage visuel, sans copier sa mascotte, son logo ni son nom. Étudiant fictif : Kossi.

## 11. Prompts par écran

Chaque prompt commence par : « Dans le projet Présence, avec le système de design, ». Génère l'écran 7 en premier.

### Écran 1 : Splash

> Écran d'accueil. Moitié haute fond bleu acier avec le nom « Présence » en crème, une grande vague organique sépare vers la moitié basse beige, où se trouve une forme abstraite faite de cercles et de vagues bleu clair. En bas, un bouton pastille pleine largeur « Commencer » fond bleu acier. Sous le nom, une ligne : « Pointe ta présence en quelques secondes ».

### Écran 2 : Inscription

> Écran d'inscription sur fond bleu clair plein écran. Titre « Active ton compte ». Quatre champs à trait inférieur : Matricule, Nom, Mot de passe, Confirmer le mot de passe. En bas à droite, un bouton rond noir avec une flèche crème. Sous les champs, un lien « J'ai déjà un compte ».

### Écran 3 : Connexion

> Écran de connexion, fond crème, nom de l'app et ligne ondulée en haut. Titre « Content de te revoir ». Champs à trait inférieur : Matricule, Mot de passe. Bouton pastille pleine largeur « Se connecter ». Lien « Activer mon compte ».

### Écran 4a : Enrôlement du visage, explication

> Écran d'explication, fond crème. Titre « Enregistre ton visage ». Trois lignes courtes avec icônes Phosphor : « Une seule fois, en 30 secondes », « Ta photo est supprimée après validation », « Ton enseignant valide ton compte ». Bouton pastille « Commencer ».

### Écran 4b : Enrôlement du visage, capture

> Écran de capture. Indicateur « 1 sur 3 » en haut. Au centre, un aperçu caméra dans un masque circulaire avec un anneau bleu acier. Sous le cercle, l'instruction « Tourne légèrement la tête à gauche ». Bouton secondaire « Annuler » en bas.

### Écran 5 : Attente de validation

> Écran d'état, fond crème. Une forme abstraite de cercles concentriques bleu clair. Titre « Compte en attente ». Texte « Ton enseignant doit valider ton compte. Reviens dans un moment ». Bouton secondaire « Actualiser ».

### Écran 6 : Déverrouillage

> Écran de déverrouillage, fond crème. Grand cercle bleu acier avec une icône d'empreinte en crème. Titre « Déverrouille pour continuer ». Lien « Utiliser mon visage ».

### Écran 7 : Aujourd'hui (écran de référence)

> Écran d'accueil. En-tête : nom de l'app centré, ligne ondulée, salutation « Bonjour » avec « Kossi » en gras, badge circulaire « 82 % » à droite. Bande des jours de la semaine, jour sélectionné « Lun 14 ». Liste de trois cours du jour en lignes fond bleu clair : « Programmation Flutter, 08:00 à 10:00, Salle B12 » avec la pastille « À l'heure », « Base de données, 10:15 à 12:15, Salle B12 » avec la pastille « À pointer », « Réseaux, 14:00 à 16:00, Salle B12 » avec la pastille « À venir ». Barre du bas noire avec quatre icônes et le bouton rond central de pointage.

### Écran 7 bis : Aujourd'hui, sans cours

> Même écran que Aujourd'hui, sans cours ce jour. Au centre, une forme abstraite de vagues bleu clair et la phrase « Pas de cours aujourd'hui. Profites-en ». Même en-tête et même barre du bas.

### Écran 8 : Pointage, scan du QR

> Écran de pointage, étape 1 sur 3. Trois cercles reliés en haut, le premier actif, libellés « QR », « Position », « Visage ». Au centre, un viseur carré aux coins arrondis sur l'aperçu caméra. Texte « Scanne le code collé dans la salle ». Bouton secondaire « Annuler ».

### Écran 9 : Pointage, position

> Écran de pointage, étape 2 sur 3, le deuxième cercle actif. Au centre, un grand anneau de progression bleu acier qui tourne autour d'une icône de localisation. Texte « Recherche du signal ». Sous le texte, une ligne « Précision : 14 m ». Même en-tête d'étapes que l'écran précédent.

### Écran 10 : Pointage, visage

> Écran de pointage, étape 3 sur 3, le troisième cercle actif. Aperçu caméra dans un masque circulaire avec un anneau bleu acier. Instruction sous le cercle : « Cligne des yeux ». Bouton secondaire « Annuler ».

### Écran 11a : Résultat, à l'heure

> Écran de résultat. Grand cercle bleu acier avec une coche crème. Titre « Présence enregistrée ». Dessous : « Programmation Flutter, 08:03 ». Pastille « À l'heure ». Bouton pastille « Retour ».

### Écran 11b : Résultat, en retard

> Même écran de résultat avec la pastille « En retard » fond surbrillance, et l'heure « 08:22 ».

### Écran 11c : Résultat, à vérifier

> Même écran de résultat, cercle bleu clair avec une icône de sablier. Titre « Pointage à vérifier ». Texte « Ton enseignant va confirmer ton pointage ». Pastille « À vérifier ».

### Écran 11d : Résultat, échec

> Écran d'échec, cercle noir avec une croix crème. Titre « Pointage refusé ». Bandeau fond surbrillance : « Tu es trop loin de la salle ». Boutons « Réessayer » (principal) et « Retour » (secondaire).

### Écran 12 : Historique

> Écran Historique avec l'en-tête habituel. Un panneau fond bleu clair monte sur 70 % de l'écran, coins hauts arrondis, poignée centrée. Contrôle segmenté « Semaine, Mois, Tout ». Liste groupée par date, avec « Lun 14 déc. » puis des lignes : « Programmation Flutter, 08:03 » avec « À l'heure », « Base de données, 10:31 » avec « En retard ». Barre du bas noire.

### Écran 13 : Statistiques

> Écran Statistiques avec l'en-tête habituel. Au centre, un grand badge circulaire « 82 % » en 56 px. Dessous, la liste par cours : « Programmation Flutter, 90 % », « Base de données, 75 % », « Réseaux, 80 % », chaque ligne avec une fine barre de progression bleu acier sur piste teinte. Contrôle segmenté « Semaine, Mois ». Barre du bas noire.

### Écran 14 : Profil

> Écran Profil avec l'en-tête habituel. Lignes d'information sur fond bleu clair : « Nom : Kossi Adjovi », « Matricule : exemple 23-0142 », « Téléphone lié : Android ». Bouton secondaire « Se déconnecter ». Barre du bas noire.

## 12. Prompts de retouche

Un seul changement par prompt, en nommant l'élément.

- « Sur l'écran Aujourd'hui, réduis la hauteur de la ligne ondulée de moitié. »
- « Sur la barre du bas, agrandis le bouton rond central à 60 px et rapproche-le de la barre. »
- « Sur toutes les lignes de cours, remplace le texte de l'heure par une taille de 12 px. »
- « Sur l'écran Inscription, passe le fond au bleu clair un ton plus doux. »
- « Sur l'écran Statistiques, supprime l'ombre sous le badge. »
- « Pour l'écran Profil, copie exactement l'en-tête et la barre du bas de l'écran Aujourd'hui. »
- « Remplace tout tiret long dans les textes par une virgule ou un deux-points. »
- « Rends le contraste du texte des pastilles « En retard » plus fort. »

## 13. Après la génération

- Exporte les écrans (HTML et images) et ce fichier. Ils servent de **référence visuelle** pour écrire les écrans en Flutter : il n'y a pas d'export Flutter direct.
- Relève les couleurs exactes à la pipette sur les écrans validés et mets-les à jour dans la partie 2 avant de coder `tokens.dart`.
- Vérifie chaque écran : aucun emoji, aucun tiret long, aucune ombre, aucun rouge ni vert, aucune copie de la mascotte de la maquette.
