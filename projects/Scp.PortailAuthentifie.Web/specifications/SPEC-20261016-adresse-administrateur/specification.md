# SPEC-20261016-adresse-administrateur

- **Mode** : complet
- **État** : Terminé — cycle complet confirmé manuellement par l’utilisateur dans Edge et Chrome le 2026-10-16; build et tests Playwright non exécutés
- **Domaine** : application
- **Bounded context** : saisie du dossier DSR — renseignements de l’administrateur
- **Date** : 2026-10-16

## Contexte

Dans la fonctionnalité `SaisieDossierDsrAdministrateur`, l’activation du bouton associé à `Administrateur.Adresse` ne produit aucune action visible et aucune erreur. Des corrections antérieures, possiblement liées à l’introduction de `safeHtml`, n’ont pas rétabli le comportement.

## Faits et hypothèses

- **Confirmé par l’utilisateur** : le clic ne déclenche aucune action observable et aucune erreur visible.
- **Confirmé par l’utilisateur** : plusieurs corrections ont déjà été tentées sans succès.
- **Inféré** : une interaction entre le rendu HTML sécurisé et le branchement JavaScript peut être en cause.
- **État final** : cause et chaîne technique documentées; comportement fonctionnel confirmé par l’utilisateur dans Edge et Chrome le 2026-10-16.

## Use case

### UC-001 — Ouvrir la saisie de l’adresse de l’administrateur

- **Acteur** : utilisateur autorisé saisissant un dossier DSR.
- **Déclencheur** : activation du bouton Adresse dans les renseignements de l’administrateur.
- **Préconditions** : écran de saisie chargé et section Administrateur disponible.
- **Flux nominal** : l’action Adresse attendue est déclenchée une seule fois.
- **Postcondition** : l’interface de saisie ou de sélection d’adresse prévue devient accessible.
- **Statut** : Réussi — parcours complet confirmé manuellement par l’utilisateur dans Edge et Chrome le 2026-10-16.

## Règles et invariants

- **INV-001** : la sécurisation du contenu HTML ne doit pas neutraliser le comportement interactif légitime du bouton.
- **INV-002** : la correction ne doit pas réintroduire une possibilité d’injection HTML ou de script.

## Scénario

### SC-001 — Activation du bouton Adresse

**Given** la page `SaisieDossierDsrAdministrateur` est chargée  
**When** l’utilisateur active le bouton `Administrateur.Adresse`  
**Then** l’action Adresse prévue est exécutée exactement une fois  
**And** aucune erreur JavaScript non gérée n’est produite.

## Critères d’acceptation

- **AC-001 (Must)** : la cause racine du clic sans effet est identifiée par une chaîne de preuves reliant rendu, sélecteur, gestionnaire et action attendue.
- **AC-002 (Must)** : une solution définitive minimale est proposée sans affaiblir l’encodage ou la protection XSS.
- **AC-003 (Must)** : les régressions potentielles et les validations nécessaires sont documentées.

## Périmètre

- Modification de configuration.
- Lecture ou modification du projet legacy exclu `NE_PAS_ARCHIVER.Scp.Extranet`.
- Données réelles ou sensibles.

L’autorisation d’implémentation applicative a été donnée par l’utilisateur le 2026-10-16 (« ok, tu peux avancer »). Le changement a été limité à la page DSR, au fragment ciblé, au mode passif partagé et au script DSR.

## Preuves attendues

- **PREUVE-ROUTAGE-001** : manifeste, exclusions et mémoire validés.
- **PREUVE-DIAGNOSTIC-001** : références de code démontrant la cause racine.
- **PREUVE-SECURITE-001** : analyse de l’impact de `safeHtml` et maintien de la protection XSS.
- **PREUVE-VALIDATION-001** : tests ou contrôles reproductibles recommandés.

## Diagnostic

### Mécanisme de régression confirmé

