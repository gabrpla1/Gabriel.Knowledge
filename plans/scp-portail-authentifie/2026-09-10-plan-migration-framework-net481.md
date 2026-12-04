# Plan de migration du framework vers .NET Framework 4.8.1

**Projet :** `scp-portail-authentifie`  
**Date :** 2026-09-10  
**Statut :** Plan proposé — exécution non commencée  
**Périmètre :** migration du framework .NET Framework 4.6.2 vers 4.8.1, sans migration applicative vers MVC 5  
**Autorisation :** validation humaine explicite reçue (`ok`)  
**Dépôts autorisés :** `Misa` et `Misa/App/Scp/Scp.PortailAuthentifie.Web`  
**Exclusion absolue :** le projet legacy `NE_PAS_ARCHIVER.Scp.Extranet` n’a pas été lu, recherché, inventorié, cité ni transmis.

## 1. Objectif et principes directeurs

L’objectif est de recompiler et valider le périmètre Scp Portail Authentifié sous **.NET Framework 4.8.1**, en conservant les URLs, contrats, comportements MVC/WebForms encore utilisés, intégrations et modes de déploiement existants.

Principes :

- modifier uniquement les fichiers projet et le code strictement nécessaire à la compatibilité ;
- traiter les projets communs et satellites selon le graphe de dépendances, jamais isolément ;
- ne pas profiter de cette phase pour migrer vers ASP.NET Core, .NET 8/10 ou remplacer MVC ;
- ne pas remplacer `System.Web`, `System.Web.Mvc` ou Telerik MVC dans cette phase ;
- ne pas lire, recopier ou modifier le contenu des configurations sensibles ;
- conserver un point de retour vers la révision compilable .NET 4.6.2 ;
- marquer chaque résultat comme **Confirmé**, **Inféré** ou **À valider**.

## 2. État initial observé

### 2.1 Faits confirmés

- La solution ciblée est `Scp.PortailAuthentifie.Web.sln`.
- Les trois projets locaux ciblés déclarent `TargetFrameworkVersion` à `v4.6.2` :
  - `Scp.PortailAuthentifie.Web` ;
  - `Scp.Demandes.Mvc` ;
  - `Scp.PortailAuthentifie.Web.Tests`.
- La solution contient ces trois projets et référence également deux projets Chiffrier : `Misa.Chiffrier.AgentService.ExcelReader` et `Misa.Chiffrier.AgentService.Entites`.
- L’application et les tests référencent `System.Web`, `System.Web.Mvc`, Razor/WebPages et `Telerik.Web.Mvc`.
- `Scp.Demandes.Mvc` dépend directement de nombreux composants communs, CRM, GFO, GID, Scp et projets d’entités ; l’application et les tests ont également de nombreuses références de projet.
- Des assemblies compilées ciblent notamment `net462`, `net461`, `net45`, `net40` et `net46` dans les chemins de packages observés. Cela ne prouve pas leur compatibilité fonctionnelle avec 4.8.1 ; elle devra être vérifiée par restauration et build.
- Des références ou usages concernent WCF (`System.ServiceModel` et packages associés), HTTP, Redis session, CRM SDK, journalisation/NLog, Unity, ReportViewer, sécurité cryptographique, JSON, compression et bibliothèques natives ou externes.
- Le code de `Scp.Demandes.Mvc` utilise la session ASP.NET, `HttpClient`, une configuration explicite TLS 1.2, `BinaryFormatter`, `System.Web.Mvc` et Telerik MVC.
- Les tests utilisent MSTest Adapter/Framework 2.2.10, Moq 4.0.10827, FluentAssertions 5.6.0 et des helpers `System.Web`/MVC/Telerik.

### 2.2 Éléments inférés

- La migration devra probablement être coordonnée avec les propriétaires des projets communs référencés par chemin relatif, car la compilation de la solution peut les reconstruire ou exiger des binaires cohérents.
- Le changement de cible de l’application ne devrait pas imposer une migration MVC : MVC 5 et `System.Web` sont compatibles avec une cible .NET Framework 4.8.1 sous réserve des versions réellement restaurées et du runtime IIS.
- Les packages modernes observés avec assemblies `net462` et versions majeures récentes doivent être traités comme une zone de risque de binding et de compatibilité, même si leur compilation peut réussir.

### 2.3 Points à valider

