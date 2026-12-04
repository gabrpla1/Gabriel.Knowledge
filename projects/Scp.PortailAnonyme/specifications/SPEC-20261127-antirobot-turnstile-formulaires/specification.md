# Spécification — SPEC-20261127-antirobot-turnstile-formulaires

## Métadonnées

- **Mode :** complet
- **Objectif :** aucune demande anonyme n'est envoyée au CRM sans une vérification anti-robot Turnstile valide, faite côté serveur. Le composant est réutilisable par tous les formulaires et testable de façon déterministe sur le poste et en DEV.
- **Bounded context :** Portail anonyme — soumission des demandes (couche transport/présentation). Le domaine `Demande` n'est pas modifié.
- **Périmètre :**
  - `Misa.PortailAnonyme.Application`, `.Infrastructure` et `.Web` (dossiers `AntiRobot/`, tag helper, TypeScript, textes) ;
  - intégration dans `Pages/Formulaires/DemandeInformationGenerale/Etape1` ;
  - tests xUnit et Playwright.
- **Exclusions :**
  - configuration (`appsettings*.json`, `launchSettings.json`), Key Vault et secrets (humain / Plateforme) ;
  - `Misa.PortailAnonyme.Domain` ;
  - legacy `Scp.PortailAnonyme.Web` ;
  - limitation de débit et CSP (décision séparée) ;
  - endpoint API `/api/demandes-anonymes` (non exposé en production).
- **Statut :** En cours — clôture bloquée (preuves requises encore ouvertes ; voir checkpoint).
- **Dossier :** `projects/Scp.PortailAnonyme/specifications/SPEC-20261127-antirobot-turnstile-formulaires/`
- **Artefacts créés :**
  - `brainstorm.md`, `specification.md`, `tasks.md`, `traceability.md` ;
  - maquette [06-option-a-emplacement-widget.svg](../../architecture/images/antirobot/06-option-a-emplacement-widget.svg).
- **Décision d'entrée :** option A (widget visible) — décision d'équipe du 2026-11-27, **confirmée** le 2026-11-27 (brainstorm HYP-01).

## Contexte et vocabulaire

| ID | Terme | Définition | Ambiguïté | Statut |
|---|---|---|---|---|
| VOC-01 | Vérification anti-robot | Contrôle qui établit qu'une soumission vient d'un humain, avant tout traitement métier. | Le legacy parle de « captcha ». Le terme n'est plus utilisé dans le nouveau code ni dans les messages. | Confirmé |
| VOC-02 | Widget | Composant Cloudflare Turnstile affiché dans le formulaire (case « Vérifiez que vous êtes humain »). | — | Confirmé |
| VOC-03 | Jeton | Valeur produite par le widget et envoyée dans le champ `cf-turnstile-response`. Elle est valide 300 s et ne sert qu'une fois. | Ce n'est pas le jeton antiforgery. | Confirmé |
| VOC-04 | Action | Nom stable d'un formulaire protégé (ex. `demande-information-generale`). Il est transmis au widget et vérifié côté serveur. | Sans rapport avec une action MVC. | Confirmé |
| VOC-05 | Clé de site | Identifiant **public** du widget, présent dans le HTML. | — | Confirmé |
| VOC-06 | Clé secrète | Valeur **secrète** utilisée pour `siteverify`. Elle est stockée dans Key Vault ; la configuration ne contient que son **nom**. | — | Confirmé |
| VOC-07 | Profil de test | Couple (clé de site, clé secrète) de test Cloudflare qui donne un résultat fixe, choisi **au démarrage** par la configuration de l'environnement. | Pas un mode activable par requête. | Inféré |

> **Précision de portée —** VOC-07 désigne ici le profil de vérification serveur. La sélection Playwright de la seule clé publique rendue au widget est une exception distincte, limitée à `Development` lorsque le mode test est déjà actif au démarrage; voir `SPEC-20261203-playwright-turnstile-profiles`.
| VOC-08 | *Fail-closed* | Refus de la soumission quand le service de vérification est injoignable. | Alternative *fail-open* écartée. | Confirmé (Q-01, 2026-11-27) |
| VOC-09 | Formulaire protégé | Page Razor qui porte `[VerifierAntiRobot(action)]` et affiche `<misa-anti-robot>`. | — | Confirmé |
| VOC-10 | Mode test / mode réel | Mode de vérification déduit **au démarrage** de la clé de site configurée : clé de site de test Cloudflare appartenant à la liste fermée exacte (`1x00000000000000000000AA`, `2x00000000000000000000AB`, `3x00000000000000000000FF`, `1x00000000000000000000BB`, `2x00000000000000000000BB`) → mode test ; toute autre valeur, même ressemblante → mode réel. | Ne dépend jamais de la requête (INV-04). | Confirmé (F-13, aligné sur le code le 2026-11-30) |

## Use cases

### UC-01 — Soumettre un formulaire protégé

- **Acteur :** visiteur anonyme.
- **Déclencheur :** clic sur le bouton de soumission (« Envoyer la demande »).
- **Préconditions :** la page du formulaire est affichée avec le widget, et JavaScript est actif.
- **Flux nominal :**
  1. Le widget s'affiche dans le `<form>`, entre l'avis de confidentialité et la ligne de soumission.
  2. Le visiteur remplit le formulaire et coche la case si elle est demandée. Le widget produit un jeton.
  3. Le visiteur soumet. Le serveur vérifie le jeton auprès de Cloudflare (`success`, `hostname`, `action` en mode réel — BR-03 ; règles réduites en mode test — BR-09).
  4. La vérification est valide : la demande est envoyée et la confirmation est affichée.
- **Alternatives/erreurs :**
  - **A1 — Soumission sans jeton :** le navigateur bloque l'envoi, affiche un message près du widget et y place le focus. Le bouton reste actif.
  - **A2 — Jeton refusé par le serveur :** la page est réaffichée avec les données saisies et un message d'erreur. Un nouveau widget est rendu.
  - **A3 — Cloudflare injoignable côté serveur :** la soumission est refusée et la page est réaffichée avec un message distinct (BR-04).
  - **A4 — Widget bloqué ou en erreur côté client :** un message « vérification impossible » s'affiche avec un nouvel essai possible.
  - **A5 — JavaScript désactivé :** un message `<noscript>` indique que la soumission est impossible.
