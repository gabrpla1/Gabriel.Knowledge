# Traçabilité — SPEC-20261210-antirobot-shared-component-cleanup

**État :** Cadrage validé; implémentation à commencer.

## Preuves

- **P-01 — Inventaire et validation du périmètre (2026-12-10) :** `Application/AntiRobot` ne contient que `IVerificationAntiRobot` et `ResultatVerificationAntiRobot`; les usages Application/Infrastructure/Web/tests ont été inventoriés. Les anciens dossiers Application Attachments, Traductions et Demandes, ainsi que Tests Attachments et Demandes, ont été observés vides. Revue architecte favorable au déplacement des deux contrats seuls sous SharedComponents, avec implémentation et DI conservées dans Infrastructure et filtres dans Web. L’utilisateur a explicitement validé le déplacement et le nettoyage conditionnel. Écart de processus : l’agent de revue signale avoir ouvert une note d’architecture adjacente hors de la liste de lecture autorisée; elle n’a pas été utilisée comme preuve, aucun fichier n’a été modifié. Aucun changement de comportement/configuration autorisé.
- **P-02 — Déplacement, suppression conditionnelle, build/tests :** à produire après TASK-002.

| ID | Exigence / tâche | Code ou symbole | Test/contrôle | Preuve | Statut |
|---|---|---|---|---|---|
| TASK-001 | Valider le cadrage | Deux contrats AntiRobot et anciens dossiers ciblés | Confirmation utilisateur + inventaire | P-01 | Réussi |
| TASK-002 | Déplacer les contrats et supprimer dossiers vides | `SharedComponents.AntiRobot` | Recherche, tests/build, revue diff | P-02 à produire | À faire |
| AC-001 / INV-001 | Contrats sous SharedComponents; plus d’ancien namespace | `IVerificationAntiRobot`, `ResultatVerificationAntiRobot` | Structure et grep ciblé | P-02 | À valider |
| AC-002 / INV-002 | Références compilent et comportement reste inchangé | Web/Infrastructure/tests | Tests/build | P-02 | À valider |
| AC-003 / INV-003 | Seuls les dossiers vides ciblés sont retirés | Répertoires legacy listés | Vérification physique | P-02 | À valider |
| AC-004 / INV-004 | Pas de changement projet/configuration | Diff | Revue | P-02 | À valider |
