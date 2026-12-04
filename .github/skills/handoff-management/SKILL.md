---
name: handoff-management
description: >
  Protocole de gestion des handoffs et de la mémoire entre agents.
  Utiliser cette skill quand un agent doit créer, enrichir, archiver un handoff,
  ou mettre à jour les fichiers mémoire du projet.
  Déclencher sur : handoff, migration-state, pattern-library, error-catalog,
  app-conventions, page analysée, migration complète, archivage, pattern découvert,
  erreur résolue, mise à jour mémoire.
license: MIT — Usage interne AMF
---

# Skill : Gestion des Handoffs et de la Mémoire

## Contexte

Système de mémoire centralisée pour les projets autorisés.
Tous les fichiers sont dans le dépôt Git — 100% local, 0 donnée externe.
Copilot Memory native (GitHub) non utilisée — incompatible avec les exigences réglementaires.

---

## Catégories de mémoire

```
projects/<solution-folder-name>/
├── specifications/           ← Paquets SDD, lorsqu'un workflow SDD est retenu
├── decisions/                 ← Décisions validées, si nécessaire
├── patterns/                  ← Patterns validés, si nécessaire
├── errors/                    ← Erreurs résolues, si nécessaire
└── handoffs/                  ← Handoffs, lorsqu'une transmission est requise
```

Ce schéma illustre des catégories logiques ; il n'impose pas de répertoires
physiques. `active/`, `teams/` et `conventions/` sont facultatifs et chargés à
la demande. Leurs champs `memory.active`, `memory.teams` et
`memory.conventions` ne sont requis que si les fonctions correspondantes sont
utilisées. L'absence d'une catégorie facultative ne bloque ni le routage ni un
handoff sans rapport. Tout chemin déclaré ou ciblé est normalisé et contrôlé
contre les exclusions et l'autorisation. Les projets existants qui utilisent
ces catégories restent pris en charge.

---

## Règle d'or : lire avant d'agir

Pour une tâche du domaine `application`, activer `project-memory-routing`,
valider le manifeste et `memory_exclusions`, puis appliquer le profil minimal
`handoff`, `implementation`, `diagnostic` ou `architecture`. Ne jamais lire un
répertoire mémoire globalement. Une tâche `governance` ne crée pas de handoff
projet et reste dans `.github`.

Le handoff est lu avant la reprise du travail ; les conventions, patterns,
erreurs ou décisions ne sont ajoutés que s'ils sont directement référencés par
le handoff ou requis par le profil. Aucun agent historique numéroté n'est une
référence de routage.

## Contrôle des handoffs

Avant de créer ou de reprendre un handoff :

1. résoudre le projet avec `project-memory-routing` ;
2. lire les entrées `exclusions` et `memory_exclusions` du manifeste ;
3. vérifier que le fichier source, les dépendances et les chemins à transmettre
  ne sont pas exclus ;
4. transmettre au prochain agent uniquement `project_id`, `memory_root`, le
  chemin du handoff et le périmètre autorisé.

Un handoff ne doit jamais contenir le contenu, les symboles ou les dépendances
d'un chemin déclaré avec `access: none`, ni reprendre un document listé dans
`memory_exclusions`. Si un handoff existant contient une référence à un chemin
exclu, l'agent doit l'ignorer et signaler le blocage.

---

## Protocole de création d'un handoff

Après l'analyse d'une page, créer `<PROJECT_MEMORY_ROOT>/handoffs/[YYYY-MM-DD]-[slug-page].md`
en utilisant ce template :

