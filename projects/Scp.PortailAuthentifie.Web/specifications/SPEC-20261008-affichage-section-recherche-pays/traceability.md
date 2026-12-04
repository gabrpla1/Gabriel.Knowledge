# Traçabilité — SPEC-20261008-affichage-section-recherche-pays

État : **Validé par l'utilisateur — vérification manuelle rapportée le 2026-10-08 dans Chrome et Edge**.

| ID | Fichier/symbole prévu | Vérification/preuve attendue | État |
|---|---|---|---|
| BR-001 / AC-001 | `ValidationAdresse.aspx`; gestionnaire dans `Scripts/AMF.ValidationAdresse.js`; partial Canada | Validation manuelle rapportée par l'utilisateur le 2026-10-08 : Canada affiche `SectionRecherche`, dans Chrome et Edge | Réussi — confirmé par l'utilisateur |
| SC-001 | `ValidationAdresse.aspx`; gestionnaire dans `Scripts/AMF.ValidationAdresse.js`; partial Canada | Canada sélectionné affiche `SectionRecherche`; scénario inclus dans la validation manuelle rapportée dans Chrome et Edge le 2026-10-08 | Réussi — confirmé par l'utilisateur |
| BR-002 / SC-002 / AC-002 | Gestionnaire dans `Scripts/AMF.ValidationAdresse.js`; partial USA | USA sélectionné masque `SectionRecherche`; scénario inclus dans la validation manuelle rapportée dans Chrome et Edge le 2026-10-08 | Réussi — confirmé par l'utilisateur |
| BR-002 / SC-003 / AC-003 | Gestionnaire dans `Scripts/AMF.ValidationAdresse.js`; partial Autre | Autre sélectionné masque `SectionRecherche`; scénario inclus dans la validation manuelle rapportée dans Chrome et Edge le 2026-10-08 | Réussi — confirmé par l'utilisateur |
| SC-005 | `ValidationAdresse.aspx` et gestionnaire dans `AMF.ValidationAdresse.js` | Validation manuelle rapportée le 2026-10-08 : après chargement initial USA, sélection de Canada affiche `SectionRecherche`, dans Chrome et Edge | Réussi — confirmé par l'utilisateur |
| SC-004 / AC-004 | `ValidationAdresse.aspx` et gestionnaire dans `AMF.ValidationAdresse.js` | Transitions successives et retours vers Canada rapportés réussis par l'utilisateur dans Chrome et Edge le 2026-10-08 | Réussi — confirmé par l'utilisateur |
| INV-001 | Fichier visé uniquement | Aucun autre comportement de formulaire modifié | À valider |
| TASK-001 | `specification.md`, `tasks.md` | Critères demandés par l'utilisateur documentés; tâche de cadrage validée le 2026-10-08 | Réussi |
| TASK-002 | `Scripts/AMF.ValidationAdresse.js`; `Areas/Client/Views/ValidationAdresse/ValidationAdresse.aspx` | Validation manuelle rapportée par l'utilisateur le 2026-10-08 dans Chrome et Edge couvrant Canada affiché, USA et Autre masqués, ainsi que les transitions successives avec retour vers Canada. Aucune trace détaillée ni exécution automatisée n'est rapportée | Réussi — confirmé par l'utilisateur |

## Preuve et checkpoint

- **Preuve :** retour utilisateur daté du 2026-10-08 indiquant que tous les scénarios ont fonctionné dans Chrome et Edge; validation manuelle rapportée, sans trace automatisée.
- **Checkpoint :** AC-001 à AC-004, SC-001 à SC-005 et TASK-002 — Réussi / confirmé par l'utilisateur. Aucun test automatisé n'est revendiqué.
