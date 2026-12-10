# Tâches — SPEC-20261210-application-feature-organization

## TASK-001 — Cadrer l’organisation feature-first

- **Objectif :** confirmer la structure cible, le renommage public et les exclusions avant toute modification.
- **Périmètre :** Application, tests associés, références directes dans Web/Infrastructure; aucun changement au comportement ou à la configuration.
- **Entrées :** SPEC-20261210; convention observée dans Misa.Demande.Application.Features; autorisation explicite utilisateur.
- **Résultat attendu :** décision validée sur les chemins des slices et les noms command/handler/result.
- **Validation :** revue d’architecture lecture seule; inventaire complet des références; absence d’impact sur les contrats externes.
- **Propriétaire :** orchestrateur.
- **État d’exécution :** Réussi.
- **Validation de cadrage :** Validée — l’utilisateur a confirmé le lot; la structure suit le pattern observé; revue d’architecture recommande de préserver le contrat antivirus consommé par Infrastructure.
- **Preuve de cadrage :** P-01 dans `traceability.md`.

## TASK-002 — Réorganiser et renommer les slices

- **Objectif :** appliquer la structure feature-first validée et aligner la commande d’envoi sur le nom demandé.
- **Périmètre :** fichiers C# du cas d’usage Demandes et du cas d’usage Attachment; tests associés; références directes dans Web et tests. Préserver `IAntivirusScanner`, `AntivirusScanResult`, `AntivirusScanVerdict` et leurs namespaces pour Infrastructure. Aucun changement de code de production antivirus, `.csproj`, solution, configuration, contrat API/WCF ou logique métier.
- **Entrées :** SPEC-20261210, TASK-001 avec cadrage Validé, preuve P-01.
- **Résultat attendu :** slices de cas d’usage placées sous `Application/Features`; commande `SendDemandeInformationGeneraleCommand`; tests miroirs; références compilables.
- **Validation :** TDD/refactor vérifié par tests existants; build des projets Application, Application.Tests, Infrastructure, Web.Tests; recherche de l’ancien identifiant.
- **Propriétaire :** orchestrateur / implémentation backend.
- **État d’exécution :** Réussi.
- **Validation de cadrage :** Validée par TASK-001/P-01.
- **Preuve :** P-02 dans `traceability.md` — slices et tests déplacés/renommés, aucun ancien type/namespace trouvé, tests Application 13/13 et Web 270/270; compilation des dépendances réussie.

## Gate d’implémentation

Gate satisfaite : TASK-001/P-01 a validé le cadrage avant implémentation; TASK-002 est vérifiée par P-02. Le contrat antivirus public et le code Infrastructure sont restés inchangés. Toute extension de périmètre, particulièrement vers AntiRobot, Traductions, Domain ou configuration, nécessite une nouvelle autorisation.
