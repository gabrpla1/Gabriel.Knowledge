# Traçabilité — SPEC-20261202-hardening-antirobot

| Critère | Fichiers / symboles | Preuve attendue | État |
| --- | --- | --- | --- |
| AC-01 | `TurnstileVerificationAntiRobot.VerifierAsync` | PREUVE-01 : tests de résultat ciblés réussis. PREUVE-02 : inspection du diff/source; absence de transmission d’objet exception aux journaux constatée. Les tests explicites sans exception couvrent uniquement Key Vault; les autres branches sont étayées par l’inspection de la source et les tests de résultat, sans assertions dédiées des journaux. Aucune validation complète du logging n’est revendiquée. | Validé avec limite de preuve |
| AC-02 | `AntiRobotOptionsValidator.Validate`; `TurnstileVerificationAntiRobot.EvaluerReponse` | PREUVE-01 : tests ciblés réussis. PREUVE-02 : inspection confirme le rejet des noms d’hôte configurés nuls/blancs et le refus explicite d’une réponse hostname vide. | Validé |
| AC-03 | `TurnstileVerificationAntiRobot.ObtenirAdressePublique` / `EstAdressePublique` | PREUVE-01 : tests ciblés réussis. PREUVE-02 : les parenthèses ajoutées servent uniquement au regroupement explicite; aucune plage, aucun opérateur ni comportement n’a été modifié. Le filtrage correspond aux plages énumérées dans les tests; aucune certification exhaustive IANA n’est revendiquée. | Validé pour les plages ciblées |
| AC-04 | `anti-robot.spec.ts` — `Observations`, `protegerLesRequetes` | PREUVE-02 : inspection statique confirme la suppression de `postAttempts` et la conservation de `formPostAttempts`. | Validé par inspection |
| AC-05 | `anti-robot.spec.ts` — E2E-04 et E2E-05 | PREUVE-02 : inspection statique confirme que les deux scénarios restent inconditionnellement `skip`. Aucun E2E, POST navigateur ou appel réseau exécuté. | Validé par inspection; non-exécution confirmée |

## Registre des preuves d’exécution

- **PREUVE-01 — Tests unitaires anti-robot (2026-12-02, après ajout des parenthèses explicites) :** `AntiRobotOptionsValidatorTests` et `TurnstileVerificationAntiRobotTests`, ciblés sur `net10.0`; 112 réussis, 0 échec, 0 ignoré, durée 1,4 s. `BuildProjectReferences=false` a été utilisé car le serveur Web actif verrouillait la DLL de référence. Une première tentative de build complet a échoué avec MSB3027/MSB3021 en raison de ce verrouillage.
- **PREUVE-02 — Inspection statique finale et diagnostics IDE ciblés (2026-12-02) :** `postAttempts` est absent et `formPostAttempts` conservé; E2E-04/-05 restent inconditionnellement `skip`. Les diagnostics IDE ciblés ne signalent aucune erreur dans `TurnstileVerificationAntiRobot.cs` après le changement de parenthèses. Aucun E2E, POST, test navigateur ou appel réseau n’a été lancé.
- **Limites :** PREUVE-01 ne remplace pas un build complet; la première tentative de build complet reste bloquée par MSB3027/MSB3021 et le verrouillage de DLL du serveur Web. Les tests explicites sans exception couvrent uniquement Key Vault; les autres branches sont étayées par l’inspection de la source et les tests de résultat, sans assertions dédiées des journaux. Aucune validation complète du logging n’est revendiquée. AC-03 ne couvre que les plages ciblées, sans certification exhaustive IANA. E2E-04/-05 restent inconditionnellement `skip`; aucun E2E, POST, test navigateur ou appel réseau n’a été exécuté.

## Gate de cadrage

- **TASK-01 :** Validation de cadrage Validée.
- **Preuve :** réponse utilisateur « ok » du 2026-12-02 après présentation du périmètre et des risques.
- **Exécution :** Réussie dans le périmètre ciblé; voir PREUVE-01 et PREUVE-02. Le build complet demeure bloqué par le verrouillage de DLL et aucune validation E2E n’est revendiquée.
