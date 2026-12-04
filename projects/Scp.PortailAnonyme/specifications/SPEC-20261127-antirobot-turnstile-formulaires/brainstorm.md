# Brainstorm — SPEC-20261127-antirobot-turnstile-formulaires

> Artefact documentaire du mode complet. Aucun code, secret ou choix non validé
> n'est présenté comme une décision.

## Métadonnées

- **Dossier de spécification :** `projects/Scp.PortailAnonyme/specifications/SPEC-20261127-antirobot-turnstile-formulaires/`
- **Statut :** Brouillon
- **Objectif :** protéger la soumission des formulaires anonymes du nouveau portail (`Misa.PortailAnonyme`) contre les robots avec un composant réutilisable, testable de façon automatisée sur le poste et en DEV.
- **Périmètre :** formulaire *Demande d'information générale* (premier formulaire) ; composant réutilisable pour *Demande d'assistance* et les formulaires futurs ; stratégie de test (unitaire + Playwright).
- **Exclusions :** configuration (`appsettings*.json`, `launchSettings.json`), secrets et Key Vault (réservés à un humain / à la Plateforme) ; limitation de débit et CSP (décision séparée) ; legacy `Scp.PortailAnonyme.Web`.
- **Sources :**
  - [Proposition anti-robot du 2026-11-26](../../architecture/2026-11-26-proposition-antirobot-formulaires.md) ;
  - [maquette option A](../../architecture/images/antirobot/06-option-a-emplacement-widget.svg) ;
  - [SPEC-20261009-information-identification](../SPEC-20261009-information-identification/specification.md) (comportement legacy du captcha).

## Discover — faits observés

