# Plan — Simplification de la mémoire et optimisation sélective des agents

- **Date :** 2026-10-06
- **Projet :** Scp.PortailAuthentifie.Web (`project_id: scp-portail-authentifie`)
- **Racine mémoire validée :** `projects/Scp.PortailAuthentifie.Web` (`path_base: knowledge-root`)
- **Statut :** plan proposé; aucune modification d'implémentation ni suppression autorisée par ce document.

## Objectif

Préparer, dans un lot d'implémentation ultérieurement autorisé, la suppression des dossiers mémoire projet `active/`, `conventions/` et `teams/`, la mise à jour cohérente de la documentation projet et de la gouvernance, et une optimisation sélective du workflow des agents. Conserver un parcours léger pour les demandes simples/localisées et les contrôles complets pour les travaux ambigus, multi-couches, de migration ou à risque élevé.

## Périmètre et faits établis

Le routage application et son manifeste ont été résolus avant ce plan. `memory_exclusions` est explicitement vide; l'exclusion applicative `NE_PAS_ARCHIVER.Scp.Extranet` reste `access: none` et hors du périmètre de toute étape future. Le dépôt applicatif, y compris ce chemin exclu, ne doit pas être consulté pour ce chantier.

Inventaire fourni pour le présent audit :

- `conventions/` ne contient que `.gitkeep`.
- `active/` contient les consignes `README` et des dossiers d'équipes / `_unassigned` avec seulement des `README` et/ou `.gitkeep`; aucun work-item n'a été inventorié.
- `teams/` contient son `README` et trois dossiers d'équipe ne contenant que `.gitkeep`.
- `specifications/SPEC-20261006-amelioration-tests-playwright/` existe et contient brainstorm, checkpoint, spécification, tâches et matrice de traçabilité. Son état est « in progress » / « Verify partial ».
- Le manifeste déclare `memory.root`, `memory.conventions`, `memory.active` et `memory.teams`, ainsi que les chemins mémoire permanents; il ne déclare ni `memory.specifications` ni `memory.plans`.
- Le `README` projet décrit actuellement `active/`, `conventions/` et `teams/`. `plans/` n'existe pas encore; ce document est le premier plan à y être créé.

Références d'état : [README projet](../README.md), [manifest.yaml](../manifest.yaml), [spécification active](../specifications/SPEC-20261006-amelioration-tests-playwright/specification.md).

## Décisions à prendre lors du lot d'implémentation

1. Confirmer les noms des dossiers à retirer et vérifier à nouveau leur contenu ainsi que l'état Git immédiatement avant suppression. Tout contenu actif ou non inventorié bloque la suppression jusqu'à décision explicite.
2. Ajouter obligatoirement au manifeste `memory.specifications: projects/<solution-folder-name>/specifications` et documenter ce chemin dans le README. La compatibilité avec le schéma et les règles de routage est une validation d'implémentation; un échec de validation doit être résolu, sans rendre facultative ni permettre d'omettre cette déclaration. Évaluer séparément si `memory.plans` doit être déclaré explicitement; cette évaluation reste optionnelle, sauf exigence déjà établie.
3. Décider comment les conventions actuellement référencées globalement deviennent des règles optionnelles ou chargées à la demande après retrait du dossier projet `conventions/`. Ne pas affaiblir les obligations transversales de sécurité, d'autorisation ou d'exclusion.
4. Adopter une sélection graduée du workflow Superpowers, plutôt que son exécution systématique : fast path pour une demande simple et localisée; workflow complet pour migration, ambiguïté, changement multi-couches, traçabilité métier ou risque élevé.

## Workstreams et étapes

### A. Simplification de la mémoire projet

1. Avant toute suppression, enregistrer l'état Git et refaire l'inventaire des trois dossiers ciblés; vérifier qu'ils ne contiennent ni travail actif, ni éléments ignorés/non suivis à préserver. **Bloquant :** toute donnée autre que les placeholders/consignes recensés.
2. Mettre à jour le manifeste et le README : retirer les clés/références devenues invalides pour `active`, `conventions` et `teams`; examiner et retirer les mappings `teams[*].active_memory` et `teams[*].coordination` devenus obsolètes; préserver l'identité du projet, la racine mémoire, les exclusions et les chemins permanents encore utilisés.
3. Déclarer obligatoirement `memory.specifications: projects/<solution-folder-name>/specifications` et expliquer ce chemin dans le README. Valider sa cohérence avec le schéma, les validations du manifeste et les routes canoniques; traiter toute incompatibilité comme un défaut à résoudre, jamais comme un motif pour omettre le champ. Évaluer séparément, de façon optionnelle, le besoin de `memory.plans`.
4. Mettre à jour les consignes de projet sous `active/**/README.md` et `teams/README.md` si elles sont encore pertinentes, ou les classer comme éléments à supprimer avec leurs répertoires dans le lot autorisé. Ne pas les supprimer dans le présent plan.

