# Spécification opérationnelle d’exécution — Migration .NET Framework 4.6.2 vers 4.8.1

**Projet :** `scp-portail-authentifie`  
**Date :** 2026-09-10  
**Statut :** spécification prête pour exécution — migration non exécutée  
**Plan de référence :** `2026-09-10-plan-migration-framework-net481.md`  
**Autorisation humaine :** `ok` reçu avant production de cette spécification  
**Dépôts applicatifs autorisés :** `Misa` et `Misa/App/Scp/Scp.PortailAuthentifie.Web`  
**Cible technique :** .NET Framework 4.8.1  
**Langage principal :** VB.NET  

> Cette spécification transforme le plan humain en consignes contrôlables par Copilot. Elle n’autorise pas l’exécution automatique de la migration sans validation humaine aux points de contrôle définis ci-dessous.

---

## 1. Mission exacte de Copilot

Copilot doit préparer, exécuter par lots approuvés et vérifier une migration de ciblage du framework **.NET Framework 4.6.2 vers .NET Framework 4.8.1** pour le périmètre autorisé.

Copilot doit :

1. établir une baseline reproductible en 4.6.2 ;
2. inventorier les projets, références, packages et dépendances nécessaires ;
3. proposer puis appliquer uniquement les retargetings explicitement approuvés ;
4. corriger seulement les incompatibilités de compilation ou de runtime directement causées par le retargeting ;
5. compiler, tester et comparer la cible 4.8.1 à la baseline ;
6. produire des preuves masquées et traçables pour chaque lot ;
7. préparer les contrôles CI/CD, déploiement de validation et rollback sans exposer ni modifier les secrets ;
8. s’arrêter immédiatement dès qu’une règle d’arrêt est satisfaite.

Copilot ne doit pas transformer cette mission en migration applicative, refonte d’architecture ou mise à niveau opportuniste de bibliothèques.

---

## 2. État initial confirmé et objectif cible

### 2.1 État initial confirmé

Les éléments suivants sont confirmés par le plan de référence et la mémoire projet :

- la solution ciblée est `Scp.PortailAuthentifie.Web.sln` ;
- les projets locaux ciblés sont `Scp.PortailAuthentifie.Web`, `Scp.Demandes.Mvc` et `Scp.PortailAuthentifie.Web.Tests` ;
- ces projets déclarent actuellement .NET Framework 4.6.2 ;
- la solution comporte des références de projets communs et des références Chiffrier ;
- l’application utilise ASP.NET, `System.Web`, MVC 5, Razor et Telerik MVC ;
- les tests utilisent MSTest ainsi que des composants MVC/System.Web/Telerik ;
- le graphe complet de dépendances externes doit être confirmé au démarrage ;
- aucun build de migration n’est considéré comme exécuté dans le présent livrable.

Les faits dépendant de la branche, de l’agent de build ou de l’environnement doivent être marqués `À valider` dans les comptes rendus.

### 2.2 Objectif cible

Obtenir une version qui :

- cible .NET Framework 4.8.1 pour tous les projets compilables du graphe approuvé, ou possède une dérogation documentée et approuvée ;
- conserve les URLs, Areas, routes, contrats publics, signatures et comportements fonctionnels ;
- conserve ASP.NET MVC 5, `System.Web`, le pipeline existant et Telerik MVC ;
- se restaure et se compile de façon reproductible en CI ;
- passe les tests et les parcours critiques avec zéro régression critique non acceptée ;
- dispose d’un artefact 4.6.2 approuvé et d’un rollback vérifié.

---

## 3. Périmètre autorisé

### 3.1 Dépôts et projets autorisés

Copilot peut travailler uniquement dans :

- le dépôt `Misa` ;
- le périmètre applicatif `Misa/App/Scp/Scp.PortailAuthentifie.Web` ;
- les projets communs ou satellites référencés par la solution, uniquement lorsqu’ils sont confirmés nécessaires, disponibles et explicitement inclus dans le lot.

Projets prioritaires :

- `Scp.PortailAuthentifie.Web` ;
- `Scp.Demandes.Mvc` ;
- `Scp.PortailAuthentifie.Web.Tests` ;
- les projets Chiffrier et composants communs réellement référencés par le graphe approuvé.

### 3.2 Types de fichiers autorisés — documentation

Copilot peut créer ou modifier, dans le dépôt de documentation prévu, uniquement les livrables relatifs à cette migration :

