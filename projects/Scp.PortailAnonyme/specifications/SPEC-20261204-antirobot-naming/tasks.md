# Tâches — SPEC-20261204-antirobot-naming

État global : À valider — implémentation et tests réussis; contrôle final du périmètre Git limité par des changements préexistants mêlés.

## TASK-01 — Harmoniser les identifiants techniques anti-robot

- **Objectif :** satisfaire AC-01 à AC-05 de `specification.md` par des renommages cohérents, sans changement de comportement.
- **Périmètre :** composants techniques anti-robot accessibles dans l’Infrastructure et le Web, inscriptions DI nécessaires, références du formulaire, TypeScript source, styles internes et tests associés; exclusions détaillées dans la SPEC.
- **Entrées :** audit en lecture seule du 2026-12-04, table de renommages de la SPEC et documents mémoire anti-robot ciblés.
- **Résultat attendu :** identifiants techniques accessibles en anglais, identifiants métier en français, aucun contrat externe ni comportement modifié.
- **Validation :** compilation/diagnostics; tests unitaires anti-robot pertinents; recherche ciblée d’anciens identifiants; revue du diff; aucun Playwright E2E/POST métier ni appel externe.
- **Propriétaire :** dev-backend (C# Infrastructure/Web) et dev-frontend (TypeScript/styles/Playwright), qa-validator pour la vérification.
- **État d’exécution :** À valider — compilation réussie et 270 tests réussis; AC-05 reste ouvert faute de pouvoir attribuer tous les changements Git préexistants.
- **Validation de cadrage :** Validée.
- **Preuve de cadrage :** approbation explicite de l’utilisateur « ok, tu peux ajuster » du 2026-12-04 après présentation du périmètre et des renommages proposés.
- **PREUVE-01 :** `dotnet test Misa.PortailAnonyme.Web.Tests.csproj --no-restore --verbosity minimal -p:BaseOutputPath=$env:TEMP/PortailAnonyme-build-isolated/` — build réussi; net10.0 : 270 tests réussis, 0 échec, 0 ignoré. La sortie isolée évite le verrou de DLL du serveur Web déjà en cours.
- **PREUVE-02 :** recherche ciblée des anciens identifiants sans occurrence résiduelle dans le périmètre accessible; noms des fichiers/types renommés alignés; diagnostics sans erreur. Aucune exécution E2E, aucun POST métier ni appel externe.
- **Validation restante :** confirmer AC-05 à partir d’un état Git de référence qui distingue les modifications préexistantes des changements du lot.
- **Dépendances :** validation utilisateur de TASK-01; confirmation de la faisabilité des références sans accès aux fichiers ignorés.
- **Point d’arrêt :** tout symbole partagé avec un fichier ignoré ou dont les références ne peuvent pas être vérifiées est laissé inchangé et signalé avant d’élargir le périmètre.
