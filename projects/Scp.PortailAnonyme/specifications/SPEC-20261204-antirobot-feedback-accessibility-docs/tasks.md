# Tâches — SPEC-20261204-antirobot-feedback-accessibility-docs

État global : **À faire**

## TASK-001 — Cadrage et gate d’implémentation

- **Objectif :** cadrer l’accessibilité du feedback, la couverture de tests et les mises à jour README/TypeScript.
- **Périmètre :** SPEC `SPEC-20261204-antirobot-feedback-accessibility-docs`; aucun changement applicatif dans cette tâche.
- **Entrées :** revue anti-robot précédente; autorisation utilisateur « oui » du 2026-12-04; 265 tests .NET réussis; Playwright bloqués avant navigation par absence d’écoute locale.
- **Résultat attendu :** AC, tâches, preuves et risques documentés; détails techniques inconnus maintenus `À valider`.
- **Validation :** accord explicite de l’utilisateur couvrant la SPEC et le périmètre de changements proposé.
- **Propriétaire :** orchestrateur.
- **État d’exécution :** Réussi.
- **Validation de cadrage :** Validée.
- **Preuve :** réponse utilisateur « oui » le 2026-12-04, après présentation du périmètre comprenant SPEC et mise en œuvre.

## TASK-002 — Vérifier l’annonce accessible et le callback

- **Objectif :** confirmer le comportement accessible et le test de callback déjà présents, sans dupliquer l’implémentation.
- **Périmètre :** Tag Helper, TypeScript associé et tests de rendu/client en lecture/validation; aucun changement de code anticipé.
- **Entrées :** AC-001, AC-002, AC-003; markup actuel `span.text-danger` et focus du widget.
- **Résultat attendu :** erreur annoncée une seule fois; clavier/focus cohérents; effacement au succès du widget; aucun envoi automatique. Les validations navigateur dépendent d’une instance recompilée.
- **Validation :** test rendu/attributs, scénario du callback, revue du comportement accessible; tests .NET concernés.
- **Propriétaire :** dev-frontend avec avis architecte si impact structurel.
- **État d’exécution :** À valider.
- **Validation de cadrage :** Validée.

## TASK-003 — Fournir une commande TypeScript explicite

- **Objectif :** fournir une vérification d’éditeur correcte pour les tests Playwright.
- **Périmètre :** `Misa.PortailAnonyme.Web/package.json` seulement; les deux fichiers `tsconfig.json` restent inchangés.
- **Entrées :** AC-007 et diagnostic d’éditeur `node:crypto` absent alors que la vérification CLI dédiée avait réussi.
- **Résultat attendu :** tests inclus dans un contexte TypeScript avec types Node, sans élargir l’entrée Vite des assets.
- **Validation :** avis architecte avant édition; vérification TypeScript des assets et tests; build Vite.
- **Propriétaire :** architecte (avis), puis dev-frontend si approuvé.
- **État d’exécution :** Réussi.
- **Validation de cadrage :** Validée.
- **Décision technique :** conserver les deux `tsconfig.json`; l’architecte recommande un script dédié `typecheck` exécutant les deux projets TS. La vérification a confirmé que les types des tests Playwright se résolvent.
- **Preuve :** `npm run typecheck` a terminé sans diagnostic d’erreur.

## TASK-004 — Mettre à jour le README

- **Objectif :** refléter la structure actuelle des tests et lever l’ambiguïté sur l’URL Playwright.
- **Périmètre :** `Misa.PortailAnonyme.Web/README.md` seulement.
- **Entrées :** AC-006; solution, trois projets de tests .NET, configuration Playwright et URL de profil local déjà observées.
- **Résultat attendu :** liste complète des projets de test, séparation claire .NET/Playwright et instruction sûre pour les scénarios POST.
- **Validation :** vérifier chaque commande et port par rapport aux fichiers non sensibles concernés; ne lancer aucun POST.
- **Propriétaire :** orchestrateur — réassignation à valider si une équipe documentaire est requise.
- **État d’exécution :** Réussi.
- **Validation de cadrage :** Validée.
- **Preuve :** README relu après modification; les trois projets .NET, la base URL Playwright et les ports du profil local concordent avec les fichiers ciblés.

## TASK-005 — Vérification et revue finale

- **Objectif :** prouver les critères d’acceptation et consigner les limites.
- **Périmètre :** tests .NET; TypeScript/build Vite; scénarios Playwright non-POST uniquement lorsque l’application locale est effectivement disponible; revue lecture seule.
- **Entrées :** AC-001 à AC-008 et modifications acceptées.
- **Résultat attendu :** preuves nommées par AC; statuts ouverts conservés si application indisponible ou preuve insuffisante.
- **Validation :** `dotnet test` de la solution; vérification TypeScript; `npm run build`; Playwright non-POST uniquement. Aucun E2E-04/E2E-05.
- **Propriétaire :** qa-validator.
- **État d’exécution :** Bloqué.
- **Validation de cadrage :** À valider.
- **Preuve :** exécution Debug de la solution bloquée par le fichier Web DLL/exécutable utilisé par `Misa.PortailAnonyme.Web (26724)`; Web.Tests exécuté sans build avant le changement de message : 260 réussis. Une tentative de build ciblée après le changement a été bloquée par le même verrou. Playwright a échoué avant les scénarios utiles, car l’instance active ne rend pas `aria-live="polite"`. Aucun POST métier n’a été exécuté.

## TASK-006 — Ajuster le libellé RTMP052

- **Objectif :** remplacer le message de champ obligatoire par une consigne d’action claire, en français et en anglais.
- **Périmètre :** entrée RTMP052 de `MockFoundationTranslationApiClient.cs`, tests anti-robot ciblés et mention du message dans la SPEC existante.
- **Entrées :** formulation approuvée par l’utilisateur : « Veuillez compléter la vérification anti-robot pour envoyer votre demande. »
- **Résultat attendu :** même texte rendu côté serveur/client, traduction anglaise correspondante et assertions synchronisées.
- **Validation :** diagnostics C#/TypeScript, tests ciblés de traduction et Tag Helper, puis recherche ciblée de l’ancien texte.
- **Propriétaire :** dev-backend et dev-frontend selon les fichiers.
- **État d’exécution :** À valider.
- **Validation de cadrage :** Validée par « ok » de l’utilisateur le 2026-12-04.
- **Preuve actuelle :** anciens libellés absents des fichiers de tests et TypeScript vérifiés; aucun diagnostic d’éditeur. Les tests ciblés n’ont pas pu être construits, car le processus Web actif verrouille les assemblies.

## Gate

La gate de cadrage TASK-001 et la TASK-006 sont couvertes par l’approbation utilisateur. Les TASK-003 et TASK-004 sont réussies. TASK-002 reste à valider avec une instance reconstruite et une revue lecteur d’écran. TASK-005 est bloquée par le processus Web actif; TASK-006 attend des tests ciblés après libération des assemblies. Aucun statut ouvert n’est converti en succès.
