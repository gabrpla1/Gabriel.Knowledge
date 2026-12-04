# Traçabilité — SPEC-20261015-correction-boutons-dsr-safehtml

**Statut :** À valider  
**Date :** 2026-10-15  

| ID | Fichier ou symbole | Test / validation | Preuve | Statut |
| --- | --- | --- | --- | --- |
| BR-001 | `AMF.SaisieDossierDsr.js`, `AMF.RecherchePersonneMorale.js` | Vérifier que les handlers résident dans des scripts statiques | P-001, P-002, P-003 | Réussi statique |
| BR-002 | `SelectionAdresse.ascx`, classe `selection-adresse` | Vérifier le handler délégué et l'absence d'`onclick` | P-001, P-002 | Réussi statique |
| BR-003 | `SelectionAdresse.ascx`, attributs `name` et `title` | Vérifier la conservation des paramètres après sanitisation | P-002 | À valider runtime |
| BR-004 | `PersonneMoraleGenererFenetreRecherche.ascx` | Vérifier les champs cachés URL/titre | P-003 | Réussi statique |
| BR-005 | `AMF.RecherchePersonneMorale.js` | Vérifier l'initialisation après injection | P-001, P-003 | Réussi statique |
| BR-006 | Formulaire DSR et règles de mode | Vérifier les états `Ajout`, `Consultation`, `Modification`, `Retrait` | P-005 | À valider |
| BR-007 | `OuvrirFenetreRecherchePersonneMorale()` et génération AJAX | Vérifier la mise en attente avant disponibilité de l'URL et de Telerik | P-006 | Réussi statique |
| BR-008 | Création des iframes dans les scripts statiques | Vérifier que les fenêtres disposent d'un frame après `safeHtml()` | P-007 | Réussi statique |
| BR-009 | Handler `change` de `PersonneRessource.IdSalutation` | Vérifier l'utilisation de `$(this).val()` | P-008 | Réussi statique |
| INV-001 | `AMF.Security.js` / `safeHtml()` | Vérifier l'absence de modification de l'allowlist | P-004 | Réussi |
| INV-002 | Fichiers applicatifs modifiés | Rechercher l'absence de secret ou de configuration sensible | P-004 | Réussi |
| INV-003 | `AMF.RecherchePersonneMorale.js` | Vérifier l'injection avec `AMF.Security.safeHtml(data)` | P-003 | Réussi statique |
| SC-001 | `btnSelectionAdresse`, `ValidationAdresseWindow` | Test navigateur du clic adresse | P-005 | À valider |
| SC-002 | `rechAssureur1`, `rechAssureur2`, `rechAssureur3` | Test navigateur des trois recherches | P-005 | À valider |
| SC-003 | Fragment de recherche personne morale | Revue statique de la sanitisation et test runtime | P-003, P-005 | À valider runtime |
| SC-004 | Modes du formulaire DSR | Test navigateur du verrouillage métier | P-005 | À valider |
| SC-005 | Ouverture assureur pendant la génération AJAX | Vérifier l'absence d'appel `indexOf` sur une URL `null` | P-006, P-005 | À valider runtime |
| SC-006 | `btnSelectionAdresse`, `framewindow` | Vérifier la création du frame et l'ouverture de la fenêtre adresse | P-007, P-005 | À valider runtime |
| SC-007 | Liste `PersonneRessource.IdSalutation` | Vérifier la recopie de la valeur sans exception JavaScript | P-008, P-005 | À valider runtime |
| AC-001 | `btnSelectionAdresse` | Ouverture de `ValidationAdresseWindow` en mode `Ajout` | P-005 | À valider |
| AC-002 | Trois boutons assureur | Ouverture de `FenetreRecherchePersonneMorale` en mode `Ajout` | P-005 | À valider |
| AC-003 | Attributs et champs cachés | Vérification de la disponibilité des paramètres après sanitisation | P-002, P-003, P-005 | À valider runtime |
| AC-004 | `safeHtml()` | Revue de non-régression sécurité | P-004 | Réussi |
| AC-005 | Modes métier | Vérification du verrouillage existant | P-005 | À valider |
| AC-006 | Cinq fichiers modifiés | Diagnostics statiques | P-001 | Réussi |
| AC-007 | Périmètre autorisé | Contrôle des fichiers touchés et des exclusions | P-004 | Réussi |
| AC-008 | `OuvrirFenetreRecherchePersonneMorale()` | Test du clic anticipé et absence de l'erreur `indexOf` sur `null` | P-006, P-005 | À valider runtime |
| AC-009 | `OuvrirFenetreSelectionAdresse()` | Vérifier la création du frame et l'ouverture de `ValidationAdresseWindow` | P-007, P-005 | À valider runtime |
| AC-010 | Handler de salutation | Vérifier l'absence de `this.val is not a function` | P-008, P-005 | À valider runtime |
| BR-010 | `AMF.SaisieDossierDsr.js`, callback `ready` | Vérifier que les sélecteurs exécutés avant les handlers sont valides | P-009 | Réussi statique |
| SC-008 | Handler `.selection-adresse` | Vérifier que le callback `ready` atteint l'enregistrement du handler | P-009, P-005 | À valider runtime |
| AC-011 | Initialisation DSR et handler adresse | Vérifier l'absence d'exception avant l'enregistrement de `.selection-adresse` | P-009, P-005 | À valider runtime |
| TASK-001 | Cadrage de la régression | Analyse safeHtml / vues / JavaScript | P-001, P-002, P-003 | Réussi |
| TASK-002 | Sélection d'adresse | Inspection du code et diagnostics | P-001, P-002 | Réussi |
| TASK-003 | Recherche personne morale | Inspection du code et diagnostics | P-001, P-003 | Réussi |
| TASK-004 | Sécurité | Inspection ciblée | P-004 | Réussi |
| TASK-005 | Validation mode Ajout | Exécution navigateur | P-005 | À valider |
| TASK-006 | Modes verrouillés | Exécution navigateur | P-005 | À valider |
| TASK-007 | Condition de course URL/Telerik | Diagnostic et correction JavaScript | P-006 | Réussi statique |
| TASK-008 | Iframes supprimés par `safeHtml()` | Correction JavaScript et diagnostics | P-007 | Réussi statique |
| TASK-009 | Lecture de la salutation | Correction de `this.val()` et diagnostics | P-008 | Réussi statique |
| TASK-010 | Enregistrement des handlers après initialisation | Correction des sélecteurs jQuery mal fermés et diagnostics | P-009 | Réussi statique |