| ID | Fait | Source | Statut |
|---|---|---|---|
| F-01 | Le legacy protège *Identification* et *Soumettre demande* avec un widget Turnstile **visible** (`.cf-turnstile`, rendu implicite). La validation serveur (`CaptchaValidator`) ne vérifie que `success`. | Proposition §3.1, SPEC-20261009 | Confirmé |
| F-02 | En cas d'échec, le legacy refuse la soumission avec `M002_CAPTCHA_NON_VALIDE` (*fail-closed*). | Proposition §3.1 | Confirmé |
| F-03 | Le nouveau portail n'a **aucune** vérification anti-robot. `Etape1/IndexModel.OnPostAsync` envoie `EnvoyerDemandeInformationGeneraleCommand` dès que `ModelState.IsValid`. | Code `Etape1/Index.cshtml.cs` | Confirmé |
| F-04 | Le formulaire est un POST classique avec un jeton antiforgery automatique (Razor Pages). Le bouton est un `<misa-button type="submit">`. | Code `Etape1/Index.cshtml` | Confirmé |
| F-05 | Les couches suivent `Domain` / `Application` (contrats) / `Infrastructure` (adaptateurs) / `Web`. L'enregistrement passe par `AddApplication()` / `AddInfrastructure()`. | Code `DependencyInjection.cs` | Confirmé |
| F-06 | `Misa.AzureClient` est enregistré avec `AddSecretClient()` dans `AddInfrastructure()`. | Code `Infrastructure/DependencyInjection.cs` | Confirmé |
| F-07 | Les textes viennent du Dictionnaire (CRM). Les codes temporaires `RTMPxxx` sont servis par `MockFoundationTranslationApiClient`. Le démarrage échoue si un code demandé au Dictionnaire est absent. | Code `InMemoryTranslationCatalog.cs` | Confirmé |
| F-08 | Les composants visuels réutilisables sont des tag helpers (`FormHeroTagHelper`). | Code `TagHelpers/` | Confirmé |
| F-09 | Playwright est configuré (`tests/`, `PLAYWRIGHT_BASE_URL`, valeur par défaut `https://localhost:1284`). Un test soumet déjà le formulaire de bout en bout. | `playwright.config.ts`, `demande-information-generale.spec.ts` | Confirmé |
| F-10 | Tests .NET : xUnit + Moq, `Assert` natif. Les adaptateurs `Infrastructure` sont testés dans `Web.Tests`. | Code `Web.Tests` | Confirmé |
| F-11 | Cloudflare publie des clés de site et des clés secrètes **de test** (toujours valide, toujours en échec, interaction forcée). Elles fonctionnent sur tous les noms d'hôte, y compris `localhost`. Les clés de site de test produisent le jeton factice `XXXX.DUMMY.TOKEN.XXXX`. Les secrets de test n'acceptent que ce jeton ; les vrais secrets le refusent. | [Documentation Cloudflare *Testing*](https://developers.cloudflare.com/turnstile/troubleshooting/testing/), consultée le 2026-11-27 | Confirmé |
| F-12 | La proposition du 2026-11-26 recommande l'option C et indique que l'option A est « refusée par le client ». | Proposition §5 | Confirmé — **dépassé** : l'option A est le choix confirmé le 2026-11-27 (HYP-01) |
| F-13 | Avec un secret de test, une validation réussie renvoie **toujours** `hostname = example.com` et **ne contient pas** `action` ni `cdata`. Cloudflare recommande de tester la vérification `hostname`/`action` avec la vraie clé. | Documentation Cloudflare *Testing*, « Validation response » | Confirmé |
| F-14 | Cloudflare déconseille d'autoriser `localhost` / `127.0.0.1` sur une clé de production. Les navigateurs automatisés (Playwright) sont détectés comme robots par une vraie clé. | Documentation Cloudflare *Testing* | Confirmé |
| F-15 | L'équipe teste localement sous le nom `misa-dev-9b-internet-iac.lautorite-dev.ca`. Un profil de lancement « hote DEV » (`launchUrl` sur ce nom, port 1284, `applicationUrl` inchangée) a été ajouté par un humain. Il exige une entrée `hosts` et un certificat valide pour ce nom. | `launchSettings.json` (modifié par l'utilisateur), échange du 2026-11-27 | Confirmé |
| F-16 | Le legacy ne contient **aucune logique par environnement** pour Turnstile : la clé de site est lue par `ConfigurationManager.AppSettings("CaptchaPublicKey")` dans les vues (`Identification.aspx`, `_SoumettreDemande.ascx`), avec repli sur `ObtenirConfigurationSecurisee(Of ConfigurationCloudflareTurnstile)().SiteKey` (`Global.asax.vb`) ; le secret vient toujours de la configuration sécurisée (`ValidationTurnstile.vb`). Le choix des clés par environnement dépend uniquement des fichiers de configuration déployés (exclus, non lus). Le legacy ne vérifiant pas `hostname`, une clé de test en production n'y serait détectée par aucun contrôle. | Lecture du code legacy le 2026-11-27 (hors `Configuration/**` et `*.config`) | Confirmé |
| F-17 | Le nouveau portail limite déjà des fonctions de test à une liste d'environnements codée : `IsDevelopment() \|\| IsEnvironment("Unitaire")` (`Program.cs` l.93, `CacheProbe.cshtml.cs` l.45). `Pages/Index.cshtml.cs` l.27 utilise `"Testing"` au lieu de `"Unitaire"` (incohérence à signaler, hors périmètre). | Code `Misa.PortailAnonyme.Web` | Confirmé |
| F-18 | Le profil « hote DEV » de `launchSettings.json` s'exécute **sur le poste** (`applicationUrl` `localhost:1284`, `ASPNETCORE_ENVIRONMENT = Development`) ; il ouvre seulement le navigateur sur le nom DEV. Il est donc couvert par `Development`. Aucun fichier du dépôt n'indique l'environnement du **serveur DEV déployé** : pas d'`appsettings*.json`, `docs/` vide, déploiement délégué à `.cicd/pipelines/` (hors périmètre). `Unitaire` n'apparaît que dans `Program.cs` l.93 et les tests `CacheProbeModelTests` (l.46). | Lecture du dépôt le 2026-11-30 | Confirmé |
| F-19 | Appel réel `siteverify` depuis le poste (2026-11-30) avec le secret de test public « toujours valide » et le jeton factice : `success = True`, `hostname = example.com`, `error-codes` vide, pas d'`action`, et un champ **`metadata.result_with_testing_key = True`** non décrit dans la documentation consultée. | Exécution manuelle par l'utilisateur, 2026-11-30 | Confirmé |
| F-20 | Pipeline `Misa.Phase02/.cicd` : `vars-all.yml` fixe `ASPNETCORE_ENVIRONMENT` au nom de l'environnement cible (`environment.name`, `jobs/deploy-cellule.yml`). Le palier DEV s'appelle **`Unitaire`** (`Environments.un.yml`, `Environments.un.misa9.e2e.yml` : couloir 9, cellule B → `misa-dev-9b-…`, Key Vault `kv-sc-misa-dv-cc`). Autres noms : `Fonctionnel`, `Partenaire`, `Acceptation`, `PreProduction`, `Production`. `Fonctionnel` (cellule R, `Environments.Ref.yml`) partage le Key Vault DEV. La variable n'est transmise à l'application que par remplacement de jetons dans `appsettings*.json` / `web.config` (`steps/deploy/deploy.yml`) ; le dépôt du portail n'en contient aucun → risque que l'application tourne en `Production` (valeur par défaut d'ASP.NET Core) sur le serveur DEV. | Lecture de `.cicd/` le 2026-11-30 (autorisée par l'utilisateur) | Confirmé (pipeline) ; effet réel sur le serveur : À valider |

