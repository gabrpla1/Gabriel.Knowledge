# SPEC-20261008-affichage-section-recherche-pays

- **État :** Validé par l'utilisateur — tous les scénarios de comportement ont été rapportés réussis dans Chrome et Edge le 2026-10-08.
- **Date :** 2026-10-08
- **Mode :** complet
- **Projet :** Scp.PortailAuthentifie.Web
- **Profil de lecture :** diagnostic

## 1. Contexte

Dans la fenêtre « Obtenir une adresse », l'affichage de `SectionRecherche` doit suivre le pays sélectionné dans `RadioButtonPays`.

- **Acteur :** utilisateur qui saisit ou modifie une adresse.
- **Bounded context :** formulaire de validation d'adresse.
- **Confirmé par le besoin utilisateur :** USA et Autre ne doivent pas afficher `SectionRecherche`; Canada doit l'afficher.
- **Confirmé par inspection statique :** le changement de pays passe par `AMF.ValidationAdresse.js` et la réponse AJAX remplace le formulaire par le partial du pays sélectionné.
- **Confirmé par inspection statique :** `AMF.ValidationAdresse.js` n'est inclus par la vue que si le pays initial est Canada; un chargement initial sur USA ou Autre peut donc ne pas installer le gestionnaire de changement vers Canada.
- **Confirmé par l'utilisateur le 2026-10-08 :** la fenêtre s'ouvre correctement avec USA, mais sélectionner Canada ne change pas la page.
- **Confirmé par inspection statique :** seul le partial Canada contient `SectionRecherche`; les partials USA et Autre ne le rendent pas.
- **Validation manuelle rapportée le 2026-10-08 :** comportement visuel des changements successifs confirmé par l'utilisateur dans Chrome et Edge.
- **Non-objectifs :** changer la logique de recherche d'adresse, les contrôleurs, les partials, le routage AJAX, les tests d'autres fonctionnalités ou le projet legacy exclu.

## 2. Vocabulaire

| ID | Terme | Définition | Statut |
|---|---|---|---|
| VOC-001 | Pays sélectionné | Valeur du bouton radio coché dans `RadioButtonPays` | Confirmé |
| VOC-002 | SectionRecherche | Section de recherche d'adresse canadienne | Confirmé |

## 3. Cas d'utilisation

### UC-001 — Adapter la recherche au pays choisi
- **Acteur :** utilisateur.
- **Déclencheur :** changement du bouton radio du pays.
- **Préconditions :** fenêtre « Obtenir une adresse » ouverte.
- **Flux nominal :** l'utilisateur sélectionne un pays; l'affichage est ajusté et le formulaire correspondant au pays est rendu.
- **Alternatives :** USA et Autre n'affichent pas la section de recherche canadienne; Canada l'affiche.
- **Postconditions :** l'affichage de `SectionRecherche` correspond au pays sélectionné.

## 4. Règles et invariants

- **BR-001 — Confirmé :** si le pays sélectionné est Canada, `SectionRecherche` est affichée.
- **BR-002 — Confirmé :** si le pays sélectionné est USA ou Autre, `SectionRecherche` n'est pas affichée.
- **INV-001 — Obligatoire :** ne pas modifier les données ni les autres contrôles du formulaire de pays.

## 5. Scénarios

### SC-001 — Canada sélectionné — Réussi, confirmé par l'utilisateur le 2026-10-08 dans Chrome et Edge
**Étant donné** la fenêtre « Obtenir une adresse », **quand** l'utilisateur coche Canada, **alors** `SectionRecherche` est affichée dans le formulaire Canada.

### SC-002 — USA sélectionné — Réussi, confirmé par l'utilisateur le 2026-10-08 dans Chrome et Edge
**Étant donné** le formulaire Canada affiché, **quand** l'utilisateur coche USA, **alors** `SectionRecherche` n'est pas affichée.