```markdown
# Handoff — [NomPage].aspx
# Créé par    : [agent/team]
# Statut      : draft
# Owner       : [person/team]
# Owner team  : [team]
# Créé le     : [date]
# Vérifié le  : [date ou null]
# Revu le     : [date ou null]
# Supersedes  : [handoff ou null]

---

## Métadonnées de contrôle

- `status` : `draft`, `active`, `blocked`, `accepted`, `superseded`, `closed`,
  `expired` ou `stale`.
- `ownership` : responsable décisionnel et responsable d'exécution ; renseigner
  `owner` et `owner_team` sans donnée sensible.
- `verification_date` et `review_date` : dates ISO de dernière vérification et
  de revue, ou `null` si non réalisées.
- `supersedes` : référence du handoff remplacé, ou `null`.
- `receipts` : preuves minimales et non sensibles (fichiers contrôlés,
  validations, résultats), avec date et agent/team.

Les mises à jour sont **append-only** : ajouter une entrée datée et préserver
les états et receipts existants. Ne jamais réécrire l'historique pour masquer
un blocage ; utiliser `superseded`, `closed`, `expired` ou `stale` selon le cas.

### Receipts

| Date | Agent/team | Vérification ou résultat | Référence non sensible |
|---|---|---|---|
| [date] | [agent/team] | [résultat] | [fichier ou validation] |

## Section 1 — Informations de Base

| Champ | Valeur |
|-------|--------|
| Fichier source | [chemin relatif] |
| Module / Area cible | [NomModule] |
| Complexité | [LOW / MEDIUM / HIGH] |
| Effort estimé | [X–Yh] |
| URL originale | ~/[Dossier]/[NomPage].aspx |
| URL préservée via | MapPageRoute("[NomRoute]", "[slug]", "~/[path].aspx") |
| Dépendances | [Pages à migrer avant / "Aucune"] |

---

## Section 2 — Rapport PageAnalyzer

### Complexité : [LOW / MEDIUM / HIGH] — Estimation : [X–Yh]

### Contrôles Telerik AJAX
| Contrôle | ID | Config notable |
|----------|----|--------------  |

### Contrôles ASP.NET
| Contrôle | ID | Notes |
|----------|----|-------|

### Infrastructure : UpdatePanel=[O/N] ScriptManager=[O/N]
### Structure : Master Page=[nom] UserControls=[liste]
### État : Session=[O/N] ViewState=[intensité]

### Alertes .NET 8
[SESSION] [VIEWSTATE] [SCRIPTMANAGER] [STATIC] selon détection

### Patterns reconnus (depuis pattern-library.md)
- [pattern-fichier] applicable car [raison]

---

## Section 3 — Mapping Telerik
<!-- Remplie si des contrôles Telerik sont présents -->

### Mapping des Contrôles
[Tableau ASPX → Kendo UI]

### Nouveau pattern Telerik découvert
- [ ] À ajouter dans `<PROJECT_MEMORY_ROOT>/patterns/` : [description]

---

## Section 4 — Controller + ViewModel
<!-- Remplie par l'équipe d'implémentation -->

### Fichiers générés
| Fichier | Chemin | Statut |
|---------|--------|--------|
| [Nom]Controller.vb | Controllers/... | ✅ |
| [Nom]ViewModel.vb | Models/ViewModels/... | ✅ |

### Actions Controller
[Tableau actions GET/POST]

### Logique à extraire vers Service
- [ ] [méthode] → I[Nom]Service.[Méthode]()

### Nouveau pattern découvert
- [ ] À ajouter dans `<PROJECT_MEMORY_ROOT>/patterns/` : [description]

---

## Section 5 — Vue Razor
<!-- Remplie par l'équipe frontend -->

### Fichier généré : Views/[Module]/[Page].vbhtml ✅
### UpdatePanel traités : [O/N — description si O]

---

## Section 6 — Gate de Qualité
<!-- Remplie par le développeur avant archivage -->

| Vérification | Statut |
|--------------|--------|
| Page .aspx originale fonctionne | ⏳ |
| Vue Razor répond à la même URL | ⏳ |
| Compilation sans erreurs | ⏳ |
| Anti-forgery token présent | ⏳ |
| 0 secret hardcodé | ⏳ |
| Code review Architecte .NET | ⏳ |
| Pattern ajouté dans `<PROJECT_MEMORY_ROOT>/patterns/` | ⏳ |
| État d'architecture mis à jour si nécessaire | ⏳ |

**Validé le :** [date] — **Par :** [Lead Migration]
```

---

## Protocole de Mise à Jour de migration-state.md

Après analyse d'une page, ajouter un fichier dans
`<PROJECT_MEMORY_ROOT>/architecture/` ou `<PROJECT_MEMORY_ROOT>/handoffs/` :

