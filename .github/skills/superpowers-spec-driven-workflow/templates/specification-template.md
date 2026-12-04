# Specification — SPEC-XXX

> Modèle documentaire non applicatif. Remplacer les placeholders et conserver les identifiants stables.

## Métadonnées

- **Mode :** léger | complet
- **Objectif :** [résultat observable]
- **Bounded context :** [contexte]
- **Périmètre :** [inclus]
- **Exclusions :** [explicitement exclu]
- **Statut :** Brouillon | En cours | Réussi | À valider | Bloqué | Échoué
- **Dossier :** `<memory.root>/specifications/SPEC-YYYYMMDD-slug/`
- **Artefacts créés :** [chemins réels ; en mode léger, indiquer les sections regroupées]

## Contexte et vocabulaire

| ID | Terme | Définition | Ambiguïté | Statut |
| --- | --- | --- | --- | --- |
| VOC-001 | [terme] | [définition] | [écart] | Confirmé / Inféré / À valider |

## Use cases

### UC-001 — [nom]

- **Acteur :** [rôle]
- **Déclencheur :** [événement]
- **Préconditions :** [conditions]
- **Flux nominal :** [étapes]
- **Alternatives/erreurs :** [résultats attendus]
- **Postconditions :** [état garanti]

## Règles, invariants et scénarios

- **BR-001 :** [règle, source, conséquence, statut]
- **INV-001 :** [propriété toujours vraie, frontière, statut]

### SC-001 — [nom]

- **Given :** [contexte]
- **When :** [action]
- **Then :** [résultat observable]
- **And :** [effet ou invariant]

## Critères d’acceptation

| ID | Critère observable | Priorité | Scénarios liés | Preuve attendue | Statut |
| --- | --- | --- | --- | --- | --- |
| AC-001 | [résultat mesurable] | Must / Should / Could | SC-001 | [test/contrôle] | À valider |

## TASK exécutables

- **TASK-001 — [nom]**
  - **Objectif :** [résultat]
  - **Périmètre :** [fichiers/symboles autorisés et exclusions]
  - **Entrées :** [IDs, préconditions, données non sensibles]
  - **Résultat attendu :** [état produit]
  - **Validation :** [test/contrôle et preuve]
  - **Validation de cadrage :** À valider | Validée — [preuve]
  - **État :** À faire

## Preuves et checkpoint

- **Preuves :** [références non sensibles aux résultats]
- **Checkpoint :** [chemin ou `Non applicable`]
- **Questions ouvertes :** [éléments À valider]