- **Postconditions :**
  - si la vérification est valide, une seule demande est envoyée au CRM ;
  - sinon, aucune demande n'est envoyée.

### UC-02 — Intégrer la vérification dans un nouveau formulaire

- **Acteur :** développeur.
- **Déclencheur :** création d'un formulaire anonyme (ex. *Demande d'assistance*).
- **Préconditions :** le composant anti-robot existe.
- **Flux nominal :**
  1. Ajouter une constante dans `ActionsAntiRobot`.
  2. Poser `[VerifierAntiRobot(ActionsAntiRobot.X)]` sur le `PageModel` de la page de soumission finale.
  3. Ajouter `<misa-anti-robot action="@ActionsAntiRobot.X">` dans le `<form>`, avant la ligne de soumission.
- **Alternatives/erreurs :**
  - **Formulaire en plusieurs étapes :** vérification seulement sur la page de soumission finale. Le paramètre facultatif `Gestionnaires` limite la vérification à certains `OnPost{Handler}`.
- **Postconditions :** le formulaire respecte BR-01 à BR-09 sans code supplémentaire.

### UC-03 — Exécuter les tests automatisés anti-robot

- **Acteur :** développeur ou QA, ou le pipeline.
- **Déclencheur :** `npm test` (Playwright) ou `dotnet test`.
- **Préconditions :** l'application tourne sur le poste ou en DEV avec un profil de test (VOC-07).
- **Flux nominal :**
  1. Les tests lisent `data-sitekey` dans la page pour connaître le profil du serveur.
  2. Ils exécutent les scénarios compatibles avec ce profil et ignorent (`skip`) les autres.
  3. Les résultats sont identiques d'une exécution à l'autre.
- **Alternatives/erreurs :** Cloudflare injoignable depuis le poste → les scénarios dépendants échouent avec un message explicite. Les scénarios simulés (`page.route`) restent exécutables.
- **Postconditions :** aucun mécanisme de contournement n'a été utilisé.

### UC-04 — Déployer la configuration anti-robot

- **Acteur :** Plateforme / Sécurité.
- **Déclencheur :** déploiement dans un environnement.
- **Préconditions :** clé de site, nom du secret et noms d'hôte autorisés définis pour l'environnement ; secret présent dans le Key Vault.
- **Flux nominal :** l'application valide les options au démarrage, puis démarre.
- **Alternatives/erreurs :** option manquante, ou clé de test dans un environnement hors de la liste fermée (INV-03) → **refus de démarrer** avec un message explicite (sans valeur secrète).
- **Postconditions :** l'environnement utilise le profil prévu.

## Règles, invariants et scénarios