Fichiers à réexaminer : [README projet](../README.md), [manifest.yaml](../manifest.yaml), [consignes générales active](../active/README.md), [README teams](../teams/README.md); inventorier aussi les README d'équipe sous `active/` avant suppression.

### B. Synchronisation des règles et références de gouvernance

1. Faire examiner par le responsable gouvernance les routes canoniques, exemples et instructions génériques qui supposent `active/` ou `teams/`; remplacer ces chemins par des chemins optionnels/lazy-load, ou par le nouveau modèle convenu, sans produire de références vers les dossiers supprimés.
2. Réexaminer les mentions de `conventions/` et définir si leur contenu est déplacé vers une source existante, rendu facultatif ou supprimé après vérification. Ne pas inventer de nouvelle source de vérité dans ce plan.
3. Synchroniser les références et exemples dans les fichiers ciblés ci-dessous; effectuer aussi une recherche bornée dans `.github/` et dans la mémoire projet autorisée afin de détecter d'autres instructions obsolètes. Ne pas explorer les dépôts applicatifs.

Fichiers de gouvernance ciblés : [.github/copilot-instructions.md](../../../.github/copilot-instructions.md), [.github/AGENTS.md](../../../.github/AGENTS.md), [project-memory-routing](../../../.github/skills/project-memory-routing/SKILL.md), [handoff-management](../../../.github/skills/handoff-management/SKILL.md), [superpowers-spec-driven-workflow](../../../.github/skills/superpowers-spec-driven-workflow/SKILL.md), [superpowers-spec-driven.agent.md](../../../.github/agents/superpowers-spec-driven.agent.md). Examiner également les définitions d'agents concernées, notamment [orchestrator](../../../.github/agents/orchestrator.agent.md), [dev-backend](../../../.github/agents/dev-backend.agent.md), [dev-frontend](../../../.github/agents/dev-frontend.agent.md) et [security](../../../.github/agents/security.agent.md).

