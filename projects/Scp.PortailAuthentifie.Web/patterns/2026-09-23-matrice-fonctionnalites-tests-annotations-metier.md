# Pattern — Matrice fonctionnalité ↔ test et annotations métier

- **Date de vérification :** 2026-09-23
- **Projet :** `scp-portail-authentifie`
- **Statut :** `accepted`
- **owner_team :** `null`
- **created_at :** 2026-09-23
- **verified_at :** 2026-09-23
- **review_due :** `null`
- **supersedes :** `null`
- **Périmètre :** documentation fonctionnelle et tests Playwright

## Règle

**Confirmé :** associer chaque fonctionnalité métier couverte à une référence de
test explicite dans une matrice dédiée. Les scénarios doivent porter des
annotations métier suffisamment précises pour être compris sans déduire leur
intention à partir du seul nom de fichier.

Une ligne de matrice doit au minimum identifier :

- la fonctionnalité ou le parcours métier ;
- le canal concerné ;
- le contexte ou les préconditions ;
- le résultat attendu ;
- la référence du test automatisé ;
- le statut de couverture (`couvert`, `partiel` ou `à couvrir`) ;
- les réserves connues, lorsqu’elles affectent la fiabilité.

## Application

- Placer la description fonctionnelle dans la documentation Playwright prévue
  à cet effet.
- Utiliser des annotations métier stables et orientées comportement, plutôt
  que des détails d’implémentation fragiles.
- Relier une même fonctionnalité à plusieurs tests lorsque les canaux,
  variantes ou règles métier diffèrent.
- Conserver la matrice comme support de revue de couverture ; elle ne remplace
  ni l’exécution des tests ni la vérification des assertions.

## Qualification

- **Confirmé :** la matrice doit relier couverture fonctionnelle et références
  automatisées.
- **Inféré :** la matrice facilitera le suivi des écarts entre les 229 tests
  découverts et les fonctionnalités documentées.
- **À valider :** vocabulaire canonique des annotations, propriétaire de la
  matrice et règle de mise à jour lors de l’ajout ou du retrait d’un test.

## État de validation

La découverte Playwright est confirmée avec **229 tests dans 65 fichiers**.
**TypeScript est confirmé sans erreur**. Le runtime n’a pas été exécuté ; la
matrice ne doit donc pas présenter la couverture d’exécution comme acquise.

## Périmètre et sécurité

Cette entrée concerne uniquement la documentation et les tests Playwright.
Elle ne contient aucun identifiant réel, secret, URL interne, donnée bancaire
ou donnée personnelle.
