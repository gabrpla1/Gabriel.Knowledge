# Tâches — durcissement anti-robot

## TASK-01 — Cadrage

- Objectif : préparer les corrections de validation, confidentialité réseau et journalisation.
- Périmètre : code anti-robot concerné, tests associés et présent paquet documentaire ; aucune configuration sensible.
- Entrées : revue statique et autorisation explicite de l'utilisateur du 1 décembre 2026.
- Résultat attendu : critères d'acceptation et tests ciblés sans secret ; maintien de l'envoi facultatif d'une adresse admissible.
- Validation : cohérence avec la demande et les exclusions ; preuves d'exécution des tests requises avant clôture.
- Propriétaire : orchestrateur.
- État : À faire.
- Validation de cadrage : Validée.
- Preuve : autorisation explicite de l'utilisateur du 1 décembre 2026 pour les trois corrections, les tests et le cadrage ; routage et exclusions contrôlés, chemin documentaire vérifié sans jonction.

## TASK-02 — Tests et implémentation

- Objectif : satisfaire AC-01 à AC-04 sans régression.
- Périmètre : validateur des options, vérification Turnstile et tests associés.
- Entrées : spécification, revue et TASK-01 validée.
- Résultat attendu : corrections minimales et tests ciblés.
- Validation : test rouge, implémentation, test vert, non-régression et revue sécurité.
- Propriétaire : dev-backend.
- État : Bloqué.
- Validation de cadrage : À valider.

## Reprise

- Les tests ciblés ont été ajoutés dans le fichier de tests Turnstile existant ; le code de production reste inchangé.
- Diagnostic éditeur du fichier modifié : aucune erreur signalée.
- Preuve rouge : absente ; aucun outil d'exécution de commande n'est accessible à l'orchestrateur.
- Prochain pas : exécuter les tests ciblés, consigner le résultat sans données sensibles, puis déléguer les corrections et vérifier les tests verts.