- Branche, révision exacte et état propre du dépôt avant démarrage.
- Installation effective du Developer Pack/Targeting Pack .NET Framework 4.8.1 sur les agents et postes de build.
- Disponibilité réelle des deux projets Chiffrier et de tous les projets communs référencés par chemin relatif.
- Versions effectivement restaurées depuis les sources NuGet autorisées ; aucun `packages.config` n’a été trouvé dans les trois projets ciblés selon la recherche effectuée.
- Compatibilité des composants binaires propriétaires, Telerik historique, ReportViewer, Redis, CRM, WCF, gRPC et bibliothèques natives.
- Configuration IIS, pool applicatif, TLS, authentification, session distribuée et paramètres de déploiement ; ces sujets ne peuvent pas être confirmés sans consulter les équipes habilitées et les configurations hors lecture agent.
- Résultat d’un build propre et de la suite de tests ; aucun build n’a été exécuté dans cette analyse.

## 3. Lots et ordre d’exécution

| Lot | Intitulé | Dépendances | Effort relatif |
| --- | --- | --- | --- |
| L0 | Cadrage et baseline | Accès dépôt/build | Faible |
| L1 | Cartographie des dépendances | L0 | Moyen |
| L2 | Préparation outillage et branches | L0, L1 | Faible à moyen |
| L3 | Cible 4.8.1 des projets applicatifs et tests | L1, L2 | Moyen |
| L4 | Projets communs, satellites et packages | L3, disponibilité des propriétaires | Élevé |
| L5 | Compatibilité code et sécurité runtime | L3, L4 | Moyen à élevé |
| L6 | Tests et non-régression | L4, L5 | Élevé |
| L7 | CI/CD et déploiement contrôlé | L6, validation exploitation/sécurité | Moyen |
| L8 | Go/no-go, validation et retour arrière | L7 | Moyen |

Les estimations sont relatives et non calendaires : le principal facteur d’incertitude est le graphe de dépendances hors des trois projets locaux.

## 4. Plan opérationnel par phases

### Phase 0 — Cadrage et baseline

**Objectif :** figer l’état de référence et les critères de comparaison.

**Fichiers/projets concernés :** solution ciblée, trois projets locaux, tests, artefacts de build non sensibles. Ne pas ouvrir les configurations sensibles.

**Actions :**

1. Créer une branche de migration dédiée à partir d’une révision approuvée.
2. Vérifier l’état Git propre et archiver les journaux de build sans valeurs sensibles.
3. Capturer la matrice actuelle : configurations de solution (`Debug`, `Release`, `Intranet`, `Extranet`, `Acceptation`, `Fonc`, `CompileView`), plateforme `Any CPU`, sorties et tests exécutés.
4. Établir une baseline fonctionnelle : démarrage, authentification, navigation par Area, parcours métier prioritaires, appels HTTP/WCF, session, génération de documents et journalisation.
5. Définir les seuils de comparaison : erreurs de compilation, tests passants, erreurs runtime, temps de démarrage et erreurs de binding.

**Prérequis :** révision approuvée, environnement de build reproductible, jeux de tests et référents métier/exploitation.

**Risques :** baseline incomplète ; impossibilité de distinguer une régression .NET d’un défaut préexistant.

**Responsable suggéré :** lead migration + QA, avec appui exploitation.

**Critères de sortie :** baseline signée, liste des parcours prioritaires et journal des anomalies préexistantes.

**Preuves attendues :** rapport de build/test de référence, hash de révision, matrice des configurations, procès-verbal de baseline.

### Phase 1 — Cartographie et préparation

**Objectif :** rendre explicites les projets qui doivent être alignés avant compilation 4.8.1.

**Fichiers/projets concernés :** solution, `Scp.PortailAuthentifie.Web`, `Scp.Demandes.Mvc`, `Scp.PortailAuthentifie.Web.Tests`, deux projets Chiffrier référencés par la solution/application, projets communs référencés par chemins relatifs et dossiers de packages autorisés.

**Actions :**

1. Produire le graphe projet → projet et projet → assembly, avec propriétaire et emplacement.
2. Pour chaque projet commun, relever uniquement dans les fichiers projet : cible, type de sortie, références framework, références packages et dépendances natives.
3. Vérifier que les projets référencés par chemin relatif existent sur l’agent de build et sont inclus dans la stratégie de compilation.
4. Classer les dépendances : `net40/net45`, `net461`, `net462`, framework système, packages modernes, assemblies propriétaires, composants natifs.
5. Identifier les références qui ne peuvent pas être recompilées dans ce chantier et exiger un binaire signé/supporté compatible.
6. Vérifier les contraintes VB.NET (`Option Strict On`, `Option Explicit On`, `Option Infer On`) et les configurations de compilation.

