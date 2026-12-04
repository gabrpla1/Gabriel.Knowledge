# Brainstorm — SPEC-20261009-preserver-municipalite-existante

État : **Brouillon** — 2026-10-09.

## Problème

La municipalité est absente à l'ouverture initiale d'une adresse existante, alors que les autres champs sont affichés et que le flux après recherche a été corrigé séparément.

## Options

1. **Préserver la valeur serveur lors de l'initialisation initiale.** Évite que la logique de résultats de recherche efface les données préremplies; recommandée à vérifier avec un test rouge.
2. **Réparer la sérialisation initiale pour aligner les listes de rues et municipalités.** Peut être nécessaire si l'incohérence est dans le modèle, mais cette modification dépasserait le périmètre approuvé et demanderait un nouvel arrêt/accord.
3. **Réutiliser sans condition le calcul de municipalité après recherche au chargement.** Non retenue en première intention : l'état initial n'est pas forcément une réponse de recherche et ses listes peuvent avoir une autre cardinalité.

## Hypothèse proposée

`initialiserResultat()` applique au chargement la même correspondance par index utilisée après recherche. Le modèle initial sérialise la municipalité existante avec une liste qui peut ne pas être parallèle aux options de rue. Vérifier en premier lieu le HTML et l'état DOM du test (sans conserver la valeur) avant de modifier le script.

## Risques et questions

- Confirmer par un test que la valeur est présente dans le rendu serveur puis effacée par JavaScript.
- La correction doit distinguer ouverture initiale et réponse de recherche; ne pas modifier la règle de sélection après recherche.
- Ne jamais journaliser ou inclure la municipalité réelle dans une assertion ou un artefact.
- Si la valeur est absente dès le rendu serveur, le périmètre script/test ne suffit pas : suspendre et demander une nouvelle autorisation.
