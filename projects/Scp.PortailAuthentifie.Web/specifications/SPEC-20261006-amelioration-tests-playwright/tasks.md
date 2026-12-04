# Tâches — SPEC-20261006-amelioration-tests-playwright

- **Statut global :** En cours
- **Date :** 2026-10-06

## TASK-001 — Auditer et prioriser les améliorations Playwright

- **Objectif :** établir un diagnostic reproductible et un plan de corrections priorisé pour la suite Playwright.
- **Périmètre :** `Scp.PortailAuthentifie.Playwright` uniquement ; inclut package, configuration, fixtures, pages, scénarios, specs, reporters, données de test et documentation associée ; exclut `NE_PAS_ARCHIVER.Scp.Extranet` et toute valeur sensible.
- **Entrées :** SPEC-20261006-amelioration-tests-playwright, manifeste projet, README projet, conventions et patterns Playwright ciblés, fichiers existants du projet de tests.
- **Résultat attendu :** inventaire des tests et composants, risques classés, améliorations proposées, preuves attendues et tâches d'implémentation découplées.
- **Validation :** revue de l'audit, contrôle des exclusions, diagnostics TypeScript sans erreur, traçabilité AC-001 à AC-004 et validation humaine du cadrage.
- **Propriétaire :** orchestrator / à confirmer
- **État d'exécution :** Réussi
- **Validation de cadrage :** Validée
- **Preuve de validation de cadrage :** autorisation explicite de l'utilisateur le 2026-10-06 (`Oui`)
- **Preuve de cadrage :** résultats de l'audit statique du 2026-10-06, inventaire de 75 fichiers `*.spec.ts`, diagnostics TypeScript sans erreur et périmètre exclu non lu
- **Preuve d'exécution :** inventaire et plan priorisé consignés dans la SPEC; relecture architecturale et validation humaine reçue; AUD-002/AUD-005 réconciliés à l'état courant et AUD-006 clos comme constat obsolète.

## TASK-002 — Stabiliser les fondations de test

- **Objectif :** à définir après TASK-001.
- **Périmètre :** fichiers explicitement retenus par le plan validé.
- **Entrées :** résultats de TASK-001.
- **Résultat attendu :** à définir.
- **Validation :** tests ciblés et contrôle statique.
- **Propriétaire :** à confirmer
- **État d'exécution :** À faire
- **Validation de cadrage :** Validée
- **Preuve de validation de cadrage :** autorisation explicite de l'utilisateur le 2026-10-06 (`Oui`), périmètre limité aux fichiers retenus par le plan

## TASK-003 — Améliorer le diagnostic et la maintenabilité

- **Objectif :** à définir après TASK-001.
- **Périmètre :** reporters, artefacts, fixtures, page objects ou documentation retenus par le plan validé.
- **Entrées :** résultats de TASK-001.
- **Résultat attendu :** à définir.
- **Validation :** exécution Playwright et revue des rapports.
- **Propriétaire :** à confirmer
- **État d'exécution :** À faire
- **Validation de cadrage :** Validée
- **Preuve de validation de cadrage :** autorisation explicite de l'utilisateur le 2026-10-06 (`Oui`), périmètre limité aux fichiers retenus par le plan

## TASK-004 — Traiter les attentes et sélections fragiles

