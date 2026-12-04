---
name: superpowers-spec-driven-workflow
description: "Workflow Spec-Driven Development + Domain-Driven Design pour brainstormer, découvrir, spécifier, planifier, implémenter en TDD, déboguer, vérifier, revoir et transmettre une fonctionnalité avec TASK exécutables, checkpoints, critères bloquants et traçabilité spécification-code-tests."
argument-hint: "Décrire la fonctionnalité, le domaine, le périmètre autorisé et le mode léger ou complet souhaité."
user-invocable: true
---

# Workflow Superpowers Spec-Driven + DDD

## Quand l'utiliser

Activer cette skill si SDD/DDD est explicitement demandé, ou pour une migration,
une règle métier ambiguë, un travail multi-couche, un impact d'architecture ou
un risque élevé. Une tâche simple, locale, claire et à faible risque qui ne
demande pas SDD/DDD suit le fast path normal, sans workflow ni documentation
SDD imposés. Choisir le mode complet pour les cas complexes ci-dessus et par
défaut pour une demande explicite SDD/DDD ; le mode léger s'applique uniquement
si l'utilisateur le demande explicitement pour une tâche localisée et à faible
risque.

Une question ou investigation strictement en lecture seule, même complexe ou
adressée à l'agent SDD, ne déclenche ni workflow d'implémentation ni bootstrap
documentaire. Elle suit les garde-fous globaux de lecture ciblée et peut être
déléguée en lecture seule sans routage préalable ; aucune écriture ni accès
mémoire n'en découle. Le routage et les gates restent obligatoires pour tout
workflow SDD d'implémentation et ses artefacts ou délégations correspondantes.

## Principes

- La spécification est courte, versionnable, testable et révisable.
- Le domaine métier précède les détails d'implémentation.
- Chaque règle importante possède un identifiant stable et une preuve attendue.
- Les décisions inconnues restent `À valider`; elles ne sont pas inventées.
- Le périmètre, les exclusions, l'autorisation et la sécurité sont des gates,
  pas des notes facultatives.
- Le mode léger peut regrouper les sections dans un seul document structuré,
  dans un dossier `<memory.root>/specifications/SPEC-.../`, contenant au
  minimum SPEC, TASK, AC et une preuve nommée.
- Une preuve manquante ou un statut `À valider`, `Bloqué` ou `Échoué` interdit
  la clôture en succès.
- Une session doit pouvoir être reprise par un autre agent à partir d'un
  checkpoint sans secret ni contexte implicite.

## Contrat de spécification et artefacts

Pour une tâche `application` où le workflow SDD est sélectionné, le bootstrap
crée un dossier dans la mémoire centralisée du projet, après résolution du
manifeste, validation de `memory.root`, contrôle des exclusions et autorisation
couvrant explicitement cette création :

`<memory.root>/specifications/SPEC-YYYYMMDD-slug/`

Le dépôt applicatif contient le code et les tests associés, mais ne reçoit pas
les spécifications ni les artefacts de workflow. La création de
`docs/specifications/` dans ce dépôt est interdite par défaut. Les plans
transverses qui ne sont pas contenus dans un paquet de spécification vont dans
`<memory.root>/plans/`; les décisions, handoffs et autres entrées mémoire
respectent les sous-répertoires canoniques existants.

Plusieurs équipes peuvent contribuer au même paquet. `<memory.root>/active/<equipe>/`
peut accueillir des brouillons si le dossier existe ou si sa création est
nécessaire et autorisée. `active/`,
`teams/` et `conventions/` sont facultatifs et chargés à la demande ; leur
absence ne bloque pas le bootstrap. Au besoin, les équipes renseignent
`owner_team` puis publient une seule version canonique dans `specifications/`,
sans copie concurrente.

Le `slug` est court, ASCII, en minuscules, séparé par des tirets et sans donnée
sensible. L'identifiant complet est stable et unique. En mode complet, le
bootstrap crée ces artefacts avec leur état initial :

| Fichier | État initial |
|---|---|
| `specification.md` | `Brouillon` |
| `tasks.md` | `À faire` |
| `traceability.md` | `À valider` |
| `brainstorm.md` | `Brouillon` |
Un checkpoint séparé n'est pas créé au bootstrap ; il est produit seulement si
une pause, un blocage ou un handoff nécessite une reprise fiable.

