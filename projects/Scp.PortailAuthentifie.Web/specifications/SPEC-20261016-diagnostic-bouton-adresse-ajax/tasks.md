# Tâches — SPEC-20261016-diagnostic-bouton-adresse-ajax

**Statut global :** À valider  
**Projet :** scp-portail-authentifie  
**Owner :** orchestrator

## TASK-001 — Diagnostiquer la perte du comportement du bouton après sanitisation

- **Objectif :** établir la cause observable et cadrer un parcours sûr pour le bouton adresse du fragment AJAX.
- **Périmètre :** lecture ciblée du flux AJAX, du fragment d’employé, du contrôle partagé, de `safeHtml()` et du JavaScript statique associé. Aucun changement de code.
- **Entrées :** HTML fourni par l’utilisateur et fichiers applicatifs autorisés par le manifeste.
- **Résultat attendu :** cause racine probable, limites de la preuve statique, option sûre et validations restantes documentées.
- **Validation :** inspection des attributs/balises retirés, du point d’injection AJAX et des handlers disponibles ; confirmation utilisateur du périmètre de lecture et de documentation.
- **Propriétaire :** orchestrator.
- **État d’exécution :** Réussi — diagnostic statique seulement.
- **Validation de cadrage :** Validée pour le diagnostic/documentation uniquement (accord utilisateur « Ok » du 2026-10-16).
- **Preuve :** P-001 dans `specification.md`.

## TASK-002 — Implémenter et vérifier le parcours adresse statique

- **Objectif :** permettre l’ouverture de la fenêtre d’adresse après injection AJAX sans exécuter de contenu du fragment.
- **Périmètre :** non autorisé dans la session actuelle ; fichiers de code/tests à confirmer après nouvelle autorisation explicite.
- **Entrées :** AC-001 à AC-005, SC-001 à SC-003 et décision de conserver `safeHtml()` strict.
- **Résultat attendu :** handler délégué statique, dépendances/init fenêtre disponibles après insertion, sans modification de l’allowlist.
- **Validation :** test rouge/vert, test navigateur du clic et revue sécurité ; produire P-002 et P-003.
- **Propriétaire :** à déterminer après autorisation.
- **État d’exécution :** À faire — bloquée par absence d’autorisation d’implémentation.
- **Validation de cadrage :** À valider.
- **Preuve attendue :** P-002 et P-003.
