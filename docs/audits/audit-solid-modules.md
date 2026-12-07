# Audit SOLID par module — 03/12/2026

Périmètre : `server/src/BeninConnect.Api` (14 modules, `Shared`, `Host`), après les étapes 1 à 4 et S5 de l'audit Clean Architecture / SOLID.
Méthode : contrôles automatiques sur les sources (rôles cumulés par classe, nombre de dépendances, taille des interfaces et usage réel,
tests de type concret, `new` de services, localisation de services, `switch` sur des types), puis lecture de chaque point relevé.

**Réserve :** build et tests non relancés depuis les derniers découpages ; verdict valable si `dotnet test` est vert.

## 1. Verdict

| Principe | Verdict | Résumé |
|---|---|---|
| S — Responsabilité unique | ◐ | 3 classes cumulent encore chargement, écriture, diffusion et audit : `SupportInbox` (Messaging), `ServicesModeration` (Services), `AdminExportSupport` (Administration). |
| O — Ouvert / fermé | ◐ | Moderation : le type de cible (`ReportTarget`) est traité par 3 `switch` (actions, affichage, propriétaire) ; ajouter une cible oblige à les modifier tous. Exports admin : `switch` sur le nom de l'export. |
| L — Substitution de Liskov | ◐ (mineur) | `MediaModule` teste `IMediaStorage is LocalMediaStorage` pour choisir son pipeline. |
| I — Ségrégation des interfaces | ✔ | Aucun contrat de module au-delà de 6 opérations ; chaque classe ne reçoit que les rôles qu'elle appelle. |
| D — Inversion des dépendances | ✔ | Application ne voit que des ports ; aucun cast vers un type concret ; les `new` de clients (S3, SMTP) sont dans les adaptateurs ou la racine de composition. |

**Conclusion : SOLID n'est pas encore entièrement respecté.** Il reste 3 écarts de responsabilité unique, 1 écart ouvert/fermé
significatif (Moderation) et 2 points mineurs. Environ une journée de corrections (section 4).

## 2. Ce qui est vérifié et conforme

- **S** : une classe par cas d'usage ; 7 dépendances au plus par classe ; plus aucune classe « fourre-tout » parmi les 13 découpées
  (`ServicesData`, `VoyagesData`, `TripSupport`, `ConversationSupport`, `ServiceRequestSupport`, `JobImporter`, `BookingSupport`,
  `AdminVoyageSupport`, `AdminJobSupport`, `AdminReportSupport`, `AdminEditorialSupport`, `PostCommandSupport`, `ProviderSelfSupport`).
  Les classes à une seule méthode qui enregistrent puis renvoient le DTO (`CandidateChanges`, `JobOfferDecisions`, `MessageEditor`) délèguent
  l'affichage à une classe de vue : un seul rôle, « appliquer une modification ».
- **O** : sources d'offres d'emploi par adaptateurs (`IJobOfferSource`), stockages média interchangeables, abonnés aux événements et
  statistiques de modules découverts par injection (`IIntegrationEventHandler<>`, `IModuleStatistics`, `IMemberReferences`).
- **L** : aucune implémentation qui lève `NotImplementedException` / `NotSupportedException` ; plus de cast d'un port vers `DbContext`.
- **I** : contrats découpés par rôle (`IMemberDirectory`, `IFeedModeration`, `ICommunityDirectory`…), règle automatique à 6 opérations.
- **D** : ports `IXxxDb`, `IModuleDb`, `IMediaFormats`, `IImageSizeReader`… ; localisation de services limitée aux tâches de fond
  (un scope par unité de travail), ce qui est le schéma attendu pour un service hébergé.

### Points acceptés (pas des écarts)

- `IServicesDb` expose 8 ensembles : un port par module est la règle de l'ADR 0001 ; il n'expose que des racines.
- `IdentityModuleService`, `FeedModuleService`, `CommunitiesModuleService` implémentent plusieurs rôles : côté clients, chacun ne voit que le rôle injecté.
- `SearchServicesHandler` (83 lignes), `SearchTripsHandler` (55) : une seule responsabilité (la recherche), longues mais cohérentes.
- `switch` d'affichage d'un libellé par type de cible (Services, Voyages) et sur les 3 étapes éditoriales : liste fermée, sans comportement.

## 3. Écarts relevés

