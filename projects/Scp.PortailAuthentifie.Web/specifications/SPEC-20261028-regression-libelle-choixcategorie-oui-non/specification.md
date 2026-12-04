# SPEC-20261028-regression-libelle-choixcategorie-oui-non

Status: Actif
Mode: complet
Owner team: _unassigned
Created at: 2026-10-28

## 1. Contexte

- Demande utilisateur: dans ChoixCategorie, les libelles affiches pour les radios montrent `ListeCategorie0_EstDemandeRenouvellement_Oui` et `_Non` au lieu de `Oui` et `Non`.
- Contrainte de session: verifier la cause, rollback du correctif applique dans cette session, puis produire une SPEC retroactive.
- Perimetre applicatif autorise: `Scp.PortailAuthentifie.Web`.
- Exclusion respectee: aucun acces a `NE_PAS_ARCHIVER.Scp.Extranet` pour cette execution.

## 2. Vocabulaire

| ID | Terme | Definition | Statut |
|---|---|---|---|
| VOC-001 | Libelle radio | Texte visible associe a un input radio | Confirme |
| VOC-002 | Expression MVC | Nom de champ passe au helper `Html.Label` | Confirme |
| VOC-003 | Regression UI | Affichage incorrect d'un libelle utilisateur | Confirme |

## 3. Use case

### UC-001 - Afficher correctement les choix Oui/Non
- Acteur: Utilisateur Portail Authentifie
- Declencheur: ouverture de la page ChoixCategorie
- Preconditions: categories chargees
- Flux nominal:
  1. Le tableau des categories est rendu.
  2. Chaque ligne affiche deux radios avec les libelles Oui/Non.
- Postcondition: aucun libelle technique (`ListeCategorie...`) n'est visible.

## 4. Regles et invariants

- BR-001: Le texte affiche pour les radios de `EstDemandeRenouvellement` doit etre un libelle utilisateur (`Oui`/`Non`) et non un identifiant technique.
- INV-001: Aucun changement de comportement metier (selection, binding POST) n'est autorise pour corriger uniquement le rendu texte.

## 5. Scenarios

### SC-001
Given la page ChoixCategorie ouverte
When le tableau des categories est rendu
Then les libelles visibles sont `Oui` et `Non`.

### SC-002
Given la page ChoixCategorie ouverte
When un libelle radio est calcule via helper MVC
Then le texte ne doit pas provenir de l'expression technique du champ.

## 6. Criteres d'acceptation

- AC-001: Le rendu des radios n'affiche pas `ListeCategorie*_EstDemandeRenouvellement_*`.
- AC-002: Le rollback du correctif de session est effectue et trace.
- AC-003: La cause technique probable est documentee avec preuves de code.

## 7. Analyse de cause (etat valide)

### Faits confirmes
- `ChoixCategorie.aspx` alimente `ViewData("libelleOui")` et `ViewData("libelleNon")`.
- `TableauCategorie.ascx` utilise `Html.Label(idRadio & "Oui", ViewData("libelleOui"))` et equivalent Non.
- Dans le perimetre actif, ces deux appels sont les seuls usages `Html.Label(..., ViewData(...))`.

### Cause retenue
- Le second argument de `Html.Label` est de type `Object` via `ViewData(...)`.
- Selon la resolution d'overload MVC, cet argument peut etre interprete comme `htmlAttributes` et non comme `labelText`.
- Dans ce cas, le helper retombe sur le texte derive de l'expression (`ListeCategorie...`), ce qui produit le symptome observe.

### Correctif applique
- Fichier corrige: `Areas/Renouvellement/Views/Renouvellement/TableauCategorie.ascx`.
- Strategie: conversion explicite en `String` des valeurs `ViewData("libelleOui")`/`ViewData("libelleNon")`, puis utilisation de ces chaines dans `Html.Label`.
- Effet attendu: affichage stable de `Oui`/`Non` sans impact sur le binding des radios.

### Lien avec corrections vulnerabilites
- Constat: de nombreux correctifs Fortify existent dans le depot.
- Point de vigilance: un changement de stack/rendering/encodage peut avoir rendu visible un bug latent d'overload.
- Statut: correlation temporelle possible; causalite directe non demontree.

### Verification hypothese safeHtml / DOMPurify
- Constat: `Scripts/AMF.Security.js` contient `safeHtml` avec bloc DOMPurify commente et `return html;`.
- Impact sur ce bug ChoixCategorie: non-causal (cette page ne repose pas sur injection Ajax via `safeHtml`).
- Impact global potentiel: eleve, car de nombreux ecrans injectent du HTML via `safeHtml`.

## 8. Hors perimetre

- Pas de modification de configuration sensible.
- Pas de changement de logique metier de renouvellement.
- Pas d'analyse du projet legacy exclu.

## 9. Checkpoint

- Phase courante: Verify
- Prochaine phase: Review securite transversale safeHtml
- Etat global: Partiellement valide (bug ChoixCategorie corrige, risque global safeHtml a traiter)