### SC-003 — Autre sélectionné — Réussi, confirmé par l'utilisateur le 2026-10-08 dans Chrome et Edge
**Étant donné** le formulaire Canada affiché, **quand** l'utilisateur coche Autre, **alors** `SectionRecherche` n'est pas affichée.

### SC-004 — Retours successifs vers Canada — Réussi, confirmé par l'utilisateur le 2026-10-08 dans Chrome et Edge
**Étant donné** USA ou Autre sélectionné, **quand** l'utilisateur coche ensuite Canada, **alors** le formulaire Canada affiche `SectionRecherche`.

### SC-005 — Changer de pays après un chargement initial USA — Réussi, confirmé par l'utilisateur le 2026-10-08 dans Chrome et Edge
**Étant donné** que la fenêtre a été chargée initialement avec USA, **quand** l'utilisateur coche Canada, **alors** le formulaire Canada est chargé et `SectionRecherche` est affichée.

- **État de validation : Réussi — confirmé par l'utilisateur le 2026-10-08** dans Chrome et Edge pour Canada affiché, USA masqué, Autre masqué et les transitions successives avec retour vers Canada. Validation manuelle rapportée; aucune trace détaillée ni exécution automatisée n'est fournie.

## 6. Critères d'acceptation

| ID | Critère observable | Priorité | Scénarios liés | Statut |
|---|---|---|---|---|
| AC-001 | Canada sélectionné affiche `SectionRecherche`. | Must | SC-001, SC-004 | Réussi — confirmé par l'utilisateur dans Chrome et Edge le 2026-10-08 |
| AC-002 | USA sélectionné masque ou retire `SectionRecherche`. | Must | SC-002 | Réussi — confirmé par l'utilisateur dans Chrome et Edge le 2026-10-08 |
| AC-003 | Autre sélectionné masque ou retire `SectionRecherche`. | Must | SC-003 | Réussi — confirmé par l'utilisateur dans Chrome et Edge le 2026-10-08 |
| AC-004 | Les changements successifs de pays restent cohérents, sans modifier les autres formulaires. | Should | SC-004, SC-005 | Réussi — transitions et retours vers Canada confirmés par l'utilisateur dans Chrome et Edge le 2026-10-08; aucune trace détaillée fournie |

## 7. Périmètre et risques

- **Fichier autorisé et modifié :** `Scp.PortailAuthentifie.Web/Scripts/AMF.ValidationAdresse.js`.
- **Fichier également autorisé :** `Areas/Client/Views/ValidationAdresse/ValidationAdresse.aspx`, pour charger le gestionnaire de changement de pays indépendamment du pays initial; la logique spécifique de recherche Canada reste conditionnelle.
- **Fichiers hors modification :** contrôleur, partials, configuration, helper AJAX global, projet legacy exclu.
- **Risque :** régression possible de chargement du formulaire pays si le script de changement est déplacé ou inclus au mauvais moment.
- **Validation rapportée :** vérification manuelle par l'utilisateur dans Chrome et Edge le 2026-10-08, couvrant Canada, USA, Autre et les transitions successives avec retour vers Canada. Aucun test automatisé n'est revendiqué.

## 8. Preuves et checkpoint

- **Preuve nommée :** `preuve-affichage-section-recherche-pays` — confirmation utilisateur des scénarios SC-001 à SC-005 après correction.
- **État de la preuve :** validation manuelle rapportée par l'utilisateur le 2026-10-08 dans Chrome et Edge : Canada affiche `SectionRecherche`; USA et Autre la masquent; les transitions successives et retours vers Canada l'affichent de nouveau. Aucune trace détaillée n'a été fournie et aucun test automatisé n'est revendiqué.
- **Checkpoint (2026-10-08) :** AC-001 à AC-004 et SC-001 à SC-005 — Réussi / confirmé par l'utilisateur dans Chrome et Edge, sur la base des scénarios rapportés ci-dessus. Validation manuelle uniquement; aucune preuve automatisée n'est fournie.