**Prérequis :** accès aux fichiers projet des composants autorisés et inventaire de restauration NuGet, sans lire les valeurs de configuration.

**Risques :** projet manquant, référence relative cassée, incohérence de versions entre application/tests/communs, assembly ancienne non supportée.

**Responsable suggéré :** architecte build + responsables des composants communs.

**Critères de sortie :** graphe complet ou liste d’écarts bloquants, avec propriétaire et décision attendue pour chaque écart.

**Preuves attendues :** inventaire versionné des projets, matrice de compatibilité des dépendances, liste des blocages.

### Phase 2 — Migration des projets vers 4.8.1

**Objectif :** aligner les projets compilables sur `v4.8.1` sans changement de modèle applicatif.

**Fichiers/projets concernés :** fichiers `.vbproj` des trois projets ciblés, puis fichiers `.vbproj` des projets communs/satellites validés par leurs propriétaires ; solution si la liste des projets doit être ajustée. Aucun fichier de configuration.

**Actions :**

1. Mettre à jour `TargetFrameworkVersion` vers `v4.8.1` dans l’ordre : bibliothèques communes bas niveau, entités/satellites, `Scp.Demandes.Mvc`, application Web, tests.
2. Conserver `Option Strict`, les configurations de solution et les sorties existantes sauf nécessité démontrée.
3. Vérifier les références framework `System.Web`, MVC, WCF, `System.Net.Http`, sérialisation et autres assemblies système après retargeting.
4. Régénérer ou actualiser les fichiers générés uniquement si le build l’exige ; ne pas intégrer de changement de code non lié.
5. Compiler à chaque étape avant de passer au projet dépendant suivant.
6. Documenter séparément tout projet ne pouvant pas être retargeté et définir sa compatibilité binaire.

**Prérequis :** Developer Pack 4.8.1, MSBuild/Visual Studio supportés, projets communs disponibles, baseline validée.

**Risques :** erreurs de résolution d’assembly, changement de comportement framework, incompatibilité de tâches MSBuild/Code Contracts, projet externe absent, régression du pipeline de vues.

**Responsable suggéré :** développeur backend/build, revue architecte.

**Critères de sortie :** tous les projets du graphe sélectionné ciblent 4.8.1 ou disposent d’une dérogation documentée ; compilation au moins en `Debug` et `Release` sans erreur.

**Preuves attendues :** diff des fichiers projet, logs MSBuild nettoyés, inventaire des dérogations, binaires produits.

### Phase 3 — Dépendances et packages

**Objectif :** rendre la restauration et le chargement des dépendances déterministes sous 4.8.1.

**Fichiers/projets concernés :** `.vbproj`, fichiers de gestion de packages autorisés, répertoire packages hors configuration sensible, références DLL propriétaires et natives.

**Actions :**

1. Restaurer dans un cache propre et enregistrer les packages réellement sélectionnés, sans publier de secrets ni d’URL internes.
2. Vérifier les assets disponibles pour les cibles `net462`, `net461`, `net45` et `net40`; ne pas changer une version uniquement pour moderniser.
3. Traiter en priorité les familles à risque observées : `System.*` modernes, `Microsoft.Extensions.*`, WCF, JSON, Redis, CRM, NLog/journalisation, Unity, ReportViewer, Telerik, gRPC et cryptographie.
4. Contrôler les conflits de versions et les redirects nécessaires via une instruction générique à l’équipe habilitée ; aucune modification de configuration sensible par l’agent.
5. Vérifier les bibliothèques natives et le couple architecture/processus (`Any CPU`, x86/x64) sur chaque environnement supporté.
6. Évaluer séparément `BinaryFormatter` et toute sérialisation héritée : maintien temporaire uniquement si le fonctionnement est démontré et si la sécurité l’autorise ; remédiation planifiée hors simple retargeting si nécessaire.

**Prérequis :** sources de packages autorisées, propriétaires des DLL, validation sécurité pour cryptographie/TLS/sérialisation.

**Risques :** package sans asset compatible, binding redirect manquant, DLL native incompatible, vulnérabilité d’une dépendance ancienne, divergence application/tests.

**Responsable suggéré :** responsable dépendances + sécurité + architecture.

**Critères de sortie :** restauration propre reproductible, aucun conflit non traité, inventaire des versions observées et acceptation des exceptions.

**Preuves attendues :** logs de restauration, lock/inventaire approuvé si disponible, rapport de dépendances, validation sécurité.

