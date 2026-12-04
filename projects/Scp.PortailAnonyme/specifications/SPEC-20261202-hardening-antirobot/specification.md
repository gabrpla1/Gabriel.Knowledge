# SPEC-20261202-hardening-antirobot

**État :** Revue — validation ciblée terminée; portée et limites documentées.  
**Projet :** Scp.PortailAnonyme  
**Périmètre :** durcissement ciblé de la vérification Turnstile et simplification d’un test Playwright.

## Contexte

La revue statique a relevé des erreurs de validation d’hôte, la transmission d’exceptions aux journaux, des adresses IP hors des plages ciblées et un compteur Playwright global inutilisé. La validation ciblée du 2026-12-02 a couvert les comportements demandés par les tests unitaires et l’inspection statique; elle ne constitue pas une validation exhaustive des journaux, des plages IANA ou de l’intégration réelle.

Les E2E-04 et E2E-05 restent inconditionnellement désactivés. Aucun E2E, POST navigateur ou appel réseau n’a été exécuté dans cette validation.

## Vocabulaire

| Terme | Définition | Statut |
| --- | --- | --- |
| Hôte autorisé | Nom d’hôte non vide attendu dans une réponse `siteverify` en mode réel. | Confirmé |
| Adresse IP publique | Adresse transmise à `siteverify` uniquement si elle n’appartient pas aux plages non globales couvertes par les tests. | Confirmé pour les cas de test ciblés |
| Mode test via clé résolue du Key Vault | Configuration où une référence Key Vault fournit une clé de site de test. | À valider, hors périmètre de cette TASK |

## Critères d’acceptation

- **AC-01 :** les erreurs de lecture du secret et les erreurs réseau/temporisation/JSON ne transmettent pas d’objet exception aux journaux; les résultats fonctionnels restent inchangés. La preuve obtenue comporte une vérification explicite pour Key Vault; les autres branches sont étayées par inspection et tests de résultat, sans assertions dédiées des journaux.
- **AC-02 :** le validateur rejette les noms d’hôte configurés nuls, vides ou blancs; le vérificateur refuse également une réponse `siteverify` dont l’hôte est nul, vide ou blanc, même si les options sont construites sans validateur.
- **AC-03 :** les plages CGNAT et non globales déjà énumérées dans les tests ne sont pas transmises dans `remoteip`; les adresses globales de contrôle continuent d’être transmises.
- **AC-04 :** le compteur global `postAttempts`, sans assertion ni consommateur, est supprimé; l’observation des POST du formulaire est conservée.
- **AC-05 :** les scénarios E2E-04 et E2E-05 demeurent désactivés et aucun POST navigateur n’est exécuté dans cette tâche.

## TASK de cadrage — TASK-01

- **Objectif :** appliquer AC-01 à AC-05 au code anti-robot ciblé.
- **Périmètre autorisé :**
  - `Misa.PortailAnonyme.Infrastructure/AntiRobot/TurnstileVerificationAntiRobot.cs`
  - `Misa.PortailAnonyme.Infrastructure/AntiRobot/AntiRobotOptionsValidator.cs`
  - `Misa.PortailAnonyme.Web.Tests/AntiRobot/TurnstileVerificationAntiRobotTests.cs`
  - `Misa.PortailAnonyme.Web.Tests/AntiRobot/AntiRobotOptionsValidatorTests.cs`
  - `Misa.PortailAnonyme.Web/tests/anti-robot.spec.ts`
- **Entrées :** constats de la revue statique et tests unitaires existants ciblant ces comportements.
- **Résultat attendu :** correctifs minimaux, cohérents avec les conventions du projet, et tests unitaires ciblés verts.
- **Validation :** exécuter uniquement les tests unitaires anti-robot concernés; vérifier statiquement que les deux E2E restent désactivés et que `postAttempts` n’existe plus. Aucun test d’interface, serveur, POST, appel réseau, configuration ou secret.
- **Propriétaire :** dev-backend (C#) et dev-frontend (TypeScript), validation par qa-validator.
- **État d’exécution :** Réussi — validation ciblée du 2026-12-02; limites ci-dessous.
- **Validation de cadrage :** Validée.
- **Preuve de cadrage :** approbation explicite de l’utilisateur « ok » du 2026-12-02 après présentation du périmètre et des risques.
- **Preuves d’exécution :**
  - **PREUVE-01 — Tests unitaires anti-robot (2026-12-02, après ajout des parenthèses explicites) :** `AntiRobotOptionsValidatorTests` et `TurnstileVerificationAntiRobotTests`, ciblés sur `net10.0`; 112 réussis, 0 échec, 0 ignoré, en 1,4 s. Exécution avec `BuildProjectReferences=false`, car le serveur Web actif verrouillait la DLL de référence. Une première tentative de build complet a échoué avec MSB3027/MSB3021 en raison de ce verrouillage; le build complet reste donc bloqué et n’est pas déclaré validé.
  - **PREUVE-02 — Inspection statique finale et diagnostics IDE ciblés (2026-12-02) :** le filtrage IP utilise des parenthèses pour un regroupement explicite uniquement; aucune plage, aucun opérateur ni comportement n’a été modifié. `postAttempts` est absent et `formPostAttempts` est conservé; E2E-04/-05 restent inconditionnellement `skip`. Les diagnostics IDE ciblés ne signalent aucune erreur dans `TurnstileVerificationAntiRobot.cs` après ce changement. Aucun E2E, POST, test navigateur ou appel réseau n’a été lancé.
- **Limites de validation :** les tests explicites vérifiant l’absence d’exception dans les journaux couvrent uniquement Key Vault; les autres branches sont étayées par l’inspection de la source et les tests de résultat, sans assertions dédiées des journaux. Aucune validation complète du logging n’est revendiquée. Le filtrage IP n’est attesté que pour les plages ciblées par les tests, sans certification exhaustive IANA. La première tentative de build complet reste bloquée par le verrouillage de DLL du processus Web. Aucun E2E, POST, test navigateur ou appel réseau n’a été exécuté; aucun succès global ou exhaustif n’est revendiqué.

## Hors périmètre et risques

- La cohérence du mode test quand une référence Key Vault résout une clé de site de test reste à valider; aucune modification de cette architecture n’est autorisée par cette TASK.
- Aucune configuration sensible, dépendance de build, fichier hors liste ou intégration réelle Cloudflare/CRM n’est touché.
- Les règles de filtrage IP sont limitées aux plages et contrôles définis par les tests ciblés; elles ne constituent pas une certification exhaustive des registres IANA.
