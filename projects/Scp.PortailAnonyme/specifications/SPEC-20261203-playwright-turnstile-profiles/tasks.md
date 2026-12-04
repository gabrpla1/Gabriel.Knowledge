# Tâches — SPEC-20261203-playwright-turnstile-profiles

## TASK-00 — Cadrage de l’exception de profil de test

- **Objectif :** décider si un en-tête de test peut sélectionner la clé publique de rendu par scénario, uniquement en `Development`.
- **Périmètre :** cette SPEC et sa relation avec `INV-04` de `SPEC-20261127-antirobot-turnstile-formulaires`.
- **Entrées :** besoin utilisateur; implémentation actuelle du Tag Helper et du mode test; invariant existant `INV-04`.
- **Résultat attendu :** décision explicite sur une exception de rendu limitée à `Development`, sans modification du mode ou du secret serveur.
- **Validation :** confirmation humaine de l’exception; mise à jour de la traçabilité documentaire applicable.
- **Propriétaire :** utilisateur / architecture.
- **État d’exécution :** Réussi.
- **Validation de cadrage :** Validée.
- **Preuve :** message utilisateur du 2026-12-03 confirmant le périmètre Development/CRM Unitaire, suivi de l’autorisation explicite « ok » au lot documentaire et à la création de données de test.

## TASK-01 — Sélecteur de profil fermé côté serveur

- **Objectif :** rendre au widget la clé publique correspondant au profil Playwright demandé, uniquement en `Development`.
- **Périmètre :** `ClesTestTurnstile`, `AntiRobotTagHelper`, tests unitaires associés; aucune configuration.
- **Entrées :** TASK-00 validée; mapping des cinq profils du README.
- **Résultat attendu :** les cinq profils descriptifs sont allowlistés; sélection permise seulement en `Development` lorsque le mode test est déjà actif au démarrage; profil inconnu ou condition non satisfaite → fournisseur existant.
- **Validation :** TDD rouge puis vert; tests unitaires couvrant chaque profil, valeur inconnue, mode inactif et environnement non autorisé.
- **Propriétaire :** dev-backend.
- **Dépendance :** TASK-00.
- **État d’exécution :** À valider.
- **Validation de cadrage :** Validée — autorisation utilisateur de poursuivre le lot confirmée le 2026-12-03.
- **Preuve :** 56 tests unitaires ciblés réussis; la preuve TDD rouge initiale reste absente, donc la tâche n’est pas déclarée réussie.

## TASK-02 — Scénarios Playwright sans POST

- **Objectif :** demander les profils par scénario et vérifier le rendu/état du widget sans soumettre le formulaire; le header ne doit être envoyé qu’à l’origine de l’application.
- **Périmètre :** `tests/anti-robot.spec.ts`; aucun test de soumission réelle.
- **Entrées :** TASK-01 validée.
- **Résultat attendu :** couverture des profils visibles et invisibles sans POST; défi interactif explicitement manuel; E2E-04/-05 restent exclus de cette TASK et sont couverts par TASK-04.
- **Validation :** inspection statique et, si autorisé, Playwright contre l’instance locale identifiée.
- **Propriétaire :** dev-frontend / qa-validator.
- **Dépendance :** TASK-01.
- **État d’exécution :** Réussi.
- **Validation de cadrage :** Validée — autorisation utilisateur de poursuivre le lot confirmée le 2026-12-03.
- **Preuve :** `npm test -- --grep @anti-robot --grep-invert 'E2E-04|E2E-05'` — 8 scénarios réussis; les scénarios widget vérifient l’absence de POST métier. Les deux E2E ont été exclus explicitement de ce run non-POST, ils ne sont pas ignorés par défaut.

## TASK-03 — Documentation locale

- **Objectif :** expliquer la sélection des profils, la restriction Development/test, le sitekey fourni par le mécanisme existant hors Development et les conditions des scénarios E2E.
- **Périmètre :** README Web uniquement; aucune configuration locale modifiée.
- **Entrées :** décision TASK-00 et implémentation TASK-01/02/04.
- **Résultat attendu :** procédure reproductible sans divulgation ni changement de secret.
- **Validation :** revue des instructions et concordance avec le code.
- **Propriétaire :** dev-frontend.
- **Dépendance :** TASK-01, TASK-02 et TASK-04.
- **État d’exécution :** Réussi.
- **Validation de cadrage :** Validée — autorisation utilisateur de poursuivre le lot confirmée le 2026-12-03.
- **Preuve :** diff du README relu et comparé au mapping, aux gardes serveur et aux commandes Playwright; aucune configuration n’a été modifiée dans cette tâche.

## TASK-04 — Refus E2E-04/-05 en Development avec CRM Unitaire

- **Objectif :** simplifier les deux POST de contrôle, vérifier leur refus serveur et documenter leur exécution intégrée à la suite locale `Development`.
- **Périmètre :** scénarios E2E-04/-05 de `tests/anti-robot.spec.ts`; aucun autre POST métier.
- **Entrées :** TASK-00 validée; `Development`; mode test actif au démarrage; connexion de Development au CRM `Unitaire` confirmée par l’utilisateur le 2026-12-03.
- **Résultat attendu :** aucun flag CRM; précontrôle d’origine loopback et du profil `VisibleSuccess`; E2E-04 envoie un jeton absent et E2E-05 un jeton supérieur à la limite serveur de 2048 caractères; l’antiforgery est conservé et les deux réponses montrent le refus avant traitement métier.
- **Validation :** vérification statique que seuls ces deux tests autorisent un POST unique vers le formulaire; découverte Playwright; tests non-E2E; exécution E2E contre l’instance locale `Development`/CRM `Unitaire` après résolution du précédent échec E2E-05.
- **Propriétaire :** dev-frontend / qa-validator.
- **Dépendance :** TASK-01 et TASK-02 (réutilisation des helpers Playwright et modification séquencée du même fichier de scénarios).
- **État d’exécution :** À valider.
- **Validation de cadrage :** Validée — cible et garde-fous confirmés; autorisation utilisateur d’exécuter les deux E2E accordée, avec suspension de toute relance jusqu’à la vérification de l’ancien POST.
- **Preuve :** l’ancienne E2E-04 a réussi; l’ancienne E2E-05 a échoué après POST car la réponse ne contenait pas le message attendu. Les nouveaux tests découvrent bien deux cas Playwright; diagnostic TypeScript sans erreur; 8 scénarios sans POST réussis avec le filtre explicite.
- **Blocage :** un enregistrement synthétique peut provenir de l’ancienne E2E-05. Vérifier le CRM Unitaire avec le marqueur `Example company E2E` et nettoyer tout résultat correspondant avant toute nouvelle exécution des deux tests.
