# Traçabilité — SPEC-20261204-antirobot-feedback-accessibility

| ID | Critère / tâche | Code ou artefact | Test / validation | Preuve | État |
|---|---|---|---|---|---|
| TASK-001 | Cadrage annonce accessible et typage tests | `decision.md` DEC-001/DEC-002 | avis architecte lecture seule | `aria-live="polite"` seul; `tests/tsconfig.json` dédié recommandé | Réussi |
| AC-001 | Message visible, annoncé et soumission bloquée côté client | `Misa.PortailAnonyme.Web/TagHelpers/AntiRobotTagHelper.cs`; `Misa.PortailAnonyme.Web/Assets/ts/components/anti-robot.ts` | test Tag Helper + Playwright sans POST | test résultat à ajouter | À vérifier |
| AC-002 | Effacement après jeton, sans soumission automatique | `Misa.PortailAnonyme.Web/Assets/ts/components/anti-robot.ts` | test callback/Playwright ciblé | test résultat à ajouter | À vérifier |
| AC-003 | Refus serveur, message traduit et encodage conservés | `Misa.PortailAnonyme.Web/AntiRobot/AntiRobotVerificationFilter.cs`; `Misa.PortailAnonyme.Web.Tests/AntiRobot/AntiRobotVerificationFilterTests.cs`; `Misa.PortailAnonyme.Web.Tests/TagHelpers/AntiRobotTagHelperTests.cs` | tests .NET ciblés et suite .NET | dernière suite fournie : 265 tests réussis, à rejouer après changements | À vérifier |
| AC-004 | README cohérent avec projets/tests/URL | `Misa.PortailAnonyme.Web/README.md` | revue documentaire | à consigner après édition | À vérifier |
| AC-005 | Diagnostic TypeScript des tests corrigé sans effet sur la prod | `Misa.PortailAnonyme.Web/tsconfig.json` seulement si avis favorable; tests Playwright | `tsc` ciblé + `npm run build` | ancienne vérification CLI rapportée réussie; à rejouer | À vérifier |
| AC-006 | Non-régression solution .NET | solution et projets existants | `dotnet test Misa.PortailAnonyme.sln --framework net10.0` | dernière suite fournie : 265 réussis, à rejouer après changements | À vérifier |
| BR-001 / INV-001 | Texte unique et refus fail-closed | `AntiRobotVerificationFilter.cs`, codes et mock | tests filtre et catalogue | à rejouer | À vérifier |
| INV-002 | Encodage et absence de fuite | `AntiRobotTagHelper.cs` | test HTML encoding / inspection | test existant à rejouer | À vérifier |
| INV-003 | Aucun auto-submit au callback | composant TypeScript | test callback ciblé | à créer | À vérifier |
| BR-003 | E2E POST documenté et non exécuté | README, Playwright | revue de périmètre | aucun POST autorisé par cette SPEC | Conforme |