## Reformulation

Un visiteur anonyme remplit un formulaire public et le transmet. Avant que la demande soit envoyée au CRM, le portail doit avoir une preuve raisonnable que la soumission vient d'un humain. L'équipe a retenu un widget Turnstile **visible** (option A). Le mécanisme doit être :

- **réutilisable** : un nouveau formulaire l'intègre sans recopier de logique ;
- **testable automatiquement** avec des résultats déterministes, sur le poste et en DEV ;
- **sûr** : aucun secret exposé, aucune porte dérobée de test en production.

## Options explorées

### Axe 1 — Type de vérification

Reprise de la proposition du 2026-11-26 (§5).

| ID | Option | Valeur | Complexité | Réversibilité | Risques |
|---|---|---|---|---|---|
| OPT-A | Turnstile **visible** (Managed, toujours affiché) | Comportement connu (legacy), recours toujours disponible | Faible | Haute (passer à OPT-C = options du widget) | Friction pour tous les clients |
| OPT-B | Turnstile Invisible | Aucune friction | Faible | Haute | Client jugé suspect refusé sans recours |
| OPT-C | Managed + `interaction-only` + bouton toujours actif | Invisible dans la majorité des cas, recours si doute | Faible à moyenne | Haute | Logique d'attente du jeton côté client |
| OPT-D | Champ piège + délai + limitation de débit | Aucun tiers | Faible | Haute | Contournement facile, faux positifs avec le remplissage automatique |
| OPT-E | Preuve de travail auto-hébergée (ALTCHA) | Aucun tiers | Moyenne | Moyenne | Nouveau composant à maintenir, moins efficace |

### Axe 2 — Point d'application serveur

| ID | Option | Valeur | Risques |
|---|---|---|---|
| OPT-S1 | **Filtre de page** `[VerifierAntiRobot(action)]` dans `Web` | Le jeton est une donnée de transport HTTP ; un seul point à auditer ; vérification avant le gestionnaire | Doit être posé sur chaque page protégée (contrôlable par test) |
| OPT-S2 | Comportement MediatR + `IRequireCaptcha` sur les commandes | Centralisé dans `Application` | Les commandes portent un objet du domaine, pas le jeton ; mélange transport et métier |
| OPT-S3 | Vérification manuelle dans chaque `OnPostAsync` | Simple | Duplication, oubli possible |

