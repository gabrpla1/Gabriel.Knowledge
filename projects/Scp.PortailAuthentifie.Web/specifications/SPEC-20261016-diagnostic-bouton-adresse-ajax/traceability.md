# Traçabilité — SPEC-20261016-diagnostic-bouton-adresse-ajax

**Statut :** À valider  
**Date :** 2026-10-16

| ID | Fichier/symbole | Test / validation | Preuve | Statut |
| --- | --- | --- | --- | --- |
| BR-001 / INV-001 | `Scripts/AMF.Security.js`, `safeHtml()` | Inspection des balises/attributs autorisés | P-001 | Confirmé statiquement |
| BR-002 | Fragment de sélection d’adresse fourni | Contrôle des scripts, de l’iframe et de l’initialisation Telerik | P-001 | Confirmé sur l’extrait fourni ; runtime à valider |
| BR-003 | `Scripts/Octroi/AMF.ExpertReglementSinistreDeclaration.js` | Inspection des appels d’insertion `safeHtml(data)` | P-001 | Confirmé statiquement |
| BR-004 / AC-001 / AC-003 | Fragment et handlers statiques de la page | Test d’insertion puis clic navigateur | P-002 | À valider |
| INV-002 / AC-004 / SC-002 | `safeHtml()` et futur correctif autorisé | Revue sécurité | P-003 | À valider |
| AC-005 / SC-001 / SC-003 | Formulaire employé non certifié | Test navigateur, y compris réinsertion AJAX | P-002 | À valider |
| AC-006 | Initialisation datepicker du fragment | Confirmer si la régression fait partie du besoin | À produire | À valider |
| TASK-001 | Cadrage diagnostic | Inspection statique ciblée | P-001 | Réussi statiquement |
| TASK-002 | Implémentation du parcours adresse | TDD et test navigateur après autorisation | P-002, P-003 | Bloquée / À faire |

## Preuves

- **P-001 — Diagnostic statique :** fragment fourni, code de `safeHtml()` et point d’injection AJAX inspectés le 2026-10-16. Aucun test navigateur exécuté.
- **P-002 — Validation runtime :** à produire après autorisation d’implémentation.
- **P-003 — Revue sécurité :** à produire après tout changement de code autorisé.
