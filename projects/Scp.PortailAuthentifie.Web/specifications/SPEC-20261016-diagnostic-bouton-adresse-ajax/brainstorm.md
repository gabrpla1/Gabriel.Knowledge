# Brainstorm — SPEC-20261016-diagnostic-bouton-adresse-ajax

**Statut :** Brouillon  
**Date :** 2026-10-16

## Problème observé

Le fragment AJAX fourni contient un bouton dont l’action est portée par `onclick`, des scripts (dont du code d’initialisation Telerik) et un iframe. `safeHtml()` ne permet pas ces contenus exécutables/éléments ; l’injection conserve donc du HTML visible sans nécessairement conserver le comportement associé.

## Options

### Option A — Garder l’assainisseur strict et déplacer le comportement dans des scripts statiques

- Enregistrer un handler délégué dans un script chargé par la page hôte.
- Transmettre uniquement les paramètres nécessaires par des attributs HTML non exécutables autorisés, ou des sélecteurs stables.
- Charger les dépendances de confiance hors du fragment et initialiser/créer la fenêtre/iframe après l’injection.
- **Avantages :** maintient la frontière de sécurité et survit aux réinsertions AJAX.
- **Risques :** nécessite de vérifier les dépendances déjà chargées et les instances Telerik existantes.
- **Évaluation :** option recommandée, sous réserve de validation dans le navigateur.

### Option B — Ajouter `onclick`, `script` ou `iframe` à l’allowlist

- **Avantage :** rapproche le rendu de l’ancien comportement inline.
- **Risques :** réintroduit l’exécution de contenu non fiable, élargit l’exposition DOM XSS et va à l’encontre de l’invariant sécurité.
- **Évaluation :** rejetée.

### Option C — Remplacer la réponse HTML par des données et reconstruire l’interface

- **Avantage :** sépare les données du markup et rend les handlers explicitement contrôlés.
- **Risques :** changement plus large du contrat serveur/client et du rendu MVC legacy.
- **Évaluation :** alternative possible à long terme ; disproportionnée pour le diagnostic actuel.

## Proposition

Retenir l’option A pour un correctif ultérieur : conserver `AMF.Security.safeHtml()` sans assouplissement, déléguer le clic depuis un script statique et garantir que la fenêtre, son iframe et ses dépendances sont initialisés côté client après insertion.

## Questions ouvertes

- Le symptôme rapporté concerne-t-il uniquement le bouton d’adresse, ou également l’initialisation des datepickers visible dans le même fragment ?
- Les dépendances d’adresse sont-elles déjà chargées statiquement par la page hôte, ou uniquement émises dans la réponse AJAX ?
- Une instance Telerik de fenêtre existe-t-elle avant l’insertion du fragment, ou doit-elle être reconstruite après chaque insertion ?
- Quels scénarios navigateur/Playwright sont disponibles pour prouver l’ouverture et la sélection d’adresse ?
