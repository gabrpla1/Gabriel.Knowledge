# Correction du test LAD — association de la deuxième pièce et reprise des documents existants

- **Statut :** accepted
- **Projet :** `scp-portail-authentifie`
- **Owner team :** non précisée
- **Créé le :** 2026-09-25
- **Vérifié le :** 2026-09-25
- **Supersedes :** null

## Contexte

Le rapport du scénario montrait deux lignes contenant `Misa1.pdf`, alors qu’aucun champ de téléversement n’était visible pour la pièce attendue. Le test Playwright devait conserver l’association entre la deuxième pièce et sa ligne malgré la reconstruction ou l’état courant du DOM.

## Cause et correction validée

- L’identifiant de la checkbox de la deuxième pièce est capturé avant l’appel à `check()` afin de préserver l’association avec la ligne correspondante.
- La pièce est ensuite associée à sa ligne à partir de cet identifiant, au lieu d’utiliser une recherche globale.
- La sélection porte sur une ligne ne contenant pas encore de fichier, ce qui évite de réutiliser une ligne déjà occupée par `Misa1.pdf`.
- Si deux documents sont déjà présents, le test reprend l’état existant et recherche une ligne encore disponible plutôt que d’attendre un champ visible qui ne peut plus apparaître sur les lignes déjà remplies.

## Receipt de validation

| Date | Vérification | Résultat |
| --- | --- | --- |
| 2026-09-25 | Diagnostics statiques `get_errors` | Réussi |
| 2026-09-25 | `npx tsc --noEmit` | Réussi |
| 2026-09-25 | Exécution fonctionnelle du scénario | Non relancée |

## Impact et limites

- Le correctif concerne uniquement le scénario Playwright de dépôt de demande institutionnelle.
- Aucun fichier de configuration, secret, identifiant sensible ou donnée d’environnement n’est requis par cette correction.
- L’exécution fonctionnelle reste à effectuer dans un environnement autorisé avec des données de test appropriées.

## Classification des faits

- **Confirmé :** rapport avec deux lignes `Misa1.pdf` et absence de champ visible ; identifiant de checkbox capturé avant `check()` ; sélection d’une ligne sans fichier restant ; reprise lorsque deux documents sont déjà présents ; validations `get_errors` et `npx tsc --noEmit` réussies le 2026-09-25.
- **À valider :** comportement fonctionnel lors d’une exécution réelle du scénario.
