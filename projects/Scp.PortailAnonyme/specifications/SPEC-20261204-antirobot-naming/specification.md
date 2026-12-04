# SPEC-20261204-antirobot-naming — Harmonisation du nommage anti-robot

- **État :** Validée
- **Projet :** Scp.PortailAnonyme
- **Mode :** Complet
- **Date :** 2026-12-04
- **Owner team :** Non déterminée

## 1. Contexte et objectif

La convention confirmée par l’utilisateur distingue les identifiants métier, en français, des identifiants techniques, en anglais. L’audit en lecture seule a constaté des identifiants techniques français ou mixtes dans les couches Infrastructure, Web, TypeScript et tests. Cette tâche vise à les harmoniser sans modifier le comportement du dispositif anti-robot.

Les contrats de l’Application décrivant le résultat métier, notamment `IVerificationAntiRobot.VerifierAsync` et `ResultatVerificationAntiRobot`, restent en français. Les identifiants correspondant aux concepts métier, comme `DemandeInformationGenerale`, restent également en français. Les conventions déjà visibles dans `SPEC-20261203-playwright-turnstile-profiles` (identifiants de profil, en-tête de test, périmètre de sélection) sont préservées.

Les documents consultés ne définissent pas d’autre convention de nommage technique :
- `architecture/2026-11-26-proposition-antirobot-formulaires.md` décrit les composants et flux, sans règle linguistique de nommage;
- `specifications/SPEC-20261202-hardening-antirobot/specification.md` consigne les limites de validation et l’interdiction de changer le comportement;
- `specifications/SPEC-20261203-playwright-turnstile-profiles/specification.md` confirme que les profils et l’en-tête de test sont des contrats à préserver.

## 2. Faits, hypothèses et vocabulaire

| Terme | Définition | Statut |
|---|---|---|
| Identifiant métier | Nom qui représente une règle, une opération ou un résultat compris par le domaine; français. | Confirmé par l’utilisateur |
| Identifiant technique | Nom d’adaptateur, helper, type de test ou mécanisme d’intégration; anglais. | Confirmé par l’utilisateur |
| Contrat externe | Nom consommé par Cloudflare, Razor, HTML/TypeScript ou une interface/framework publique; préservé dans cette tâche sauf identifiant interne explicitement visé. | Confirmé par l’audit |
| Renommage | Modification d’un symbole et de toutes ses références autorisées, sans changement de valeur ni de comportement. | Confirmé |

## 3. Use cases

### UC-01 — Comprendre les responsabilités anti-robot dans le code
- **Acteur :** développeur ou mainteneur.
- **Déclencheur :** lecture ou évolution du composant anti-robot.
- **Préconditions :** utiliser la convention technique anglais / métier français.
- **Flux nominal :** les types, méthodes et fonctions techniques portent des noms anglais; les contrats et concepts métier demeurent en français.
- **Alternatives :** noms imposés par une API tierce ou un framework conservés tels quels.
- **Postconditions :** la responsabilité est identifiable sans mélange de langues dans un même identifiant technique.

### UC-02 — Vérifier l’équivalence après renommage
- **Acteur :** équipe de développement et de validation.
- **Déclencheur :** renommage des symboles ciblés.
- **Préconditions :** références de code et tests mis à jour dans le périmètre autorisé.
- **Flux nominal :** compilation, tests unitaires ciblés et recherches statiques confirment l’absence de références internes obsolètes et la conservation des contrats.
- **Alternatives :** test bloqué par artefact, processus externe ou fichier ignoré; le statut reste ouvert et la limite est rapportée.
- **Postconditions :** aucun changement fonctionnel n’est revendiqué sans preuve.

## 4. Règles et invariants

- **BR-01 — Langue des identifiants :** types, fonctions et méthodes techniques visés sont nommés en anglais; contrats et concepts métier restent en français.
- **BR-02 — Pas de changement fonctionnel :** la modification porte uniquement sur les identifiants et leurs références internes autorisées.
- **BR-03 — Noms contractuels :** les champs JSON Cloudflare, méthodes imposées par framework, attributs `data-*`, noms d’en-tête, noms de routes et valeurs métier ne changent pas.
- **BR-04 — Noms d’options :** les noms des propriétés `AntiRobotOptions` sont hors périmètre afin d’éviter tout impact sur le binding.
- **INV-01 :** toutes les références accessibles et autorisées à un symbole renommé sont mises à jour ensemble.
- **INV-02 :** valeurs et contrats inter-composants restent identiques avant/après.
- **INV-03 :** aucun secret, fichier de configuration, fichier généré ou code sans rapport avec la fonctionnalité n’est consulté ou modifié.