- **BR-01 :** la vérification n'a lieu que sur les requêtes **POST** d'un formulaire protégé, **avant** l'exécution du gestionnaire de page. Source : proposition §6.5. Statut : Inféré.
- **BR-02 :** un jeton absent, vide ou de plus de 2048 caractères est refusé **sans** appel à Cloudflare. Source : documentation Cloudflare (limite de taille). Statut : Inféré.
- **BR-03 (mode réel) :** un jeton est valide seulement si `success = true`, `hostname` fait partie des noms d'hôte autorisés **et** `action` est égale à l'action attendue. Source : proposition §9. Statut : Inféré.
- **BR-04 :** si Cloudflare est injoignable (erreur HTTP, délai dépassé, réponse illisible), la soumission est **refusée** avec un message distinct. Source : legacy (F-02). Statut : **Confirmé** (Q-01, 2026-11-27).
- **BR-05 :** en cas de refus, la page est réaffichée avec les données saisies et une erreur sous la clé `ModelState` `AntiRobot`. Les pièces jointes doivent être sélectionnées de nouveau. Statut : Inféré.
- **BR-06 :** le bouton de soumission n'a **jamais** l'attribut `disabled`. Source : proposition §4.3 (accessibilité). Statut : Inféré.
- **BR-07 :** la langue du widget suit la culture de la page (`fr` / `en`). Statut : Confirmé (legacy F-01, adapté).
- **BR-08 :** les journaux contiennent les codes d'erreur Cloudflare et l'action, **jamais** le jeton ni la clé secrète. Statut : Confirmé (règle de sécurité).
- **BR-09 (mode test) :** si la clé de site configurée est une clé de test (VOC-10), un jeton est valide seulement si `success = true` **et** `hostname = example.com` ; l'`action` n'est pas vérifiée (absente des réponses de test). Source : documentation Cloudflare *Testing* (F-13). Statut : Confirmé (comportement Cloudflare) ; choix OPT-M1 à valider.
- **BR-10 (défense en profondeur) :** une réponse `siteverify` contenant `metadata.result_with_testing_key = true` est `Refuse` lorsque l'application est en mode réel **ou** que l'environnement n'est pas dans la liste fermée `EnvironnementsClesTestPermises`. Protège contre un secret de test déployé par erreur, indépendamment du `hostname`. Champ absent → aucun effet. Source : F-19, HYP-06. Statut : **Confirmé** (décision du 2026-11-30).
- **BR-11 (résolution de la clé de site) :** si `AntiRobot:SiteKey` a le format d'une clé de site Cloudflare (préfixe `0x`, `1x`, `2x` ou `3x`), elle est rendue telle quelle ; sinon, la valeur est le **nom** d'un secret Key Vault dont le contenu est la clé de site publique. La valeur lue est mise en cache pour la durée de vie de l'application ; un échec de lecture n'est pas mis en cache. En cas d'échec, le widget n'est pas initialisé, le message « service indisponible » (RTMP054) est affiché et la soumission reste refusée côté serveur (*fail-closed*). Le mode (VOC-10) reste déduit de la valeur configurée : un nom de secret implique le mode réel. Source : constat du 2026-11-30 (`appsettings.json` porte le nom du secret, widget « clé de site non valide » sur le poste et en DEV). Statut : **Confirmé** (décision utilisateur du 2026-11-30, option B2).
- **BR-12 (minimisation de l'adresse IP) :** le portail n'ajoute pas l'adresse IP du visiteur au champ facultatif `remoteip` de la requête `siteverify`. La vérification serveur du jeton, du `hostname` et de l'`action` demeure inchangée. Source : décision utilisateur du 2026-12-02 ; documentation Cloudflare, où `remoteip` est facultatif. Statut : **Confirmé**.
- **INV-01 :** aucun POST protégé n'atteint le gestionnaire de page sans un résultat `Valide`.
- **INV-02 :** la clé secrète réelle n'est jamais lue depuis la configuration ni rendue dans le HTML ; seul son nom est configuré et elle est lue dans le Key Vault. Exception (décision 2026-11-30, option 2) : en mode test (VOC-10) **et** dans la liste fermée d'environnements (INV-03), le secret public Cloudflare `1x0000000000000000000000000000000AA` est fourni par le code, sans lecture du Key Vault. Hors de cette liste, le Key Vault reste toujours utilisé (*fail-closed*).
- **INV-03 :** une clé de test Cloudflare n'est acceptée au démarrage que dans une **liste fermée** d'environnements définie dans le code (poste, DEV, CI — noms exacts selon Q-04/Q-09). Tout autre environnement, dont `Fonctionnel` (qui partage pourtant le Key Vault DEV), `Partenaire`, `Acceptation`, `PreProduction` et `Production`, refuse de démarrer. Proposition (F-20) : `Development` + `Unitaire`. Mise à jour 2026-11-30 : aucun secret de test n'est placé dans un Key Vault (option 2, voir INV-02). Le vrai secret est celui du portail legacy, réutilisé en lecture seule ; il porte le même nom dans le coffre de chaque environnement et le widget Cloudflare est partagé avec le legacy.
- **INV-04 :** aucun mécanisme par requête (en-tête, cookie, paramètre, route) ne permet de changer de profil, de mode ou de contourner la vérification.
- **Précision de portée —** l’exception documentée dans `SPEC-20261203-playwright-turnstile-profiles` autorise uniquement la sélection de la clé publique de rendu du widget par un identifiant fermé P1–P5, en `Development` et lorsque le mode test est déjà actif. INV-04 reste inchangé pour le profil de vérification serveur, le mode, le secret et tout contournement; hors de `Development`, le sitekey est résolu depuis le coffre de l’environnement et l’en-tête est ignoré.
- **INV-05 :** en mode réel, `example.com` n'est jamais un nom d'hôte autorisé : il est refusé par le validateur d'options et toute réponse `siteverify` portant ce nom est `Refuse`. Un secret de test déployé par erreur avec une vraie clé de site ne peut donc pas valider le jeton factice.

### SC-01 — Parcours nominal

- **Given** le formulaire *Demande d'information générale* avec le profil « toujours valide »
- **When** le visiteur remplit le formulaire, obtient un jeton et soumet
- **Then** la page de confirmation est affichée
- **And** une seule commande `EnvoyerDemandeInformationGeneraleCommand` est envoyée.

### SC-02 — Emplacement du widget

- **Given** le formulaire affiché en `fr` ou en `en`
- **When** la page est chargée
- **Then** le widget est visible dans le `<form>`, après l'avis de confidentialité et avant la ligne de soumission
- **And** sa langue correspond à la page.

### SC-03 — Soumission sans jeton (client)

- **Given** le script Cloudflare bloqué ou la case non cochée
- **When** le visiteur clique sur le bouton de soumission
- **Then** aucun POST n'est envoyé, un message apparaît près du widget et le focus y est placé
- **And** le bouton n'est pas `disabled`.

### SC-04 — POST sans jeton (serveur)

- **Given** un POST du formulaire sans `cf-turnstile-response`
- **When** le serveur traite la requête
- **Then** la page est réaffichée avec les données saisies et un message `role="alert"`
- **And** aucune commande n'est envoyée et Cloudflare n'est pas appelé.

### SC-05 — Jeton refusé par le serveur

- **Given** le profil « refus serveur »
- **When** le visiteur soumet avec un jeton
- **Then** la page est réaffichée avec le message de refus et un nouveau widget
- **And** aucune commande n'est envoyée.

### SC-06 — Interaction demandée

- **Given** le profil « interaction forcée »
- **When** le visiteur coche la case, puis soumet
- **Then** la confirmation est affichée.

### SC-07 — Widget bloqué côté client

- **Given** le profil « échoue toujours » (P4) ou un appel Cloudflare intercepté
- **When** la page est chargée
- **Then** un message « vérification impossible » s'affiche, avec un nouvel essai possible.

### SC-08 — Cloudflare injoignable côté serveur

- **Given** `siteverify` en erreur HTTP ou délai dépassé
- **When** le serveur vérifie un jeton
- **Then** le résultat est `ServiceIndisponible` et la page est réaffichée avec le message distinct (BR-04).

### SC-09 — Mauvaise action ou mauvais nom d'hôte (mode réel)

- **Given** le mode réel et une réponse `siteverify` avec `success = true` mais une `action` ou un `hostname` inattendu
- **When** le serveur vérifie
- **Then** le résultat est `Refuse`.

### SC-10 — Clé de test hors de la liste fermée d'environnements

- **Given** un environnement hors de la liste fermée (ex. `Fonctionnel`, `Acceptation`, `Production`) et une clé de site de test
- **When** l'application démarre
- **Then** le démarrage échoue avec une erreur de validation des options, sans valeur secrète dans le message.

### SC-11 — Clés de test sur le poste (`localhost`)

- **Given** l'environnement du poste, le profil P1 et l'application servie sur `https://localhost:1284`
- **When** le visiteur soumet avec le jeton factice
- **Then** `siteverify` renvoie `success = true`, `hostname = example.com` sans `action`
- **And** le résultat est `Valide` (BR-09) et la confirmation est affichée.

### SC-12 — Réponse de test reçue en mode réel

- **Given** le mode réel et une réponse `siteverify` avec `success = true` et `hostname = example.com`
- **When** le serveur vérifie
- **Then** le résultat est `Refuse` (INV-05).

### SC-13 — Clé de site lue dans le Key Vault

- **Given** `AntiRobot:SiteKey` contenant un nom de secret (ex. `srt-…-site-key`) et non une clé Cloudflare
- **When** la page d'un formulaire protégé est rendue
- **Then** `data-sitekey` contient la valeur lue dans le Key Vault, jamais le nom du secret
- **And** si la lecture échoue, `data-sitekey` est absent et le message RTMP054 est affiché, sans valeur sensible dans le HTML ni les journaux.

### SC-14 — Vérification Turnstile sans adresse IP du visiteur

- **Given** un jeton soumis à la vérification serveur
- **When** le portail appelle `siteverify`
- **Then** le formulaire envoyé contient `secret`, `response` et `idempotency_key`, sans champ `remoteip`
- **And** la décision continue de dépendre de la réponse Cloudflare et des validations `success`, `hostname` et `action` applicables.

## Critères d'acceptation

| ID | Critère observable | Priorité | Scénarios liés | Preuve attendue | Statut |
|---|---|---|---|---|---|
| AC-01 | Widget visible dans le `<form>`, entre l'avis de confidentialité et la ligne de soumission, en FR et en EN. | Must | SC-02 | Playwright E2E-01, E2E-08 | À valider |
| AC-02 | Avec un jeton valide, la demande est envoyée et la confirmation affichée. | Must | SC-01, SC-06 | Playwright E2E-02 ; test unitaire du filtre | À valider |
| AC-03 | Sans jeton ou avec un jeton refusé, aucune commande n'est envoyée ; la page est réaffichée avec les données et un message `role="alert"`. | Must | SC-04, SC-05, SC-09 | Playwright E2E-04, E2E-05 ; tests du filtre et de la vérification | À valider |
| AC-04 | Cloudflare injoignable → refus avec un message distinct. | Must | SC-08 | Tests unitaires de la vérification et du filtre | À valider |
| AC-05 | Le bouton de soumission n'a jamais l'attribut `disabled` ; la soumission sans jeton est bloquée côté client avec un message. | Must | SC-03 | Playwright E2E-03 | À valider |
| AC-06 | La clé secrète n'apparaît ni dans la configuration, ni dans le HTML, ni dans les journaux. | Must | — | Revue sécurité ; test de journalisation ; test du tag helper | À valider |
| AC-07 | Démarrage refusé avec une clé de test hors de la liste fermée d'environnements, ou avec `example.com` dans les noms d'hôte autorisés. | Must | SC-10 | Tests `AntiRobotOptionsValidator` | À valider |
| AC-08 | En mode réel, `hostname` et `action` sont validés côté serveur et `example.com` est refusé. | Must | SC-09, SC-12 | Tests unitaires des deux modes ; **test manuel** avec la vraie clé en Test ou Acceptation (pas de widget non-production, Q-07). Pas de preuve Playwright (F-14). | À valider |
| AC-09 | Intégrer un nouveau formulaire demande uniquement : une constante, un attribut, une balise. | Should | UC-02 | Revue de code ; guide (annexe A.3) | À valider |
| AC-10 | Les tests Playwright donnent le même résultat sur 3 exécutions consécutives, sur le poste et en DEV. | Must | UC-03 | 3 rapports Playwright verts par environnement | À valider |
| AC-11 | JavaScript désactivé → message `<noscript>` affiché. | Should | UC-01 A5 | Test du tag helper | À valider |
| AC-12 | Avec les clés de test, une soumission depuis `localhost` est acceptée malgré `hostname = example.com` et l'absence d'`action`. | Must | SC-11 | Tests unitaires du mode test ; Playwright E2E-02 sur le poste | À valider |
| AC-13 | Une clé de site Cloudflare configurée est rendue telle quelle ; un nom de secret est résolu par le Key Vault (lecture unique) ; un échec de lecture affiche RTMP054 sans `data-sitekey`. | Must | SC-13 | Tests du fournisseur de clé de site et du tag helper ; contrôle visuel sur `localhost` et DEV avec les vraies clés | À valider |
| AC-14 | La requête `siteverify` n'inclut jamais le champ facultatif `remoteip` ; la validation serveur du jeton reste active. | Should | SC-14 | PRV-13-01 : tests unitaires ciblés, dont le formulaire HTTP sans `remoteip` et les résultats `Valide`/`Refuse` | Réussi — preuve verte acquise ; dérogation à la preuve rouge TDD acceptée explicitement par l'utilisateur le 2026-12-02 |

## TASK exécutables

Les cartes détaillées sont dans [tasks.md](tasks.md). La carte de cadrage **TASK-00** est une gate : aucune délégation d'implémentation avant `Validation de cadrage : Validée`.

## Preuves et checkpoint

- **Preuves :**
  - PRV-00-01 (2026-11-30) : appel `siteverify` depuis le poste avec le secret de test public et le jeton factice → `success = True`, `hostname = example.com`, `metadata.result_with_testing_key = True` (F-19, HYP-03 poste).
  - PRV-00-02 (2026-11-30) : lecture du dépôt — `SecretClient` enregistré, `RTMP052`–`RTMP055` libres dans le mock, profils de lancement sous `Development` (F-18, HYP-04, Q-05).
  - PRV-00-03 (2026-11-30) : lecture de `Misa.Phase02/.cicd/` — palier DEV `Unitaire`, `ASPNETCORE_ENVIRONMENT` issu du nom d'environnement, transmission dépendante du remplacement de jetons (F-20).
  - PRV-00-04 (2026-11-30) : accès du poste au Key Vault `kv-sc-misa-dv-cc` confirmé par l'utilisateur (HYP-04a). Aucun nom ni valeur de secret consigné.
  - PRV-01-01 (2026-11-30) : compilation réussie de `Application`, `Infrastructure`, `Web` et `Web.Tests` sur le poste (exécution par l'utilisateur) — TASK-01.
  - PRV-02-01 (2026-11-30) : preuve rouge TASK-02 — `dotnet test Misa.PortailAnonyme.Web.Tests --filter "FullyQualifiedName~Misa.PortailAnonyme.Web.Tests.AntiRobot"` → total 85, échecs 85, réussis 0 (squelettes `NotImplementedException`, enregistrement DI absent).
  - PRV-02-02 (2026-11-30) : correctif d'isolement `VariableKeyVaultFixture` — les tests `AddInfrastructure` et `DictionnaireTranslationApiClientTests` passent (151 tests, 150 réussis, seul échec = test rouge PRV-02-03).
  - PRV-02-03 (2026-11-30) : preuve rouge option 2 — `VerifierAsync_uses_the_public_testing_secret_without_reading_key_vault_in_test_mode` échoue (`MockException`, fournisseur de secret strict sollicité).
  - PRV-02-04 (2026-11-30) : preuve verte TASK-02 — `dotnet test Misa.PortailAnonyme.Web.Tests` → tous les tests réussis (151 attendus), confirmé par l'utilisateur.
  - PRV-03-01 (2026-11-30) : preuve rouge TASK-03 — `dotnet test Misa.PortailAnonyme.Web.Tests` → total 194, échecs 27, réussis 167 (filtre et attribut `NotImplementedException`, garde du constructeur absente, 3 tests Key Vault recevant l'exception Azure).
  - PRV-04-01 (2026-11-30) : preuve rouge TASK-04 — `dotnet test Misa.PortailAnonyme.Web.Tests --filter "FullyQualifiedName~AntiRobotTagHelperTests"` → total 22, échecs 20, réussis 2 (constructeur), confirmé par l'utilisateur.
  - PRV-05-01 (2026-11-30) : preuve rouge TASK-05 — `dotnet test Misa.PortailAnonyme.Web.Tests --filter "FullyQualifiedName~DemandeInformationGenerale.IndexModelTests"` → total 8, échecs 3 (attribut absent sur `IndexModel`), réussis 5, confirmé par l'utilisateur.
  - PRV-05-02 (2026-11-30) : preuve verte TASK-05 — `dotnet test Misa.PortailAnonyme.Web.Tests` → total 219, échecs 0, réussis 219, build réussi, confirmé par l'utilisateur. Phase verte conservée avec accord a posteriori (choix « 1 » du 2026-11-30).
  - PRV-04-02 (2026-11-30) : preuve verte TASK-04 — `dotnet test Misa.PortailAnonyme.Web.Tests` → tous les tests réussis (216 attendus), confirmé par l'utilisateur. PRV-04-03 (`npm run build`) à confirmer.
  - PRV-03-02 (2026-11-30) : preuve verte TASK-03 — `dotnet build` sans avertissement ni erreur de code, puis `dotnet test Misa.PortailAnonyme.Web.Tests` → 194/194, confirmé par l'utilisateur.
  - PRV-12-01 (2026-11-30) : preuve rouge TASK-12 — `dotnet test Misa.PortailAnonyme.Web.Tests` → compilation réussie, total 246, échecs 43, réussis 203. Échecs uniquement dus à `NotImplementedException` (fournisseur de clé de site, `ProcessAsync`) et à l'enregistrement DI absent ; aucune régression sur les tests existants. Exécuté par l'utilisateur.
  - PRV-12-02 (2026-11-30) : preuve verte TASK-12 — `dotnet test Misa.PortailAnonyme.Web.Tests` → build réussi, total 246, échecs 0, réussis 246. Exécuté par l'utilisateur.
  - PRV-13-01 (2026-12-02) : tests anti-robot ciblés — 88 réussis, 0 échec ; diagnostics C# sans erreur. Vérifie notamment l'absence de `remoteip` dans le formulaire HTTP simulé et conserve les cas de réponse `Valide` et `Refuse`. Aucun appel réseau à Cloudflare ni test E2E/POST.
- **Checkpoint :** inline.
  - **Revue de clôture documentaire (2026-12-02) :** clôture globale bloquée par la gate de `traceability.md`. Pour TASK-13, PRV-13-01 apporte une preuve verte (88 tests ciblés) ; la preuve rouge TDD n'existe pas, mais l'utilisateur a explicitement accepté le 2026-12-02 une dérogation à cette preuve, consignée dans `tasks.md` et `traceability.md`. TASK-06 n'établit ni le refus réel par Cloudflare pour E2E-05, ni les trois exécutions consécutives en local et en DEV ; une création dans le CRM Unitaire a été rapportée lors d'un essai E2E-05, donc aucune nouvelle soumission n'est autorisée par cette revue. Les preuves PRV-04-03, PRV-05-03 et PRV-12-03 restent non confirmées, et d'autres critères de la matrice demeurent ouverts. Aucun build ni test n'a été exécuté pendant cette revue documentaire. La SPEC ne peut pas être déclarée terminée tant que les autres lignes ouvertes ne sont pas résolues.
  - **Mise à jour 2026-12-01 :** l'utilisateur indique « TASK-04 et TASK-05 sont ok » puis « task12 est ok ». Ces confirmations générales ne précisent pas les résultats de PRV-04-03, PRV-05-03 ou PRV-12-03 : ces preuves restent à détailler avant clôture formelle. L'alignement du style des messages anti-robot a été modifié après les preuves unitaires historiques ; sa régression reste à valider. Les lignes datées du 2026-11-30 ci-dessous sont conservées comme historique.
  - **Cadrage TASK-06, réévaluation du 2026-12-01 :** P1 pour le nominal, P3 pour le contrôle manuel ; P4 est proposé pour l'échec du widget, en complément du blocage réseau. Pour E2E-05, un POST direct avec réponse non vide invalide en P1 est une hypothèse non vérifiée ; l'hôte isolé simulé reste un repli. La méthode de preuve d'absence d'envoi CRM, la protection contre un envoi imprévu et la validation du cadrage restent ouvertes. Aucun test n'a été exécuté pour cette réévaluation.
  - **Phase :** Implement — cadrage de TASK-01 à TASK-04 validé le 2026-11-30 ; TASK-01 réussie (PRV-01-01) ; TASK-02 réussie (PRV-02-01 à PRV-02-04) ; TASK-03 réussie (PRV-03-01, PRV-03-02) ; TASK-04 à valider (PRV-04-01, PRV-04-02 ; `npm run build` à confirmer) ; TASK-05 à valider (PRV-05-01, PRV-05-02 ; contrôle visuel PRV-05-03 à confirmer).
  - **En cours (2026-11-30) :** TASK-12 — PRV-12-01 (rouge) et PRV-12-02 (verte, 246/246) acquises ; reste le contrôle visuel avec les vraies clés PRV-12-03 (qui débloque PRV-05-03).
  - **Suivante :** preuves PRV-04-03 et PRV-05-03 (utilisateur), puis TASK-06 (`dev-frontend`, Playwright) après « ok » explicite ; accord explicite requis entre phase rouge et phase verte, avec un arrêt après chaque TASK pour l'exécution des tests par l'utilisateur. Modification de `.csproj` non autorisée.
  - **Fichiers applicatifs modifiés :** `Misa.PortailAnonyme.Application/AntiRobot/IVerificationAntiRobot.cs`, `ResultatVerificationAntiRobot.cs` (créés) ; `Misa.PortailAnonyme.Infrastructure/AntiRobot/**` et `DependencyInjection.cs` ; `Misa.PortailAnonyme.Web.Tests/AntiRobot/**`, `VariableKeyVaultFixture.cs`, `VariableKeyVaultCollection.cs`, attribut `[Collection]` sur `DictionnaireTranslationApiClientTests` ; TASK-03 : `Misa.PortailAnonyme.Web/AntiRobot/**`, `Web/Localization/AntiRobotTextCodes.cs`, `ReferenceTextCatalog.cs`, `Infrastructure/Traductions/MockFoundationTranslationApiClient.cs`, `Infrastructure/AntiRobot/TurnstileVerificationAntiRobot.cs`.
  - **Dépendance externe :** story de mise en production (backlog, numéro à préciser) — configuration du déploiement dans tous les environnements ; porte les exigences anti-robot listées dans TASK-07.
  - **Risque accepté (2026-11-30) :** environnement DEV non vérifiable tant qu'aucun déploiement n'existe. Si le premier déploiement démarre en `Production`, les clés de test sont refusées au démarrage (INV-03) : impact de disponibilité en DEV, aucun affaiblissement de la sécurité. Correctif côté Plateforme. La partie « DEV » d'AC-10 dépend de ce déploiement.
- **Décisions du 2026-11-30 :** BR-10 retenue ; Q-03 = P1 + P2 (P3 réservé au test manuel, P4 écarté) ; HYP-05 = E2E-06 en test manuel ; HYP-03 (serveur) et confirmation de `Unitaire` (Q-04/Q-09) reportées à la story de mise en production.
- **Questions ouvertes :** HYP-04b (preuve finale en TASK-02, après création du secret en TASK-07), HYP-06, Q-04/Q-09 (confirmation `Unitaire` au déploiement), Q-05 (codes CRM, TASK-09), Q-06 (juridique, bloque la production seulement) et Q-08 (facultative) ([brainstorm.md](brainstorm.md)). Tranchées le 2026-11-27 : HYP-01 (option A), Q-01 (*fail-closed*), Q-02 et Q-07 (clés de test « toujours valide » par défaut, pas de widget non-production). HYP-02 est infirmée (F-13) et traitée par BR-09 / INV-05.

---

## Annexe A — Conception technique

> Annexe de conception qui guide le plan. Elle n'ajoute pas de règle métier.

### A.1 Normes existantes appliquées

| Norme observée | Application |
|---|---|
| Couches `Domain` / `Application` / `Infrastructure` / `Web`, dossiers par fonctionnalité | Dossier `AntiRobot/` dans `Application`, `Infrastructure` et `Web` ; rien dans `Domain`. |
| Contrats dans `Application`, implémentations dans `Infrastructure` | `IVerificationAntiRobot` (Application) ; `TurnstileVerificationAntiRobot` (Infrastructure). |
| `AddApplication()` / `AddInfrastructure()` sans paramètre `IConfiguration` | `AddOptions<AntiRobotOptions>().BindConfiguration("AntiRobot").ValidateOnStart()` + `AddHttpClient<…>()` dans `AddInfrastructure()`. |
| Secrets via `Misa.AzureClient` (`AddSecretClient()`) | `KeyVaultTurnstileSecretProvider` lit le secret par son nom et le met en cache. |
| Tag helpers maison (`FormHeroTagHelper`) | `AntiRobotTagHelper` (`<misa-anti-robot>`). |
| Codes de texte par groupe + `ReferenceTextCatalog` ; codes `RTMP` temporaires via `MockFoundationTranslationApiClient` | `AntiRobotTextCodes` ajouté au catalogue ; codes `RTMP` temporaires jusqu'à la création des textes au CRM. |
| TypeScript dans `Assets/ts`, Vite, `site.js` chargé par `_FormLayout` | `Assets/ts/components/anti-robot.ts`, initialisé par `site.ts` si un conteneur est présent. |
| xUnit + Moq, `Assert` natif, noms en snake_case ; adaptateurs testés dans `Web.Tests` | `Web.Tests/AntiRobot/*Tests.cs`. |
| Playwright `tests/`, `PLAYWRIGHT_BASE_URL` | `tests/helpers/anti-robot.ts`, `tests/anti-robot.spec.ts`. |

### A.2 Arborescence des changements

```text
Misa.PortailAnonyme.Application/AntiRobot/
  IVerificationAntiRobot.cs, ResultatVerificationAntiRobot.cs
Misa.PortailAnonyme.Infrastructure/AntiRobot/
  AntiRobotOptions.cs, AntiRobotOptionsValidator.cs, ClesTestTurnstile.cs (préfixes de test, liste fermée d'environnements),
  ITurnstileSecretProvider.cs, KeyVaultTurnstileSecretProvider.cs,
  TurnstileVerificationAntiRobot.cs, SiteVerifyResponse.cs
Misa.PortailAnonyme.Infrastructure/DependencyInjection.cs                  (modifié)
Misa.PortailAnonyme.Infrastructure/Traductions/MockFoundationTranslationApiClient.cs (modifié)
Misa.PortailAnonyme.Web/AntiRobot/
  ActionsAntiRobot.cs, VerifierAntiRobotAttribute.cs, VerifierAntiRobotFilter.cs
Misa.PortailAnonyme.Web/Localization/AntiRobotTextCodes.cs
Misa.PortailAnonyme.Web/Localization/ReferenceTextCatalog.cs              (modifié)
Misa.PortailAnonyme.Web/TagHelpers/AntiRobotTagHelper.cs
Misa.PortailAnonyme.Web/Assets/ts/components/anti-robot.ts
Misa.PortailAnonyme.Web/Assets/ts/site.ts                                 (modifié)
Misa.PortailAnonyme.Web/Assets/css/_anti-robot.scss (+ import site.scss)
Misa.PortailAnonyme.Web/Pages/Formulaires/DemandeInformationGenerale/Etape1/Index.cshtml(.cs) (modifiés)
Misa.PortailAnonyme.Web/tests/helpers/anti-robot.ts, tests/anti-robot.spec.ts
Misa.PortailAnonyme.Web/tests/demande-information-generale.spec.ts        (modifié)
Misa.PortailAnonyme.Web.Tests/AntiRobot/*
```

### A.3 Contrats et patron d'intégration

```csharp
// Application/AntiRobot
public enum ResultatVerificationAntiRobot { Valide, Refuse, ServiceIndisponible }

public interface IVerificationAntiRobot
{
    Task<ResultatVerificationAntiRobot> VerifierAsync(
  string? jeton, string actionAttendue, CancellationToken cancellationToken);
}
```

```csharp
// Infrastructure/AntiRobot — section "AntiRobot"
public sealed class AntiRobotOptions
{
    public string SiteKey { get; init; } = string.Empty;              // publique
    public string NomSecret { get; init; } = string.Empty;            // nom du secret Key Vault
    public string[] HostnamesAutorises { get; init; } = [];           // requis en mode réel ; ignoré en mode test
    public TimeSpan DelaiAppelCloudflare { get; init; } = TimeSpan.FromSeconds(10);

    // VOC-10 : déduit de la clé de site, jamais configuré ni modifiable par requête
    public bool EstModeTest => ClesTestTurnstile.EstCleDeTest(SiteKey);
}
```

`AntiRobotOptionsValidator : IValidateOptions<AntiRobotOptions>` reçoit `IHostEnvironment` et refuse le démarrage si :

- `SiteKey` ou `NomSecret` est vide ;
- mode réel et `HostnamesAutorises` est vide ;
- `HostnamesAutorises` contient `example.com` (INV-05) ;
- mode test et l'environnement n'est pas dans la liste fermée `EnvironnementsClesTestPermises`, définie **dans le code** et non dans la configuration (INV-03, Q-09).

`TurnstileVerificationAntiRobot` applique BR-03 en mode réel et BR-09 en mode test :

| Mode | `success` | `hostname` exigé | `action` exigée |
|---|---|---|---|
| Réel | `true` | dans `HostnamesAutorises` (jamais `example.com`) | égale à `actionAttendue` |
| Test | `true` | `example.com` | non vérifiée |

Le mode test n'ouvre pas de contournement : avec un vrai secret, Cloudflare refuse le jeton factice ; avec un secret de test et une vraie clé de site, la réponse porte `example.com` et est refusée (INV-05).

BR-10 étant retenue, `SiteVerifyResponse` désérialise aussi `metadata.result_with_testing_key` (booléen facultatif, absent = `false`) ; une valeur `true` donne `Refuse` en mode réel ou hors de `EnvironnementsClesTestPermises`.

Le champ facultatif `remoteip` n'est pas envoyé. Le portail n'a donc plus besoin de lire, classifier ou transmettre l'adresse IP du visiteur pour la vérification Turnstile.

```csharp
public static class ActionsAntiRobot
{
    // Cloudflare : 32 caractères max, [A-Za-z0-9_-]
    public const string DemandeInformationGenerale = "demande-information-generale";
}
```

Le tag helper produit :

- le conteneur `data-misa-anti-robot` avec `data-sitekey`, `data-action` et `data-language` ;
- la zone d'erreur `role="alert"` (clé `ModelState` `AntiRobot`) ;
- le message `<noscript>`.

Le script client utilise le rendu explicite (`api.js?render=explicit`) et charge le script Cloudflare une seule fois.

```cshtml
@* Dans le <form>, après l'avis de confidentialité, avant la ligne de soumission *@
<misa-anti-robot action="@ActionsAntiRobot.DemandeInformationGenerale"></misa-anti-robot>
```

```csharp
[VerifierAntiRobot(ActionsAntiRobot.DemandeInformationGenerale)]
public sealed class IndexModel : PageModel { /* inchangé */ }
```

### A.4 Clés de test Cloudflare et profils

Valeurs **publiques** documentées par Cloudflare ([Testing](https://developers.cloudflare.com/turnstile/troubleshooting/testing/)), confirmées le 2026-11-27 (F-11, F-13). Une réponse de test réussie contient `hostname = example.com`, sans `action` ni `cdata`.

| Type | Valeur | Comportement |
|---|---|---|
| Clé de site | `1x00000000000000000000AA` | Visible, toujours valide |
| Clé de site | `2x00000000000000000000AB` | Visible, échoue toujours |
| Clé de site | `3x00000000000000000000FF` | Visible, interaction forcée |
| Clé secrète | `1x0000000000000000000000000000000AA` | `siteverify` toujours valide |
| Clé secrète | `2x0000000000000000000000000000000AA` | `siteverify` toujours refusé |
| Clé secrète | `3x0000000000000000000000000000000AA` | Erreur « jeton déjà utilisé » |
| Jeton factice | `XXXX.DUMMY.TOKEN.XXXX` | Produit par les clés de site de test ; refusé par les vraies clés secrètes |

| Profil | Clé de site | Secret | Environnement |
|---|---|---|---|
| P1 — Valide (Playwright) | `1x…AA` | public `1x…AA`, fourni par le code | Poste, CI (`Development`, `Unitaire`) |
| ~~P2 — Refus serveur~~ | `1x…AA` | ~~test `2x…AA`~~ | Non retenu (2026-11-30, option 2 : un seul secret de test) ; refus serveur couvert par les tests unitaires (TASK-02, TASK-03) |
| P3 — Interaction | `3x…FF` | public `1x…AA`, fourni par le code | Poste (test manuel E2E-06 seulement) |
| ~~P4 — Échoue toujours~~ | `2x…AB` | public `1x…AA` | Non retenu (Q-03) ; SC-07 couvert par `page.route` |
| Réel (défaut) | widget legacy partagé | vrai secret legacy, lu dans le Key Vault de l'environnement | Poste, DEV et tous les autres environnements |

**Réévaluation du 2026-12-01 — proposition à valider :** réexaminer P4 pour tester l'erreur du widget et le nouvel essai, sans remplacer le test distinct de blocage réseau. Les clés de site pilotent le widget ; elles ne sélectionnent pas le résultat de la vérification serveur. En mode test autorisé, l'application choisit toujours le secret public « toujours valide » : P4 ne rétablit donc pas P2. La documentation Cloudflare précise que les secrets de test n'acceptent que le jeton factice de test et rejettent les vrais jetons ; le résultat d'une valeur arbitraire invalide reste à vérifier. Les clés invisibles ne sont pas prioritaires pour le widget visible retenu. La décision historique d'écarter P4 n'est pas modifiée tant que la proposition n'est pas validée.

Accès local par le nom DEV (Q-08) : le profil de lancement « hote DEV » (F-15) ouvre `https://misa-dev-9b-internet-iac.lautorite-dev.ca:1284/`. Il exige une entrée `hosts` vers `127.0.0.1` et un certificat valide pour ce nom ; tant que l'entrée est active, le poste ne joint plus le vrai serveur DEV. Ces réglages sont faits par un humain (exclusions de configuration).

Principes :

- La configuration ne contient que `AntiRobot:SiteKey` (publique) et `AntiRobot:NomSecret`. Aucun secret de test n'est stocké dans un Key Vault (option 2, 2026-11-30).
- Par défaut, le poste utilise la paire réelle (clé de site legacy et secret du coffre DEV) ; `localhost` doit figurer dans `HostnamesAutorises` de `Development` et dans le widget Cloudflare.
- Pour Playwright, P1 est activé au lancement sans modifier de fichier : `$env:AntiRobot__SiteKey = "1x00000000000000000000AA"` avant `dotnet run`.
- Après une rotation du secret legacy : mettre à jour chaque coffre et redémarrer chaque application (secret mis en cache).
- Le profil de vérification serveur est fixé au démarrage par la configuration de l'environnement, jamais par requête (INV-04). Exception distincte pour le seul sitekey de rendu Playwright en `Development` : voir `SPEC-20261203-playwright-turnstile-profiles`.
- Les tests Playwright lisent `data-sitekey` et s'ignorent (`test.skip`) si le profil du serveur ne correspond pas. La même suite fonctionne sur le poste, en DEV et en CI.

### A.5 Scénarios Playwright

> **Cadrage E2E-04/-05 précisé le 2026-12-03 :** ces POST directs de contrôle visent la protection serveur et ne représentent pas un parcours normal du visiteur. Leur exécution est limitée à `Development` avec CRM `Unitaire` confirmé par l’opérateur, activation explicite et conservation de l’antiforgery; le résultat attendu est le refus avant traitement métier. L’instance Unitaire est une mesure de confinement, pas une preuve indépendante que le gestionnaire métier ne sera jamais atteint. En cas de régression, un enregistrement synthétique peut être créé et devra être nettoyé. Voir `SPEC-20261203-playwright-turnstile-profiles`.

| ID | Scénario | Profil | SC | Technique |
|---|---|---|---|---|
| E2E-01 | Emplacement du widget dans le `<form>` | Tous | SC-02 | Ordre DOM, `toBeVisible` |
| E2E-02 | Parcours nominal (mode test, `localhost` accepté) | P1 | SC-01, SC-11 | Attente de `input[name="cf-turnstile-response"]` non vide |
| E2E-03 | Soumission sans jeton bloquée côté client, bouton actif | Tous | SC-03 | `page.route('**/challenges.cloudflare.com/**', r => r.abort())` |
| E2E-04 | POST sans jeton → refus serveur | Tous | SC-04 | POST direct de test conservant l'antiforgery ; technique à valider, `requestSubmit()` pouvant être intercepté côté client |
| E2E-05 | Refus serveur avec réponse non vide | P1 proposé | SC-05 | POST direct de test conservant l'antiforgery, valeur invalide ; refus réel Cloudflare et faisabilité à vérifier. Repli : hôte isolé simulé, qui ne prouve pas le refus Cloudflare |
| E2E-06 | Interaction forcée | P3 | SC-06 | **Test manuel sur le poste** (HYP-05, décision du 2026-11-30) ; résultat consigné sans jeton |
| E2E-07 | Widget en échec | Tous ; P4 proposé séparément | SC-07 | Blocage réseau via `page.route` ; proposer en complément un passage P4 pour erreur du widget, absence de POST et nouvel essai |
| E2E-08 | Langue `en` | Tous | SC-02 | `data-language` du conteneur |
| E2E-09 | Non-régression des tests existants | P1 | SC-01 | `attendreJetonAntiRobot(page)` avant le clic |

Commandes cibles (scripts `package.json` à confirmer) :

```bash
npm test                                   # poste, profil P1
npm test -- --grep @anti-robot             # poste, après démarrage avec un autre profil
PLAYWRIGHT_BASE_URL=https://<hote-dev> npm test   # DEV
```

### A.6 Textes temporaires proposés

Numéros `RTMP` à confirmer (Q-05).

| Code | Usage | Français | Anglais |
|---|---|---|---|
| `RTMP052` | Case non cochée (client) | Veuillez cocher la case de vérification de sécurité avant d'envoyer la demande. | Please tick the security check box before submitting your request. |
| `RTMP053` | Refus serveur | La vérification de sécurité n'a pas été confirmée. Vos renseignements sont conservés. Veuillez cocher de nouveau la case, puis envoyer la demande. | The security check could not be confirmed. Your information has been kept. Please tick the box again, then submit your request. |
| `RTMP054` | Service indisponible | Nous n'avons pas pu effectuer la vérification de sécurité. Vérifiez votre connexion Internet ou désactivez tout bloqueur de contenu pour ce site, puis réessayez. | We were unable to complete the security check. Check your Internet connection or disable any content blocker for this site, then try again. |
| `RTMP055` | JavaScript désactivé | JavaScript doit être activé pour transmettre ce formulaire. | JavaScript must be enabled to submit this form. |

### A.7 Risques

| Risque | Mitigation |
|---|---|
| Les tests Playwright existants échouent dès l'ajout du filtre | E2E-09 dans la même livraison (TASK-05 + TASK-06). |
| Clé de test déployée hors poste/DEV/CI | Validateur d'options au démarrage avec liste fermée (INV-03, AC-07). |
| Secret de test déployé avec une vraie clé de site | Réponse `example.com` refusée en mode réel (INV-05, SC-12). |
| Vérification `hostname`/`action` réelle non exercée par Playwright | Tests unitaires du mode réel + test manuel avec la vraie clé (AC-08). |
| Iframe Cloudflare non pilotable par Playwright | E2E-06 en test manuel (HYP-05). |
| Reftexts absents → l'application ne démarre pas | Codes `RTMP` temporaires jusqu'à TASK-09. |
| Pièces jointes perdues après un refus serveur | Limite connue d'un POST classique ; message (BR-05, proposition §7.1). |
| Dépendance à Cloudflare | Déjà le cas pour le legacy ; avis de confidentialité (Q-06). |
