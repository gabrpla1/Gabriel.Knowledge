---
name: project-memory-routing
description: "Résout la mémoire centralisée du projet à partir de son manifeste. Utiliser pour onboarding, architecture, handoffs, décisions, patterns, erreurs et toute tâche nécessitant la mémoire d'un projet."
license: MIT — Usage interne AMF
---

# Skill : Routage de la mémoire projet

## Source de vérité et domaines

Cette skill distingue deux domaines exclusifs :

- **governance** : personnalisation Copilot et règles de flotte sous `.github/` de
  `Misa.Knowledge`. La source de vérité est `.github/copilot-instructions.md`,
  `.github/AGENTS.md`, puis le fichier d'agent ou de skill ciblé. Aucun manifeste
  applicatif ni `projects/**` n'est lu pour ce domaine.
- **application** : une investigation strictement en lecture seule du workspace
  peut précéder le routage conformément aux conventions globales. Pour les
  écritures, artefacts, accès mémoire et délégations correspondantes, la source
  de vérité est le manifeste résolu, puis sa mémoire sous `memory.root`.

Le domaine est déterminé avant toute recherche. Une tâche qui mélange les deux
domaines est scindée en lots explicites ; chaque lot est routé séparément.

Sans routage validé, une lecture applicative strictement ciblée et autorisée
reste possible selon les garde-fous de `.github/copilot-instructions.md` :
racines physiques du workspace, exclusions connues, interdictions sensibles et
recherches à liste positive. Les exclusions projet non résolues sont inconnues,
non vides par défaut. Ne pas lire la mémoire via cette exception. Une cible
explicitement interdite par un routage ou une exclusion connue reste interdite.
Une investigation séparée n'autorise ni écriture, ni artefact, ni délégation
d'implémentation ; ces opérations restent bloquées tant que le routage échoue.

## Base canonique des chemins

La convention obligatoire du registre et de chaque manifeste est :

```yaml
path_base: knowledge-root
```

`knowledge-root` désigne la racine physique canonique du dépôt
`Misa.Knowledge`, jamais le répertoire courant, le dossier du manifeste ou le
dépôt applicatif. Tout chemin relatif déclaré est ancré à cette racine ; les
segments `.` et `..` sont normalisés avant toute comparaison. La normalisation
et les comparaisons utilisent des chemins canoniques et des limites de
composants, pas une simple comparaison de préfixes textuels. Une base implicite
ou une résolution dépendante du répertoire courant est invalide.

La règle de confinement dépend de la portée du champ :

- Les chemins mémoire et documentaires du projet (`memory.root`, les champs
  `memory.*` et leurs chemins dérivés, notamment spécifications et plans)
  doivent, après normalisation physique, rester sous la racine de
  `Misa.Knowledge`. `memory.root` doit en outre respecter la convention du
  dossier physique `projects/<solution-folder-name>/`.
- Seuls les champs de portée applicative explicitement enregistrés —
  `application_root`, `repositories[].path` et `routing.application_prefixes`
  ou leurs équivalents déjà reconnus par le registre, ainsi que le champ de
  référence `memory_reference_repository` défini ci-dessous — peuvent se normaliser
  hors de `Misa.Knowledge`. Cette exception est valide uniquement si le
  registre déclare le dépôt et le manifeste correspondant confirme le même
  chemin canonique. Un préfixe doit être contenu dans ce dépôt confirmé ; il ne
  peut pas étendre son périmètre. La référence doit désigner exactement une
  racine de dépôt déjà autorisée pour le projet ; elle ne confère aucun accès.
  `path_base` n'autorise jamais, à lui seul, l'accès à un chemin externe.
- Tout autre chemin déclaré reste soumis au confinement de
  `Misa.Knowledge`. Les `exclusions` continuent de s'appliquer selon leur
  portée déclarée et ne peuvent que restreindre un périmètre déjà autorisé ;
  elles ne donnent aucun droit d'accès. Une exclusion applicative doit être
  dans le dépôt autorisé qu'elle restreint, et une exclusion mémoire doit
  rester dans la portée mémoire correspondante.

Pour une comparaison ou un accès, résoudre les liens symboliques/jonctions
quand ils sont présents et vérifier la limite physique du dépôt autorisé. Si
la normalisation ou cette vérification est impossible, échouer fermé. Aucune
exception applicative ne s'étend aux chemins mémoire, aux artefacts
documentaires, ni aux chemins non déclarés.

`path_base` doit être déclaré explicitement dans le registre et dans le
manifeste utilisé. Une valeur absente, inconnue ou différente entre le registre
et le manifeste entraîne un échec fermé ; l'agent ne peut pas déduire,
remplacer ou corriger la base en cours de routage. Les chemins applicatifs
déclarés dans les deux sources doivent correspondre après normalisation ; une
différence de cible ou de portée est une incohérence, pas une permission
d'élargir l'accès.