Le détail administrateur est chargé par AJAX puis injecté avec `AMF.Security.safeHtml(data)`. DOMPurify retire correctement les balises `script`, les gestionnaires `onclick` et l’`iframe` contenus dans la vue partielle. Par ailleurs, le `ScriptRegistrar` est rendu avec la page complète avant que la fenêtre déclarée dans la réponse AJAX soit connue. L’initialisation Telerik peut donc ne jamais être émise dans ce cycle, plutôt qu’être uniquement supprimée par DOMPurify. Le bouton reste visible, mais ses dépendances actives ne sont pas garanties.

### Cause résiduelle à forte confiance

Les corrections actuelles ont déplacé le clic vers un gestionnaire délégué et tentent de reconstruire la fenêtre. Toutefois, `OuvrirFenetreSelectionAdresse` quitte silencieusement lorsque le plug-in `tWindow` n’est pas disponible. Comme la fenêtre Telerik n’existe que dans la réponse AJAX assainie, le `ScriptRegistrar` de la page initiale n’a aucune garantie de charger ni d’initialiser le module Window. Ce chemin explique exactement « aucun message, aucune action ».

Le cycle fonctionnel complet a été confirmé par l’utilisateur dans Edge et Chrome le 2026-10-16. La présence de `$.fn.tWindow` n’a pas été relevée séparément dans la console; le parcours manuel a toutefois réussi.

## Solution définitive proposée

1. Rendre la vue partielle administrateur strictement passive : aucun `script`, `onclick`, `iframe` ou composant Telerik à initialiser dans la réponse AJAX.
2. Déclarer les fenêtres `ValidationAdresseWindow` et `FenetreSelectionPersonneMorale` une seule fois dans la page parente rendue initialement.
3. Charger les dépendances (`AMF.Adresse.js` et module Telerik Window) depuis la page parente afin que le `ScriptRegistrar` les connaisse avant son rendu et reste l’unique propriétaire de l’initialisation Telerik.
4. Conserver `safeHtml` strict, sans autoriser `script`, `onclick` ou `iframe`.
5. Relier les boutons dynamiques par des gestionnaires délégués externes, nommés et idempotents.
6. Appeler un initialiseur externe après chacune des trois injections AJAX afin de restaurer l’état métier, la validation et les comportements non inline, sans réinitialiser une seconde fois les fenêtres Telerik.
7. Remplacer les retours silencieux par une erreur diagnostique contrôlée en développement et un traitement d’échec utilisateur approprié, sans donnée sensible.

Cette solution supprime la dépendance au code actif assaini au lieu d’affaiblir DOMPurify.

## Validation requise

- Vérifier `typeof $.fn.tWindow` avant et après le correctif.
- Tester affichage initial, ajout et sélection d’une ligne.
- Vérifier Adresse, Recherche administrateur et Annuler.
- Vérifier qu’aucun `script`, `onclick`, `onerror`, `javascript:` ou attribut inattendu ne survit à `safeHtml`.
- Vérifier les modes Ajout, Modification, Consultation et Retrait.

## État après implémentation

- Les hôtes Telerik ont été déplacés dans la page parente, rendue avant le `ScriptRegistrar`.
- Le fragment administrateur utilise désormais le mode passif ciblé de `SelectionAdresse`; le rendu actif par défaut des autres consommateurs est préservé.
- Adresse, Recherche et Annuler sont raccordés par des handlers externes délégués. L’initialiseur du fragment s’exécute après affichage initial, ajout et sélection.
- `AMF.Security.js` et l’allowlist DOMPurify n’ont pas été modifiés.
- La revue et la validation statiques n’ont pas trouvé de défaut bloquant; diagnostics éditeur sans erreur sur les quatre fichiers applicatifs.
- L’utilisateur confirme avoir parcouru le cycle complet dans Edge et Chrome le 2026-10-16. La présence de `$.fn.tWindow` n’a pas été inspectée séparément; build et tests Playwright non exécutés. La preuve utilisateur est inscrite comme PREUVE-NAVIGATEUR-001 dans `traceability.md`.
