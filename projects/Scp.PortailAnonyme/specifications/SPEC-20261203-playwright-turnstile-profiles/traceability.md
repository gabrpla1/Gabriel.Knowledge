# Traçabilité — SPEC-20261203-playwright-turnstile-profiles

**État :** En cours — validations partielles; TASK-00 est cadrée et validée, les preuves restantes sont indiquées ci-dessous.

| Critère | Fichier/symbole prévu | Validation attendue | Preuve | État |
|---|---|---|---|---|
| AC-01 / SC-01 / BR-01 / INV-01 | `ClesTestTurnstile`; `AntiRobotTagHelper` | Mapping exact des cinq profils descriptifs, uniquement via la liste fermée | 56 tests unitaires ciblés réussis; preuve TDD rouge absente | À valider |
| AC-02 / SC-02 / INV-02 | `AntiRobotTagHelper` | Profil absent/inconnu ou mode test inactif retourne au fournisseur existant | Tests unitaires ciblés réussis; preuve TDD rouge absente | À valider |
| AC-03 / SC-04 / BR-02 / INV-03 | `AntiRobotTagHelper`; `ICleSiteAntiRobotProvider` | Hors `Development`, sitekey résolu depuis le coffre de l’environnement; header ignoré | Tests unitaires ciblés réussis; revue de code complète restant à consigner | À valider |
| AC-04 / SC-01 / SC-08 / INV-07 | `tests/anti-robot.spec.ts` | Profils visibles/invisibles sans POST; `InteractiveChallenge` manuel | `npm test -- --grep @anti-robot --grep-invert 'E2E-04|E2E-05'` : 8 réussis; assertions d’absence de POST métier | Réussi |
| AC-05 / SC-05 / SC-07 / INV-05 / INV-06 | E2E-04/-05 de `tests/anti-robot.spec.ts` | Les E2E sont intégrés sans flag; origine loopback et profil `VisibleSuccess` vérifiés avant tout POST | Découverte Playwright : 2 cas présents; revue du garde et diagnostic TypeScript sans erreur | À valider |
| AC-06 / SC-06 / SC-09 / BR-04 / BR-05 / INV-06 | E2E-04/-05 de `tests/anti-robot.spec.ts` | POST avec antiforgery; jeton absent ou trop long; refus avant traitement métier et `siteverify` pour le jeton trop long | Ancienne E2E-04 réussie; ancienne E2E-05 a échoué après POST; nouveaux cas non exécutés en attente de vérification/nettoyage CRM | À valider |
| AC-07 / INV-04 | Fichiers ciblés | Aucun changement de configuration; aucun secret dans HTML/logs/docs; mode/secret/siteverify inchangés | Les changements de ce lot n’éditent aucune configuration; un changement indexé à `Misa.PortailAnonyme.Web/appsettings.Development.json` est présent dans l’état du dépôt et n’a pas été ouvert; attribution et contenu non vérifiés | À valider |
| BR-03 / INV-02 (révision 2026-12-04) | `Misa.PortailAnonyme.Web/AntiRobot/ConfigurationAntiRobotDeveloppement.cs`; `Program.cs`; `Misa.PortailAnonyme.Web.Tests/AntiRobot/ConfigurationAntiRobotDeveloppementTests.cs` | En `Development` seulement, sitekey de test `VisibleSuccess` imposé au démarrage; Unitaire/Staging/Production inchangés; la source surcharge les précédentes | 2026-12-04 : `dotnet test -c Release --filter AntiRobot` 210/210 réussis; Playwright 16/16 réussis contre une instance Development (Release, port 5299) sans clé passée en argument; preuve TDD rouge non capturée | Réussi |
| TASK-00 | SPEC et `SPEC-20261127-antirobot-turnstile-formulaires` | Décision humaine sur l’exception et les E2E Unitaire | Message utilisateur du 2026-12-03 | Validée |

Lors de l’ancienne exécution, E2E-04 a réussi et E2E-05 a échoué après POST; vérifier/nettoyer le CRM Unitaire avec le marqueur synthétique avant tout nouvel E2E. Les nouveaux tests sont découverts et passent l’analyse statique; les huit scénarios sans POST réussissent. Les preuves TDD rouge et le refus serveur des nouveaux E2E restent à produire.