## Preuves

- **P-001 — Diagnostics statiques :** aucun diagnostic signalé sur `AMF.SaisieDossierDsr.js`, `AMF.RecherchePersonneMorale.js`, `SelectionAdresse.ascx`, `SaisieDossierDsrAdministrateur.aspx` et `PersonneMoraleGenererFenetreRecherche.ascx`, vérifié le 2026-10-15.
- **P-002 — Inspection du bouton adresse :** le bouton ne contient plus d'`onclick`, utilise `selection-adresse`, `name` et `title`, vérifié le 2026-10-15.
- **P-003 — Inspection de la recherche personne morale :** l'URL et le titre sont exposés par champs cachés et la fenêtre Telerik est initialisée après injection, vérifié le 2026-10-15.
- **P-004 — Contrôle de sécurité et périmètre :** `safeHtml()` n'a pas été assoupli ; aucun fichier de configuration sensible ni chemin exclu n'a été modifié, vérifié le 2026-10-15.
- **P-005 — Validation runtime navigateur :** preuve attendue pour les quatre boutons et les modes métier ; non produite dans la session actuelle.
- **P-006 — Correction statique de la condition de course :** les ouvertures anticipées sont mises en attente jusqu'à la fin de la génération AJAX ; aucun diagnostic signalé sur `AMF.RecherchePersonneMorale.js`, vérifié le 2026-10-15.
- **P-007 — Correction statique des iframes :** `framewindow` et `iframeRecherchePersonneMorale` sont créés côté JavaScript statique après la sanitisation ; aucun diagnostic signalé sur les scripts modifiés, vérifié le 2026-10-15.
- **P-008 — Correction statique du handler de salutation :** `this.val()` est remplacé par `$(this).val()` ; aucun diagnostic signalé sur `AMF.SaisieDossierDsr.js`, vérifié le 2026-10-15.
- **P-009 — Correction du blocage du `ready` :** les sélecteurs jQuery mal fermés sont corrigés dans `AMF.SaisieDossierDsr.js`; la recherche ciblée ne trouve plus de motif mal formé et `get_errors` retourne `No errors found`, vérifié le 2026-10-15.