En mode léger, `specification.md` peut être le seul fichier : il regroupe
explicitement SPEC, au moins une carte TASK, un AC et une preuve. Le chemin du
dossier et le chemin réel de chaque fichier créé doivent être restitués.
Le checkpoint reste inline dans cette SPEC ; ne créer un artefact de checkpoint
séparé que si une pause, un blocage ou un handoff nécessite une reprise fiable.
Les chemins réels sont rapportés uniquement pour les artefacts créés dans le
périmètre autorisé.

### Gate Spec Bootstrap et délégation

Le bootstrap est une phase explicite avant `Discover`, `Brainstorm` et
`Specify`. Il crée les artefacts uniquement sous le `memory.root` validé et
seulement si l'autorisation humaine couvre le dossier et les artefacts
annoncés ; il ne crée pas de spécification dans le dépôt applicatif. Une carte de
cadrage contient objectif, périmètre, entrées, résultat attendu, validation,
propriétaire, état d'exécution et `Validation de cadrage : À valider | Validée`.

Aucune délégation d'implémentation à `dev-backend` ou `dev-frontend` ne peut démarrer avant que
la spécification soit créée et qu'au moins une carte TASK ait une
`Validation de cadrage : Validée` avec sa preuve. Une TASK peut rester `À faire`
pour l'exécution : la validation de cadrage n'est pas un succès d'implémentation.

`project-onboarding` n'est appelé que si le manifeste ou la mémoire projet sont
absents ou incohérents, ou si un onboarding ou un audit d'architecture est
demandé. Il ne crée pas les spécifications quotidiennes d'une fonctionnalité.

La spécification peut être un YAML valide ou un document Markdown structuré.
Dans les deux cas, elle contient au minimum :

```yaml
id: SPEC-001
mode: léger # ou complet
contexte: "objectif et périmètre"
criteres_acceptation: [] # AC-... avec preuve attendue
tasks: [] # TASK-... avec les champs de la carte ci-dessous
preuves: [] # preuves nommées et statut
# Enrichir en mode complet ou si applicable : vocabulaire, use_cases (UC-...),
# regles (BR-...), invariants (INV-...), scenarios (SC-...), checkpoint.
```

En mode complet, conserver les rubriques et identifiants stables ci-dessus ;
les éléments non applicables sont notés `Non applicable`. En mode léger, la SPEC
compacte contient le contexte nécessaire, une TASK, un AC et une preuve nommée,
plus les règles ou scénarios utiles au changement. Les modèles optionnels sont
disponibles dans [templates](./templates/), notamment
[specification-template.md](./templates/specification-template.md),
[task-template.md](./templates/task-template.md),
[traceability-template.md](./templates/traceability-template.md),
[checkpoint-template.md](./templates/checkpoint-template.md) et
[brainstorm-template.md](./templates/brainstorm-template.md).

## Gate initiale de gouvernance

Avant toute lecture, écriture ou délégation :

1. Classer la tâche en `governance` ou `application`.
2. Pour `governance`, rester dans `.github` de `Misa.Knowledge`, ne pas résoudre
   de mémoire applicative et router les personnalisations vers
   `customization-maintainer`.
3. Pour une investigation `application` strictement en lecture seule,
  appliquer les garde-fous globaux sans exiger de routage ; signaler les
  exclusions non résolues comme inconnues. Pour le workflow d'implémentation,
  les écritures, l'accès mémoire et leurs délégations, appliquer
  `project-memory-routing` et vérifier le manifeste, le périmètre,
  `exclusions`, `memory_exclusions`, `path_base`, le préfixe le plus spécifique
  et `memory.root`. Dériver les artefacts sous cette racine, jamais sous le
  dépôt applicatif.
4. Déclarer l'intention, les fichiers ciblés, les risques et la validation
   attendue. Ne poursuivre qu'après validation humaine explicite directe ou
   héritée couvrant exactement le lot.
5. Refuser toute valeur sensible : secret, token, credential, clé, mot de passe,
   chaîne de connexion, URL interne ou donnée personnelle réelle.
6. Ne jamais modifier une configuration sensible, un fichier exclu ou un chemin
   non annoncé. Un changement de lot redémarre la gate.

## Choix du mode

### Mode léger

Utiliser ce mode uniquement lorsque l'utilisateur le demande explicitement
pour un changement localisé, au comportement connu, à faible risque et avec peu
de règles. Utiliser une seule SPEC compacte avec :

- contexte et vocabulaire minimal ;
- `UC-...`, `BR/INV-...` ou `SC-...` Given/When/Then si applicables ;
- `AC-...` testable ;
- fichiers/symboles prévus ;
- test ou validation et résultat ;
- éléments non couverts.

