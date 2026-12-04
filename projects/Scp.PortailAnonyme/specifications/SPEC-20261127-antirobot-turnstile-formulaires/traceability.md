# Matrice de traçabilité — SPEC-20261127-antirobot-turnstile-formulaires

> Statut : **À valider**. Une ligne sans preuve, ou avec un statut ouvert, bloque la clôture en succès.
> Mise à jour 2026-12-02 : le code omet l'IP visiteur du flux `siteverify`; `remoteip` est facultatif et la validation du jeton reste inchangée. PRV-13-01 : 88 tests ciblés réussis, 0 échec et diagnostics C# sans erreur. La preuve rouge TDD reste absente ; l'utilisateur a accepté explicitement une dérogation le 2026-12-02 ; TASK-13 est clôturée avec cet écart documenté. Les autres statuts ouverts continuent de bloquer la clôture globale.

| Spécification / TASK | Code (fichier/symbole) prévu | Test ou contrôle / étape TDD | Preuve | Statut |
|---|---|---|---|---|
| AC-01 / SC-02 / TASK-04, TASK-05 | `TagHelpers/AntiRobotTagHelper`, `Etape1/Index.cshtml` | `AntiRobotTagHelperTests` ; Playwright E2E-01, E2E-08 | PRV-04-01 → PRV-04-02 (tag helper) ; PRV-05-02 (intégration) | Partiel — contrôle visuel PRV-05-03, Playwright TASK-06 |
| AC-02 / SC-01 / TASK-03, TASK-05 | `AntiRobot/VerifierAntiRobotFilter`, `Etape1/IndexModel` | Test du filtre (cas `Valide`) ; Playwright E2E-02, E2E-09 | PRV-03-01 → PRV-03-02 (filtre) ; PRV-05-02 (attribut sur `IndexModel`) | Partiel — Playwright TASK-06 |
| AC-02 / SC-06 / TASK-08 | `Assets/ts/components/anti-robot.ts` | Test manuel E2E-06 sur le poste, profil P3 (HYP-05) | — | À valider |
| AC-03 / SC-04 / TASK-03 | `VerifierAntiRobotFilter` | Test du filtre (jeton absent) ; essai Playwright E2E-04 consigné dans `tasks.md` : refus serveur observé et absence de création CRM confirmée par l'utilisateur | PRV-03-01 → PRV-03-02 (filtre) ; essai E2E-04 (voir TASK-06e) | Partiel — preuve rouge/verte TDD et complétude du critère restent ouvertes |
| AC-03 / SC-05 / TASK-03, TASK-06 | `VerifierAntiRobotFilter`, `TurnstileVerificationAntiRobot` | Test du filtre (`Refuse`) ; essais E2E-05 consignés dans `tasks.md` | PRV-03-01 → PRV-03-02 (filtre) ; essais E2E-05 (voir TASK-06e) | Partiel — aucun refus Cloudflare établi ; une création CRM Unitaire a été rapportée ; ne pas relancer sans sécurisation et autorisation distincte |
| AC-03, AC-08 / SC-09 / TASK-02, TASK-08 | `TurnstileVerificationAntiRobot` | Tests mode réel : mauvaise `action`, mauvais `hostname` ; test manuel avec la vraie clé (TASK-08) | PRV-02-01 → PRV-02-04 (unitaires) | Partiel — test manuel TASK-08 |
| AC-08 / SC-12 / INV-05 / TASK-02 | `TurnstileVerificationAntiRobot`, `AntiRobotOptionsValidator` | Tests : mode réel + `hostname = example.com` → `Refuse` ; `example.com` dans `HostnamesAutorises` → démarrage refusé | PRV-02-01 → PRV-02-04 | Réussi |
| AC-12 / SC-11 / BR-09 / TASK-02, TASK-06 | `TurnstileVerificationAntiRobot`, `AntiRobotOptions.EstModeTest` | Tests mode test : `example.com` sans `action` → `Valide`, autre nom → `Refuse` ; Playwright E2E-02 sur `localhost` | PRV-02-01 → PRV-02-04 (unitaires) | Partiel — Playwright TASK-06 |
| AC-04 / SC-08 / TASK-02, TASK-03 | `TurnstileVerificationAntiRobot`, `VerifierAntiRobotFilter` | Tests : HTTP 500, délai dépassé, JSON invalide → `ServiceIndisponible` → message distinct | PRV-02-01 → PRV-02-04 (service) ; PRV-03-01 → PRV-03-02 (filtre, échec Key Vault → `ServiceIndisponible`) | Réussi |
| AC-05 / SC-03 / TASK-04, TASK-06 | `anti-robot.ts` | Playwright E2E-03 (`disabled` absent, message, focus) | — | À valider |
| AC-05 / SC-07 / TASK-04, TASK-06 | `anti-robot.ts` | TASK-06a : contrôles client avec POST bloqués ; TASK-06c/06d : passage P4 et suite P1/P4, résultats consignés dans `tasks.md` | Exécutions Playwright TASK-06a, TASK-06c et TASK-06d | Partiel — preuves côté client acquises pour les profils exécutés ; répétitions requises et validation DEV restent ouvertes |
| AC-06 / INV-02 / BR-08 / TASK-02, TASK-04 | `KeyVaultTurnstileSecretProvider`, `TurnstileVerificationAntiRobot`, `AntiRobotTagHelper` | Test de journalisation ; tests du secret public en mode test sans Key Vault et du Key Vault hors liste fermée ; test du tag helper (aucun secret) ; revue sécurité | PRV-02-01 → PRV-02-04 (service) ; PRV-04-02 (tag helper : aucun secret rendu) | Partiel — revue sécurité TASK-08 |
| AC-14 / SC-14 / BR-12 / TASK-13 | `IVerificationAntiRobot`, `VerifierAntiRobotFilter`, `TurnstileVerificationAntiRobot` | Tests du contrat et du filtre sans adresse IP ; assertion sur le formulaire HTTP sans `remoteip` ; régression des résultats `Valide`/`Refuse` | PRV-13-01 : 88 tests réussis, 0 échec | Réussi avec dérogation TDD acceptée par l'utilisateur le 2026-12-02 ; preuve rouge absente |
| AC-07 / SC-10 / INV-03 / TASK-02 | `AntiRobotOptionsValidator` | Tests : clé de test hors liste fermée (dont `Production`) refusée, dans la liste acceptée ; option manquante | PRV-02-01 → PRV-02-04 | Partiel — confirmation de `Unitaire` (Q-09) à la mise en production |
| AC-09 / UC-02 / TASK-05 | `ActionsAntiRobot`, `VerifierAntiRobotAttribute`, `<misa-anti-robot>` | Revue : intégration = constante + attribut + balise ; test de réflexion sur `IndexModel` | PRV-05-01 → PRV-05-02 (test de réflexion) | Partiel — revue TASK-08 |
| AC-10 / UC-03 / TASK-06, TASK-07 | `tests/anti-robot.spec.ts`, `tests/helpers/anti-robot.ts` | 3 exécutions vertes consécutives sur le poste et en DEV | — | À valider |
| AC-11 / UC-01 A5 / TASK-04 | `AntiRobotTagHelper` | Test du tag helper (`<noscript>`) | PRV-04-01 → PRV-04-02 | Réussi |
| BR-11 / SC-13 / AC-13 / TASK-12 | `Infrastructure/AntiRobot/CleSiteAntiRobotProvider`, `AntiRobotTagHelper` | Tests du fournisseur (clé directe, lecture Key Vault unique, échec non mis en cache) ; tests du tag helper (clé résolue, échec → RTMP054) ; contrôle visuel vraies clés | PRV-12-01 → PRV-12-02 (246/246) | Partiel — contrôle visuel PRV-12-03 |
| BR-01 / INV-01 / TASK-03 | `VerifierAntiRobotFilter` | Tests : GET non vérifié ; POST non `Valide` → gestionnaire non exécuté | PRV-03-01 → PRV-03-02 | Réussi |
| BR-02 / TASK-02 | `TurnstileVerificationAntiRobot` | Tests : jeton vide ou > 2048 caractères → aucun appel HTTP | PRV-02-01 → PRV-02-04 | Réussi |
| BR-03 / TASK-02 | `TurnstileVerificationAntiRobot` | Tests mode réel `success` / `hostname` / `action` | PRV-02-01 → PRV-02-04 | Réussi |
| BR-04 / TASK-02, TASK-03 | `TurnstileVerificationAntiRobot`, `VerifierAntiRobotFilter` | Voir AC-04 | PRV-02-04 (service) ; PRV-03-02 (filtre) | Réussi |
| BR-10 / INV-05 / TASK-02 | `SiteVerifyResponse`, `TurnstileVerificationAntiRobot` | Tests : `result_with_testing_key = true` en mode réel ou hors liste fermée → `Refuse` ; champ absent → sans effet | PRV-02-01 → PRV-02-04 | Réussi |
| BR-12 / TASK-13 | `IVerificationAntiRobot`, `VerifierAntiRobotFilter`, `TurnstileVerificationAntiRobot` | Vérifier qu'aucune donnée IP visiteur ni champ `remoteip` n'est transmis et que les contrôles du jeton restent actifs | PRV-13-01 : test HTTP sans `remoteip` et tests des résultats `Valide`/`Refuse` | Réussi avec dérogation TDD acceptée par l'utilisateur le 2026-12-02 ; preuve rouge absente |
| BR-05 / TASK-03 | `VerifierAntiRobotFilter` | Test : `PageResult` + `ModelState["AntiRobot"]` ; données conservées (E2E-04) | PRV-03-01 → PRV-03-02 (filtre) | Partiel — affichage TASK-05, E2E-04 TASK-06 |
| BR-06 / TASK-04 | `anti-robot.ts` | Voir AC-05 | — | À valider |
| BR-07 / TASK-04 | `AntiRobotTagHelper` | Test du tag helper (`data-language`) ; E2E-08 | PRV-04-01 → PRV-04-02 (tag helper) | Partiel — E2E-08 TASK-06 |
| INV-04 / TASK-03, TASK-08 | `VerifierAntiRobotFilter`, configuration | Test : aucune lecture d'en-tête, cookie ou paramètre de contournement ; revue sécurité | PRV-03-01 → PRV-03-02 (tests) | Partiel — revue sécurité TASK-08 |

## Gate de sortie

- [ ] Chaque `AC`, `SC`, `BR` et `INV` déclaré possède une ligne.
- [ ] Chaque ligne possède une preuve explicite.
- [ ] Aucun statut n'est `À valider`, `Bloqué` ou `Échoué`.
- [ ] Les preuves de test rouge, test vert et régression sont consignées lorsque TDD s'applique.