- spécification d’exécution ;
- comptes rendus de lots ;
- inventaires non sensibles ;
- matrices de validation ;
- rapports de build/test expurgés ;
- décisions ou handoffs datés lorsqu’ils sont demandés et validés.

### 3.3 Types de fichiers autorisés — code

Après validation du lot concerné, Copilot peut modifier uniquement les fichiers strictement nécessaires :

- fichiers projet `.vbproj` et solution lorsque le retargeting l’exige ;
- fichiers `.vb`, `.cs`, `.aspx`, `.ascx`, `.vbhtml` et fichiers de ressources si une incompatibilité directement liée au framework est démontrée ;
- fichiers de gestion de packages autorisés, si leur modification est explicitement incluse dans le lot dépendances ;
- scripts CI/CD et scripts de build autorisés, uniquement pour rendre la compilation 4.8.1 reproductible.

Toute modification doit être minimale, réversible, justifiée par une erreur ou un résultat mesuré, et limitée au périmètre approuvé.

---

## 4. Exclusions absolues

Copilot doit exclure sans lecture, recherche, indexation, transmission, analyse ou modification le projet legacy nommé `NE_PAS_ARCHIVER.Scp.Extranet`. Si un outil retourne ce chemin, Copilot doit l’ignorer, ne pas l’ouvrir et signaler seulement qu’un chemin exclu a été ignoré.

Sont également exclus :

- `web.config`, `app.config`, `appsettings.json`, fichiers d’environnement et tout fichier contenant des secrets ou des credentials ;
- toute valeur réelle de mot de passe, token, clé API, certificat, chaîne de connexion, URL interne, IP, compte de service ou identifiant d’environnement ;
- la migration ou refonte ASP.NET MVC 5 ;
- la migration ASP.NET Core, .NET 8, .NET 10 ou tout autre .NET moderne ;
- le remplacement de `System.Web` ;
- la migration Telerik MVC vers Kendo ou toute autre bibliothèque UI ;
- la modernisation opportuniste des packages sans nécessité démontrée ;
- les changements fonctionnels, de routes, d’authentification ou de contrats publics non imposés par la compatibilité 4.8.1.

---

## 5. Règles de sécurité et de confidentialité

1. Ne jamais lire le contenu d’une configuration sensible. La présence, le nom ou la structure nécessaire peuvent être inventoriés sans valeur réelle.
2. Ne jamais modifier une configuration sensible. Copilot produit uniquement une instruction générique destinée à l’équipe habilitée.
3. Ne jamais écrire dans un rapport une valeur sensible trouvée dans un log. La remplacer immédiatement par `[VALEUR_MASQUÉE]`.
4. Ne jamais écrire de secret, token, clé, mot de passe, chaîne de connexion, URL interne, IP ou identifiant d’environnement dans le code, la documentation, les commits ou les artefacts.
5. Ne jamais utiliser de données personnelles ou métier réelles pour les tests si un jeu de données de test non sensible est disponible.
6. Ne pas contourner TLS, authentification, contrôle d’accès ou validation de certificat pour faire passer un build ou un test.
7. Ne pas transmettre à un autre agent un chemin, contenu ou symbole provenant du projet exclu.
8. Conserver les logs uniquement après masquage des secrets, identifiants, données personnelles et paramètres sensibles.
9. Utiliser exclusivement des placeholders génériques : `[NOM_CONNEXION]`, `[NOM_CLE]`, `[BASE_URL_FOURNIE_PAR_L_ENVIRONNEMENT]`.

### Instruction générique obligatoire pour une configuration

Lorsque le changement dépend d’une configuration, Copilot doit produire ce format, sans valeur réelle :

```text
INSTRUCTION DE CONFIGURATION
Fichier : [nom du fichier sensible, communiqué uniquement à l’équipe habilitée]
Section : [section concernée]
Action : appliquer la structure nécessaire pour l’exécution 4.8.1
Valeurs : fournies et vérifiées par l’équipe sécurité/DBA/exploitation ; jamais par Copilot
Contrôle : vérifier la présence, le format et les droits sans divulguer les valeurs
```

---

## 6. Préconditions et validations humaines

Avant le lot L0, les conditions suivantes doivent être confirmées par un humain habilité :

- branche et révision de départ approuvées ;
- état Git propre ou écarts explicitement acceptés ;
- accès aux dépôts et projets autorisés ;
- Developer Pack/Targeting Pack .NET Framework 4.8.1 installé sur les agents concernés ;
- version MSBuild/Visual Studio approuvée ;
- sources NuGet autorisées disponibles ;
- propriétaires identifiés pour les projets communs, assemblies propriétaires et composants natifs ;
- environnement de test et données de test non sensibles disponibles ;
- équipe sécurité disponible pour TLS, cryptographie, sérialisation et secrets ;
- équipe exploitation disponible pour IIS, pool applicatif, session, déploiement et rollback.

