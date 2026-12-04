# Misa Knowledge

Dépôt de connaissance du système `Misa` de l’Autorité des marchés financiers (AMF).

Le code du système est réparti dans deux dépôts ouverts dans le même workspace :

- [`Misa`](../Misa/) contient notamment les applications, les composants communs, les outils, les scripts de build et les éléments d’exploitation;
- [`Misa.Phase02`](../Misa.Phase02/) contient les applications de la phase 02, leur configuration, la documentation technique, les gabarits et les outils associés.

Ce dépôt regroupe les éléments qui doivent évoluer indépendamment du code applicatif :

- les agents d’IA et leur configuration;
- les skills réutilisables;
- les prompts;
- la documentation fonctionnelle, technique et opérationnelle;
- les plans de réalisation et de migration;
- les décisions d’architecture et les règles de contribution.

## Objectif

Les dépôts `Misa` et `Misa.Phase02` évoluent sur plusieurs branches et doivent rester centrés sur le code. La documentation transverse ne doit donc pas être fusionnée dans chaque branche de développement.

`Misa.Knowledge` est la source de vérité commune pour la connaissance du système. Une modification de documentation est publiée ici une seule fois, puis consultable avec n’importe quelle branche de `Misa` ou de `Misa.Phase02` lorsqu’un développeur ouvre le workspace partagé.

Cette séparation permet de :

- conserver une documentation stable pendant les développements de fonctionnalités;
- éviter les conflits et les fusions répétées de fichiers documentaires;
- réutiliser les mêmes agents, skills et prompts pour les deux dépôts de code;
- suivre explicitement la compatibilité entre la documentation et les versions du code;
- faire évoluer les plans et les décisions sans modifier les dépôts applicatifs.

## Utilisation dans VS Code

1. Cloner les trois dépôts dans le même dossier parent :

	```text
	DPTI/
	├── Misa/
	├── Misa.Knowledge/
	└── Misa.Phase02/
	```

2. Ouvrir [Misa.Knowledge.code-workspace](Misa.Knowledge.code-workspace).
3. Sélectionner `Misa` ou `Misa.Phase02` pour modifier le code, et `Misa.Knowledge` pour modifier la connaissance.
4. Utiliser les chemins relatifs documentés dans ce README pour passer d’un dépôt à l’autre : `../Misa/` et `../Misa.Phase02/` depuis `Misa.Knowledge`.

Le workspace ne fusionne pas les dépôts et ne crée pas de dépendance Git entre eux. Il fournit uniquement une vue de travail commune dans VS Code.

## Organisation du dépôt de connaissance

L’organisation recommandée est la suivante :

```text
Misa.Knowledge/
├── .github/
│   ├── agents/                  # Agents spécialisés
│   ├── prompts/                 # Prompts réutilisables
│   ├── skills/                  # Skills et instructions spécialisées
├── docs/                        # Documentation durable du système
├── plans/
│   └── <nom du projet>/         # Plans pour un projet
├── Misa.Knowledge.code-workspace
└── README.md
```

L’arborescence pourra évoluer, mais les règles suivantes doivent rester vraies :

- un agent appartient à `.github/agents/`;
- un prompt réutilisable appartient à `.github/prompts/`;
- une skill appartient à `.github/skills/`;
- une information durable sur le système appartient à `docs/`;
- une démarche temporaire ou séquencée appartient à `plans/`.

## Dépôts de code et dépôt de connaissance

### Dépôt `Misa`

Le dépôt `Misa` contient notamment :

- les applications et composants organisés sous `App/`, `Arq/`, `Bdni/`, `Cmd/`, `Commun/`, `CtrlExec/`, `Migration/`, `Misa/`, `Outils/` et `Utcc/`;
- les scripts de build, de validation et d’exploitation sous `_Builds/`, `_Scripts/` et `.cicd/`;
- les tests associés au code et les instructions propres au dépôt, notamment [son README](../Misa/README.md) et [son script de tests](../Misa/vstest.ps1);
- les fichiers de configuration nécessaires au fonctionnement du dépôt.

