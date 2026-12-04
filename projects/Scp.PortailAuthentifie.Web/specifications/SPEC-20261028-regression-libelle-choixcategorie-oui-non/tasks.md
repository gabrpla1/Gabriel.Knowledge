# TASKS - SPEC-20261028-regression-libelle-choixcategorie-oui-non

Status: En cours
Updated at: 2026-10-28

## TASK-001 - Cadrage et verification de cause
- Objectif: Etablir la cause technique du mauvais libelle Oui/Non.
- Perimetre: vues Renouvellement de ChoixCategorie uniquement.
- Entrees: `ChoixCategorie.aspx`, `TableauCategorie.ascx`, symptome utilisateur.
- Resultat attendu: cause probable documentee avec faits confirmes.
- Validation:
  - preuve de recherche sur usages `Html.Label(..., ViewData(...))`
  - references code dans `traceability.md`
- Proprietaire: Copilot
- Etat execution: Reussi
- Validation de cadrage: Validee
- Preuve: P-CAUSE-20261028-01

## TASK-002 - Rollback des modifications de session
- Objectif: Annuler les changements apportes durant cette session dans la vue impactee.
- Perimetre: `TableauCategorie.ascx` uniquement.
- Entrees: patch de session precedent.
- Resultat attendu: fichier revenu a l'etat avant intervention de cette session.
- Validation:
  - lecture du fichier montrant retour aux lignes originales
  - verification erreurs fichier = aucune
- Proprietaire: Copilot
- Etat execution: Reussi
- Validation de cadrage: Validee
- Preuve: P-ROLLBACK-20261028-01

## TASK-003 - Correctif fonctionnel final
- Objectif: Corriger durablement l'affichage Oui/Non sans impacter le binding.
- Perimetre: `TableauCategorie.ascx`.
- Entrees: resultat TASK-001.
- Resultat attendu: libelles utilisateurs stables (`Oui`/`Non`) en toutes circonstances.
- Validation:
  - AC-001 satisfait
  - non-regression du POST
- Proprietaire: Copilot
- Etat execution: Reussi
- Validation de cadrage: Validee
- Preuve: P-FIX-20261028-01

## TASK-004 - Evaluation impact global safeHtml
- Objectif: Evaluer si la desactivation de DOMPurify dans safeHtml peut impacter d'autres fonctionnalites.
- Perimetre: scripts JavaScript utilisant `AMF.Security.safeHtml`.
- Entrees: `Scripts/AMF.Security.js`, recherche des appels `safeHtml(...)`.
- Resultat attendu: inventaire quantifie et conclusion causale locale vs transversale.
- Validation:
  - preuve de code que `safeHtml` retourne actuellement le HTML brut
  - preuve de nombre d'usages dans les scripts applicatifs
- Proprietaire: Copilot
- Etat execution: Reussi
- Validation de cadrage: Validee
- Preuve: P-SAFEHTML-20261028-01