Une validation humaine est obligatoire avant chaque lot qui modifie le code, les fichiers projet, les packages, la CI/CD ou le déploiement.

---

## 7. Workflow séquentiel par lots

Aucun lot ne peut commencer si le précédent n’a pas une sortie approuvée. Pour chaque lot, Copilot doit fournir : entrée, actions, sortie, preuves, écarts et décision `GO`, `NO-GO` ou `À VALIDER`.

### L0 — Cadrage et baseline

**Entrée :** révision approuvée, périmètre, outils de build, critères de succès.  
**Actions :** vérifier l’état du dépôt, confirmer l’exclusion absolue, capturer la version 4.6.2, compiler les configurations autorisées, exécuter les tests de référence et documenter les anomalies préexistantes.  
**Sortie :** baseline signée et reproductible.  
**Preuves :** hash de révision, matrice de configurations, logs masqués, rapport de tests, liste d’anomalies préexistantes.

### L1 — Inventaire du graphe et des dépendances

**Entrée :** baseline L0.  
**Actions :** inventorier les projets, références projet, assemblies, packages, frameworks ciblés, dépendances natives et propriétaires ; vérifier les chemins autorisés et les projets réellement disponibles. Ne pas lire les configurations sensibles.  
**Sortie :** graphe complet ou liste de blocages.  
**Preuves :** inventaire daté, matrice projet/dépendance/propriétaire/cible, rapport des projets manquants.

### L2 — Préparation de l’outillage et de la branche

**Entrée :** inventaire L1 et approbation humaine.  
**Actions :** créer ou confirmer la branche de migration, vérifier le targeting pack 4.8.1, MSBuild, restore, architecture de processus et cache de packages ; définir les commandes reproductibles sans inclure de valeurs sensibles.  
**Sortie :** environnement prêt et procédure de build validée à blanc.  
**Preuves :** versions d’outils, résultat de restore à blanc, état Git, validation humaine.

### L3 — Retargeting des projets

**Entrée :** graphe L1, outillage L2 et autorisation de modification.  
**Actions :** retargeter dans l’ordre des dépendances, des bibliothèques bas niveau vers l’application puis les tests ; modifier seulement les propriétés de cible nécessaires ; compiler après chaque groupe. Conserver `System.Web`, MVC 5, Telerik, routes et options VB existantes.  
**Sortie :** projets ciblant 4.8.1 ou dérogations documentées.  
**Preuves :** diff minimal des fichiers projet, logs MSBuild par groupe, liste des dérogations, binaires produits.

### L4 — Dépendances et packages

**Entrée :** projets retargetés et erreurs de restore/build.  
**Actions :** restaurer en cache propre, comparer les versions réellement résolues, traiter les conflits d’assembly, vérifier les assets `net462`/`net461`/`net45`/`net40`, contrôler les DLL natives et les composants propriétaires. Ne pas mettre à jour un package sans justification de compatibilité.  
**Sortie :** restore reproductible et conflits traités ou bloquants explicitement listés.  
**Preuves :** logs expurgés, inventaire de versions, rapport de conflits, avis des propriétaires et de la sécurité.

### L5 — Compatibilité du code

**Entrée :** build L3/L4 et erreurs reproductibles.  
**Actions :** corriger uniquement les incompatibilités directement causées par 4.8.1 ; vérifier VB.NET, APIs framework, `System.Web`, session, MVC, Telerik, WCF, HTTP, sérialisation, TLS et bibliothèques natives ; préserver les contrats publics et le comportement.  
**Sortie :** code compilable sans incompatibilité connue non acceptée.  
**Preuves :** liste erreur→correction, diffs minimaux, revue de code, analyse statique et avis sécurité lorsque nécessaire.

### L6 — Compilation et tests

**Entrée :** code L5 et environnement de test.  
**Actions :** compiler Debug/Release et les configurations supportées ; exécuter MSTest, tests des composants, tests de vues, tests d’intégration et parcours navigateur prioritaires ; comparer avec la baseline.  
**Sortie :** preuve d’équivalence ou anomalies triées.  
**Preuves :** rapports de compilation, résultats de tests, matrice baseline/cible, liste des anomalies avec propriétaire et sévérité.

