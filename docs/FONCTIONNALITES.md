# Fonctionnalités

BéninConnect réunit les Béninois du pays et de la diaspora : un réseau social, des services pratiques
(emploi, prestataires, envoi de colis) et une équipe qui modère depuis une console.

## Application des membres

### Compte et profil (Identity)
- Inscription avec code de vérification par email, connexion, mot de passe oublié.
- Profil : photo, couverture, ville, pays, centres d'intérêt.
- Confidentialité : profil privé, ville masquée, refus des nouveaux messages ; blocage d'un membre (dans les deux sens).
- Suppression du compte : toutes les données du membre sont effacées dans chaque module.

### Fil d'actualité (Feed)
- Publications avec texte, photos et vidéos, dans le fil général ou dans une communauté.
- Hashtags (vue en grille ou en fil), mentions de membres, j'aime, commentaires avec réactions.
- Enregistrer une publication, épingler un commentaire, partager par lien (page web avec aperçu).
- Publications du compte officiel BéninConnect, signalées par un badge vérifié.

### Communautés (Communities)
- Communautés par catégorie, publiques ou privées (rejoindre une communauté privée crée une demande d'adhésion).
- Page de communauté : couverture, membres, publications et événements.

### Événements (Events)
- Événements rattachés à une communauté, filtres par catégorie et par ville.
- Participation à un événement, événements d'un membre et d'une communauté.

### Messagerie (Messaging)
- Discussions en temps réel : saisie en cours, présence, lu / non lu.
- Réponse à un message, réactions, modification pendant 15 minutes, suppression pour tous.
- Pièces jointes (photo, PDF, message vocal, 20 Mo), partage d'une publication.
- Messages chiffrés en base ; pièces jointes privées accessibles aux seuls participants.
- Discussion avec le support, assuré par le compte officiel.

### Notifications (Notifications)
- Notifications dans l'application et push (catégories : social, communautés, messages, événements, système),
  chaque catégorie pouvant être coupée.
- Chiffre de non-lus sur l'icône de l'application.

### Emploi (Jobs)
- Offres importées automatiquement de France Travail, Adzuna, ReliefWeb et Remotive, dédoublonnées.
- Filtres, favoris, signalement d'une offre.

### Services entre membres (Services)
- Un membre devient prestataire : profil, offres (coiffure, déménagement, peinture…), portfolio.
- Justificatifs vérifiés par l'équipe pour les métiers qui l'exigent ; profil publié après validation.
- Recherche par catégorie et par ville, favoris.
- Demande de mise en relation, conversation, prestation terminée, puis avis vérifié.
  BéninConnect ne prend aucun paiement.

### Voyages : « Qui part au pays ? » (Voyages)
- Un voyageur publie un trajet avec ses kilos disponibles ; un expéditeur réserve des kilos pour un colis.
- Acceptation, conversation ouverte automatiquement, code de remise à 6 chiffres saisi à la livraison.
- Litiges arbitrés par l'équipe, avis des deux côtés, alertes de trajet.
- Module activé ou masqué par l'équipe. Détail et règles : [modules/VOYAGES.md](modules/VOYAGES.md).

### Mises à jour (AppVersionManagement)
- L'application signale sa version ; un écran bloque les versions trop anciennes, un bandeau propose les mises à jour.

## Console d'administration

Comptes distincts des membres, 5 rôles (SuperAdmin, Admin, Modérateur, Comptable, Développeur) ;
chaque écran et chaque route exige sa permission.

| Écran | Usage |
|---|---|
| Tableau de bord | Activité des membres et des contenus |
| Signalements | Décision par cible (publication, commentaire, membre, communauté) : classer, masquer, supprimer, suspendre |
| Membres | Fiche, activité, suspension et réactivation |
| Publications, communautés, événements | Masquer, rétablir, supprimer |
| Emploi | Sources d'offres, réglages, offres signalées |
| Services | Prestataires, justificatifs, catégories, avis, signalements |
| Voyages | Activation du module, trajets, litiges, signalements, avis |
| Compte officiel | Collecte de sources RSS, brouillons rédigés par Claude, validation humaine avant publication ([détail](../server/src/BeninConnect.Api/Modules/Editorial/README.md)) |
| Support | Discussions des membres avec le compte officiel |
| Bannières | Bannières de l'accueil de l'application, avec dates et cibles |
| Versions | Versions de référence, parc installé, relances push et email validées par l'équipe |
| Sauvegardes | Sauvegardes quotidiennes, copie distante, vérification, téléchargement |
| Tâches planifiées | Horaire, historique, lancement manuel ([catalogue](../server/src/BeninConnect.Api/BackgroundJobs/README.md)) |
| Exports | Exports CSV (membres, communautés, événements, activité) |
| Administrateurs, journal d'audit, système | Gestion des comptes, traçabilité de chaque action, état de l'API |

## Tâches automatiques

19 tâches planifiées, dont : import des offres d'emploi, sauvegarde et vérification de la base, rappels de départ des
voyages, rappels d'avis, diffusion des publications officielles, purge des notifications, nettoyage des comptes non vérifiés
et des fichiers orphelins, relances de mise à jour, reprise des événements en échec.
