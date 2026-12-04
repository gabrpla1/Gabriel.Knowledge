# Brainstorm — SPEC-20261015-correction-boutons-dsr-safehtml

**Date :** 2026-10-15  
**Statut :** Conclu — validation runtime restante  

## Problème reformulé

Les fragments HTML DSR sont maintenant nettoyés avant injection. Les scripts inline et les attributs `onclick` ne peuvent donc plus porter le comportement des boutons adresse et assureur. Le correctif doit restaurer les interactions sans affaiblir la protection XSS.

## Options évaluées

### Option A — Réautoriser les scripts et les handlers inline

- **Avantage :** restauration rapide du comportement historique.
- **Inconvénients :** affaiblissement direct de `safeHtml()`, réintroduction de code exécutable issu de fragments AJAX et risque XSS.
- **Décision :** rejetée.

### Option B — Désactiver `safeHtml()` pour les fragments concernés

- **Avantage :** les scripts existants seraient conservés.
- **Inconvénients :** suppression d'une barrière de sécurité et non-conformité au correctif DOM XSS.
- **Décision :** rejetée.

### Option C — Externaliser uniquement les handlers

- **Avantage :** faible modification et conservation de la sanitisation.
- **Inconvénients :** les fenêtres Telerik générées dynamiquement peuvent rester non initialisées ; l'URL de recherche personne morale peut encore dépendre d'une variable inline supprimée.
- **Décision :** insuffisante seule.

### Option D — Externaliser les handlers et réinitialiser explicitement Telerik

- **Avantages :** conserve `safeHtml()`, fonctionne avec du HTML non exécutable et traite l'initialisation après injection.
- **Inconvénients :** nécessite une validation navigateur et une attention particulière aux sélecteurs et aux paramètres transmis par le fragment.
- **Décision :** retenue.

## Décision retenue

1. Conserver `AMF.Security.safeHtml()` sans changement.
2. Utiliser un handler délégué statique pour la classe `selection-adresse`.
3. Transmettre le préfixe et le type d'adresse dans des attributs HTML non exécutables.
4. Charger `AMF.Adresse.js` au niveau de la page administrateur.
5. Transmettre l'URL et le titre de la recherche personne morale dans des champs cachés.
6. Réinitialiser explicitement `FenetreRecherchePersonneMorale` après injection du fragment.
7. Ne pas modifier la logique métier qui désactive les boutons selon le mode du dossier.

## Risques résiduels

- La compatibilité réelle entre le markup Telerik injecté et `tWindow()` doit être confirmée dans un navigateur.
- Les trois boutons assureur doivent être testés séparément en mode `Ajout`.
- Les modes `Consultation`, `Modification` et `Retrait` doivent être vérifiés pour éviter une réactivation involontaire.
- Les handlers inline résiduels de `rechAdministrateur` et du bouton Annuler ne sont pas couverts par ce lot.

## Questions ouvertes

- Le scénario Playwright existant peut-il atteindre le formulaire administrateur avec les données de test disponibles ?
- La fenêtre d'adresse et la fenêtre personne morale possèdent-elles exactement les instances Telerik attendues après injection ?
- Faut-il ouvrir un lot séparé pour les handlers inline résiduels du détail administrateur ?
