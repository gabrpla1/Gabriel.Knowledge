# Tâches — SPEC-20261210-antirobot-shared-component-cleanup

## TASK-001 — Valider le cadrage AntiRobot et nettoyage

- **Objectif :** confirmer le déplacement des deux contrats AntiRobot et la suppression conditionnelle des dossiers vides ciblés.
- **Périmètre :** deux fichiers Application AntiRobot, références de namespace directes, anciens dossiers vides nommés dans la SPEC.
- **Entrées :** demande utilisateur; inventaire ciblé; décision SharedComponents précédente; revue architecturale à obtenir.
- **Résultat attendu :** décision documentée, aucune ambiguïté sur l’exclusion du comportement et de la configuration.
- **Validation :** confirmation utilisateur « oui » du périmètre; revue architecte lecture seule favorable; preuve P-01.
- **Propriétaire :** orchestrateur.
- **État d’exécution :** Réussi.
- **Validation de cadrage :** Validée — l’utilisateur a confirmé le périmètre annoncé.
- **Preuve :** P-01 dans `traceability.md`, incluant la vacuité initiale observée des dossiers et la revue architecte.

## TASK-002 — Déplacer le contrat AntiRobot et nettoyer les dossiers vides

- **Objectif :** placer le port et son résultat sous SharedComponents, aligner les consommateurs et supprimer les répertoires legacy vides ciblés.
- **Périmètre :** Application/AntiRobot, consommateurs C# dans Application/Infrastructure/Web/tests, suppression des seuls répertoires explicitement nommés et vérifiés vides.
- **Entrées :** TASK-001 validée et P-01.
- **Résultat attendu :** namespace `Application.SharedComponents.AntiRobot`, références compilables, anciens répertoires ciblés absents.
- **Validation :** tests Web.Tests et tests AntiRobot disponibles; compilation; recherche d’ancien namespace; vérification des dossiers; revue du diff.
- **Propriétaire :** dev-backend.
- **État d’exécution :** À faire.
- **Validation de cadrage :** Validée par TASK-001/P-01.
- **Preuve attendue :** P-02 dans `traceability.md`.

## Gate

La gate TASK-001 est satisfaite. Aucune modification de configuration, projet, solution ou comportement n’est autorisée dans TASK-002.