### L7 — CI/CD

**Entrée :** artefacts et procédure de build L6.  
**Actions :** exécuter restore et build sur agent propre, vérifier le targeting pack, produire des artefacts identifiables, masquer les logs, vérifier les contrôles qualité et conserver l’artefact 4.6.2 de rollback.  
**Sortie :** pipeline reproductible et vert selon les seuils approuvés.  
**Preuves :** exécution CI, versions d’agents, manifeste d’artefacts, rapports qualité et approbation DevOps.

### L8 — Déploiement de validation

**Entrée :** pipeline L7, artefact 4.8.1 et approbations exploitation/sécurité.  
**Actions :** déployer dans l’environnement de validation autorisé ; faire vérifier par exploitation les prérequis IIS, pool, droits, session, TLS, assemblies natives et composants hôtes ; exécuter les smoke tests.  
**Sortie :** validation d’exploitation ou retour à l’artefact précédent.  
**Preuves :** journal de déploiement masqué, smoke tests, validation exploitation/sécurité, rapport de surveillance.

### L9 — Go/no-go et rollback

**Entrée :** toutes les preuves L0 à L8.  
**Actions :** tenir la revue finale ; vérifier les critères d’acceptation ; décider mise en production, report ou rejet ; tester ou exécuter le rollback si requis ; archiver la décision.  
**Sortie :** décision formelle et plan de surveillance.  
**Preuves :** procès-verbal, checklist signée, artefact choisi, procédure de rollback, responsables et fenêtre de surveillance.

---

## 8. Tâches détaillées de contrôle

### 8.1 Baseline

- figer la révision 4.6.2 ;
- compiler les configurations réellement supportées ;
- exécuter les tests existants ;
- mesurer les parcours critiques, erreurs et temps de démarrage ;
- distinguer les anomalies préexistantes des régressions ;
- exclure du rapport toute valeur sensible.

### 8.2 Inventaire

- produire le graphe projet→projet et projet→assembly ;
- relever les cibles et références uniquement dans les fichiers projet autorisés ;
- identifier packages, DLL propriétaires, DLL natives et contraintes x86/x64/Any CPU ;
- identifier les propriétaires et les décisions attendues ;
- signaler tout projet absent sans tenter de le reconstituer.

### 8.3 Retargeting

- modifier `TargetFrameworkVersion` vers `v4.8.1` par ordre de dépendance ;
- conserver les configurations, options VB, sorties, routes et références applicatives ;
- compiler immédiatement après chaque groupe ;
- ne pas convertir le format de projet sans décision distincte ;
- documenter toute dérogation binaire.

### 8.4 Dépendances

- restaurer dans un environnement propre ;
- contrôler les conflits de versions et assets disponibles ;
- contrôler Telerik, MVC, WCF, HTTP, CRM, Redis, ReportViewer, journalisation, cryptographie, sérialisation et composants natifs ;
- ne pas remplacer une dépendance par une bibliothèque moderne sans lot séparé ;
- ne pas modifier une configuration pour ajouter des redirects : produire seulement une instruction générique à l’équipe habilitée.

### 8.5 Compilation

- exécuter les builds Debug et Release ;
- vérifier les configurations additionnelles approuvées ;
- capturer erreur, projet, fichier et catégorie sans donnée sensible ;
- arrêter sur toute erreur non expliquée ;
- conserver les warnings connus et traiter les warnings critiques.

### 8.6 Tests

- exécuter unitaires, intégration, vues et parcours navigateur prioritaires ;
- vérifier authentification/autorisation, routes, Areas, session, sérialisation, appels externes, fichiers et journalisation ;
- utiliser uniquement comptes et données fournis par l’équipe habilitée ;
- ne jamais enregistrer de credentials dans les traces ;
- comparer les résultats à la baseline.

### 8.7 CI/CD

- vérifier agent, MSBuild, targeting pack, sources de packages et cache propre ;
- restaurer, compiler, tester et publier un artefact versionné ;
- activer le masquage des secrets dans les logs ;
- vérifier que le pipeline ne dépend pas d’un chemin local non reproductible ;
- conserver l’artefact 4.6.2 approuvé.

### 8.8 Déploiement

- déployer d’abord en validation ;
- ne pas modifier les fichiers de configuration sensibles ;
- demander à l’exploitation d’appliquer les paramètres d’environnement hors Copilot ;
- exécuter démarrage, authentification, routes, session, parcours critique, intégrations et arrêt ;
- surveiller erreurs et performances pendant la fenêtre approuvée.

