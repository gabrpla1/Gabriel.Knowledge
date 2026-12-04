# Tâches — SPEC-20261015-correction-boutons-dsr-safehtml

**Statut global :** À valider  
**Projet :** scp-portail-authentifie  
**Owner :** orchestrator  
**Owner team :** equipe-a  

## TASK-001 — Cadrer la régression des boutons DSR

- **Objectif :** identifier l'impact de `safeHtml()` sur les boutons adresse et assureur.
- **Périmètre :** vues partielles, page administrateur, JavaScript statique et mécanisme Telerik.
- **Entrées :** symptômes signalés, code applicatif autorisé, diagnostic de la session du 2026-10-15.
- **Résultat attendu :** cause racine, périmètre et critères de validation identifiés.
- **Validation :** analyse des scripts inline supprimés, des handlers et des fenêtres générées dynamiquement.
- **Propriétaire :** orchestrator.
- **État d'exécution :** Réussi.
- **Validation de cadrage :** Validée.
- **Preuve :** diagnostic statique et autorisation utilisateur du 2026-10-15.

## TASK-002 — Externaliser la sélection d'adresse

- **Objectif :** rendre `btnSelectionAdresse` fonctionnel après sanitisation.
- **Périmètre :** `SelectionAdresse.ascx`, `AMF.SaisieDossierDsr.js` et chargement dans `SaisieDossierDsrAdministrateur.aspx`.
- **Entrées :** préfixe d'adresse, type d'adresse et fenêtre `ValidationAdresseWindow`.
- **Résultat attendu :** handler statique délégué, paramètres conservés et ouverture de la fenêtre Telerik.
- **Validation :** inspection statique et diagnostics des fichiers modifiés.
- **Propriétaire :** dev-frontend.
- **État d'exécution :** Réussi.
- **Validation de cadrage :** Validée.
- **Preuve :** P-001 et P-002.

## TASK-003 — Externaliser la recherche personne morale

- **Objectif :** rétablir les boutons `rechAssureur1`, `rechAssureur2` et `rechAssureur3` sans script inline.
- **Périmètre :** `PersonneMoraleGenererFenetreRecherche.ascx` et `AMF.RecherchePersonneMorale.js`.
- **Entrées :** URL et titre de recherche, conteneur de fenêtre Telerik.
- **Résultat attendu :** URL et titre transmis par champs cachés ; fenêtre initialisée après injection sécurisée.
- **Validation :** inspection du fragment, du code JavaScript et des diagnostics statiques.
- **Propriétaire :** dev-frontend.
- **État d'exécution :** Réussi.
- **Validation de cadrage :** Validée.
- **Preuve :** P-001 et P-003.

## TASK-004 — Contrôler la non-régression sécurité

- **Objectif :** préserver la protection DOM XSS existante.
- **Périmètre :** usage de `safeHtml()`, absence d'élargissement de l'allowlist et absence de configuration sensible.
- **Entrées :** fichiers modifiés et règles `security-regulatory`.
- **Résultat attendu :** aucune réautorisation de script, aucun secret et aucun fichier exclu touché.
- **Validation :** revue statique ciblée.
- **Propriétaire :** reviewer.
- **État d'exécution :** Réussi.
- **Validation de cadrage :** Validée.
- **Preuve :** P-004.

## TASK-005 — Valider le parcours navigateur en mode Ajout

- **Objectif :** démontrer le fonctionnement des quatre boutons concernés.
- **Périmètre :** formulaire administrateur DSR et fenêtres adresse/personne morale.
- **Entrées :** environnement applicatif et données de test non sensibles.
- **Résultat attendu :** clic fonctionnel sur `btnSelectionAdresse`, `rechAssureur1`, `rechAssureur2` et `rechAssureur3`.
- **Validation :** scénario navigateur ou Playwright ; observer l'ouverture des fenêtres et l'absence de navigation inattendue.
- **Propriétaire :** qa-validator.
- **État d'exécution :** À valider.
- **Validation de cadrage :** Validée.
- **Preuve attendue :** P-005.

## TASK-006 — Vérifier les modes métier verrouillés

