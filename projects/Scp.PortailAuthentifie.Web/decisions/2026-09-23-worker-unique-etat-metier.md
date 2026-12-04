# Décision — Worker unique jusqu’à isolation de l’état métier

- **Date :** 2026-09-23
- **Projet :** `scp-portail-authentifie`
- **Statut :** `accepted`
- **owner_team :** `null`
- **created_at :** 2026-09-23
- **verified_at :** 2026-09-23
- **review_due :** `null`
- **supersedes :** `null`

## Décision

**Confirmé :** conserver un worker Playwright unique et ne pas activer le
parallélisme tant que l’état métier utilisé par les scénarios n’est pas isolé.

L’isolation doit couvrir au minimum les données, les contextes de navigation et
les effets de bord métier partagés entre scénarios. L’augmentation du nombre de
workers sera une décision distincte, prise après vérification de cette
isolation.

## Motif

- Un worker unique limite les interférences entre scénarios dépendants d’un
  état métier commun.
- Le parallélisme avant isolation rendrait les échecs non déterministes et
  compliquerait leur diagnostic.
- La décision est compatible avec l’état de validation actuel : la découverte
  des tests est réalisée, mais le runtime n’a pas encore été exécuté.

## Qualification

- **Confirmé :** worker unique comme garde-fou actuel.
- **Inféré :** l’état métier partagé est le risque principal à traiter avant
  tout gain de débit.
- **À valider :** critères mesurables d’isolation, stratégie de données de test
  indépendantes et seuil de stabilité permettant une future activation du
  parallélisme.

## Périmètre et sécurité

Cette décision concerne uniquement les tests Playwright du dépôt
`Scp.PortailAuthentifie.Playwright`. Elle ne modifie aucun code applicatif,
aucune configuration sensible et ne contient aucune valeur d’environnement,
URL, identité ou donnée métier réelle.

## Receipt

| Date | Agent/team | Vérification | Référence non sensible |
|---|---|---|---|
| 2026-09-23 | `memory-curator` | Décision capitalisée après revue du lot P0 + fondations P1 | État de validation Playwright fourni pour la session |