Les procédures strictement liées à l’exécution ou à la maintenance de `Misa` restent dans ce dépôt lorsqu’elles sont nécessaires à son fonctionnement.

### Dépôt `Misa.Phase02`

Le dépôt `Misa.Phase02` contient notamment :

- les applications et bibliothèques sous `App/`;
- la configuration des différents environnements sous `Config/`;
- la documentation technique propre au code sous `Docs/`;
- les gabarits et les outils sous `Gabarit/` et `Tools/`;
- les fichiers de configuration communs au dépôt, notamment [Directory.Build.props](../Misa.Phase02/App/Directory.Build.props) et `App/Directory.Packages.props`.

Les procédures strictement liées à l’exécution ou à la maintenance de `Misa.Phase02` restent dans ce dépôt lorsqu’elles sont nécessaires à son fonctionnement.

### Dépôt `Misa.Knowledge`

Le dépôt de connaissance contient les éléments communs aux deux dépôts de code :

- le modèle mental du système et ses dépendances;
- les choix d’architecture et leurs justifications;
- les procédures fonctionnelles, techniques et opérationnelles transverses;
- les agents, skills et prompts partagés;
- les plans de réalisation, de migration et de décommissionnement;
- les liens vers les fichiers et symboles des dépôts de code.

Une information qui décrit **comment le système fonctionne** appartient à `docs/`. Une information qui indique **comment compiler, tester ou exécuter un dépôt** peut rester dans `Misa` ou `Misa.Phase02` lorsqu’elle est indispensable à ce dépôt. Dans le doute, conserver le détail local dans le dépôt concerné et documenter ici le contexte, la décision et le lien vers ce détail.

## Stratégie de versionnement

La branche de référence de `Misa.Knowledge` est la référence commune par défaut. Les branches de `Misa` et de `Misa.Phase02` ne doivent pas recevoir une copie de la documentation générale.

Pour qu’une documentation partagée reste intelligible pendant l’évolution du code :

1. Les documents stables décrivent le comportement attendu et ne mentionnent une branche que lorsque c’est nécessaire.
2. Les documents dépendants d’une version indiquent le dépôt, la branche ou la version concernés, ainsi que la date de vérification, par exemple :

	```markdown
	Compatibilité : Misa `master` et Misa.Phase02 `master`, vérifiés le 2026-09-04
	```

3. Les changements incompatibles entre `Misa`, `Misa.Phase02` et la documentation sont signalés dans le document concerné et dans une décision d’architecture ou un plan de migration.
4. Les liens vers le code utilisent un chemin relatif depuis le dépôt de connaissance lorsque le workspace le permet, par exemple :

	```markdown
	Voir [README de Misa](../Misa/README.md) ou [Directory.Build.props de Misa.Phase02](../Misa.Phase02/App/Directory.Build.props).
	```

5. Lorsqu’une branche de `Misa` ou de `Misa.Phase02` introduit un comportement encore non disponible dans la version de référence, la documentation correspondante peut être préparée dans une branche de ce dépôt. Elle est fusionnée dans la branche de référence lorsque le comportement devient partagé.

Les branches de `Misa` et de `Misa.Phase02` peuvent donc utiliser la même documentation publiée, tout en précisant les écarts propres à leur version lorsqu’ils sont importants.

## Règles de contribution

Avant de créer ou de modifier un document :

- rechercher un document ou un plan existant sur le même sujet;
- identifier le dépôt (`Misa` ou `Misa.Phase02`), l’application, le module ou le composant concerné;
- vérifier les chemins et les noms de symboles dans le dépôt de code concerné;
- préciser la date de vérification lorsque l’information dépend d’un état du code;
- mettre à jour les liens et les documents connexes dans la même pull request lorsque c’est nécessaire.

Une pull request de connaissance devrait répondre à ces questions :

