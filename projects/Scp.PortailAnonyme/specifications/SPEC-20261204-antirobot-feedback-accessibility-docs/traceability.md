# Traçabilité — SPEC-20261204-antirobot-feedback-accessibility-docs

État : **À valider**. Les lignes ci-dessous sont prévisionnelles; aucune preuve nouvelle n’est encore produite.

| Exigence | Fichier/symbole pressenti | Test/validation attendu | Preuve | État |
| --- | --- | --- | --- | --- |
| AC-001 / SC-001 | `Misa.PortailAnonyme.Web/Assets/ts/components/anti-robot.ts` — handler `submit` | Playwright non-POST; vérifie `preventDefault`, texte exact et absence de POST | Bloqué : prérequis `aria-live` absent de l’instance active | Bloqué |
| AC-002 / SC-001 | `Misa.PortailAnonyme.Web/TagHelpers/AntiRobotTagHelper.cs` — `CreateValidationMessage()` | Tests DOM/attributs; revue lecteur d’écran sans doublon | HTML source + test unitaire; lecteur d’écran non évalué | À valider |
| AC-003 / SC-002 | `Misa.PortailAnonyme.Web/Assets/ts/components/anti-robot.ts` — callback Turnstile | Test callback après erreur sans soumission automatique | Test présent, mais Playwright bloqué avant callback par l’instance ancienne | Bloqué |
| AC-004 / SC-003 | `Misa.PortailAnonyme.Web/AntiRobot/AntiRobotVerificationFilter.cs` | Tests .NET refus/indisponibilité, ModelState identique, handler non exécuté | Web.Tests sans build : 260 réussis, 0 échec | Réussi |
| AC-005 / INV-002 | `Misa.PortailAnonyme.Web.Tests/TagHelpers/AntiRobotTagHelperTests.cs`; `AntiRobotMessageCodesTests.cs`; catalogue RTMP052 | Tests encodage, valeur bilingue et recherche ciblée des anciens messages | Ancien texte absent des tests et TS ciblés; build/test après changement bloqué par assembly verrouillée | À valider |
| AC-006 / SC-004 | `Misa.PortailAnonyme.Web/README.md` | Comparaison au solution, projets de tests et configuration Playwright; pas de POST | Relecture après mise à jour | Réussi |
| AC-007 / SC-004 | `Misa.PortailAnonyme.Web/tsconfig.json`, `tests/tsconfig.json`, `package.json` | Avis architecte et `npm run typecheck`; les tsconfig restent inchangés | Avis architecte + typecheck sans diagnostic | Réussi |
| AC-008 | Solution .NET, build Vite, Playwright non-POST | Exécuter uniquement selon les conditions de sûreté; POST E2E exclus | Web.Tests : 260 réussis; solution bloquée par DLL verrouillée; Vite non relancé; Playwright échoue sur instance ancienne | Bloqué |

## Preuves antérieures (contexte, non substitut aux preuves post-changement)

- Build solution .NET et 265 tests : réussis avant cette SPEC; ne constituent pas une preuve post-changement.
- Build Vite : réussi avant cette SPEC; non relancé, car aucune source d’asset/Vite n’a changé et la commande viderait puis régénérerait `wwwroot` pendant que l’application est active.
- Tentative Playwright antérieure : 14 scénarios en échec avant navigation utile (`ERR_CONNECTION_REFUSED`); ne prouve aucun comportement navigateur.
- Exécution Playwright actuelle : 2 scénarios échouent pendant `openForm`, car l’application active sur `localhost:1284` ne rend pas `aria-live`; aucun POST métier exécuté. Les autres résultats ne sont pas considérés comme preuve d’acceptation tant que l’instance n’est pas reconstruite.
- Tentative de test de solution actuelle : copie des assemblies impossible, verrouillées par le processus Web actif. Tests `Misa.PortailAnonyme.Web.Tests` exécutés sans build : 260 réussis, 0 échec.
- `npm run typecheck` : terminé sans diagnostic d’erreur.
- Mise à jour du libellé RTMP052 et de ses attentes de test : diagnostics d’éditeur sans erreur; tests ciblés non exécutés, le build étant bloqué par le processus Web actif.