### 8.9 Rollback

- utiliser uniquement l’artefact 4.6.2 approuvé ;
- définir les étapes d’arrêt, restauration, redémarrage et smoke test ;
- ne pas mélanger binaires 4.8.1 et 4.6.2 ;
- consigner la cause et les preuves masquées ;
- ouvrir une analyse séparée avant toute nouvelle tentative.

---

## 9. Règles d’arrêt obligatoires

Copilot doit passer en `NO-GO`, ne pas poursuivre le lot et demander une décision humaine si :

1. le projet ou la dépendance nécessaire est manquant ;
2. un chemin exclu est rencontré ;
3. une erreur de compilation persiste après reproduction et analyse ;
4. un conflit de package, assembly, binding ou architecture n’est pas résolu ;
5. un test critique échoue ou un parcours prioritaire régresse ;
6. un secret, credential, token, URL interne, IP, chaîne de connexion ou donnée sensible est détecté ;
7. une configuration sensible devrait être lue ou modifiée ;
8. le périmètre ou le propriétaire d’une modification est ambigu ;
9. une correction nécessiterait MVC 5, ASP.NET Core/.NET moderne ou Telerik/Kendo ;
10. le build local et le build CI divergent sans cause expliquée ;
11. le rollback n’est pas disponible ou n’est pas testable ;
12. une validation humaine obligatoire manque.

Un arrêt doit inclure la cause masquée, le lot, l’impact, la preuve minimale et la décision attendue, sans reproduire la donnée sensible.

---

## 10. Critères d’acceptation mesurables

La migration est acceptée uniquement si toutes les conditions suivantes sont satisfaites :

- 100 % des projets inclus ciblent 4.8.1 ou disposent d’une dérogation écrite et approuvée ;
- 0 erreur de compilation dans les configurations approuvées ;
- restore propre reproductible au moins une fois sur un agent CI propre ;
- 0 conflit de package/assembly non trié ;
- 100 % des tests critiques passants ;
- 0 régression critique sur les parcours d’authentification, routes, Areas, session et parcours métier prioritaires ;
- 100 % des échecs non critiques restants ont une cause, un propriétaire, une sévérité et une décision ;
- 0 secret, credential, URL interne, IP ou chaîne de connexion dans les livrables, logs et artefacts inspectés ;
- 0 modification de configuration sensible par Copilot ;
- 0 changement non approuvé de MVC 5, Telerik, routes ou contrats publics ;
- pipeline CI/CD vert avec artefact identifiable ;
- smoke tests de validation passants ;
- rollback vers l’artefact 4.6.2 approuvé documenté et vérifié ;
- validations humaines développement, architecture, QA, sécurité et exploitation obtenues.

---

## 11. Actions interdites à Copilot

Copilot ne doit jamais :

- lire, transmettre ou modifier le projet legacy exclu ;
- modifier `web.config`, `app.config`, `appsettings`, fichiers secrets ou paramètres d’environnement ;
- inventer ou remplir une valeur de secret, URL, IP, compte ou chaîne de connexion ;
- committer des credentials ou contourner les contrôles de sécurité ;
- migrer MVC 5, ASP.NET Core/.NET moderne, `System.Web` ou Telerik/Kendo ;
- changer une URL, route, Area, signature publique ou contrat sans autorisation distincte ;
- mettre à jour des packages par simple opportunité ;
- supprimer un test qui échoue ou diminuer un seuil pour obtenir un résultat vert ;
- ignorer une erreur de compilation, un test critique ou un conflit de dépendance ;
- déployer en production sans go/no-go formel ;
- mélanger les artefacts 4.6.2 et 4.8.1 ;
- exposer dans un rapport le contenu brut d’un log contenant une donnée sensible ;
- créer une nouvelle migration applicative non prévue par cette spécification.

---

## 12. Format du compte rendu après chaque lot

Chaque compte rendu doit être un document daté ou une section dédiée comportant exactement :

```text
# Compte rendu — [L0 à L9] — [date]

Statut : GO | NO-GO | À VALIDER
Projet : scp-portail-authentifie
Révision : [hash ou identifiant non sensible]
Périmètre exécuté : [liste courte]

## Entrées
- [éléments et validations disponibles]

## Actions réalisées
- [action] — résultat : Confirmé | Inféré | À valider

## Résultats
- Compilation : [résultat et configurations]
- Tests : [passants/échoués, sans données sensibles]
- Dépendances : [résultat]
- Sécurité : [résultat masqué]

## Écarts et blocages
| ID | Sévérité | Description masquée | Propriétaire | Décision attendue |

## Preuves
- [chemins de rapports autorisés, logs masqués, hash d’artefact]

## Validation humaine requise
- [rôle] — statut : [en attente/validé/refusé]

## Décision de sortie
- [GO, NO-GO ou À VALIDER]
- [prochaine étape autorisée]
```

