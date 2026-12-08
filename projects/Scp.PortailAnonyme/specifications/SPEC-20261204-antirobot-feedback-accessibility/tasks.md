# Tâches — SPEC-20261204-antirobot-feedback-accessibility

État global : **À faire**

## TASK-001 — Cadrage accessibilité et typage des tests
- **Objectif :** confirmer le comportement d’annonce dynamique et l’approche du typage des tests Playwright.
- **Périmètre :** Tag Helper, TypeScript anti-robot, tests ciblés, `tsconfig.json` en lecture seule.
- **Entrées :** constat de revue sur absence de région d’annonce; config TypeScript actuelle qui n’inclut que les sources `Assets/ts`.
- **Résultat attendu :** décision d’architecture sur la région live/association accessible; recommandation sur configuration de tests distincte ou typage autrement.
- **Validation :** avis lecture seule de l’architecte, sans modification de configuration.
- **Propriétaire :** architect.
- **État :** Réussi — l’architecte recommande `aria-live="polite"` seul et un `tsconfig` dédié aux tests hérité de la configuration racine.
- **Validation de cadrage :** Validée (autorisation utilisateur du 2026-12-04).

## TASK-002 — Rendre le feedback dynamique accessible
- **Objectif :** annoncer le message exact lorsque la soumission est bloquée, sans doublonner Turnstile.
- **Périmètre :** Tag Helper et composant TypeScript.
- **Entrées :** décision TASK-001.
- **Résultat attendu :** message affiché et annoncé; erreur effacée à la réussite du widget; aucun envoi automatique.
- **Validation :** test unitaire de rendu, test client ciblé et preuve d’accessibilité disponible.
- **Propriétaire :** dev-frontend.
- **État :** À faire.
- **Dépendance :** TASK-001.
- **Validation de cadrage :** Validée — l’autorisation utilisateur du 2026-12-04 couvre l’annonce accessible dans le périmètre listé.

## TASK-003 — Compléter les tests de comportement
- **Objectif :** tester l’apparition et l’effacement du message en plus du refus serveur existant.
- **Périmètre :** tests Web ciblés et `anti-robot.spec.ts` sans scénario POST.
- **Entrées :** TASK-001 et TASK-002.
- **Résultat attendu :** couverture des cas client sans jeton, jeton reçu après erreur et refus serveur.
- **Validation :** tests .NET; test Playwright seulement si l’instance locale autorisée est active; aucun POST métier.
- **Propriétaire :** dev-frontend / qa-validator.
- **État :** À faire.
- **Dépendance :** TASK-002.
- **Validation de cadrage :** Validée — l’autorisation utilisateur du 2026-12-04 couvre les tests ciblés non-POST.

## TASK-004 — Actualiser le README
- **Objectif :** décrire correctement les projets et commandes de tests et clarifier la baseURL Playwright par rapport au profil de lancement.
- **Périmètre :** sections Structure, Playwright, lancement local, compilation et Tests du README Web.
- **Entrées :** commandes de validation effectivement exécutées; configuration de test déjà ciblée en lecture.
- **Résultat attendu :** instructions cohérentes et distinction explicite entre tests .NET, Playwright sans POST et E2E POST.
- **Validation :** revue documentaire sans commande à effet de bord.
- **Propriétaire :** orchestrateur.
- **État :** À faire.
- **Validation de cadrage :** Validée — l’autorisation utilisateur du 2026-12-04 couvre la mise à jour documentaire proposée.

## TASK-005 — Diagnostiquer les tests TypeScript dans l’éditeur
- **Objectif :** faire disparaître le diagnostic `node:crypto` des tests sans typer ou modifier incorrectement le bundle de production.
- **Périmètre :** recommandation architecturale puis, si nécessaire, fichier TypeScript de configuration ciblé autorisé.
- **Entrées :** erreur de diagnostic éditeur et réussite du contrôle CLI ciblé rapportée.
- **Résultat attendu :** configuration de test séparée ou autre solution approuvée; build Vite inchangé.
- **Validation :** `tsc` source + tests et `npm run build`.
- **Propriétaire :** architect / dev-frontend.
- **État :** À faire.
- **Dépendance :** TASK-001.
- **Validation de cadrage :** Validée — changement limité à `tests/tsconfig.json`, conformément à l’avis d’architecture; aucune config runtime.

## TASK-006 — Vérification finale
- **Objectif :** vérifier non-régression et traçabilité.
- **Périmètre :** build Vite, compilation/tests .NET, diagnostics TypeScript, tests navigateur non-POST seulement si l’instance locale adaptée est disponible et autorisée.
- **Résultat attendu :** preuves nommées pour AC-001 à AC-006; tout test non exécuté reste À valider.
- **Validation :** résultats de commandes documentés dans la matrice.
- **Propriétaire :** qa-validator.
- **État :** À faire.
- **Dépendance :** TASK-002 à TASK-005.
- **Validation de cadrage :** Validée — validation .NET, Vite/TypeScript et Playwright non-POST seulement.
