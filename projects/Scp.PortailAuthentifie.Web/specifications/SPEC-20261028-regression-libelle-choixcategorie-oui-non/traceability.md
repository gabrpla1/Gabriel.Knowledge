# Traceability - SPEC-20261028-regression-libelle-choixcategorie-oui-non

Status: Valide partiel
Updated at: 2026-10-28

## Mapping exigences -> code -> preuve

| ID | Type | Exigence | Fichier/Symbole | Validation | Preuve | Statut |
|---|---|---|---|---|---|---|
| AC-001 | Acceptance | Ne pas afficher `ListeCategorie*_EstDemandeRenouvellement_*` | `Areas/Renouvellement/Views/Renouvellement/TableauCategorie.ascx` (`Html.Label`) | Correctif applique + verif fichier | P-FIX-20261028-01 | Reussi |
| AC-002 | Acceptance | Rollback du correctif de session effectue | `Areas/Renouvellement/Views/Renouvellement/TableauCategorie.ascx` | Diff applique + verif erreurs | P-ROLLBACK-20261028-01 | Reussi |
| AC-003 | Acceptance | Cause technique probable documentee | `Areas/Renouvellement/Views/Renouvellement/ChoixCategorie.aspx`, `Areas/Renouvellement/Views/Renouvellement/TableauCategorie.ascx` | Analyse statique | P-CAUSE-20261028-01 | Reussi |
| BR-001 | Business rule | Libelle utilisateur explicite pour radios | `TableauCategorie.ascx` | Correctif local type-safe | P-FIX-20261028-01 | Reussi |
| INV-001 | Invariant | Ne pas changer logique metier de binding | `TableauCategorie.ascx` | Correctif limite au texte du label | P-FIX-20261028-01 | Reussi |
| RSK-001 | Risque transversal | safeHtml retourne du HTML brut si DOMPurify est commente | `Scripts/AMF.Security.js` + scripts consommateurs | Analyse statique | P-SAFEHTML-20261028-01 | A valider |

## Preuves

### P-CAUSE-20261028-01
- Constat de code: `ViewData("libelleOui")` et `ViewData("libelleNon")` sont stockes en `Object`.
- Constat de code: appel `Html.Label(idRadio & "Oui", ViewData("libelleOui"))` (idem Non).
- Constat de code: seulement 2 usages de pattern `Html.Label(..., ViewData(...))` dans le perimetre actif, tous dans `TableauCategorie.ascx`.
- Interpretation: risque de resolution d'overload vers parametre `htmlAttributes` au lieu `labelText`, ce qui produit le texte technique derive de l'expression.

### P-ROLLBACK-20261028-01
- Rollback applique sur `TableauCategorie.ascx` pour retirer le cast/fallback ajoute en session.
- Verification post-edit: aucune erreur sur le fichier.

### P-FIX-20261028-01
- Correctif applique sur `TableauCategorie.ascx`:
	- cast explicite `ViewData("libelleOui")`/`ViewData("libelleNon")` vers `String`
	- passage de `String` a `Html.Label` pour supprimer l'ambiguite d'overload
- Verification post-edit: aucune erreur sur le fichier.

### P-SAFEHTML-20261028-01
- Constat de code dans `Scripts/AMF.Security.js`: `safeHtml` retourne actuellement `html` sans sanitization (`return html;`), tandis que le bloc DOMPurify est commente.
- Inventaire: 59 usages `safeHtml(...)` detectes dans les scripts applicatifs.
- Conclusion causale:
	- non-causal pour le bug de libelle ChoixCategorie (page non basee sur injection Ajax safeHtml)
	- risque transversal eleve pour toutes injections `.html(...)`/`innerHTML` passant par `safeHtml`.
