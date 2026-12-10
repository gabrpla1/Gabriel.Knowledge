# Traçabilité — SPEC-20261210-application-feature-organization

**État :** Implémentation et vérification terminées.

## Preuves

- **P-01 — Inventaire, routage et revue d’architecture (2026-12-10) :** registre/manifeste `Scp.PortailAnonyme` concordants (`path_base`, préfixes, `memory.root`, exclusions); `memory_exclusions` explicitement vide; dépôt de référence `Scp.PortailAnonyme` vérifié physiquement et sans jonction; pattern voisin `Misa.Demande.Application.Features/<domaine>/Commands/<opération>` inspecté; l’utilisateur confirme le nom `Send`; revue architecte approuve la structure Send et recommande de préserver le contrat antivirus consommé par Infrastructure. Périmètre fixé aux cas d’usage, tests et références directes, sans code de production antivirus ni configuration.
- **P-02 — Déplacements, builds, tests et revue (2026-12-10) :** les slices Demandes et Attachments ainsi que leurs tests sont sous les chemins `Features/...`; la famille `SendDemandeInformationGeneraleCommand` est renommée et les consommateurs Web/tests sont alignés. Recherche dans les sources C# : aucun ancien nom de commande/résultat/handler ni ancien namespace de slice trouvé. `dotnet test Misa.PortailAnonyme.Application.Tests.csproj --no-restore` : 13 réussis, 0 échec. `dotnet test Misa.PortailAnonyme.Web.Tests.csproj --no-restore` : 270 réussis, 0 échec; compilation réussie des dépendances Domain, Application, Infrastructure, Infrastructure.Wcf et Web. Revue statique lecture seule favorable, sans défaut bloquant. Les tests antivirus ICAP externes optionnels ne sont pas activés. Les consommateurs Web n’ont changé que d’import/type; comportement et configuration hors diff.

| ID | Exigence / tâche | Code ou symbole | Test/contrôle | Preuve | Statut |
|---|---|---|---|---|---|
| TASK-001 | Valider le cadrage feature-first | Deux slices ciblées et consommateurs | Revue architecte + routage et inventaire | P-01 | Réussi |
| TASK-002 | Déplacer/renommer les slices et tests | Application.Features, Application.Tests.Features et usages | Builds/tests ciblés + recherche d’anciens identifiants | P-02 | Réussi |
| AC-001 / INV-001 | Commande, handler et résultat alignés sous la feature Demandes | `SendDemandeInformationGeneraleCommand` et associés | Revue structure + compilation Application/Web | P-02 | Vérifié |
| AC-002 / SC-002 | Slice Attachments organisée, verdicts inchangés | `ValidateAttachmentCommandHandler` | 13 tests Application réussis; usage du contrat antivirus compilé | P-02 | Vérifié |
| AC-003 / INV-002/003 | Références compilent, comportement/configuration inchangés | Web, Infrastructure compilée comme dépendance et tests concernés | Recherche ancien nom, builds/tests, revue diff | P-02 | Vérifié |