```markdown
| [NomPage].aspx | [YYYY-MM-DD]-[slug-page].md | active | pending | pending | pending | active |
```

Éviter les catalogues partagés : une page ou un module doit avoir son propre
fichier daté afin de limiter les conflits entre équipes.

Après migration complète d'une page et validation de la gate qualité, compléter le
handoff et ajouter, si nécessaire, une décision ou un pattern validé dans le
répertoire mémoire du projet.

---

## Protocole de Mise à Jour de pattern-library.md

Quand un nouveau pattern réutilisable est découvert, produire un nouveau fichier
**prêt à enregistrer** dans `<PROJECT_MEMORY_ROOT>/patterns/` :

```markdown
### [PATTERN-CAT-00N] — [Description courte]
```
Découvert dans : [NomPage].aspx   Date : [date aujourd'hui]
Validé par     : [développeur]

Pattern original  : [description du comportement dans le WebForms]
Équivalent MVC 5  : [solution en Razor VB.NET]
Équivalent .NET 8 : [si différent]
Pages utilisant   : [NomPage] (+ à compléter au fil des découvertes)

```vbnet
' Code exemple du pattern (sans valeurs sensibles)
[code]
```
```

---

## Protocole de Mise à Jour de error-catalog.md

Quand une erreur MSBuild nouvelle est résolue, produire un nouveau
fichier **prêt à enregistrer** dans `<PROJECT_MEMORY_ROOT>/errors/` :

```markdown
### [ERR-00N] [Titre court]

Catégorie  : [NAMESPACE / ROUTE / TELERIK / VIEW_ENGINE / BUNDLE / ASYNC / WEBCONFIG / SECURITY]
Sévérité   : BLOQUANT / AVERTISSEMENT
Phase      : [1 / 2 / 3]
Fréquence  : 1ère occurrence
Résolu le  : [date] par [développeur]

Symptôme :
  [message MSBuild exact]

Cause racine :
  [explication dans le contexte hybride WebForms + MVC 5]

Correction validée :
  Fichier : [nom exact]
  AVANT : [code problématique]
  APRÈS : [code corrigé]

Pattern de prévention :
  [règle à suivre]

Impact legacy WebForms :
  [cette correction peut-elle casser des .aspx ?]
```

---

## Protocole d'Archivage

Quand la gate de qualité (Section 6) est validée :

```bash
# 1. Ajouter une entrée de clôture ou de supersession au handoff
# 2. Déplacer le handoff vers une archive du projet uniquement si l'historique Git est conservé
# 3. Ajouter la décision ou le pattern validé dans le répertoire projet adapté
# 4. Mettre à jour l'état d'architecture si le périmètre a changé
```

L'archivage est non destructif : il ne supprime jamais le handoff ni son historique.
Le handoff archivé sert de référence historique pour l'audit et le debugging futur.

---

## Vérification Rapide — État du Projet

Pour connaître l'état actuel du projet à tout moment, lire :

```
#file:<PROJECT_MEMORY_ROOT>/architecture/
```

Pour diagnostiquer une erreur connue :

```
#file:<PROJECT_MEMORY_ROOT>/errors/
```

Pour réutiliser un pattern validé :

```
#file:<PROJECT_MEMORY_ROOT>/patterns/
```

---

## Enrichissements Legacy obligatoires dans les handoffs

### Section 4 (Controller/ViewModel)

Ajouter systématiquement :

- Liste des fichiers générés (`Controller.vb`, `ViewModel.vb`)
- Tableau des actions GET/POST
- Logique extraite vers service (`I[Nom]Service`)
- Risques ou écarts restants

### Section 5 (Vue Razor)

Ajouter systématiquement :

- Fichier `.vbhtml` généré
- État de conversion Telerik -> Kendo
- Refactoring `UpdatePanel` -> partial + AJAX si applicable
- QA ciblée (tri, filtre, pagination, erreurs JS)

### Section 6 (Gate qualité)

Avant archivage, vérifier au minimum :

- [ ] URL legacy préservée
- [ ] Compilation sans erreur
- [ ] Anti-forgery sur formulaires POST
- [ ] 0 secret hardcodé
- [ ] Les répertoires `architecture/` et `patterns/` du projet sont à jour
