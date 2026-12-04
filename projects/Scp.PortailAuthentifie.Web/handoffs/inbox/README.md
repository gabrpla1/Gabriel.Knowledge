# Inbox des handoffs

Cette zone reçoit les handoffs entrants à traiter.

- Créer un fichier par sujet et par date : `YYYY-MM-DD-sujet.md`.
- Renseigner obligatoirement `owner_team` (équipe confirmée ou `null`) et `status`.
- Utiliser uniquement les statuts autorisés : `draft`, `active`, `blocked`, `accepted`, `superseded`, `closed`, `expired`, `stale`.
- Conserver les métadonnées `created_at`, `verified_at`, `review_due`, `supersedes` et `receipts` lorsque pertinentes.
- Ne jamais inclure de secret, identifiant sensible, donnée personnelle ou chaîne de connexion.
- Classer l'information comme **Confirmé**, **Inféré** ou **À valider** lorsque nécessaire.

Les mises à jour sont append-only : ajouter un état daté sans réécrire l'historique.
