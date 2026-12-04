# Brainstorm — SPEC-20261015-correction-historique-incident-securite

**Date :** 2026-10-15  
**Statut :** Conclu — validation runtime restante  

## Problème reformulé

Le bouton historique est rendu dans une réponse AJAX. Après l’ajout de `safeHtml()`, le script inline qui annulait la soumission native est supprimé. Le navigateur poste donc vers l’action courante `Index`, alors que l’action attendue est `_RemplirGrilleHistoriqueTransmission`.

## Options évaluées

### Option A — Ajouter une action POST `Index`

- **Avantage :** masque directement l’exception.
- **Inconvénients :** ne corrige pas le mauvais contrat JavaScript ; risque de traiter une requête inattendue ; conserve la dépendance au script inline supprimé.
- **Décision :** rejetée.

### Option B — Réautoriser les balises `script` dans `safeHtml()`

- **Avantage :** restaure le comportement historique avec peu de code.
- **Inconvénients :** affaiblit la correction CWE-79 et réintroduit l’exécution de scripts issus d’un fragment AJAX.
- **Décision :** rejetée.

### Option C — Déplacer seulement le gestionnaire vers le JavaScript externe

- **Avantage :** corrige la soumission vers `Index` ; faible changement.
- **Inconvénient :** la grille Telerik injectée dans le fragment peut encore perdre son script d’initialisation.
- **Décision :** insuffisante seule.

### Option D — Rendre la grille dans la page principale et déléguer l’événement

- **Avantages :** conserve `safeHtml()`, permet à Telerik de s’initialiser dans le rendu principal, évite la soumission native et permet `rebind()` après sélection.
- **Inconvénients :** déplace le markup de la grille entre deux vues ; nécessite une validation Playwright.
- **Décision :** retenue.

## Décision proposée

Retenir l’option D :

1. conserver le détail de l’incident dans la vue partielle ;
2. rendre `grilleHistoriqueTransmission` dans `Index.aspx` ;
3. injecter le détail uniquement dans `incident-selection-content` ;
4. utiliser un gestionnaire délégué dans `AMF.GestionIncidentSecurite.js` ;
5. appeler `rebind()` au clic ;
6. ne pas modifier l’allowlist DOMPurify.

## Risques résiduels

- Le scénario Playwright doit confirmer que Telerik déclenche bien la requête après `rebind()`.
- Le rendu réel des colonnes et du bouton `Télécharger` doit être vérifié dans l’environnement applicatif.
- Une exécution runtime est nécessaire avant de passer la spécification à `accepted`.

## Questions ouvertes

- Le scénario Playwright est-il exécutable avec les données et l’environnement actuellement disponibles ?
- Le téléchargement PDF utilise-t-il toujours l’une des deux routes documentaires attendues ?