- **Objectif :** confirmer que le correctif ne modifie pas le verrouillage existant.
- **Périmètre :** modes `Consultation`, `Modification` et `Retrait`.
- **Entrées :** formulaires représentatifs et règles métier existantes.
- **Résultat attendu :** les boutons restent verrouillés lorsque le mode l'impose.
- **Validation :** vérification navigateur ciblée.
- **Propriétaire :** qa-validator.
- **État d'exécution :** À valider.
- **Validation de cadrage :** Validée.
- **Preuve attendue :** P-005.

## TASK-007 — Corriger la condition de course de la fenêtre personne morale

- **Objectif :** empêcher l'appel à `indexOf` lorsque l'URL de recherche n'est pas encore disponible.
- **Périmètre :** `AMF.RecherchePersonneMorale.js`, génération AJAX et ouverture de `FenetreRecherchePersonneMorale`.
- **Entrées :** erreur runtime `urlInitiale.indexOf` sur une valeur `null` et ordre d'exécution des handlers.
- **Résultat attendu :** une ouverture anticipée est mise en attente jusqu'à la disponibilité de l'URL et de l'instance Telerik.
- **Validation :** analyse du flux asynchrone, diagnostic statique JavaScript et test runtime à rejouer.
- **Propriétaire :** dev-frontend.
- **État d'exécution :** Réussi.
- **Validation de cadrage :** Validée.
- **Preuve :** P-006 ; P-005 reste nécessaire pour la validation navigateur.

## TASK-008 — Recréer les iframes supprimés par la sanitisation

- **Objectif :** permettre aux fenêtres adresse et personne morale d'afficher leur contenu après `safeHtml()`.
- **Périmètre :** `AMF.SaisieDossierDsr.js` et `AMF.RecherchePersonneMorale.js`.
- **Entrées :** markup Telerik contenant `framewindow` et `iframeRecherchePersonneMorale`, supprimés par l'allowlist actuelle.
- **Résultat attendu :** les iframes de confiance sont créés côté JavaScript statique avant l'affectation de leur source.
- **Validation :** inspection statique des éléments créés et diagnostics JavaScript ; validation navigateur attendue.
- **Propriétaire :** dev-frontend.
- **État d'exécution :** Réussi.
- **Validation de cadrage :** Validée.
- **Preuve :** P-007 ; P-005 reste nécessaire pour la validation navigateur.

## TASK-009 — Corriger la lecture de la salutation

- **Objectif :** supprimer l'appel invalide `this.val()` dans le handler `change`.
- **Périmètre :** `AMF.SaisieDossierDsr.js`, synchronisation du champ `PersonneRessource.IdSalutation`.
- **Entrées :** erreur runtime `this.val is not a function` sur un élément `HTMLSelectElement`.
- **Résultat attendu :** la valeur est lue avec `$(this).val()` et recopiée sans exception.
- **Validation :** inspection statique et diagnostics JavaScript ; validation navigateur attendue.
- **Propriétaire :** dev-frontend.
- **État d'exécution :** Réussi.
- **Validation de cadrage :** Validée.
- **Preuve :** P-008 ; P-005 reste nécessaire pour la validation navigateur.

## TASK-010 — Rétablir l'enregistrement des handlers après l'initialisation DSR

- **Objectif :** empêcher une exception d'initialisation de bloquer le handler `selection-adresse`.
- **Périmètre :** sélecteurs jQuery mal fermés dans `AMF.SaisieDossierDsr.js`, notamment dans `rafraichirEtatPage()` et les fonctions appelées pendant le `ready`.
- **Entrées :** bouton présent dans le DOM mais sans réaction ; ordre d'exécution du callback `ready`.
- **Résultat attendu :** l'initialisation de la page s'exécute jusqu'à l'enregistrement de `.selection-adresse`.
- **Validation :** recherche ciblée des sélecteurs mal formés et diagnostics JavaScript sans erreur.
- **Propriétaire :** dev-frontend.
- **État d'exécution :** Réussi.
- **Validation de cadrage :** Validée.
- **Preuve :** P-009 ; P-005 reste nécessaire pour la validation navigateur.
