---
project_id: scp-portail-authentifie
created_at: 2026-09-23
verified_at: 2026-09-23
owner_team: null
status: accepted
supersedes: null
---

# Décision P1 — URL Extranet obligatoire sans repli silencieux

## Décision

**Confirmé :** tout parcours Extranet doit recevoir
`PLAYWRIGHT_EXTRANET_URL`. Aucun fallback silencieux vers
`PLAYWRIGHT_BASE_URL` n’est autorisé.

L’absence ou la forme invalide de la variable doit être signalée par le
préflight en indiquant uniquement le nom de la variable et la correction
attendue, sans afficher sa valeur.

## Vérification statique

- `pages/extranet-entry.page.ts` demande explicitement
  `PLAYWRIGHT_EXTRANET_URL` avant la navigation.
- `README.md` documente l’obligation et l’absence volontaire de repli.
- `playwright.config.ts` conserve `PLAYWRIGHT_BASE_URL` pour la configuration
  générale ; cette valeur ne constitue pas une source de remplacement pour
  l’Extranet.

## Qualification

- **Confirmé :** règle présente dans le code et la documentation contrôlés le
  2026-09-23.
- **Inféré :** une configuration Extranet incomplète devient visible plus tôt
  et ne peut pas rediriger silencieusement un scénario vers un autre canal.
- **À valider :** comportement d’échec lors d’une exécution autorisée avec
  variable absente ou URL invalide.

## Périmètre et sécurité

Cette décision concerne uniquement la suite
`Scp.PortailAuthentifie.Playwright`. Aucune valeur d’environnement, URL réelle,
identité, secret ou donnée sensible n’est mémorisée. Aucun fichier applicatif
n’a été modifié par cette capitalisation.

## Receipt

| Date | Agent/team | Vérification | Référence non sensible |
|---|---|---|---|
| 2026-09-23 | `memory-curator` | Code et documentation P1 relus statiquement | `pages/extranet-entry.page.ts`, `README.md`, `playwright.config.ts` |