| # | Principe | Module | Où | Écart | Correction |
|---|---|---|---|---|---|
| S6 | SRP | Messaging | `SupportInbox` | Charge les discussions du support, poste au nom du compte officiel (enregistrement, temps réel, notification, audit) et marque comme lu. | `SupportConversations` (chargement, interlocuteur) et `OfficialMessages` (poster, marquer comme lu). |
| S7 | SRP | Services | `ServicesModeration` | Charge un prestataire, applique une décision (enregistrement, audit, DTO), clôt les signalements, valide un motif. | `ProviderDecisions` (décision + audit), `ServiceReportsCloser` ; chargement et validation du motif dans les handlers ou le domaine. |
| S8 / O1 | SRP + OCP | Administration | `AdminExportSupport` + `ExportCsvHandler` | 4 exports et le format CSV dans une classe ; `switch` sur le nom de l'export. | `IAdminExport` (une classe par export, nom + lignes), `CsvWriter` pour le format ; le handler choisit l'export par son nom. |
| O2 | OCP | Moderation | `ReportActions`, `AdminReportViews`, `ReportHandlers.OwnerAsync` | 3 `switch` sur `ReportTarget` ; une nouvelle cible (événement, offre…) impose de modifier les 3. | Une stratégie par cible (`IReportTarget` : propriétaire, aperçu, masquer, supprimer, auteur à suspendre), choisie par type. À faire avec l'étape 1 du DDD (même module). |
| L1 (mineur) | LSP | Media | `MediaModule.UsePipeline` | Test du type concret `LocalMediaStorage` pour activer les fichiers statiques. | Décider sur la configuration (`MediaSettings.IsS3`) ou une capacité déclarée par le stockage. |
| O3 (mineur) | OCP | Host | `DemoDataSeeder` (11 dépendances) | Le jeu de démonstration de tous les modules est dans une seule classe. | Un fournisseur de démo par module (`IDemoData`), découvert par injection. Optionnel (développement seulement). |

### Suivi

- **Étape 1 faite (03/12)** : `SupportInbox` → `SupportConversations` (chargement, membre concerné) et `OfficialMessages` (envoi, lecture) ; `ServicesModeration` → `AdminProviderStore`, `ProviderDecisions`, `ServiceReportsCloser`, `ModerationReason` (statique).
- **Étape 2 faite (03/12)** : exports admin en stratégies `IAdminExport` (`MembersExport`, `CommunitiesExport`, `EventsExport`, `ActivityExport`), découverts par injection ; format dans `Csv` (statique) ; `ExportCsvHandler` choisit l'export par son nom, sans `switch`. Ajouter un export = ajouter une classe et son enregistrement.
- **Étape 3 faite (03/12)** : `MediaModule` choisit le pipeline (fichiers statiques, relais S3) d'après `MediaSettings.IsS3` ; dossiers locaux calculés par `MediaSettings.UploadsDirectory` / `PrivateDirectory`. Plus aucun test de type concret sur un port.
- **Étape 4 faite (03/12)** : `IReportTarget` (propriétaire, aperçus par lot, masquer, supprimer, membre à suspendre) avec `PostReportTarget`, `CommentReportTarget`, `MemberReportTarget`, `CommunityReportTarget`, choisies par `ReportTargets`. Plus aucun `switch` sur la cible dans `ReportHandlers`, `ReportActions`, `AdminReportViews`. Ajouter une cible = une classe et son enregistrement. Tests : enums alignés, une stratégie par cible.

## 4. Module par module

| Module | S | O | L | I | D | Écarts |
|---|---|---|---|---|---|---|
| Administration | ✔ | ✔ | ✔ | ✔ | ✔ | — (S8 / O1 corrigés) |
| AppVersionManagement | ✔ | ✔ | ✔ | ✔ | ✔ | — |
| Communities | ✔ | ✔ | ✔ | ✔ | ✔ | — |
| Editorial | ✔ | ✔ | ✔ | ✔ | ✔ | — |
| Events | ✔ | ✔ | ✔ | ✔ | ✔ | — |
| Feed | ✔ | ✔ | ✔ | ✔ | ✔ | — |
| Identity | ✔ | ✔ | ✔ | ✔ | ✔ | — |
| Jobs | ✔ | ✔ | ✔ | ✔ | ✔ | — |
| Media | ✔ | ✔ | ✔ | ✔ | ✔ | — (L1 corrigé) |
| Messaging | ✔ | ✔ | ✔ | ✔ | ✔ | — (S6 corrigé) |
| Moderation | ✔ | ✔ | ✔ | ✔ | ✔ | — (O2 corrigé) |
| Notifications | ✔ | ✔ | ✔ | ✔ | ✔ | — |
| Services | ✔ | ✔ | ✔ | ✔ | ✔ | — (S7 corrigé) |
| Voyages | ✔ | ✔ | ✔ | ✔ | ✔ | — |
| Shared / Host | ✔ | ◐ | ✔ | ✔ | ✔ | O3 (démo, optionnel) |

**Conformes sur les 5 principes : 14 modules sur 14** (10 avant l'étape 1).

## 5. Ordre de correction proposé

| Étape | Contenu | Effort |
|---|---|---|
| 1 | S6 et S7 : découper `SupportInbox` et `ServicesModeration` (même méthode que l'étape 4). | 0,5 j |
| 2 | S8 / O1 : exports admin en stratégies `IAdminExport` + `CsvWriter`. | 0,5 j |
| 3 | L1 : pipeline média décidé par la configuration. | 0,1 j |
| 4 | O2 : stratégies par cible de signalement (Moderation). Fait le 03/12. | 0,5 j |
| 5 | O3 (optionnel) : démo par module. | 0,5 j |

Étapes 1 à 4 faites : les 14 modules sont conformes. Reste l'étape 5, optionnelle.