Le mode léger doit conserver au minimum, dans le document structuré unique
autorisé ci-dessus, une SPEC, une carte `TASK`, un `AC` et une preuve nommée.
Les phases peuvent être regroupées, mais les gates de sortie et la gate de
validation de cadrage restent applicables.

Les phases peuvent être regroupées en `Discover + Brainstorm + Specify`,
`Plan + Implement + Debug`, `Verify + Review`, puis `Handoff` si une
transmission est nécessaire. Les rubriques complètes qui ne sont pas utiles au
changement ne sont pas exigées en mode léger ; SPEC, TASK, AC et preuve nommée
restent obligatoires.

### Mode complet

Choisir ce mode pour une migration, une ambiguïté métier, plusieurs couches ou
acteurs, un impact d'architecture, un risque élevé ou une demande explicite de
workflow complet. Conserver un artefact par étape ou un document structuré
unique avec les sections pertinentes ci-dessous.

## Procédure : bootstrap puis neuf phases

```mermaid
flowchart LR
  SB[Spec Bootstrap] --> D[Discover]
  D --> B[Brainstorm]
  B --> S[Specify]
  S --> P[Plan + TASK]
  P --> I[Implement: TDD]
  I --> V[Verify]
  V --> R[Review]
  R --> H[Handoff / checkpoint]
  I -. échec .-> G[Debug systématique]
  G --> I
  V -. preuve absente ou statut ouvert .-> GATE[Gate bloquante]
  GATE --> R
```

La procédure est linéaire par défaut. Une boucle de debugging peut revenir à
`Implement`; aucune branche ne permet de contourner les gates.

### 0. Spec Bootstrap — initialiser les artefacts

Après la gate initiale et la résolution du routage applicatif, créer le dossier
`<memory.root>/specifications/SPEC-YYYYMMDD-slug/` uniquement si l'autorisation
couvre explicitement cette création. Utiliser les états initiaux du tableau
ci-dessus. Le code et les tests restent dans le dépôt applicatif autorisé ;
seuls leurs chemins peuvent être référencés dans la traçabilité.
Créer au moins une carte TASK de cadrage et laisser son état d'exécution à
`À faire` jusqu'à l'implémentation. La validation de cadrage doit être
`À valider` puis `Validée` avant toute délégation d'implémentation.

Cette phase ne doit pas être déléguée à `project-onboarding` sauf dans les cas
précisés par la règle dédiée ci-dessus. `project-onboarding` ne produit pas les
spécifications quotidiennes de fonctionnalité.

### 1. Discover — comprendre le domaine

Avec `business-analyst` si nécessaire, recueillir seulement les informations
utiles et autorisées :

- **Contexte métier** : problème, objectif, acteurs, événements, valeur,
  contraintes et non-objectifs.
- **Bounded context** : frontière du domaine, sous-domaines, agrégats ou
  services concernés, dépendances et systèmes externes décrits sans secret.
- **Vocabulaire partagé** :

  | ID | Terme | Définition | Synonyme/ambiguïté | Statut |
  |---|---|---|---|---|
  | VOC-001 | [terme] | [définition] | [écart éventuel] | Confirmé / Inféré / À valider |

- **Faits et inconnues** : distinguer explicitement `Confirmé`, `Inféré` et
  `À valider`.
- **Comportement existant** : relever les contraintes legacy sans modifier les
  composants non visés.

### 2. Brainstorm — explorer avant de décider

Explorer plusieurs options sans les présenter comme des décisions :

- reformuler le problème, les utilisateurs et le résultat observable ;
- proposer des alternatives de flux, de modèle et de vérification ;
- identifier les risques, hypothèses, inconnues, non-objectifs et questions ;
- comparer les options selon valeur, complexité, réversibilité et risque ;
- noter la décision retenue, sa justification et les éléments restant `À
  valider`.

Le brainstorming ne modifie aucun code et ne remplace pas la validation
humaine ni la phase `Specify`. En mode complet, il renseigne l'artefact
`brainstorm.md` créé au bootstrap.

### 3. Specify — rendre le besoin testable

#### Cas d'utilisation

Pour chaque use case :

```text
UC-001 — [Nom]
Acteur : [rôle]
Déclencheur : [événement]
Préconditions : [conditions]
Flux nominal : [étapes observables]
Alternatives/erreurs : [résultats attendus]
Postconditions : [état garanti]
```

#### Règles et invariants

- `BR-001` : règle métier, source, statut et conséquence observable.
- `INV-001` : propriété qui doit rester vraie avant/après l'opération.
- Indiquer l'agrégat, la frontière ou le composant responsable sans imposer
  prématurément une structure technique.