### Phase 4 — Compatibilité du code et contrôles de sécurité runtime

**Objectif :** corriger uniquement les incompatibilités révélées par compilation, analyse statique ou tests.

**Fichiers/projets concernés :** `.vb`, éventuellement `.aspx/.ascx/.vbhtml` et fichiers de projet strictement nécessaires ; jamais les configurations sensibles.

**Actions :**

1. Traiter les erreurs et avertissements bloquants liés au compilateur VB.NET, aux APIs .NET et aux références d’assembly.
2. Vérifier `System.Web`/session/`HttpContext`, MVC 5, Telerik MVC et le pipeline de vues sans les migrer vers une autre plateforme.
3. Tester les appels `HttpClient` et WCF, la gestion des timeouts, l’authentification intégrée et la négociation TLS avec des valeurs fournies par l’environnement, jamais dans le code.
4. Vérifier que le réglage TLS existant est cohérent avec la politique sécurité ; ne pas assouplir les protocoles pour faire passer un test.
5. Examiner la sérialisation JSON/XML, les types CRM, les flux compressés et les transferts de fichiers.
6. Vérifier les usages de `BinaryFormatter`, les journaux et les exceptions afin de ne pas exposer de données sensibles.
7. Conserver les contrats publics, routes, noms d’Areas, signatures de services et comportements d’authentification.

**Prérequis :** build 4.8.1, rapport de dépendances, avis sécurité sur TLS et sérialisation.

**Risques :** comportement différent malgré compilation, régression d’authentification, session ou appels externes ; divulgation accidentelle dans les logs de test.

**Responsable suggéré :** développeur backend + sécurité applicative + propriétaire intégration.

**Critères de sortie :** aucune incompatibilité connue non acceptée ; analyse statique et revue de code ciblée terminées.

**Preuves attendues :** liste des corrections minimales, rapport SAST/scan dépendances, revue sécurité, tests de contrats.

### Phase 5 — Tests et non-régression

**Objectif :** démontrer l’équivalence fonctionnelle et technique entre baseline 4.6.2 et cible 4.8.1.

**Fichiers/projets concernés :** `Scp.PortailAuthentifie.Web.Tests`, tests des projets communs, scripts de test autorisés et rapports hors données sensibles.

**Actions :**

1. Recompiler toutes les configurations supportées par la solution.
2. Exécuter les tests unitaires MSTest et catégoriser les échecs : préexistant, compilation, framework, dépendance, environnement ou fonctionnel.
3. Tester les Areas, contrôleurs, filtres, helpers MVC/Telerik, session et sérialisation.
4. Tester les parcours d’authentification avec comptes et paramètres fournis par l’équipe habilitée, sans les enregistrer dans les rapports.
5. Tester les intégrations HTTP/WCF, CRM, paiement, cache/Redis, fichiers/rapports et journalisation avec des jeux non sensibles.
6. Exécuter une validation navigateur des parcours prioritaires et des vues compilées (`CompileView`).
7. Comparer les erreurs, temps et résultats à la baseline.

**Prérequis :** environnement de test 4.8.1, données de test approuvées, services de test disponibles, critères de couverture définis.

**Risques :** dépendance à des services externes, tests instables, données personnelles dans les traces, couverture insuffisante.

**Responsable suggéré :** QA lead + équipes fonctionnelles et intégration.

**Critères de sortie :** zéro régression critique ; tous les échecs restants ont une cause, un propriétaire et une décision ; parcours prioritaires validés.

**Preuves attendues :** rapport MSTest, rapport de non-régression, résultats navigateur, matrice baseline/cible, anomalies triées.

### Phase 6 — CI/CD et déploiement contrôlé

**Objectif :** rendre la cible 4.8.1 reproductible de la restauration au déploiement.

**Fichiers/projets concernés :** définitions CI/CD et scripts de build/deploiement autorisés, sans modification des fichiers de configuration sensibles par l’agent.

**Actions :**

1. Installer/valider le targeting pack 4.8.1 sur les agents de build et vérifier la version MSBuild réellement utilisée.
2. Reproduire la restauration dans un environnement propre et compiler la solution avec les configurations approuvées.
3. Publier des artefacts identifiables et conserver les logs avec masquage des valeurs sensibles.
4. Préparer un déploiement canari ou environnement de validation avant production.
5. Faire vérifier par exploitation les prérequis IIS, pool applicatif, droits, session, TLS, assemblies natives et composants ReportViewer/Telerik.
6. Vérifier le smoke test après déploiement : démarrage, authentification, routes, appels critiques, session, logs et arrêt propre.
7. Ne pas inscrire de secret, token, credential, chaîne de connexion, URL interne ou IP dans le dépôt ou les rapports.