## Dépôt de référence pour le nom de mémoire

Le nombre de dépôts est celui des racines distinctes physiquement normalisées,
explicitement enregistrées pour le projet et confirmées par son manifeste,
après validation des autorisations et des exclusions. Une racine non vérifiable
ou une divergence entre les deux sources impose un échec fermé ; ne pas accéder
à un chemin interdit pour effectuer cette vérification.

- **Un dépôt** : cette racine reste la référence, sans nouveau champ obligatoire.
- **Plusieurs dépôts** : en priorité, le registre, dans l'entrée de ce projet, et
  son manifeste déclarent chacun `memory_reference_repository` : une seule valeur
  scalaire de type chaîne non vide contenant le chemin exact de la racine du dépôt de
  référence. Les valeurs relatives sont ancrées à `knowledge-root` ; les
  chemins absolus et relatifs sont normalisés physiquement, avec résolution des
  liens et jonctions, selon les mêmes règles et contrôles que les racines de
  dépôt. Les deux valeurs doivent être canoniquement identiques et correspondre
  exactement à une unique racine autorisée et confirmée pour ce projet, pas à
  un sous-répertoire, un préfixe, un autre projet ou un chemin exclu.
- Si `memory_reference_repository` est absent des deux sources seulement,
  `application_root` peut désigner la référence multidépôt lorsque les deux
  sources le déclarent explicitement et qu'après les mêmes validations il
  correspond exactement à une seule et même racine de dépôt autorisée et
  confirmée. Un `application_root` sous un dépôt ne suffit pas. Si le champ
  explicite est présent, il désigne seul la référence ; `application_root`
  conserve son rôle applicatif et ne la remplace pas. Lorsque
  `memory_reference_repository` est absent des deux sources, un
  `application_root` partiel, dupliqué, multiple, invalide, divergent, exclu ou
  non vérifiable impose un échec fermé, sans tenter le repli par nom.
- **Repli de compatibilité multidépôt** : seulement si
  `memory_reference_repository` et `application_root` sont tous deux absents
  dans chacune des deux sources, le registre et le manifeste doivent déclarer
  chacun `solution_folder_name` explicitement, une seule fois, comme chaîne
  scalaire non vide et non constituée uniquement d'espaces. Les valeurs sont
  strictement identiques, casse et ponctuation comprises, sans transformation
  ni normalisation du nom. Chacune représente un seul segment de nom valide
  pour le système de fichiers, jamais un chemin : pas de séparateur, racine,
  préfixe de lecteur, `.` ou `..`.
  Comparer ce nom au dernier segment physique exact de chaque racine de dépôt
  distincte, autorisée et confirmée par les deux sources, après normalisation
  physique et résolution des liens et jonctions. Une seule racine doit
  correspondre exactement ; zéro ou plusieurs correspondances imposent un échec
  fermé. Une racine non vérifiable, exclue ou dont la déclaration diverge ne
  peut être ignorée pour rendre la sélection unique : arrêter sans accéder à un
  chemin interdit. Le champ de repli absent, partiel, dupliqué, multiple,
  invalide ou divergent impose aussi un échec fermé. Ce nom ne constitue pas un
  chemin et ne confère aucun droit d'accès ; ne jamais déduire la référence du
  dépôt ciblé ni de l'ordre des dépôts.

Dans tous les cas, un champ explicite présent dans une seule source, vide,
dupliqué, multiple, invalide, contradictoire ou non vérifiable entraîne un échec fermé,
y compris pour un dépôt unique ; s'il est présent pour ce dernier, il doit
désigner sa racine. Aucune valeur n'est déduite du dépôt ciblé, de l'ordre des
dépôts ou de `project.id`. Le dernier segment physique exact de la racine de
référence validée, casse et ponctuation comprises, est `<solution-folder-name>`.
La référence ne change ni la sélection du préfixe de la cible ni les droits,
les exclusions et le confinement applicables à cette cible ou à la mémoire.

## Routage canonique des artefacts

Pour une tâche `application`, aucun artefact de spécification, de plan, de
décision, de handoff, de checkpoint, de preuve ou de traçabilité ne peut être
créé avant la résolution et la validation du manifeste, des exclusions et de
`memory.root`. Le dépôt applicatif reste réservé au code et aux tests. La
création de `docs/specifications/` ou d'un artefact de workflow dans ce dépôt
est interdite par défaut.

Après résolution, les chemins sont dérivés du `memory.root` validé, qui doit
correspondre au dossier physique exact `projects/<solution-folder-name>/` :