- quelle information devient plus facile à trouver ou à comprendre;
- à quel dépôt et à quel périmètre du système s’applique-t-elle;
- quelle version ou branche du code a été vérifiée;
- quels documents, agents, skills ou prompts sont concernés;
- comment vérifier que l’information reste correcte.

Les fichiers doivent rester lisibles en mode texte, utiliser des titres explicites et privilégier des exemples courts et vérifiables. Les secrets, clés d’API, mots de passe et données personnelles ne doivent jamais être ajoutés à ce dépôt.

## Agents, skills et prompts

Les composants d’IA doivent avoir une responsabilité claire et un périmètre limité.

### Agents

Un agent décrit un rôle spécialisé et un workflow de travail. Il doit préciser :

- son objectif;
- les types de demandes qu’il traite;
- les informations nécessaires;
- les outils qu’il peut utiliser;
- les opérations interdites ou soumises à confirmation;
- le format attendu de sa réponse.

### Skills

Une skill contient une connaissance ou une procédure réutilisable. Elle doit être suffisamment autonome pour être invoquée dans plusieurs contextes et renvoyer vers la documentation de référence plutôt que de dupliquer de longs contenus.

### Prompts

Un prompt sert à lancer une tâche répétable. Il doit indiquer son entrée attendue, ses contraintes et le résultat produit. Les prompts ne doivent pas contenir de secrets ni dépendre d’un chemin local propre à une seule machine.

Les instructions communes doivent rester courtes. Les détails propres à une extension, un processus ou un domaine doivent être placés dans `docs/` ou dans la skill concernée.

## Plans de réalisation

Un plan dans `plans/` sert à transformer une intention en réalisation vérifiable. Il devrait contenir au minimum :

- le contexte et le problème à résoudre;
- les objectifs et les éléments hors périmètre;
- l’état actuel du système;
- les étapes proposées;
- les impacts sur `Misa`, `Misa.Phase02` et ce dépôt;
- les risques, dépendances et décisions à prendre;
- la stratégie de test ou de validation;
- les critères de fin.

Lorsqu’un plan est terminé, documenter la fonctionnalité implémentée et les décisions durables dans `docs/`, puis supprimer le plan. Un plan ne doit être conservé exceptionnellement que si sa valeur historique est explicitement justifiée.

## Convention de mise à jour

La documentation doit être mise à jour au moment où une décision devient connue, et non uniquement à la fin d’un cycle de développement. Une modification de `Misa` ou de `Misa.Phase02` qui change un contrat, un flux, une permission, une intégration ou une procédure doit déclencher une vérification de la documentation concernée.

Le flux recommandé est :

```text
Modification du code dans Misa ou Misa.Phase02
		  │
		  ├── vérifier la documentation existante
		  ├── mettre à jour Misa.Knowledge si le comportement change
		  ├── indiquer le dépôt, la version ou la branche vérifiés
		  └── publier la documentation dans sa propre pull request
```

La pull request de code peut référencer la pull request de connaissance, et inversement, mais aucune copie de fichier ne doit être maintenue dans les dépôts de code et de connaissance.

## Démarrage rapide

Pour contribuer à la connaissance du système :

1. Ouvrir [Misa.Knowledge.code-workspace](Misa.Knowledge.code-workspace).
2. Lire la documentation et le plan liés au sujet avant de créer un nouveau fichier.
3. Vérifier les éléments concernés dans `Misa` et/ou `Misa.Phase02`.
4. Modifier le document, l’agent, la skill ou le prompt au bon emplacement.
5. Ajouter les liens et la version de code vérifiée.
6. Ouvrir une pull request dans `Misa.Knowledge`.
7. Référencer cette pull request depuis la pull request de code de `Misa` ou `Misa.Phase02` lorsqu’elles sont liées.

Ce dépôt est volontairement indépendant des branches applicatives de `Misa` et `Misa.Phase02`. Sa valeur vient du fait qu’une connaissance validée est publiée une fois et reste disponible à toute l’équipe.