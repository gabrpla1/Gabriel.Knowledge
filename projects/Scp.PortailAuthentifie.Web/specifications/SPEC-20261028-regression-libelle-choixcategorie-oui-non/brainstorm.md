# Brainstorm - SPEC-20261028-regression-libelle-choixcategorie-oui-non

Status: Brouillon
Updated at: 2026-10-28

## Problematique

Le rendu des libelles Oui/Non affiche parfois le nom technique du champ radio.

## Hypotheses

1. Overload `Html.Label` ambigu avec argument `Object` de `ViewData`.
2. Valeur `ViewData("libelleOui")`/`("libelleNon")` absente a certains cycles de rendu.
3. Changement annexe (packages, encodage, runtime) apres correctifs securite rendant visible un bug latent.

## Options

### Option A - Cast explicite en String dans la vue partielle
- Exemple: `Dim libelleOui As String = CStr(ViewData("libelleOui"))`
- Avantage: patch local minimal.
- Risque: besoin fallback si valeur absente.

### Option B - Eviter `ViewData` pour le texte et utiliser `ObtenirTexte` direct
- Avantage: retire l'ambiguite `Object`.
- Risque: leger couplage de la partielle aux ressources.

### Option C - Utiliser helper fortement type / wrapper interne
- Avantage: reduit risques de regressions similaires.
- Risque: changement plus large, hors correction locale.

## Decision proposee (non appliquee)

- Priorite a Option A (correctif local, faible risque) avec fallback explicite.
- Conserver le rollback actuel tant qu'aucune autorisation d'implementation n'est donnee.

## Points a valider

- Reproduction UI locale apres rollback.
- Confirmation du lien causal avec lot de corrections vulnerabilites (via historique commit/PR).
- Validation metier qu'un fallback `Oui/Non` est acceptable si ressource manquante.