- `<memory.root>/specifications/SPEC-YYYYMMDD-slug/` pour un paquet de
  spécification et ses fichiers `specification.md`, `tasks.md`,
  `traceability.md` et, en mode complet, `brainstorm.md` ; le checkpoint reste
  inline par défaut et n'a un fichier séparé que si une reprise fiable l'exige ;
- `<memory.root>/plans/` pour un plan transversal non contenu dans un paquet de
  spécification ;
- `<memory.root>/architecture/`, `conventions/`, `decisions/`, `patterns/`,
  `errors/` et `handoffs/` comme catégories logiques pour les entrées mémoire
  correspondantes, uniquement selon le besoin ;
- `<memory.root>/active/<equipe>/` pour les brouillons et états temporaires,
  uniquement si nécessaire ;
- `<memory.root>/teams/<equipe>/` pour les conventions et métadonnées d'équipe,
  uniquement si cette fonction est utilisée ;
- `<memory.root>/index/` uniquement si le manifeste et le profil autorisent sa
  mise à jour.

Le champ générique `memory.specifications`, s'il est utilisé dans une
convention de manifeste, désigne `projects/<solution-folder-name>/specifications`.
`memory.root` reste requis ; `memory.active`, `memory.teams` et
`memory.conventions` ne sont pas requis si les fonctions correspondantes ne
sont pas utilisées. Les catégories facultatives ne sont créées ou consultées
que si la tâche le justifie ; leur absence physique ne bloque pas le routage.

Les sous-répertoires mémoire ne sont pas présumés exister physiquement.
`active/`, `teams/` et `conventions/` sont facultatifs et lazy : ne les créer,
ouvrir ou parcourir que si la tâche le justifie, si le manifeste et les
exclusions l'autorisent et si l'autorisation couvre l'opération. Leur absence
ne rend pas le manifeste ou la mémoire incohérents et ne bloque pas le routage.
Les projets existants qui les utilisent restent pris en charge. Un chemin
optionnel déclaré est toujours normalisé et soumis aux exclusions lorsqu'il
est ciblé ; cela ne rend jamais facultatif le contrôle de `memory.root`, du
manifeste, de `exclusions` ou de `memory_exclusions`.

Un artefact accepté est publié dans le chemin canonique approprié et porte,
si nécessaire, `owner_team`. Les exclusions s'appliquent aux chemins dérivés
comme aux chemins déclarés directement. Un chemin dérivé hors de `memory.root`,
ou interdit par `memory_exclusions`, provoque un échec fermé.

## Routage application par préfixe

1. Vérifier `path_base: knowledge-root` dans le registre et le manifeste.
  Normaliser les chemins applicatifs enregistrés depuis la racine canonique
  de `Misa.Knowledge` ; normaliser le chemin cible depuis cette même base s'il
  est relatif, jamais depuis le répertoire courant. Un chemin cible absolu
  n'est recevable que s'il correspond à un chemin applicatif explicitement
  enregistré.
2. À partir du registre seulement, retenir les candidats dont le dépôt
  applicatif et le préfixe enregistré contiennent la cible normalisée. Les
  chemins externes ne sont candidats que par l'exception applicative ci-dessus.
3. Choisir le **préfixe d'application correspondant le plus spécifique** (le
  plus long, en composants de chemin). Un recouvrement à longueur égale, un
  préfixe absent ou une cible hors dépôt/périmètre est une ambiguïté : échec
  fermé.
4. Lire uniquement le manifeste candidat retenu et vérifier son YAML,
  `project.id`, `memory.root`, `exclusions` et `memory_exclusions`. Confirmer
  que ses déclarations applicatives correspondent aux chemins enregistrés
  dans le registre et que le préfixe reste sous le dépôt autorisé.
5. Valider les racines de dépôt du projet et déterminer le dépôt de référence
  selon la règle ci-dessus, indépendamment du dépôt contenant la cible. Déduire
  le nom de mémoire du dernier segment physique exact de cette racine ;
  `project.id` reste un identifiant logique et ne remplace jamais ce nom.
  Valider ensuite les chemins mémoire séparément, toujours sous `Misa.Knowledge`.

Le routage ne lit jamais tous les manifestes ou toute la mémoire par défaut.
Une recherche dans la mémoire routée ne peut ouvrir que le manifeste candidat
et les fichiers ciblés par le profil demandé.

## Validation fail-closed

Pour les opérations exigeant un routage validé, arrêter la lecture dépendant du
routage, l'écriture, l'indexation et la délégation correspondante si :

- le manifeste est absent, illisible, invalide ou ne contient pas les champs
  requis ;
- `path_base` est absent, inconnu, incohérent entre le registre et le manifeste,
  ou si un chemin ne peut pas être normalisé depuis la racine canonique de
  `Misa.Knowledge` indépendamment du répertoire courant ;