#### Scénarios Given/When/Then

```text
SC-001 — [nom]
Given [contexte et préconditions]
When [action déclenchée]
Then [résultat observable]
And [invariant ou effet complémentaire]
```

Couvrir le flux nominal et les alternatives importantes, notamment les refus,
les limites et les violations d'invariant.

#### Critères d'acceptation

| ID | Critère observable | Priorité | Scénarios liés | Statut |
|---|---|---|---|---|
| AC-001 | [résultat mesurable] | Must / Should / Could | SC-001 | À vérifier |

Un critère doit pouvoir être accepté ou refusé sans interprétation implicite.

#### Cartes de tâches exécutables

Chaque tranche de travail est décrite par une carte `TASK-...` autonome :

| Champ | Contenu obligatoire |
|---|---|
| Objectif | résultat métier ou technique observable |
| Périmètre | fichiers, symboles et exclusions autorisés |
| Entrées | IDs de spécification, préconditions et données non sensibles |
| Résultat attendu | comportement, artefact ou état produit |
| Validation | test, contrôle ou preuve exigée, avec IDs liés |
| État | `À faire`, `En cours`, `Réussi`, `À valider`, `Bloqué` ou `Échoué` |

Une carte ne peut passer à `Réussi` que si sa validation possède une preuve.
Utiliser [task-template.md](./templates/task-template.md) pour conserver un
format homogène.

### 4. Plan — préparer l'exécution

Avec `planner` et `architect` selon le risque :

- tranches verticales, ordre et dépendances ;
- fichiers et symboles dans le périmètre validé ;
- agent responsable par lot : `dev-backend`, `dev-frontend`, `security`, etc. ;
- stratégie de tests et de non-régression ;
- décisions d'architecture, risques et conditions d'arrêt ;
- matrice de traçabilité initiale ;
- cartes `TASK-...`, dépendances, état initial et propriétaire de chaque tâche.

La sortie du plan ne peut pas ouvrir `Implement` si la spécification n'existe
pas ou si aucune carte TASK n'a une validation de cadrage `Validée` et une
preuve associée.

### 5. Implement — construire par preuve

Après contrôle de la gate Spec Bootstrap, déléguer aux agents spécialisés avec
le contexte minimal. Pour chaque tranche :

1. rappeler les IDs `UC`, `BR`, `INV`, `SC` et `AC` concernés ;
2. implémenter uniquement le périmètre autorisé ;
3. associer les tests ou contrôles aux IDs ;
4. signaler tout écart à la spécification plutôt que de le masquer ;
5. ne jamais ajouter de valeur sensible ou de modification de configuration.

#### Boucle TDD obligatoire

Pour chaque comportement testable et chaque `TASK` concernée, suivre la boucle
suivante et consigner la preuve :

1. **Test rouge** : écrire ou sélectionner un test qui échoue pour la raison
   attendue ;
2. **Implémentation minimale** : produire le plus petit changement autorisé ;
3. **Test vert** : rejouer le test et établir la preuve de réussite ;
4. **Refactorisation** : améliorer la conception sans modifier le résultat,
   puis rejouer les tests de la tranche et la non-régression.

Si le test rouge ou vert ne peut pas être démontré, la `TASK` reste `À valider`
ou `Bloqué`.

### 6. Debug — rétablir un résultat vérifiable

Lorsqu'un test, un diagnostic ou une vérification échoue, appliquer cette
méthode dans l'ordre :

**Reproduire → Observer → Hypothèses → Vérifier → Corriger → Régression →
Vérifier**.

- `Reproduire` : capturer la commande, le scénario, l'entrée non sensible et
  l'échec exact ;
- `Observer` : relever symptômes, diagnostics, logs autorisés et état réel ;
- `Hypothèses` : classer les causes possibles sans en choisir une trop tôt ;
- `Vérifier` : isoler et tester chaque hypothèse ;
- `Corriger` : appliquer le plus petit correctif dans le périmètre ;
- `Régression` : rejouer le test de reproduction et les contrôles impactés ;
- `Vérifier` : mettre à jour la preuve et le statut de la `TASK`/du critère.

Une correction sans reproduction ou sans contrôle de régression ne peut pas
être déclarée réussie.

### 7. Verify — démontrer le résultat

Avec `qa-validator` selon le périmètre :