**Prérequis :** pipeline habilité, artefacts signés/traçables, validation exploitation et sécurité.

**Risques :** agent non équipé, différence entre build local et CI, configuration d’hébergement incompatible, rollback incomplet.

**Responsable suggéré :** DevOps + exploitation + sécurité.

**Critères de sortie :** pipeline vert sur build propre, déploiement de validation réussi, smoke tests réussis et procédure de rollback testée.

**Preuves attendues :** exécution CI/CD, manifeste d’artefacts, rapport smoke test, approbations exploitation/sécurité.

### Phase 7 — Validation finale et retour arrière

**Objectif :** décider le passage en production avec une réversibilité opérationnelle.

**Fichiers/projets concernés :** dossier de release, rapports, tickets et procédure de rollback ; aucun fichier de configuration sensible dans le plan.

**Actions :**

1. Organiser la revue go/no-go avec développement, architecture, QA, sécurité, exploitation et métier.
2. Vérifier la checklist complète ci-dessous et fermer les blocages critiques.
3. Définir le rollback par artefact : revenir à la dernière version 4.6.2 approuvée, sans réutiliser des binaires 4.8.1 partiellement déployés.
4. Prévoir la surveillance post-déploiement et une fenêtre de décision.
5. En cas d’échec, collecter les logs masqués, restaurer l’artefact précédent et ouvrir une analyse séparée.
6. Archiver la décision et les preuves ; mettre à jour la mémoire projet uniquement via un changement documentaire dédié validé.

**Prérequis :** résultats des phases précédentes, approbations formelles, artefact de retour arrière disponible.

**Risques :** décision fondée sur une couverture partielle, rollback non testé, différence de configuration entre environnements.

**Responsable suggéré :** release manager.

**Critères de sortie :** décision signée, déploiement ou rejet documenté, rollback exécutable et surveillance affectée.

**Preuves attendues :** procès-verbal go/no-go, checklist signée, plan de rollback, rapport post-déploiement.

## 5. Hors périmètre : MVC 5

La migration ASP.NET MVC vers MVC 5 est **hors périmètre de cette phase**. La cible immédiate est uniquement le framework **.NET Framework 4.8.1** du socle existant.

La présence déjà observée de `System.Web.Mvc` 5.x et de Razor/WebPages ne constitue donc pas une action de migration MVC. Le plan doit préserver :

- les routes et noms d’Areas ;
- les signatures des contrôleurs, filtres, helpers et services ;
- les contrats des ViewModels et résultats MVC ;
- l’usage actuel de `HttpContext`, session, authentification et mécanismes anti-forgery ;
- les interfaces des composants communs consommés par l’application ;
- les extensions Telerik existantes tant que leur remplacement n’est pas planifié séparément.

### Prérequis pour le futur module commun MVC 5

Avant d’ouvrir le chantier MVC 5, il faudra :

1. terminer et stabiliser la cible .NET Framework 4.8.1 ;
2. disposer d’une baseline fonctionnelle et d’une couverture de tests suffisante ;
3. inventorier les APIs MVC/Telerik et leurs usages, sans mélanger les changements de framework ;
4. définir les contrats communs du futur module : injection, filtres, validation, sérialisation, authentification, routes et gestion d’erreurs ;
5. décider le remplacement ou l’abstraction de Telerik MVC ;
6. définir une stratégie de compatibilité des URLs et de coexistence WebForms/MVC ;
7. obtenir une décision d’architecture et un plan séparé, avec validation humaine propre au module commun.

## 6. Matrice des impacts