### Axe 3 — Composant client

| ID | Option | Valeur | Risques |
|---|---|---|---|
| OPT-C1 | **Tag helper `<misa-anti-robot>`** + module TS initialisé par `site.ts` (rendu explicite) | Une balise par formulaire ; suit le patron `FormHeroTagHelper` ; compatible CSP (aucun script inline) | Script Cloudflare chargé seulement si un conteneur est présent |
| OPT-C2 | Partial Razor + script par page | Simple | Duplication du script et des attributs |
| OPT-C3 | HTML Turnstile implicite (`<div class="cf-turnstile">`) comme le legacy | Aucun TypeScript | Pas de contrôle (langue, reset, messages) ; duplication |

### Axe 4 — Tests déterministes sur le poste et en DEV

| ID | Option | Valeur | Risques |
|---|---|---|---|
| OPT-T1 | **Clés de test officielles Cloudflare** fixées par environnement au démarrage | Le vrai widget et le vrai `siteverify` sont exercés ; résultats fixes ; fonctionne sur `localhost` | Dépend de l'accès réseau à Cloudflare depuis le poste et DEV |
| OPT-T2 | Implémentation factice de `IVerificationAntiRobot` (hors Production) | Aucun accès réseau | Le vrai widget n'est pas testé ; risque d'activation par erreur |
| OPT-T3 | En-tête, cookie ou paramètre de contournement pour les tests | Pratique | **Porte dérobée** ; refusé (INV-04) |
| OPT-T4 | Interception Playwright (`page.route`) des appels Cloudflare | Simule pannes et blocages | Ne couvre que le côté client ; complémentaire seulement |

### Axe 5 — Validation `hostname`/`action` avec les clés de test (F-13)

| ID | Option | Valeur | Risques |
|---|---|---|---|
| OPT-M1 | **Mode test déduit de la clé de site** : si `SiteKey` est une clé de test, le serveur exige `hostname = example.com` et ne vérifie pas `action` ; sinon, vérification complète. Clés de test permises seulement dans une liste fermée d'environnements. | Aucun réglage supplémentaire ; impossible à activer par requête ; un secret réel refuse le jeton factice | La vérification `hostname`/`action` réelle n'est pas exercée par Playwright sur le poste et en DEV |
| OPT-M2 | Réglages manuels : `example.com` dans `HostnamesAutorises` + `ExigerAction = false` hors Production | Explicite | Deux réglages par environnement ; risque d'oubli ou de copie vers un environnement réel |
| OPT-M3 | Vraie clé sur `localhost` | Exerce la vraie vérification | Déconseillé par Cloudflare (F-14) ; Playwright détecté comme robot → tests non déterministes |
| OPT-M4 | Widget Cloudflare **non-production** distinct (autorise `localhost` et le nom DEV) | Test manuel de la vraie vérification depuis le poste, sans `hosts` ni certificat | Un widget de plus à gérer ; décision Plateforme/Sécurité (Q-07) |
| OPT-M5 | Profil « hote DEV » sur le poste (F-15) avec la vraie clé DEV | Réutilise le nom déjà autorisé sur le widget DEV | Entrée `hosts` + certificat ; le poste ne joint plus le vrai serveur DEV tant que l'entrée est active (Q-08) |

## Hypothèses et questions