Repères déjà identifiés : [.github/AGENTS.md](../../../.github/AGENTS.md#L33-L60) décrit les routes canoniques; [orchestrator.agent.md](../../../.github/agents/orchestrator.agent.md#L58-L92) encadre le fast path et les escalades; [superpowers-spec-driven-workflow/SKILL.md](../../../.github/skills/superpowers-spec-driven-workflow/SKILL.md#L35-L82) et [la suite](../../../.github/skills/superpowers-spec-driven-workflow/SKILL.md#L141-L161) définissent les gates; [superpowers-spec-driven.agent.md](../../../.github/agents/superpowers-spec-driven.agent.md#L110-L123) et [sa section de sortie](../../../.github/agents/superpowers-spec-driven.agent.md#L189-L193) définissent les artefacts/reporting; [dev-backend.agent.md](../../../.github/agents/dev-backend.agent.md#L23-L31), [dev-frontend.agent.md](../../../.github/agents/dev-frontend.agent.md#L23-L31), [orchestrator.agent.md](../../../.github/agents/orchestrator.agent.md#L130-L140) et [security.agent.md](../../../.github/agents/security.agent.md#L7-L11) sont des points de contrôle d'agents.

### C. Efficacité des agents avec garde-fous gradués

1. Définir des critères de sélection explicites :
   - **Léger :** tâche locale, bien cadrée, faible risque, peu de fichiers; éviter la délégation en chaîne, les artefacts de workflow superflus et les relectures répétées.
   - **Complet :** migration, ambiguïté métier, changement inter-couches, dépendance/architecture, risque élevé ou demande explicite de SDD; conserver cadrage, tâches, checkpoints et validations adaptés.
2. Résoudre l'incohérence du mode léger concernant `checkpoint.md` : permettre un checkpoint compact dans le document SPEC léger; créer un fichier checkpoint séparé seulement lorsqu'une pause, un blocage ou un handoff nécessite une reprise fiable. Garder le gate TASK cadré lorsque le workflow SDD est sélectionné.
3. Rendre le reporting TASK, critères d'acceptation (AC) et statut documentaire conditionnel à la présence de ces artefacts dans le périmètre; maintenir les gates d'autorisation, exclusions, cadrage validé, preuves avant déclaration de succès, et escalades sécurité/architecture/QA pour les risques concernés.
4. Mesurer avant/après sur des tâches faibles risques comparables : tokens, nombre de relais agents, documents créés et lectures répétées. Évaluer séparément la conformité des garde-fous sur un échantillon de tâches à risque élevé; ne pas conclure à une amélioration sur le seul volume de tokens.

## Ordre, dépendances et critères d'acceptation

1. **Préparation** — lot de mise en œuvre distinct, autorisé explicitement; confirmer exclusions et état Git; revalider le contenu des répertoires ciblés. Aucun travail si le périmètre a changé.
2. **Décisions mémoire** — appliquer la déclaration obligatoire `memory.specifications: projects/<solution-folder-name>/specifications`; évaluer séparément l'opportunité, non obligatoire, de `memory.plans`; trancher la destination/optionnalité des conventions et les règles de retrait des mappings d'équipe.
3. **Mise à jour documentaire projet** — mettre à jour manifeste, README et consignes locales pour déclarer et documenter `memory.specifications: projects/<solution-folder-name>/specifications`; valider le schéma, le manifeste, le routage canonique et les liens. Ces validations sont des critères d'implémentation à satisfaire et ne permettent pas de supprimer l'exigence du champ. Effectuer ces validations avant les suppressions.
4. **Mise à jour gouvernance** — synchroniser les documents `.github/` et les définitions d'agents dans un lot gouvernance autorisé, sans y faire pointer de chemin supprimé.
5. **Suppression différée** — uniquement après confirmation qu'aucune donnée active ou utile ne subsiste et après autorisation couvrant explicitement la suppression; supprimer alors les seuls dossiers projet validés.
6. **Validation** — rechercher toutes les références résiduelles dans les périmètres autorisés; valider le manifeste et le routage depuis `knowledge-root`, les liens de documentation, la découverte de SPEC/plan et la sélection léger/complet; vérifier séparément les garde-fous du parcours complet et consigner les mesures.

**Acceptation :** le manifeste déclare exactement `memory.specifications: projects/<solution-folder-name>/specifications`, et sa conformité au schéma, au manifeste et au routage canonique est validée; les spécifications existantes restent découvrables depuis la racine mémoire. L'évaluation de `memory.plans` est séparée et demeure optionnelle sauf exigence déjà établie. Aucune instruction, route, exemple ou mapping actif ne pointe vers un dossier supprimé; les exclusions sont inchangées; le parcours léger évite le coût documentaire/délégation inutile; le parcours complet garde ses gates et preuves; toutes les suppressions sont précédées d'un inventaire sans donnée à préserver.

## Risques et mitigations

- **Perte d'information** si l'inventaire placeholder-only est dépassé : refaire l'inventaire et l'état Git juste avant suppression; bloquer au moindre contenu non évalué.
- **Routage cassé** par retrait de champs manifestes référencés par des skills ou agents : mettre à jour puis rechercher les références et valider le routage avant suppression.
- **Réduction involontaire des contrôles** lors de l'allègement Superpowers : rendre les gates conditionnelles au risque, non facultatives pour les cas migration/ambigus/élevés; mesurer leur conformité séparément.
- **Dérive entre périmètres application et gouvernance :** séparer les responsables et autorisations; le lot gouvernance reste limité à `.github/`, le lot application à la mémoire projet autorisée.
- **Exclusion legacy :** ne jamais lire, rechercher, indexer, modifier ou transmettre le chemin `NE_PAS_ARCHIVER.Scp.Extranet`.

## Limites de ce plan

Ce document ne constitue pas une autorisation d'implémentation, de modification des fichiers ciblés ni de suppression de `active/`, `conventions/` ou `teams/`. Chaque futur lot doit préciser son périmètre et obtenir une autorisation explicite distincte. Dans le présent lot, seul ce plan est modifié; aucune implémentation, suppression ni autre modification n'est prévue.
