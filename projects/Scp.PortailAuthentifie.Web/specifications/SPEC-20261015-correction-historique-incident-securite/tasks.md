# Tâches — SPEC-20261015-correction-historique-incident-securite

**Statut global :** À valider  
**Projet :** scp-portail-authentifie  
**Owner team :** equipe-a  

## TASK-001 — Cadrer la régression MVC / safeHtml

- **Objectif :** identifier la cause de la soumission vers `Index`.
- **Périmètre :** contrôleur, vue partielle, JavaScript et test Playwright du signalement d’incident.
- **Entrées :** stack trace MVC, scénario `EXTRANET-SIGNAL-INCIDENT-003-PM`, code autorisé.
- **Résultat attendu :** cause racine et correction cible identifiées.
- **Validation :** analyse croisée de l’action HTTP, du gestionnaire de clic et de `safeHtml()`.
- **Propriétaire :** orchestrator.
- **État d’exécution :** Réussi.
- **Validation de cadrage :** Validée.
- **Preuve :** diagnostic du 2026-10-15 et autorisation utilisateur du 2026-10-15.

## TASK-002 — Sortir la grille Telerik du contenu sanitizé

- **Objectif :** permettre l’initialisation fiable de la grille historique.
- **Périmètre :** `Index.aspx` et `SelectionIncidentSecurite.ascx`.
- **Entrées :** grille Telerik existante et contrat `_RemplirGrilleHistoriqueTransmission`.
- **Résultat attendu :** grille rendue dans la page principale ; vue partielle limitée au détail.
- **Validation :** diagnostics statiques et inspection de la structure des vues.
- **Propriétaire :** dev-frontend.
- **État d’exécution :** Réussi.
- **Validation de cadrage :** Validée.
- **Preuve :** P-001 et P-003.

## TASK-006 — Corriger l’alignement du panneau historique

- **Objectif :** empêcher la grille de recouvrir les champs et les boutons du détail.
- **Périmètre :** structure HTML de `Index.aspx` autour de `detail-selection-incident-securite`.
- **Entrées :** éléments flottants legacy de `SelectionIncidentSecurite.ascx` et grille Telerik.
- **Résultat attendu :** grille affichée dans le panneau de détail, sous le bouton historique, avec une largeur centrée.
- **Validation :** contrôle statique des conteneurs `clear: both`, `overflow: hidden`, de l’ordre DOM et des diagnostics de la vue.
- **Propriétaire :** dev-frontend.
- **État d’exécution :** Réussi.
- **Validation de cadrage :** Validée.
- **Preuve :** P-001, P-003 et P-004.

## TASK-003 — Externaliser le gestionnaire du bouton historique

- **Objectif :** empêcher la soumission native vers `Index`.
- **Périmètre :** `AMF.GestionIncidentSecurite.js`.
- **Entrées :** bouton injecté dynamiquement dans `incident-selection-content`.
- **Résultat attendu :** gestionnaire délégué, `preventDefault()` et `rebind()` de la grille.
- **Validation :** diagnostic JavaScript, vérification du sélecteur et de l’URL d’action.
- **Propriétaire :** dev-frontend.
- **État d’exécution :** Réussi.
- **Validation de cadrage :** Validée.
- **Preuve :** P-001 et P-003.

## TASK-004 — Vérifier le parcours Playwright

- **Objectif :** démontrer le comportement fonctionnel complet.
- **Périmètre :** scénario `EXTRANET-SIGNAL-INCIDENT-003-PM - consulte l'historique après fermeture`.
- **Entrées :** incident créé puis fermé par les scénarios précédents.
- **Résultat attendu :** POST historique HTTP 200, grille visible, bouton `Télécharger`, PDF HTTP 200.
- **Validation :** exécution réelle du scénario Playwright.
- **Propriétaire :** qa-validator.
- **État d’exécution :** À valider.
- **Validation de cadrage :** Validée.
- **Preuve attendue :** P-002.

## TASK-005 — Contrôle sécurité et non-régression

- **Objectif :** vérifier qu’aucun affaiblissement de la correction CWE-79 n’a été introduit.
- **Périmètre :** usages de `safeHtml()`, absence de script inline fonctionnel dans la vue partielle, absence de configuration sensible modifiée.
- **Entrées :** diff applicatif et règles security-regulatory.
- **Résultat attendu :** sanitisation conservée et aucune donnée sensible ajoutée.
- **Validation :** revue statique ciblée.
- **Propriétaire :** reviewer.
- **État d’exécution :** Réussi.
- **Validation de cadrage :** Validée.
- **Preuve :** P-001 et P-003.