- un chemin mémoire/documentaire sort de `Misa.Knowledge` ; un chemin applicatif
  externe n'est pas explicitement déclaré par le registre et confirmé par le
  manifeste, les deux déclarations ne désignent pas la même cible canonique,
  un préfixe sort du dépôt confirmé, une cible est hors de ce dépôt, ou la
  vérification physique de ses limites est impossible ;
- le routage est absent, multiple ou ambigu, ou si le préfixe sélectionné n'est
  pas le plus spécifique ;
- la référence de dépôt est absente lorsqu'elle est requise, partielle,
  multiple, contradictoire, exclue, non autorisée, différente entre les deux
  sources ou impossible à normaliser et à vérifier physiquement ;
- lorsque le repli multidépôt s'applique, `solution_folder_name` est absent,
  partiel, dupliqué, invalide ou divergent, ou ne correspond pas exactement à
  une seule racine physique autorisée, confirmée et vérifiable ;
- `memory_exclusions` est absent, invalide ou n'a pas été lu avant la mémoire ;
- `memory.root` ne correspond pas exactement au dossier physique attendu, ou
  les chemins mémoire effectivement déclarés/ciblés sont incohérents entre eux ;
- une exclusion ou `memory_exclusions` interdit le chemin demandé.

`memory_exclusions` doit toujours être présent dans le manifeste et être lu
comme une liste explicite, y compris lorsqu'elle est vide. Toute incohérence
est signalée sans contourner le manifeste.

## Profils de lecture progressifs

Pour un accès à la mémoire routée, un agent choisit un seul profil minimal avant
de lire. Les répertoires sont consultés par chemins ou fichiers pertinents,
jamais globalement.

| Profil | Lecture minimale autorisée | Budget indicatif |
|---|---|---:|
| `route-only` | chemin cible, manifeste candidat, `exclusions`, `memory_exclusions` | 1 200 tokens |
| `plan` | `route-only` + README + conventions/décisions ciblées | 3 500 tokens |
| `implementation` | `plan` + patterns ciblés + handoff directement concerné | 6 000 tokens |
| `diagnostic` | `route-only` + erreurs ciblées + conventions/patterns liés au symptôme | 4 000 tokens |
| `architecture` | `plan` + architecture ciblée + décisions liées | 5 000 tokens |
| `handoff` | `route-only` + handoff demandé et ses références directes | 3 000 tokens |

Le budget est une borne de contexte à viser, pas une autorisation d'élargir la
recherche. Les résultats non pertinents sont écartés et non transmis.

## Exclusions et délégation

Pour une opération routée, avant toute transmission, comparer les chemins
normalisés à `exclusions` et `memory_exclusions`. Une exclusion s'applique aussi
aux recherches récursives, inventaires, audits et handoffs. Un chemin exclu est
ignoré sans ouverture, affichage ou transmission.

Le contexte minimal d'une délégation application routée contient uniquement :
`project_id`, `memory_root`, domaine, profil, périmètre autorisé, chemins exclus,
fichiers ciblés et validation attendue. Le contenu de la mémoire n'est pas
recopié si le chemin suffit.

Pour une délégation d'investigation non routée, transmettre seulement le mode
lecture seule, les racines et fichiers ciblés, opérations et autorisation,
exclusions connues, statut inconnu des autres exclusions, restrictions sensibles
et validation attendue. Ne pas inventer `project_id`, `memory_root` ou une
validation du manifeste ; aucune écriture ni lecture mémoire n'est déléguée.

## Écriture mémoire

Après résolution et validation humaine, créer un fichier daté dédié plutôt que
modifier un catalogue partagé :

| Type | Emplacement |
|---|---|
| Spécification | `<root>/specifications/SPEC-YYYYMMDD-slug/` |
| Plan transversal | `<root>/plans/YYYY-MM-DD-description.md` |
| Décision | `<root>/decisions/YYYY-MM-DD-description.md` |
| Pattern | `<root>/patterns/YYYY-MM-DD-description.md` |
| Erreur | `<root>/errors/YYYY-MM-DD-description.md` |
| Handoff | `<root>/handoffs/YYYY-MM-DD-description.md` |
| Travail temporaire (facultatif) | `<root>/active/<equipe>/` |
| Architecture (catégorie logique, selon le besoin) | `<root>/architecture/` |
| Convention (catégorie logique, selon le besoin) | `<root>/conventions/` |

Ces chemins décrivent les destinations lorsqu'un artefact correspondant est
nécessaire ; ils n'imposent pas la création préalable de répertoires. Les
champs optionnels déclarés sont normalisés et contrôlés contre les exclusions
lorsqu'ils sont ciblés.

Ne jamais écrire de secret, token, mot de passe, credential ou chaîne de
connexion. Marquer les faits `Confirmé`, `Inféré` ou `À valider` et indiquer la
date de vérification lorsque l'information dépend du code.