- exécuter les tests pertinents ou contrôles disponibles ;
- vérifier les critères d'acceptation et scénarios ;
- vérifier les invariants et les chemins d'erreur ;
- contrôler les diagnostics, conventions, sécurité et non-régression ;
- consigner les preuves sans secrets ;
- refuser la clôture si un `AC`, `SC`, `BR` ou `INV` n'a pas de preuve, ou si
  son statut est `À valider`, `Bloqué` ou `Échoué`.

#### Gate de preuve bloquante

Avant `Review` ou `Handoff`, parcourir tous les IDs déclarés dans la
spécification et la matrice. Un seul élément sans preuve explicite ou avec un
statut ouvert bloque la sortie `succès`. Il faut alors compléter la preuve,
corriger, ou déclarer la livraison non réussie avec la liste des blocages.

### 8. Review — contrôler la cohérence

Avec `reviewer` en lecture seule. Ajouter `architect` en cas d'impact
structurel et `security` si la tâche touche à l'authentification, à des données
sensibles ou à une vulnérabilité. La revue vérifie :

- cohérence entre langage métier et code ;
- respect du périmètre et des exclusions ;
- couverture des règles et scénarios ;
- traçabilité complète ou écarts explicitement listés ;
- régression potentielle et dette laissée ouverte.

### 9. Handoff — transmettre sans perte de contexte

Pour une tâche application, activer `handoff-management` et, si une mise à jour
mémoire est requise, déléguer à `memory-curator` après routage et validation.
Le handoff doit contenir le statut, le résumé, les IDs de spécification, les
fichiers/symboles concernés, les tests et preuves, les décisions, les risques,
les questions ouvertes et le prochain propriétaire. Respecter l'append-only et
les exclusions de mémoire.

Pour une tâche governance, ne pas créer de handoff projet ni consulter
`projects/**`; retourner seulement le résultat dans le périmètre `.github`.

## Checkpoint et reprise de session

Lorsqu'une pause, un blocage ou un handoff exige une reprise fiable, produire
un checkpoint sans secret contenant les IDs SPEC/TASK, phase, états, décisions,
preuves, périmètre, contrôles à rejouer, risques, questions ouvertes,
exclusions et prochain pas. Un simple changement d'agent ne requiert pas de
checkpoint séparé. En mode léger, le checkpoint reste inline dans la SPEC ; un
fichier distinct n'est créé que si nécessaire à la reprise fiable et autorisé.
Un checkpoint ne fait jamais passer un état ouvert à `Réussi` sans preuve.

Le nouvel agent commence par vérifier le périmètre et les exclusions, relire
le checkpoint, confirmer les preuves et reprendre à la première tâche non
finalisée. Utiliser [checkpoint-template.md](./templates/checkpoint-template.md)
pour une reprise inter-agent. Les templates de spécification, traçabilité et
checkpoint sont documentaires uniquement et ne constituent pas des artefacts
applicatifs.

## Traçabilité

En mode complet, utiliser cette forme en ajoutant les `TASK` et les étapes TDD.
En mode léger, garder dans la SPEC une preuve nommée reliée à l'AC/TASK ; une
matrice plus détaillée ou séparée n'est nécessaire que si plusieurs éléments
exigent une traçabilité distincte et que cette documentation est autorisée.

| Spécification / TASK | Code (fichier/symbole) | Test ou contrôle / étape TDD | Preuve/résultat | Statut |
|---|---|---|---|---|
| AC-001 / SC-001 / TASK-001 | [chemin:symbole] | [rouge → vert → refactor / validation] | [résultat non sensible] | Réussi / Échec / À valider |
| BR-001 / INV-001 / TASK-001 | [chemin:symbole] | [test invariant / régression] | [résultat] | ... |

Aucun `AC`, `SC`, `BR` ou `INV` ne doit disparaître silencieusement entre la
spécification, l'implémentation et la vérification. Une ligne sans preuve ou
avec un statut ouvert bloque la sortie `succès`. Utiliser
[traceability-template.md](./templates/traceability-template.md) si la matrice
est maintenue séparément.

## Format de restitution

Adapter la restitution au mode. En mode léger, ne restituer que les éléments
pertinents, sans exiger une matrice ou des artefacts non produits.

- Mode : `léger` ou `complet` ;
- phases exécutées et phases restantes ;
- artefacts/IDs et statuts documentaires uniquement s’ils sont dans le périmètre et effectivement produits ;
- agents délégués, skills activées et périmètres transmis ;
- matrice de traçabilité si elle est nécessaire et autorisée ;
- validations et preuves ;
- décisions, écarts, risques résiduels et éléments `À valider` ;
- checklist : réalisés, non réalisés, exclusions respectées et prochain pas.
