# Brainstorm — SPEC-20261006-amelioration-tests-playwright

- **Statut :** Brouillon
- **Date :** 2026-10-06
- **Phase :** Spec Bootstrap

## Options à comparer après l'audit

1. **Stabilisation ciblée** : corriger d'abord les tests intermittents, les sélecteurs fragiles et l'isolation.
2. **Refactorisation des fondations** : harmoniser fixtures, page objects, données et conventions avant d'ajouter de la couverture.
3. **Amélioration CI/diagnostic** : prioriser parallélisation, retries maîtrisés, reporters et artefacts.
4. **Approche par parcours critiques** : sélectionner les parcours métier prioritaires et renforcer leur couverture de bout en bout.

## Critères de choix

- réduction des faux échecs ;
- reproductibilité locale et CI ;
- valeur de couverture fonctionnelle ;
- facilité de diagnostic ;
- faible risque de régression ;
- absence de données sensibles ;
- effort de maintenance.

## Questions ouvertes

- Quels tests sont actuellement instables ou lents ?
- Quels parcours sont prioritaires pour le métier ?
- Les données de test sont-elles suffisamment isolées et réinitialisables ?
- Quels artefacts sont réellement attendus en CI ?
- Quelle stratégie de parallélisation est compatible avec l'environnement ?

## Proposition issue de l'audit

La proposition la moins risquée est une approche incrémentale :

1. conserver le worker unique tant que l'état partagé legacy n'est pas isolé ;
2. séparer la sélection smoke/full et les suites sensibles sans modifier le
  comportement métier ;
3. remplacer les attentes génériques sur un lot ciblé avant d'étendre le
  refactoring ;
4. mesurer la stabilité et la qualité des diagnostics avant toute
  parallélisation.

Cette proposition reste `À valider`. Elle privilégie la réversibilité et la
non-régression plutôt qu'une accélération prématurée.
