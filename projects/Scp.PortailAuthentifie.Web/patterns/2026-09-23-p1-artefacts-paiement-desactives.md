---
project_id: scp-portail-authentifie
created_at: 2026-09-23
verified_at: 2026-09-23
owner_team: null
status: accepted
supersedes: null
---

# Pattern P1 — Désactivation des artefacts pour les specs de paiement

## Règle

**Confirmé :** les specs de paiement concernées désactivent explicitement les
artefacts susceptibles de conserver des données de parcours ou de paiement :
`trace`, `screenshot` et `video` sont réglés à `off` avec `test.use`.

La documentation précise également qu’aucun fichier d’artefact ni attachment de
paiement ne doit être créé par ces specs. Les valeurs de paiement restent
fournies uniquement par l’environnement d’exécution sécurisé et ne sont pas
consignées dans le dépôt.

## Vérification statique

Le pattern est présent dans les specs de validation et de paiement sous
`specs/**/payments/**`, et est documenté dans la section « Sécurité des
artefacts » de `README.md`.

## Qualification

- **Confirmé :** réglages et règle documentaire relus le 2026-09-23.
- **Inféré :** la désactivation en amont réduit le risque d’exposition par
  capture, vidéo ou trace ; elle ne remplace pas une politique de sanitation
  des autres rapports.
- **À valider :** lors d’une exécution autorisée, vérifier qu’aucun attachment
  ou artefact de paiement n’est produit par les specs concernées.

## Périmètre et sécurité

Aucune donnée de carte, valeur d’environnement, URL, secret ou donnée
bancaire n’est incluse dans cette entrée. Elle ne constitue pas une preuve
d’exécution runtime.

## Receipt

| Date | Agent/team | Vérification | Référence non sensible |
|---|---|---|---|
| 2026-09-23 | `memory-curator` | Réglages d’artefacts et documentation relus statiquement | `specs/**/payments/**`, `README.md` |
