# Traçabilité — SPEC-20261008-correction-recherche-adresse-ajax

État : **À valider** — l'utilisateur rapporte le flux nominal fonctionnel dans Chrome et Edge; les scénarios restants et l'exécution Playwright demeurent ouverts.

| ID | Code/symbole ciblé (prévision) | Vérification/preuve attendue | État |
|---|---|---|---|
| UC-001 / SC-001 / AC-001 | `AMFSubmit`, `AMF.ValidationAdresse.Trouver.js`, contrôles `CodePostalRecherche`, `BoutonRecherche`, `MunicipaliteAdresseInfo` | L'utilisateur rapporte le 2026-10-08 que la recherche fonctionne dans Chrome et Edge; étapes détaillées non fournies. Test Playwright encore à exécuter. | Confirmé par l'utilisateur; test À faire |
| SC-002 / AC-002 | `RueAdresseInfo` et initialisation post-insertion | Playwright : sélectionner/changer rue et vérifier municipalité ainsi que fonctionnement du nouvel événement | À faire |
| SC-003 / AC-003 / BR-001 | règle existante de municipalité pour l'option « autre » | Test ciblé si données synthétiques disponibles; sinon revue statique dédiée et preuve runtime restant À valider | À faire |
| SC-004 / AC-004 / INV-001 / INV-002 | `AMF.Security.safeHtml` et le sink d'insertion ciblé | Revue statique : sanitisation toujours appliquée, scripts/handlers de réponse non exécutés; test hostile si fixture contrôlée | À faire |
| INV-003 | périmètre du diff | Vérifier qu'aucun changement global à `AMFSubmit`/`safeHtml` ni fichier exclu n'est modifié | À faire |
| TASK-001 | action `_ActionRecherche`, partials Canada et gestionnaires client | Lecture ciblée terminée; preuve consignée dans la SPEC et validation de cadrage autorisée | Réussi |
| TASK-002 / INV-001 / INV-002 / INV-003 | `AMF.ValidationAdresse.js`, `AMF.ValidationAdresse.Trouver.js`, `AMFSubmit`, `AMF.Security.safeHtml` | AC-001 rapporté fonctionnel dans Chrome et Edge; diagnostics éditeur sans erreur. AC-002 à AC-004 et test Playwright non validés; `safeHtml` et son sink demeurent inchangés. | À valider |
