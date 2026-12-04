# Brainstorm — SPEC-20261016-adresse-administrateur

- **État** : Brouillon

## Hypothèses initiales

1. `safeHtml` transforme ou encode le fragment contenant le bouton, empêchant la création du nœud interactif attendu.
2. Le bouton est recréé dynamiquement après le branchement direct du gestionnaire; une délégation d’événement serait nécessaire.
3. L’identifiant ou l’attribut contenant `Administrateur.Adresse` a changé ou est encodé, rendant le sélecteur invalide ou sans correspondance.
4. Une protection ajoutée retire un attribut `onclick`, une URL ou une donnée utilisée par le gestionnaire.
5. Une erreur est absorbée par une couche commune ou le gestionnaire n’est jamais chargé sur cette vue.

## Critères de choix

- Maintien de la protection XSS.
- Correctif local, explicite et testable.
- Absence de dépendance à du HTML de confiance fabriqué depuis une valeur utilisateur.
- Compatibilité avec le cycle de rendu dynamique existant.
- Non-régression des autres boutons ou champs utilisant le même composant.

## Décision

Retenir le pattern « page parente active, fragment AJAX passif » : les fenêtres Telerik, iframes créées depuis des constantes, dépendances et gestionnaires résident hors de la réponse assainie. `safeHtml` reste strict.

## Alternatives écartées

- Autoriser `onclick`, `script` ou `iframe` globalement dans DOMPurify : régression CWE-79.
- Réexécuter les scripts extraits de la réponse AJAX : équivalent à exécuter du contenu non fiable.
- Revenir à `.html(data)` : réouverture directe du sink DOM XSS.
- Continuer à reconstruire silencieusement le widget depuis la partielle : dépendance fragile au chargement implicite de `tWindow` et autres initialisations supprimées.
