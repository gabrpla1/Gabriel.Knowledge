# Tâches — SPEC-20261202-hardening-antirobot

État global : Validation ciblée terminée; limites de couverture et build consignées.

## TASK-01 — Durcir les contrôles anti-robot ciblés

- **Objectif :** satisfaire AC-01 à AC-05 de la SPEC.
- **Périmètre :** les cinq fichiers listés dans la TASK-01 de cadrage de `specification.md`.
- **Entrées :** implémentation et tests anti-robot existants.
- **Résultat attendu :** journaux sans objets exception, validation défensive des hôtes, exclusion des adresses non globales ciblées, suppression du compteur Playwright inutilisé.
- **Validation :** exécuter les tests unitaires ciblés des options et du vérificateur; contrôler que E2E-04/E2E-05 restent inconditionnellement ignorés et qu’aucun test réseau/POST n’a été exécuté.
- **Propriétaire :** dev-backend pour C#; dev-frontend pour TypeScript; qa-validator pour la vérification.
- **État :** Réussi — validation ciblée du 2026-12-02, sans prétention de validation exhaustive.
- **Validation de cadrage :** Validée.
- **Preuve de cadrage :** approbation explicite de l’utilisateur « ok » du 2026-12-02 après présentation du périmètre et des risques.
- **Preuves d’exécution :**
  - **PREUVE-01 — Tests unitaires anti-robot (2026-12-02, après ajout des parenthèses explicites) :** `AntiRobotOptionsValidatorTests` et `TurnstileVerificationAntiRobotTests`, ciblés sur `net10.0`; 112 réussis, 0 échec, 0 ignoré, durée 1,4 s. `BuildProjectReferences=false` a été utilisé car le serveur Web actif verrouillait la DLL de référence. Une première tentative de build complet a échoué avec MSB3027/MSB3021 en raison de ce verrouillage; elle reste une limite et le build complet n’est pas déclaré validé.
  - **PREUVE-02 — Inspection statique finale et diagnostics IDE ciblés (2026-12-02) :** les parenthèses du filtrage IP servent uniquement au regroupement explicite; aucune plage, aucun opérateur ni comportement n’a été modifié. `postAttempts` est absent et `formPostAttempts` conservé; E2E-04/-05 restent inconditionnellement `skip`. Aucun diagnostic IDE dans `TurnstileVerificationAntiRobot.cs` après ce changement. Aucun E2E, POST, test navigateur ou appel réseau n’a été lancé.
- **Limites / non exécuté :** seuls les tests explicites sans exception couvrent Key Vault; les autres branches sont étayées par l’inspection de la source et les tests de résultat, sans assertions dédiées des journaux. Aucune validation complète du logging ni certification exhaustive IANA n’est revendiquée. La première tentative de build complet demeure bloquée par le verrouillage de DLL du serveur Web. Aucun E2E, POST, test navigateur ou appel réseau n’a été exécuté.