## 5. Scénarios Given / When / Then

- **SC-01 — Noms techniques harmonisés** : Given un symbole technique anti-robot inclus dans le périmètre, When il est renommé, Then son nom et ses références internes accessibles sont en anglais et les fichiers métier de l’Application restent inchangés.
- **SC-02 — Contrats conservés** : Given un nom consommé par Cloudflare, Razor, HTML, le navigateur ou un framework, When le renommage est effectué, Then le nom et sa valeur observés à cette frontière restent inchangés.
- **SC-03 — Vérification statique** : Given le lot de renommage terminé, When les recherches ciblées et diagnostics sont exécutés, Then aucun ancien identifiant interne autorisé ne subsiste et aucun nouveau diagnostic pertinent n’est introduit.
- **SC-04 — Non-régression** : Given les tests unitaires anti-robot disponibles, When ils sont exécutés après compilation, Then ils réussissent sans exécuter de scénario navigateur susceptible d’envoyer un POST métier.

## 6. Critères d’acceptation

| ID | Critère observable | Priorité | Statut initial |
|---|---|---|---|
| AC-01 | Les types, fonctions et méthodes techniques explicitement retenus dans la tâche sont en anglais; les contrats métier de l’Application gardent leurs noms français. | Must | À vérifier |
| AC-02 | Les références de code et tests du périmètre compilent sans ancien symbole interne résiduel. | Must | À vérifier |
| AC-03 | Les noms/valeurs des options, champs externes, profils, en-tête de test, attributs `data-*`, codes Cloudflare et résultats métier ne changent pas. | Must | À vérifier |
| AC-04 | Les tests unitaires anti-robot pertinents et contrôles statiques réussissent; aucun E2E avec POST métier n’est exécuté. | Must | À vérifier |
| AC-05 | Les fichiers ignorés, la configuration, les sorties générées et les composants hors périmètre restent intacts. | Must | À vérifier |

## 7. Périmètre proposé

### Inclus

- Identifiants de types et méthodes techniques dans les répertoires AntiRobot de l’Infrastructure et du Web, le Tag Helper, la localisation technique, les inscriptions DI nécessaires et leurs références de pages.
- Fonctions techniques TypeScript du composant et du point d’entrée.
- Helpers, types et fonctions techniques des tests C# et Playwright.
- Classes CSS internes anti-robot en français, si leur renommage peut être appliqué de façon cohérente à leurs références source et tests.
- Tests unitaires ciblés et diagnostics statiques nécessaires à la preuve.

### Exclus

- `Misa.PortailAnonyme.Application` : le contrat métier `IVerificationAntiRobot.VerifierAsync`, le type/résultats `ResultatVerificationAntiRobot` et leurs noms français.
- Propriétés de `AntiRobotOptions`, paramètres et constantes dont le nom fait partie d’un contrat métier ou externe.
- Noms Cloudflare/JSON, membres requis par les interfaces .NET, en-tête `X-Turnstile-Test-Profile`, profils descriptifs, attributs `data-*`, nom de champ de jeton, route/formulaire et libellés de scénario destinés aux humains.
- Fichiers de configuration, valeurs sensibles, fichiers générés ou distribués, logique de vérification, journaux, règles de sécurité et contenu métier.
- Fichiers que Copilot déclare ignorés et dont la lecture est bloquée : `ITurnstileSecretProvider.cs`, `KeyVaultTurnstileSecretProvider.cs` et `KeyVaultTurnstileSecretProviderTests.cs`. Aucun changement ne sera tenté sur ces fichiers ni sur leurs seuls membres propres.

## 8. Proposition de renommages

