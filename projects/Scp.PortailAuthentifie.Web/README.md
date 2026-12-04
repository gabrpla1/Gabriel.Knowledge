# Mémoire projet — Scp Portail Authentifié

Ce répertoire centralise la connaissance durable et les travaux temporaires du
projet **Scp Portail Authentifié**.

- **Identifiant mémoire :** `scp-portail-authentifie`
- **Dossier mémoire :** `projects/Scp.PortailAuthentifie.Web`
- **Solution/application :** `Scp.PortailAuthentifie.Web`

## Organisation

| Répertoire | Contenu |
| --- | --- |
| `architecture/` | Résumé d'onboarding, architecture, flux et dépendances validés |
| `conventions/` | Conventions propres au projet |
| `decisions/` | Décisions d'architecture et décisions fonctionnelles validées |
| `patterns/` | Patterns réutilisables découverts dans le projet |
| `errors/` | Erreurs résolues et corrections validées |
| `handoffs/inbox/` | Handoffs entrants, un fichier par sujet et par date |
| `handoffs/receipts/` | Accusés de réception et validations append-only |
| `handoffs/archive/` | Handoffs clôturés ou superseded, archivés sans destruction |
| `active/` | Analyses et travaux en cours, classés par équipe |
| `active/<owner-team>/<work-item>/` | Travaux actifs par équipe et work-item court et stable |
| `active/_unassigned/` | Travaux temporaires sans équipe réellement confirmée |
| `teams/` | Informations de coordination propres à chaque équipe |

## Règles de contribution

- Créer un fichier dédié pour chaque décision, pattern ou erreur.
- Utiliser un nom préfixé par la date : `YYYY-MM-DD-description.md`.
- Ne pas modifier un fichier partagé inutilement.
- Ne pas déposer de travail directement à la racine `active/` et ne créer aucun work-item fictif.
- Renseigner `owner_team`, `status` et les métadonnées `created_at`, `verified_at`, `review_due`, `supersedes`, `receipts` selon le besoin.
- Utiliser uniquement les statuts `draft`, `active`, `blocked`, `accepted`, `superseded`, `closed`, `expired` ou `stale`.
- Utiliser `active/_unassigned/` uniquement si l'équipe est réellement inconnue ; les équipes confirmées sont celles du manifeste.
- Ne jamais ajouter de secret, token, mot de passe ou chaîne de connexion.
- Indiquer le dépôt, la branche et la date de vérification lorsqu'une information dépend du code.
- Déplacer les éléments validés de `active/` vers le répertoire permanent approprié.

## Dépôts concernés

Les dépôts applicatifs et leurs chemins sont décrits dans `manifest.yaml`.

## Périmètre exclu obligatoire

Le projet suivant est **legacy et entièrement exclu** :

`D:\dotnet2018\DPTI\Misa\Misa\App\Scp\Scp.PortailAuthentifie.Web\NE_PAS_ARCHIVER.Scp.Extranet`

Les agents ne doivent jamais :

- lire ou indexer ses fichiers ;
- analyser son architecture ou ses dépendances ;
- créer, modifier ou supprimer un fichier dans ce projet ;
- transmettre ce chemin à un agent délégué ;
- l'utiliser comme source pour un handoff ou un document d'architecture.

Cette exclusion est déclarée dans `manifest.yaml` et doit être vérifiée avant
toute lecture de dépôt, tout onboarding et toute délégation.

## Utilisation par les agents

Les agents doivent activer la skill `project-memory-routing`, lire `manifest.yaml`,
puis utiliser ce répertoire comme racine de mémoire du projet. Les informations
doivent être classées comme `Confirmé`, `Inféré` ou `À valider` lorsqu'elles sont
issues d'une analyse du code.

L'agent `project-onboarding` est responsable du bootstrap initial et de l'audit
d'architecture. Il travaille en lecture seule sur les dépôts applicatifs et
écrit uniquement un résumé daté dans `architecture/YYYY-MM-DD-onboarding-summary.md`.
Les documents d'architecture détaillés ne sont créés que par une tâche dédiée.