### Rapport final

Le rapport final doit ajouter :

- résumé exécutif ;
- état initial et état cible ;
- liste exacte des projets retargetés et dérogations ;
- matrice des builds et tests ;
- matrice des changements de code minimaux ;
- inventaire des dépendances et conflits ;
- résultats CI/CD et déploiement de validation ;
- critères d’acceptation avec preuve pour chaque ligne ;
- risques résiduels et propriétaires ;
- décision go/no-go ;
- artefact de production retenu et artefact de rollback ;
- validations humaines et date ;
- confirmation explicite que MVC 5, ASP.NET Core/.NET moderne et Telerik/Kendo sont hors périmètre.

---

## 13. Matrice des validations automatiques et humaines

| Contrôle | Automatique par Copilot/CI | Validation humaine obligatoire |
| --- | ---: | ---: |
| Détection du framework déclaré | Oui | Revue du périmètre |
| Vérification du chemin exclu | Oui | Confirmation de conformité |
| État Git et hash de révision | Oui | Approbation du point de départ |
| Restore propre | Oui | Acceptation des sources autorisées |
| Graphe des projets et références | Oui, si fichiers autorisés | Propriétaires des projets manquants |
| Retargeting des `.vbproj` | Oui après autorisation | Revue de diff |
| Compilation multi-configurations | Oui | Acceptation des warnings résiduels |
| Tests unitaires et intégration | Oui | QA et métier pour les parcours critiques |
| Scan de secrets et masquage de logs | Oui | Revue sécurité |
| Analyse des packages et vulnérabilités | Oui | Décision sécurité sur exceptions |
| Contrats MVC/routes/Areas | Partiel | Revue architecture et fonctionnelle |
| TLS, authentification, cryptographie | Partiel | Équipe sécurité |
| IIS, pool, session, composants hôtes | Non autonome | Exploitation |
| Déploiement de validation | Automatisable selon pipeline | Exploitation et sécurité |
| Smoke tests | Oui avec scripts approuvés | QA/métier |
| Rollback technique | Automatisable selon procédure | Release manager et exploitation |
| Go/no-go production | Non | Décision formelle collective |

---

## 14. Section — MVC 5 ultérieur dans le module commun

La migration MVC 5 est explicitement ultérieure et ne doit pas être introduite dans le lot .NET Framework 4.8.1. Le module commun doit continuer à exposer et consommer les contrats existants, notamment :

- routes, noms d’Areas et URLs publiques ;
- signatures des contrôleurs, actions, filtres, helpers et services ;
- contrats des ViewModels, résultats MVC et sérialisation ;
- interfaces des composants communs et services consommés ;
- comportement de `HttpContext`, session, authentification, autorisation et anti-forgery ;
- contrats d’intégration HTTP/WCF/CRM/Chiffrier et gestion des erreurs ;
- mécanismes de journalisation et niveaux d’événements, sans données sensibles ;
- usages Telerik MVC existants jusqu’à une décision distincte de remplacement.

Avant d’ouvrir ce chantier ultérieur, il faudra :

1. stabiliser la cible .NET Framework 4.8.1 ;
2. disposer d’une baseline et d’une couverture de tests validées ;
3. réaliser un inventaire indépendant des APIs MVC/Telerik ;
4. décider les contrats d’abstraction, injection, validation, authentification, sérialisation et gestion d’erreurs ;
5. définir la coexistence des pages WebForms et MVC et la compatibilité des URLs ;
6. obtenir une décision d’architecture et une autorisation humaine dédiée.

Aucune action de cette section ne peut être exécutée dans la présente migration.

---

## 15. Résultat attendu

À la fin de l’exécution approuvée, le projet doit disposer d’une version .NET Framework 4.8.1 compilée, testée et déployable dans un environnement de validation, avec dépendances documentées, preuves masquées, pipeline reproductible, rollback disponible et contrats applicatifs préservés.

La livraison est refusée si elle contient une modification de configuration sensible, une valeur secrète, une donnée interne, une migration MVC/Telerik/.NET moderne ou une preuve manquante pour un critère d’acceptation.
