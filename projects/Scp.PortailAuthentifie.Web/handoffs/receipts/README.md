# Accusés de réception des handoffs

Cette zone contient les accusés de réception et validations, en mode append-only.

Chaque entrée doit référencer le handoff sans recopier son contenu :

| Date | Référence handoff | Agent ou équipe | Statut | Résultat |
| --- | --- | --- | --- | --- |
| `YYYY-MM-DD` | `inbox/YYYY-MM-DD-sujet.md` | nom non sensible | statut autorisé | validation courte |

Utiliser les statuts autorisés : `draft`, `active`, `blocked`, `accepted`, `superseded`, `closed`, `expired`, `stale`. Préserver les receipts existants et ne pas ajouter de donnée sensible.