| Domaine | Impact attendu | Niveau | Validation |
| --- | --- | ---: | --- |
| Fichiers projet | Retarget de 4.6.2 vers 4.8.1, en cascade dans le graphe | Élevé | Diff projet + build propre |
| VB.NET | Compilation stricte et warnings existants à préserver | Moyen | Build multi-configurations |
| ASP.NET/System.Web | Aucun remplacement ; vérifier runtime, session, pipeline | Élevé | Smoke + tests MVC |
| MVC 5 | Hors périmètre ; interfaces conservées | Moyen | Revue de contrats |
| Telerik MVC | Aucun remplacement dans cette phase | Élevé | Vues, helpers et tests |
| Projets communs | Nombreuses références par chemin relatif | Bloquant potentiel | Graphe + builds propriétaires |
| Packages | Assets multi-targets et binding redirects à contrôler | Élevé | Restauration propre + scan |
| WCF/HTTP | Compatibilité transport, TLS, auth et timeouts | Élevé | Tests d’intégration |
| CRM/gRPC/Redis | Assemblies et runtime externes à valider | Élevé | Environnement d’intégration |
| Sérialisation | JSON/XML existants ; `BinaryFormatter` détecté | Élevé | Revue sécurité + tests |
| Bibliothèques natives | Architecture et présence sur agent/hôte | Élevé | Déploiement de validation |
| Tests | MSTest, Moq, FluentAssertions et helpers System.Web | Moyen à élevé | Suite complète |
| CI/CD | Targeting pack et MSBuild à aligner | Élevé | Pipeline propre |
| Déploiement | IIS, pool, session, TLS et composants hôtes | Bloquant potentiel | Smoke + approbations |
| Sécurité | Ne pas modifier les secrets/configurations ; logs masqués | Bloquant | Revue sécurité |

## 7. Dépendances bloquantes à lever

1. Developer Pack .NET Framework 4.8.1 et agent MSBuild compatible.
2. Accès aux projets Chiffrier et communs référencés, ou binaires officiellement supportés.
3. Matrice des versions réellement restaurées depuis les sources de packages autorisées.
4. Avis des propriétaires Telerik, CRM, WCF/HTTP, Redis, ReportViewer, gRPC et composants natifs.
5. Environnement d’intégration avec services de test et données non sensibles.
6. Validation sécurité des usages TLS, cryptographie, authentification, sérialisation et journalisation.
7. Procédure d’exploitation et artefact de rollback testés.

## 8. Checklist de validation

### Cadrage

- [ ] Révision et branche de migration approuvées.
- [ ] État Git propre et baseline signée.
- [ ] Exclusion legacy vérifiée et respectée.
- [ ] Aucun secret, token, credential, chaîne de connexion, URL interne, IP ou valeur d’environnement dans les livrables.

### Projets et dépendances

- [ ] Les trois projets locaux déclarent 4.8.1.
- [ ] Chaque projet commun/satellite du graphe est en 4.8.1 ou dispose d’une dérogation approuvée.
- [ ] Les deux références Chiffrier de la solution sont disponibles ou remplacées par des binaires supportés.
- [ ] Restauration propre et déterministe.
- [ ] Aucun conflit d’assembly ou binding non traité.
- [ ] Packages et DLL natives validés pour la plateforme de build et d’exécution.

### Compilation

- [ ] Build `Debug` réussi.
- [ ] Build `Release` réussi.
- [ ] Configurations `Intranet`, `Extranet`, `Acceptation`, `Fonc` et `CompileView` vérifiées selon leur usage autorisé.
- [ ] Tests et vues compilées sans erreur.
- [ ] Warnings critiques triés et acceptés explicitement.

### Fonctionnel et intégration

- [ ] Démarrage et arrêt de l’application.
- [ ] Authentification et autorisation.
- [ ] Routes root et Areas.
- [ ] Session locale/distribuée.
- [ ] Parcours métier prioritaires.
- [ ] Appels HTTP/WCF/CRM/paiement/cache selon le périmètre de test.
- [ ] Sérialisation, compression, génération de documents et journalisation.
- [ ] Aucun changement involontaire de contrat, URL ou format de données.

### Sécurité et exploitation

- [ ] Validation sécurité TLS et cryptographie.
- [ ] Revue de `BinaryFormatter` et des sérialisations héritées.
- [ ] Logs et rapports expurgés des données sensibles.
- [ ] Prérequis IIS/pool/assemblies natives validés par exploitation.
- [ ] Déploiement de validation réussi.
- [ ] Rollback testé avec l’artefact 4.6.2 approuvé.

### Gouvernance

- [ ] Revue architecte terminée.
- [ ] Revue QA terminée.
- [ ] Approbation sécurité obtenue.
- [ ] Approbation exploitation obtenue.
- [ ] Décision go/no-go enregistrée.
- [ ] MVC 5 explicitement exclu du lot livré.

## 9. Résultat attendu

La sortie de cette phase est une version de Scp Portail Authentifié compilée et validée sur .NET Framework 4.8.1, avec dépendances documentées, tests de non-régression réussis, pipeline reproductible et retour arrière opérationnel. Aucun remplacement MVC, Telerik ou `System.Web` n’est inclus dans cette livraison.