- **Objectif :** réduire les attentes temporelles génériques, les clics forcés et les motifs de découverte morts.
- **Périmètre :** `playwright.config.ts`, helpers et specs explicitement sélectionnés par le plan ; aucune configuration sensible.
- **Entrées :** AUD-001, AUD-002, AUD-006, patterns projet.
- **Résultat attendu :** sélection de tests documentée et synchronisations déterministes sur le lot retenu.
- **Validation :** typecheck, découverte Playwright et exécution ciblée autorisée.
- **Propriétaire :** dev-frontend / à confirmer
- **État d'exécution :** À valider
- **Validation de cadrage :** Validée
- **Preuve de validation de cadrage :** autorisation explicite de l'utilisateur le 2026-10-06 (`Oui`)
- **Preuve d'exécution partielle :** relecture confirmant que `test-2.spec.ts` n'est plus dans la sélection courante; re-scan sans attentes temporelles/forcées ciblées. QA exécutée le 2026-10-06 : `node --test reporters/unexpected-skips.reporter.unit.cjs` (5 réussites, 0 échec, code 0) et `npm run typecheck` (deux compilations TypeScript sans erreur, code 0). L'utilisateur rapporte le 2026-10-06 avoir lancé la suite complète dans son environnement et que les catégories passées/skippées/échouées étaient conformes aux attentes; retour non recoupé, sans commande ni compteurs et non attribué à QA. Configuration et parallélisme non modifiés. La preuve ne remplace pas les résultats détaillés de découverte/runtime Playwright; tâche maintenue ouverte / À valider.
- **Tentatives QA du 2026-10-06 :** la première commande `npm.cmd test` a été lancée au mauvais dossier; Set-Location a été rejetée, puis npm s'est exécuté à la racine sans `package.json` et a retourné ENOENT. Playwright n'a pas démarré. La seconde et unique tentative au bon emplacement, préfixée par le chemin absolu du package, a démarré Playwright; la sortie partielle annonçait 729 tests, 1 worker, un premier test affiché réussi puis le démarrage du suivant. Le terminal n'a fourni ni fin d'exécution, ni code de sortie, ni résumé final, ni projets/navigateurs. L'état final du processus est non confirmé. Aucune autre tentative n'a été faite ou n'est permise. Ces observations ne permettent pas de qualifier la suite complète comme réussie ou échouée. Le retour utilisateur sur la suite complète demeure distinct et non recoupé. Résultat QA incomplet; tâche maintenue `À valider`.

## TASK-005 — Isoler l'état métier et les diagnostics

- **Objectif :** rendre les skips dynamiques explicitement attendus et auditables sans journaliser leur description; les dialogues et artefacts restent hors de cette tranche jusqu'à validation de leurs règles.
- **Périmètre :** fixtures, reporters, helpers et specs du lot sélectionné ; aucune donnée sensible.
- **Entrées :** AUD-004, AUD-005, AUD-007, AUD-008.
- **Résultat attendu :** tests autonomes ou dépendances explicitement encapsulées, diagnostics conservés sans exposition sensible.
- **Validation :** tests unitaires du reporter, typecheck, contrôle de rédaction et découverte Playwright à rejouer.
- **Propriétaire :** dev-frontend / à confirmer
- **État d'exécution :** En cours
- **Validation de cadrage :** Validée
- **Preuve de validation de cadrage :** autorisation explicite de l'utilisateur le 2026-10-06 (`Oui`)
- **Preuve d'exécution partielle :** revue statique complémentaire confirme 14 appels annotés avec description générique et cinq cas unitaires présents. QA exécutée le 2026-10-06 : `node --test reporters/unexpected-skips.reporter.unit.cjs` (5 réussites, 0 échec, code 0) et `npm run typecheck` (deux compilations TypeScript sans erreur, code 0). Le résumé agrégé fourni par l'utilisateur et les limites de vérification sont consignés ci-dessous. Les rapports/artefacts restent à valider; tâche maintenue ouverte/partielle.

### Résumé agrégé de la suite rapportée par l'utilisateur — 2026-10-06

Le résumé partagé indique 729 tests (396 passed, 292 failed, 38 skipped, 3 did not run), somme cohérente, durée affichée 2.1h. L'utilisateur estime les catégories conformes à ses attentes, mais les causes des 292 échecs et des 3 tests non exécutés ne sont pas documentées ici. Il s'agit du résumé fourni par l'utilisateur, pas d'un résultat final récupéré par QA. La tentative QA distincte n'a retourné qu'une sortie partielle, sans code de sortie ni résumé final. Le bilan comprenant 292 échecs ne constitue pas une réussite; TASK-004 reste `À valider` et TASK-005 `En cours`/partielle.
