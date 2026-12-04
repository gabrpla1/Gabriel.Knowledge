# Tâches — SPEC-20261117

## TASK-001 — Documenter Redis et la gestion des sessions

- **Objectif :** fournir aux développeurs Web un guide pratique pour utiliser Redis, les sessions ASP.NET Core et le cache distribué.
- **Périmètre :** guide final dans `Misa.Phase02/Docs/Demande/docs/08-ArchitectureLogicielle/PortailAnonyme`. Ne modifier aucun code ni configuration.
- **Entrées :** besoin utilisateur, exemples d’intégration Redis/session pertinents et structure pédagogique fournie par l’utilisateur.
- **Résultat attendu :** guide avec démarche, snippets génériques, bonnes pratiques, tests, expiration et précautions d’exploitation; sans comparaison historique ni lien vers plan, branche ou fichiers de code.
- **Validation :** vérifier la présence des sections d’usage, l’absence des références interdites, l’absence de secret/valeur d’environnement et la validité Markdown.
- **Propriétaire :** orchestrateur.
- **État d’exécution :** Réussi.
- **Validation de cadrage :** Validée.
- **Preuve de cadrage :** autorisation explicite de l’utilisateur, confirmée le 2026-11-17, couvrant les lectures ciblées, la mise à jour des deux préfixes de routage, la création des artefacts SDD et la documentation demandée.

### Dépendances / limites

- La validation est documentaire et statique; aucune exécution du site n’a été réalisée.
- La documentation est publiée dans la navigation de la section via le fichier `.pages`.