| Actuel | Proposé | Nature |
|---|---|---|
| `TurnstileVerificationAntiRobot` | `TurnstileAntiRobotVerifier` | Adaptateur technique |
| `ICleSiteAntiRobotProvider` | `ITurnstileSiteKeyProvider` | Contrat technique |
| `CleSiteAntiRobotProvider` | `TurnstileSiteKeyProvider` | Fournisseur technique |
| `ObtenirCleSiteAsync` | `GetSiteKeyAsync` | Méthode technique |
| `ClesTestTurnstile` | `TurnstileTestKeys` | Utilitaire technique |
| `ObtenirCleSitePourProfil` | `GetSiteKeyForProfile` | Méthode technique |
| `EstCleDeTest` | `IsTestSiteKey` | Méthode technique |
| `EstEnvironnementPermis` | `IsAllowedEnvironment` | Méthode technique |
| `AppelerSiteVerifyAsync` | `CallSiteVerifyAsync` | Méthode technique |
| `EvaluerReponse` | `EvaluateResponse` | Méthode technique |
| `VerifierAntiRobotFilter` | `AntiRobotVerificationFilter` | Filtre technique |
| `VerifierAntiRobotAttribute` | `AntiRobotVerificationAttribute` | Attribut technique |
| `EstGestionnaireProtege` / `LireJetonAsync` | `IsProtectedHandler` / `ReadTokenAsync` | Helpers techniques |
| `ActionsAntiRobot` | `AntiRobotActions` | Registre technique; membre métier préservé |
| `AntiRobotTextCodes` | `AntiRobotMessageCodes` | Registre technique; codes/membres métier préservés |
| `RendreConteneur`, `LangueDuWidget`, `CreerHoteWidget`, `CreerZoneStatut`, `CreerZoneAlerte`, `CreerMessageNoScript` | `RenderContainer`, `GetWidgetLanguage`, `CreateWidgetHost`, `CreateStatusRegion`, `CreateAlertRegion`, `CreateNoScriptMessage` | Helpers techniques |
| `chargerTurnstile`, `initialiserConteneur`, `initialiserAntiRobot` | `loadTurnstile`, `initializeContainer`, `initializeAntiRobot` | Fonctions TypeScript |
| Helpers de tests français (`Creer...`, `Verifier...`, `ouvrirFormulaire`, `protegerLesRequetes`, etc.) | Équivalents anglais cohérents avec leur rôle | Helpers de tests |
| `anti-robot-statut`, `anti-robot-erreur` | `anti-robot-status`, `anti-robot-error` | Classes CSS internes, sous réserve de références complètes |

Cette table est une proposition de cadrage. Les noms imposés ou les fichiers ignorés sont exclus même si une occurrence similaire apparaît.

## 9. Validation et preuves attendues

- Tests unitaires anti-robot sur l’Infrastructure/Web et tests associés, après compilation.
- Diagnostics IDE/compilation et recherche ciblée des anciens identifiants dans les seuls fichiers inclus.
- Vérification inchangée des valeurs de contrat et des tests de profils/actions existants.
- Aucune exécution Playwright E2E, aucun POST métier, appel Cloudflare ou CRM.
- **PREUVE-01** : résultat de compilation et tests unitaires ciblés.
- **PREUVE-02** : résultats de recherche ciblée des anciens symboles et inspection de diff confirmant l’absence de changements contractuels.

## 10. Risques et points à valider

- Un symbole peut être référencé en dehors des fichiers AntiRobot; les références identifiées dans les inscriptions DI, les pages, les tests et les assets source doivent être incluses uniquement si elles appartiennent au périmètre autorisé.
- Les fichiers ignorés peuvent contenir des références que l’agent ne peut pas vérifier. Tout symbole partagé avec ces fichiers est exclu du renommage si l’absence de référence ne peut être démontrée.
- Les tests E2E peuvent envoyer des POST; ils ne seront pas exécutés.
- Le renommage des classes CSS exige des références cohérentes dans le composant, les styles et tests; toute classe dont la couverture n’est pas maîtrisée restera inchangée.
- **Cadrage validé :** carte TASK-01 et renommages proposés approuvés explicitement par l’utilisateur (« ok ») le 2026-12-04. Cette approbation autorise l’implémentation dans le périmètre défini; elle ne valide pas les critères d’acceptation ni les preuves d’exécution.
