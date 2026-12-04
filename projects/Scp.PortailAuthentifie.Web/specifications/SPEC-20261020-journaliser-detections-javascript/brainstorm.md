# Brainstorm — SPEC-20261020-journaliser-detections-javascript

**État :** Décision validée

## Options

1. **Ajouter contrôleur/action au journal existant.** Faible changement; relie l’événement au contexte MVC et à `ViewPath`. Ne prétend pas distinguer JavaScript légitime et injection.
2. **Journaliser les extraits de HTML/JavaScript.** Peut faciliter l’analyse de certains cas, mais expose le contenu dynamique, augmente les risques de données sensibles et de log forging; option écartée.
3. **Instrumenter les sources de données non fiables ou effectuer une analyse DOM structurée.** Potentiellement plus probant pour établir un flux d’injection, mais dépasse le besoin actuel et demande une conception séparée.

## Proposition

Retenir l’option 1 : enrichir uniquement l’avertissement existant avec les valeurs de route `controller` et `action`, en conservant le chemin de vue et les indicateurs; n’émettre l’avertissement que si l’environnement vaut `EnvironnementsExecution.Unitaire`. Limiter les valeurs de route à 100 caractères ASCII et le chemin de vue à 260 caractères ASCII avec les allowlists documentées dans la SPEC. Ne pas journaliser le HTML rendu, le payload, les paramètres, ni des valeurs issues des modèles.

## Risques et limites

- `script-tag`, `javascript-url` et `inline-event-handler` sont des signaux; ils peuvent correspondre à du code légitime.
- Les journaux doivent être utilisés pour localiser et examiner le code source; ils ne constituent pas une confirmation de vulnérabilité.
- Le comportement de rendu doit rester identique, y compris si une valeur de route est absente.

## Décision

Option 1 et la restriction de journalisation à `EnvironnementsExecution.Unitaire` validées par l’utilisateur le 2026-10-20.
