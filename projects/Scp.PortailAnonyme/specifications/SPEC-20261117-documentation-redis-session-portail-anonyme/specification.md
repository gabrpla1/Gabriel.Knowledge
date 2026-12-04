# SPEC-20261117 — Documentation Redis et gestion de session du Portail Anonyme

- **Statut :** Brouillon
- **Mode :** complet
- **Projet :** `scp-portail-anonyme` (`Scp.PortailAnonyme`)
- **Date :** 2026-11-17
- **Domaine :** architecture logicielle

## Contexte et objectif

Produire un guide pratique destiné aux développeurs Web du Portail Anonyme, dans `Misa.Phase02/Docs/Demande/docs/08-ArchitectureLogicielle/PortailAnonyme`. Le guide explique comment utiliser Redis pour la session ASP.NET Core et le cache distribué, dans une structure pédagogique inspirée de l’exemple fourni par l’utilisateur.

Le guide distingue la session du cache applicatif, présente la configuration sécurisée, l’injection des services, la lecture/écriture des données, l’expiration, les tests et les précautions de déploiement. Il ne contient aucune comparaison avec des systèmes antérieurs ni aucun lien vers des plans, fichiers de code ou branches.

## Faits et hypothèses

| Énoncé | Statut | Source/preuve à confirmer |
| --- | --- | --- |
| ASP.NET Core session s’appuie sur `IDistributedCache`; l’infrastructure du Portail enregistre le fournisseur Redis MISA. | Confirmé | Inspection ciblée de l’implémentation |
| Le délai d’inactivité de session est configurable et une valeur de repli existe. | Confirmé | Inspection ciblée de l’implémentation |
| Les valeurs et secrets Redis varient selon l’environnement et restent hors du guide. | Confirmé | Règles de sécurité réglementaire |
| Le trousseau Data Protection est distinct du stockage de session et doit être configuré explicitement pour le partage multi-instance. | Confirmé comme exigence de déploiement | Contrôle architectural requis |

## Vocabulaire

| Terme | Définition | Statut |
| --- | --- | --- |
| Cache distribué | Cache applicatif partagé exposé par `IMisaDistributedCache` et adossé au fournisseur Redis configuré. | À confirmer sur le code |
| Session ASP.NET Core | État associé au navigateur via le middleware de session et stocké au moyen du cache distribué. | À confirmer sur le code |
| Data Protection | Mécanisme ASP.NET Core qui protège notamment les cookies; son trousseau partagé peut être conservé dans Redis. | À confirmer sur le code et README |

## Use cases

### UC-001 — Comprendre les usages Redis

- **Acteur :** développeur ou exploitant du Portail Anonyme.
- **Déclencheur :** consultation de la documentation d’architecture.
- **Préconditions :** documentation fondée sur le code et les sources de référence autorisées.
- **Flux nominal :** distinguer cache métier, session Web et éventuel stockage Data Protection; identifier leurs propriétaires et leurs dépendances.
- **Alternatives/erreurs :** si un détail n’est pas confirmé par le code ou les docs accessibles, le marquer `À valider` plutôt que le présenter comme fait.
- **Postconditions :** le lecteur peut expliquer le rôle de Redis sans confondre cache et session.

### UC-002 — Évaluer le comportement d’une session

- **Acteur :** développeur ou exploitant.
- **Déclencheur :** diagnostic d’un état de session perdu, expiré ou non partagé.
- **Préconditions :** environnement et valeurs sensibles restent hors de la documentation.
- **Flux nominal :** comprendre le cookie, le middleware, le cache distribué, les délais, la persistance et les limites de partage entre instances à partir des mécanismes réellement configurés.
- **Alternatives/erreurs :** les paramètres non observables dans le code restent génériques ou sont marqués à confirmer.
- **Postconditions :** les vérifications d’exploitation peuvent être orientées sans divulguer d’adresse ou de secret.

## Règles et invariants

- **BR-001 — Séparer les usages :** la documentation distingue le cache applicatif des données de session HTTP et du stockage Data Protection. Statut : Confirmé comme exigence documentaire.
- **BR-002 — Guide réutilisable :** fournir une démarche concrète couvrant configuration, injection, session, cache, tests et exploitation. Statut : Confirmé.
- **INV-001 — Aucune donnée sensible :** aucun secret, mot de passe, chaîne de connexion, URL interne ou valeur d’environnement réelle n’est publié. Statut : Confirmé.
- **INV-002 — Pas de modification de comportement :** cette tâche ne modifie aucun code applicatif ni configuration d’exécution. Statut : Confirmé.
- **INV-003 — Une seule source d’architecture :** le document final est créé dans le dossier architecture explicitement demandé; les artefacts SDD restent dans la mémoire canonique. Statut : Confirmé.

## Scénarios Given/When/Then

### SC-001 — Distinction cache/session

Given le développeur choisit un mécanisme de stockage, When il consulte le guide, Then il peut distinguer la session Web du cache applicatif et choisir selon le partage et la durée de vie requis.

### SC-002 — Utilisation de session et du cache

Given le développeur implémente un parcours Web ou un cache-aside, When il suit le guide, Then il dispose d’exemples d’enregistrement, de lecture/écriture, d’expiration et de tests.

### SC-003 — Données sensibles

Given que des sources contiennent des noms de variables de configuration, When la documentation explique leur paramétrage, Then elle ne reproduit aucune valeur réelle et indique un mécanisme sûr de configuration.

## Critères d’acceptation

| ID | Critère observable | Priorité | Statut |
| --- | --- | ---: | --- |
| AC-001 | Le guide distingue la session ASP.NET Core, le cache distribué et Data Protection. | Must | Validé |
| AC-002 | Le guide fournit une démarche d’intégration et des exemples de configuration, DI, middleware, session et cache-aside. | Must | Validé |
| AC-003 | Le guide couvre expiration, erreurs, tests unitaires/intégration et déploiement multi-instance. | Must | Validé |
| AC-004 | Le guide suit une structure pédagogique comme l’exemple fourni par l’utilisateur et ne contient ni comparaison antérieure, ni lien vers un plan, une branche ou des fichiers de code. | Must | Validé |
| AC-005 | Aucun secret, chaîne de connexion ou valeur d’environnement réelle n’apparaît. | Must | Validé |

## Périmètre

- **Inclus :** vérification ciblée des usages Redis/session et des exemples disponibles; création d’un guide développeur dans le chemin demandé; artefacts de spécification dans cette mémoire.
- **Exclus :** modification de code, tests, configurations d’exécution, secrets, données de déploiement, autres applications et changements fonctionnels.
- **Contraintes de contenu :** aucune comparaison avec une implémentation antérieure; aucun lien vers des plans, branches ou fichiers de code.

## TASK

Voir `tasks.md`, carte `TASK-001`.

## Traçabilité

Voir `traceability.md`.

## Décisions et questions ouvertes

Voir `brainstorm.md`. Les détails qui ne peuvent pas être prouvés par les sources accessibles restent `À valider` dans le document final.
