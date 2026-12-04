# Travaux actifs

**Confirmé :** les travaux temporaires suivent la règle :

`active/<owner-team>/<work-item>/`

- Ne pas déposer de travail directement à la racine `active/`.
- `work-item` doit être court et stable.
- Utiliser `_unassigned` uniquement si `owner_team` est réellement inconnu.
- Renseigner au minimum `owner_team`, `status`, `created_at`, `verified_at`, `review_due`, `supersedes` et `receipts` selon le besoin.
- Les statuts autorisés sont `draft`, `active`, `blocked`, `accepted`, `superseded`, `closed`, `expired`, `stale`.
- Classer les faits comme **Confirmé**, **Inféré** ou **À valider**.

Les éléments validés rejoignent le répertoire mémoire approprié. Les mises à jour sont append-only.
