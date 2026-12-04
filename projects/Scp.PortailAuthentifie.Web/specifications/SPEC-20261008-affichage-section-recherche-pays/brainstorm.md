# Brainstorm — SPEC-20261008-affichage-section-recherche-pays

État : **Brouillon** — 2026-10-08.

## Besoin observé

Le formulaire Canada contient `SectionRecherche`; les formulaires USA et Autre ne la rendent pas. Le changement de pays passe par une requête AJAX qui remplace le formulaire. Le besoin demande que l'affichage suive le bouton radio sélectionné, y compris lors du retour vers Canada.

## Options

1. **S'appuyer uniquement sur le partial retourné par le serveur.** Les partials semblent déjà distinguer les pays; l'affichage ne change toutefois qu'après réception/remplacement de la réponse.
2. **Ajuster localement la visibilité au changement du bouton radio, tout en conservant le remplacement AJAX existant.** Répond au besoin d'affichage lié au choix et limite le changement au script de la fonctionnalité.
3. **Modifier le contrôleur ou les partials.** Non retenue à ce stade : l'inspection statique montre déjà des rendus distincts par pays et ces fichiers sont hors périmètre annoncé.

## Proposition à valider

Privilégier un ajustement local dans le gestionnaire `change` de `RadioButtonPays`, conditionné par la valeur du radio sélectionné, sans toucher au contrat AJAX ni au rendu serveur. Vérifier que le formulaire Canada reçu après le changement réaffiche bien la section.

## Risques et questions

- Confirmer l'ordre entre mise à jour locale et remplacement AJAX.
- Vérifier les changements successifs de pays, notamment le retour depuis USA ou Autre vers Canada.
- Aucun test navigateur n'a été exécuté à ce stade.