- **HYP-01 :** le client accepte maintenant un widget visible. — **`Confirmée`** le 2026-11-27 : l'option A (widget visible) est le choix retenu (confirmation de l'utilisateur dans la session SDD). F-12 est dépassé.
- **HYP-02 :** les clés de test Cloudflare renvoient un `hostname` et une `action` exploitables par la validation serveur. — **`Infirmée`** le 2026-11-27 (F-13) : `hostname` vaut toujours `example.com` et `action` est absente. Conséquence : OPT-M1 retenue, BR-09 et INV-05 ajoutées.
- **HYP-03 :** le poste et DEV peuvent joindre `challenges.cloudflare.com`. — **Poste : `Confirmée`** le 2026-11-30 (F-19). **Serveur DEV : `Reporté`** le 2026-11-30 — le portail n'est déployé dans aucun environnement (développement sur le poste seulement) ; vérification transférée à la story de mise en production (backlog), prérequis externe de TASK-07.
- **HYP-04 :** le `SecretClient` de `Misa.AzureClient` permet de lire le secret Turnstile depuis le Key Vault DEV utilisé par le poste. Statut scindé le 2026-11-30 :
  - **HYP-04a — accès du poste au coffre `kv-sc-misa-dv-cc` :** `Confirmé` (déclaration de l'utilisateur, PRV-00-04).
  - **HYP-04b — lecture du secret Turnstile par `GetSecretAsync(nom)` :** `Inféré`. `AddInfrastructure()` enregistre déjà `AddSecretClient()` (`Infrastructure/DependencyInjection.cs` l.17) ; `Misa.AzureClient` 10.0.0 dépend d'`Azure.Security.KeyVault.Secrets` 4.5.0 (`project.assets.json`). Preuve finale : test d'intégration de TASK-02 sur le poste, une fois le secret créé (TASK-07).
  - **Note :** même coffre `kv-sc-misa-dv-cc`, mais **nouveaux secrets dédiés** au nouveau portail. Le legacy lit sa clé par `Commun.ControleExecution.ContexteExecution.ObtenirConfigurationSecurisee(Of ConfigurationCloudflareTurnstile)` (`ValidationTurnstile.vb`, `Global.asax.vb`) ; son stockage n'a pas été vérifié (bibliothèque `Commun` hors manifeste, dossier `Configuration/**` exclu). Il s'agit vraisemblablement d'une vraie clé, refusée en mode test : ne pas la réutiliser.
- **HYP-05 :** Playwright peut cocher la case dans l'iframe Cloudflare avec la clé « interaction forcée ». — **Tranchée le 2026-11-30 : non tentée.** E2E-06 est un **test manuel sur le poste** (profil P3), sans automatisation Playwright.
- **HYP-06 :** le champ `metadata.result_with_testing_key` est présent de façon stable dans toute réponse obtenue avec un secret de test. — `Inféré` (F-19, une seule observation ; non documenté). Sert de base à BR-10 (retenue le 2026-11-30) ; si le champ est absent, BR-10 est sans effet et INV-05 reste la protection principale.
- **Q-01 :** comportement si Cloudflare est injoignable côté serveur. — **Tranchée le 2026-11-27 : *fail-closed*** (refus de la soumission, comme le legacy).
- **Q-02 :** profil par défaut en DEV. — **Tranchée le 2026-11-27 : clés de test « toujours valide » (P1)** sur le poste et en DEV.
- **Q-03 :** profils de test supplémentaires sur le poste (refus, interaction, blocage) — propriétaire : équipe dev. **Tranchée le 2026-11-30 : P1 par défaut + P2 (refus serveur)** pour les tests automatisés. P3 sert uniquement au test manuel E2E-06 (HYP-05). P4 n'est pas retenu : SC-07 est couvert par `page.route` (OPT-T4).
- **Q-04 :** noms des environnements .NET existants (`Development`, `Unitaire`, autres ?) — propriétaire : Plateforme.
- **Q-05 :** numéros `RTMP` libres pour les textes temporaires, puis codes CRM définitifs — propriétaire : équipe fonctionnelle CRM.
- **Q-06 :** mise à jour de l'avis de confidentialité (traitement par Cloudflare) — propriétaire : juridique / responsable de la protection des renseignements personnels.
- **Q-07 :** créer un widget Cloudflare non-production (OPT-M4) ? — **Tranchée le 2026-11-27 : non**. Les clés de test « toujours valide » sont utilisées par défaut ; la vraie vérification est testée manuellement en Test/Acceptation (AC-08).
- **Q-08 :** accès local par le nom DEV (OPT-M5) : entrée `hosts`, certificat pour `misa-dev-9b-internet-iac.lautorite-dev.ca`, usage de la vraie clé DEV sur le poste — propriétaire : équipe dev + Plateforme.
- **Q-09 :** liste fermée des environnements où les clés de test sont permises. Le legacy n'offre aucun précédent (F-16). Proposition alignée sur F-17 : `Development` + `Unitaire`, à condition que le serveur DEV s'exécute sous l'un de ces noms (Q-04) — propriétaire : architecture / Sécurité. Constat du 2026-11-30 (F-18) : le poste (deux profils) est couvert par `Development` ; l'environnement du serveur DEV déployé est **probablement** `Unitaire` mais non prouvé dans le dépôt → confirmation Plateforme requise. Si le nom diffère, il remplace `Unitaire` dans la liste fermée ; la liste n'est jamais élargie à « tout sauf Production ». Mise à jour 2026-11-30 (F-20) : le palier DEV s'appelle `Unitaire` selon le pipeline → proposition `Development` + `Unitaire` **Inférée**. `Fonctionnel` partage le Key Vault DEV mais reste hors liste. Preuve attendue : `/CacheProbe` accessible sur le portail déployé en DEV (la page ne répond qu'en `Development`/`Unitaire`) ; un 404 signifierait un démarrage en `Production` et exigerait une tâche de configuration du déploiement côté Plateforme (hors périmètre agent). Mise à jour 2026-11-30 : **`Development` `Confirmé`** pour le poste (seul lieu d'exécution actuel) ; **`Unitaire` `Inféré`**, confirmation reportée à la story de mise en production (aucun déploiement à ce jour). Liste fermée retenue : `Development` + `Unitaire`, jamais élargie.

## Décision proposée

- **Options retenues provisoirement :**
  - **OPT-A** pour le type de vérification ;
  - **OPT-S1** pour le point d'application serveur ;
  - **OPT-C1** pour le composant client ;
  - **OPT-T1 + OPT-T4** pour les tests (OPT-T2 et OPT-T3 écartées) ;
  - **OPT-M1** pour la validation avec les clés de test (OPT-M2 et OPT-M3 écartées ; OPT-M4 écartée par Q-07 ; OPT-M5 facultative selon Q-08).
- **Justification :**
  - OPT-A est la décision d'équipe du 2026-11-27. Elle est réversible vers OPT-C sans changer l'architecture : seules les options du widget et le comportement d'attente changent.
  - OPT-S1 et OPT-C1 suivent les normes observées (F-05, F-08) et réduisent l'intégration d'un formulaire à trois éléments.
  - OPT-T1 exerce le vrai composant avec des résultats fixes. OPT-T4 couvre les pannes côté client.
  - OPT-M1 rend OPT-T1 utilisable malgré F-13 sans réglage manuel. Il n'ouvre pas de contournement : un vrai secret refuse le jeton factice, et en mode réel `example.com` est toujours refusé (INV-05).
- **Validation requise :**
  - ~~HYP-01 confirmée~~ — fait le 2026-11-27 ;
  - ~~Q-01 et Q-02 tranchées~~ — fait le 2026-11-27 ; ~~Q-03, HYP-05, BR-10 tranchées et Q-09 retenue (DEV reporté)~~ — fait le 2026-11-30 ;
  - TASK-00 terminée.

## Sortie vers Specify

- **UC à formaliser :** UC-01 (soumettre un formulaire protégé), UC-02 (intégrer un nouveau formulaire), UC-03 (exécuter les tests automatisés), UC-04 (déployer la configuration).
- **BR/INV à confirmer :** BR-01 à BR-10, INV-01 à INV-05.
- **SC/AC à préparer :** SC-01 à SC-12, AC-01 à AC-12.
- **TASK de cadrage :** TASK-00.
