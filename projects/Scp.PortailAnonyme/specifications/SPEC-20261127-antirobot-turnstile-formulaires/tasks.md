# TASK — SPEC-20261127-antirobot-turnstile-formulaires

> État initial : `À faire`. **Gate :** aucune délégation à `dev-backend` / `dev-frontend` avant que TASK-00 ait `Validation de cadrage : Validée` avec sa preuve.
> Exclusions communes :
> - configuration (`appsettings*.json`, `launchSettings.json`), Key Vault et secrets (TASK-07, humain / Plateforme) ;
> - `Misa.PortailAnonyme.Domain` ;
> - legacy `Scp.PortailAnonyme.Web`.

## Ordre et dépendances

```mermaid
flowchart LR
    T0[TASK-00 Cadrage] --> T1[TASK-01 Contrat]
    T0 --> T7[TASK-07 Config/Secrets]
    T1 --> T2[TASK-02 Infrastructure]
    T1 --> T3[TASK-03 Filtre + textes]
    T0 --> T4[TASK-04 Composant visuel]
    T2 --> T5[TASK-05 Intégration DIG]
    T3 --> T5
    T4 --> T5
    T5 --> T6[TASK-06 Playwright]
    T7 --> T6
    T6 --> T8[TASK-08 Vérification/Revue]
    T9[TASK-09 Reftexts CRM] -.avant déploiement hors DEV.-> T8
    T8 --> T11[TASK-11 Mémoire]
    T12[TASK-12 Clé de site Key Vault] --> T6
    T4 --> T12
```

---

## TASK-00 — Cadrage et vérifications préalables

- **Objectif :** lever les hypothèses et questions bloquantes avant le code.
- **Périmètre :**
  - lecture seule du code et du package `Misa.AzureClient` ;
  - appels manuels à `siteverify` avec les clés de test **publiques** (contrôle d'accès réseau seulement ; le format de réponse est connu, F-13) ;
  - aucun fichier applicatif modifié.
- **Entrées :** brainstorm HYP-03 à HYP-05, Q-01 à Q-09 ; annexe A.4.
- **Résultat attendu :**
  - ~~HYP-01 confirmée~~ — fait le 2026-11-27 (option A) ;
  - accès à Cloudflare depuis le poste et DEV — **poste : fait le 2026-11-30 (PRV-00-01)** ; serveur DEV : reporté à la story de mise en production (aucun déploiement) ;
  - API exacte du `SecretClient` de `Misa.AzureClient` — **inférée le 2026-11-30** (`Azure.Security.KeyVault.Secrets` 4.5.0, `GetSecretAsync`) ; preuve finale reportée en TASK-02 ;
  - ~~faisabilité d'E2E-06 (iframe)~~ — tranchée le 2026-11-30 : test manuel sur le poste (HYP-05) ;
  - noms des environnements et liste fermée des environnements où les clés de test sont permises (Q-04, Q-09) — **retenue le 2026-11-30 : `Development` + `Unitaire`**. Poste confirmé (`Development`, F-18) ; `Unitaire` inféré du pipeline (F-20, PRV-00-03). La preuve `/CacheProbe` en DEV n'est plus bloquante : elle est transférée à la story de mise en production (voir TASK-07) ;
  - numéros `RTMP` libres — **`RTMP052`–`RTMP055` libres dans le mock le 2026-11-30 (PRV-00-02)** ; réservation CRM en TASK-09 ;
  - ~~décision sur BR-10~~ — retenue le 2026-11-30 ;
  - ~~décision sur Q-03~~ — tranchée le 2026-11-30 : P1 + P2 (P3 pour le test manuel seulement, P4 écarté) ;
  - ~~Q-01, Q-02 et Q-07 tranchées~~ — fait le 2026-11-27 ;
  - décision sur l'accès local par le nom DEV (Q-08 : `hosts`, certificat), facultatif pour l'anti-robot puisque les clés de test fonctionnent sur tout nom d'hôte.
- **Validation :** réponses consignées dans `brainstorm.md` (statuts mis à jour) et `specification.md` (BR-04, VOC-08, INV-03, annexe A.4).
- **Validation de cadrage :** Validée (2026-11-30, choix « A » de l'utilisateur : BR-10, Q-03 = P1 + P2, HYP-05 = E2E-06 manuel ; vérifications DEV reportées à la story de mise en production)
- **IDs liés :** HYP-01, HYP-03 à HYP-06, Q-01 à Q-09, BR-04, BR-10, INV-03.
- **Propriétaire :** équipe dev + architecture.
- **Dépendances :** aucune.
- **Preuves :** PRV-00-01, PRV-00-02, PRV-00-03, PRV-00-04 (voir `specification.md`, « Preuves et checkpoint ») ; décision utilisateur du 2026-11-30.
- **Reste ouvert hors gate :** HYP-04b (preuve en TASK-02, après création du secret en TASK-07), Q-05 (TASK-09), Q-06 (production), Q-08 (facultative), confirmation `Unitaire` et réseau DEV (story de mise en production).
- **État :** Réussi

## TASK-01 — Contrat Application

- **Objectif :** déclarer `IVerificationAntiRobot` et `ResultatVerificationAntiRobot`.
- **Périmètre :** `Misa.PortailAnonyme.Application/AntiRobot/` (nouveau).
- **Entrées :** annexe A.3 ; INV-01.
- **Résultat attendu :** contrat compilé, sans dépendance HTTP ni Cloudflare.
- **Validation :** compilation de la solution.
- **Validation de cadrage :** Validée (2026-11-30, « ok » utilisateur)
- **IDs liés :** INV-01.
- **Propriétaire :** `dev-backend`.
- **Dépendances :** TASK-00.
- **État :** Réussi — fichiers `Application/AntiRobot/IVerificationAntiRobot.cs` et `ResultatVerificationAntiRobot.cs` créés le 2026-11-30 ; compilation de toute la chaîne jusqu'à `Web.Tests` réussie (PRV-01-01).

## TASK-02 — Infrastructure Turnstile (TDD)

- **Objectif :**
  - `AntiRobotOptions` (mode déduit de `SiteKey`, VOC-10) et `AntiRobotOptionsValidator` (liste fermée d'environnements dans le code) ;
  - `ITurnstileSecretProvider` et `KeyVaultTurnstileSecretProvider` (cache) ;
  - `TurnstileVerificationAntiRobot` (HttpClient typé, `idempotency_key`, sans transmettre l'adresse IP du visiteur) et `SiteVerifyResponse` ;
  - enregistrement dans `AddInfrastructure()`.
- **Périmètre :** `Misa.PortailAnonyme.Infrastructure/AntiRobot/` (nouveau), `Misa.PortailAnonyme.Infrastructure/DependencyInjection.cs`, `Misa.PortailAnonyme.Web.Tests/AntiRobot/`.
- **Entrées :** BR-02, BR-03, BR-04, BR-08, BR-09, INV-02, INV-03, INV-05 ; annexe A.3 ; résultats de TASK-00.
- **Résultat attendu :** les tests suivants passent :
  - jeton vide ou trop long → `Refuse` sans appel HTTP ;
  - `success = false` → `Refuse` (deux modes) ;
  - mode réel : mauvaise `action` → `Refuse` ; mauvais `hostname` → `Refuse` ; `hostname = example.com` → `Refuse` ; réponse conforme → `Valide` ;
  - mode test : `hostname = example.com` sans `action` → `Valide` ; autre `hostname` → `Refuse` ;
  - BR-10 : `metadata.result_with_testing_key = true` en mode réel ou hors de la liste fermée → `Refuse` ; champ absent → aucun effet ;
  - HTTP 500, délai dépassé ou JSON invalide → `ServiceIndisponible` ;
  - `idempotency_key` présent ;
  - aucun champ `remoteip` n'est envoyé, quelle que soit l'adresse IP connue par le serveur ;
  - ni le secret ni le jeton dans les journaux ;
  - validateur : option manquante ; clé de test hors de la liste fermée (dont `Production`) ; clé de test acceptée dans la liste ; `example.com` dans `HostnamesAutorises` ; `HostnamesAutorises` vide en mode réel ;
  - `AddInfrastructure` enregistre les services.
- **Validation :** `dotnet test` sur `Misa.PortailAnonyme.Web.Tests` (filtre `AntiRobot`), avec la preuve rouge puis verte.
- **Validation de cadrage :** Validée (2026-11-30, « ok » utilisateur). Modification de `.csproj` **non autorisée** : si un package manque (ex. `Microsoft.Extensions.Http`), l'agent s'arrête et le signale.
- **IDs liés :** AC-04, AC-06, AC-07, AC-08, AC-12, SC-08, SC-09, SC-10, SC-11, SC-12, BR-02, BR-03, BR-04, BR-08, BR-09, BR-10, INV-02, INV-03, INV-05.
- **Propriétaire :** `dev-backend`.
- **Dépendances :** TASK-01.
- **État :** Réussi (2026-11-30, PRV-02-04) — phase rouge livrée le 2026-11-30 : squelettes `Infrastructure/AntiRobot/` (7 fichiers, corps `NotImplementedException`) et tests `Web.Tests/AntiRobot/` (5 fichiers, points 1 à 18). Aucune erreur IDE. Dépendances transitives vérifiées dans `project.assets.json` (aucun `.csproj` modifié). Preuve rouge obtenue : PRV-02-01 (85 tests, 85 échecs, compilation réussie). Phase verte (2026-11-30, `dev-backend`, option A : `ValidateOnStart` conservé) : `ClesTestTurnstile`, `AntiRobotOptionsValidator`, `TurnstileVerificationAntiRobot` et `DependencyInjection.cs` implémentés, 0 erreur IDE. **Bloqué partiel** : `ITurnstileSecretProvider.cs`, `KeyVaultTurnstileSecretProvider.cs` et `KeyVaultTurnstileSecretProviderTests.cs` sont soumis à l'exclusion de contenu Copilot (motif probable `*Secret*`) ; l'implémentation de `KeyVaultTurnstileSecretProvider` est confiée à un humain. Implémentation humaine de `KeyVaultTurnstileSecretProvider` faite (avec `IDisposable`, CA1001). Exécution 2026-11-30 : 85 tests, 83 réussis, 2 échecs (`DependencyInjectionTests`) — `AddMisaAzureClients` exige la variable d'environnement `KEY_VAULT_NAME` dès l'enregistrement ; défaut d'isolement du test, correctif à arbitrer. Preuve verte PRV-02-02 en attente. Écart ouvert : une exception du fournisseur de secret se propage au lieu de donner `ServiceIndisponible` (à arbitrer, TASK-03). Arbitrages ouverts : clés invisibles `1x…BB`/`2x…BB` ajoutées à la liste fermée ; VOC-10 à aligner (liste fermée plutôt que préfixes). Correctif 2026-11-30 : fixture xUnit `VariableKeyVaultFixture` (nom de coffre fictif, sans appel Azure) appliquée à `DependencyInjectionTests` et `DictionnaireTranslationApiClientTests` ; 147 tests, 3 échecs avant correctif. Option 2 (2026-11-30, « ok option 2 ») : en mode test dans un environnement permis, le secret public Cloudflare est fourni par le code ; phase rouge livrée (3 tests dans `TurnstileVerificationAntiRobotTests` : secret public sans Key Vault en mode test, Key Vault en mode réel, Key Vault hors environnement permis), preuve rouge PRV-02-03 obtenue (151 tests, 150 réussis, 1 échec attendu : `MockException` sur le fournisseur strict ; les 3 tests `AddInfrastructure` passent grâce à la fixture, PRV-02-02). Phase verte appliquée : constante `ClesTestTurnstile.SecretDeTest` et choix du secret dans `TurnstileVerificationAntiRobot`, 0 erreur IDE ; preuve verte PRV-02-04 obtenue (exécution utilisateur, tous les tests réussis). Points transférés : exception du fournisseur de secret → `ServiceIndisponible` (proposé en TASK-03, à valider) ; VOC-10 aligné sur la liste fermée (fait).

## TASK-03 — Filtre de page et textes (TDD)

- **Objectif :**
  - `ActionsAntiRobot` ;
  - `VerifierAntiRobotAttribute` (`IFilterFactory`, paramètre facultatif `Gestionnaires`) et `VerifierAntiRobotFilter` (`IAsyncPageFilter`) ;
  - `AntiRobotTextCodes`, ajouté au `ReferenceTextCatalog` ;
  - textes temporaires dans `MockFoundationTranslationApiClient`.
- **Périmètre :**
  - `Misa.PortailAnonyme.Web/AntiRobot/` (nouveau) ;
  - `Misa.PortailAnonyme.Web/Localization/AntiRobotTextCodes.cs` (nouveau) et `Localization/ReferenceTextCatalog.cs` ;
  - `Misa.PortailAnonyme.Infrastructure/Traductions/MockFoundationTranslationApiClient.cs` ;
  - `Misa.PortailAnonyme.Web.Tests/AntiRobot/`.
- **Entrées :** BR-01, BR-04, BR-05, INV-01, INV-04 ; annexe A.6.
- **Résultat attendu :** les tests suivants passent :
  - GET non vérifié ;
  - POST `Refuse` → `PageResult` + `ModelState["AntiRobot"]`, gestionnaire non exécuté ;
  - POST `ServiceIndisponible` → message distinct ;
  - POST `Valide` → gestionnaire exécuté ;
  - filtrage par `Gestionnaires` ;
  - aucun accès à des en-têtes, cookies ou paramètres de contournement ;
  - catalogue contenant les nouveaux codes.
- **Validation :** `dotnet test`, avec la preuve rouge puis verte.
- **Validation de cadrage :** Validée (2026-11-30, « ok » utilisateur)
- **IDs liés :** AC-02, AC-03, AC-04, SC-04, SC-08, BR-01, BR-04, BR-05, INV-01, INV-04.
- **Propriétaire :** `dev-backend`.
- **Dépendances :** TASK-01.
- **État :** Réussi (2026-11-30, PRV-03-02) — « ok TASK-03, avec l'ajout du Key Vault » (2026-11-30) : périmètre étendu à `TurnstileVerificationAntiRobot` (échec de lecture du secret → `ServiceIndisponible`, types `Azure.RequestFailedException` et `Azure.Identity.AuthenticationFailedException`, sans `catch` générique). Phase rouge livrée (`dev-backend`) : squelettes `ActionsAntiRobot`, `VerifierAntiRobotAttribute` (`GestionnaireParDefaut`), `VerifierAntiRobotFilter` (localisation via `ITranslator`) ; `AntiRobotTextCodes`, catalogue et mock RTMP052–055 ; 29 méthodes / 43 cas de test (~27 rouges attendus, ~16 verts d'emblée : constantes, catalogue, mock, garde-fou d'annulation). 0 erreur IDE. Preuve rouge PRV-03-01 obtenue (194 tests, 27 échecs, 167 réussis ; échecs = filtre et attribut `NotImplementedException`, constructeur sans garde, 3 tests Key Vault recevant l'exception Azure). Phase verte appliquée (`dev-backend`) : garde d'action et `CreateInstance` dans l'attribut ; filtre (POST seulement, liste de gestionnaires insensible à la casse, jeton lu uniquement dans le formulaire, résultat inconnu traité comme refus) ; `catch` `RequestFailedException` et `AuthenticationFailedException` → `ServiceIndisponible`. 0 erreur IDE. Preuve verte PRV-03-02 obtenue (194/194, confirmée par l'utilisateur après arrêt de l'application qui verrouillait la DLL Infrastructure). Risque TASK-05 : erreur sous la clé `AntiRobot` non affichée par `asp-validation-summary="ModelOnly"`, la vue doit l'afficher explicitement.

## TASK-04 — Composant visuel réutilisable

> **Mise à jour 2026-12-01 :** l'utilisateur indique « TASK-04 et TASK-05 sont ok ». L'état daté du 2026-11-30 ci-dessous est historique. La confirmation précise de PRV-04-03 et la validation de régression après l'ajustement du style restent à consigner avant la clôture formelle.

- **Objectif :**
  - `AntiRobotTagHelper` (`<misa-anti-robot>`) ;
  - `anti-robot.ts` : rendu explicite, `size: 'flexible'`, langue de la page, `refresh-expired: 'auto'`, `retry: 'auto'`, blocage de la soumission sans jeton, messages `role="status"`, `reset` en cas d'erreur ;
  - `_anti-robot.scss` ;
  - initialisation dans `site.ts`.
- **Périmètre :**
  - `Misa.PortailAnonyme.Web/TagHelpers/AntiRobotTagHelper.cs` ;
  - `Assets/ts/components/anti-robot.ts`, `Assets/ts/site.ts` ;
  - `Assets/css/_anti-robot.scss`, `Assets/css/site.scss` ;
  - `Misa.PortailAnonyme.Web.Tests/TagHelpers/AntiRobotTagHelperTests.cs`.
- **Entrées :** BR-05, BR-06, BR-07, INV-02 ; maquette 06.
- **Résultat attendu :**
  - attributs `data-sitekey`, `data-action` et `data-language` rendus ;
  - zone d'erreur alimentée par `ModelState["AntiRobot"]` ;
  - `<noscript>` présent ;
  - aucune valeur secrète rendue ;
  - build Vite réussi.
- **Validation :** `dotnet test` (tag helper) et `npm run build`.
- **Validation de cadrage :** Validée (2026-11-30, « ok » utilisateur)
- **IDs liés :** AC-01, AC-05, AC-06, AC-11, SC-02, SC-03, SC-07, BR-06, BR-07, INV-02.
- **Propriétaire :** `dev-frontend`.
- **Dépendances :** TASK-00.
- **État :** À valider (2026-11-30) — tests verts (PRV-04-02) ; seule la preuve `npm run build` (PRV-04-03) reste à confirmer pour passer à « Réussi ». Historique : En cours (2026-11-30, « passer à la prochaine » de l'utilisateur) — phase rouge livrée (`dev-frontend`) : squelette `TagHelpers/AntiRobotTagHelper.cs` (`NotImplementedException`) et `Web.Tests/TagHelpers/AntiRobotTagHelperTests.cs` (16 méthodes, 22 cas : 20 rouges attendus, 2 verts d'emblée sur le constructeur). 0 erreur IDE, aucun identifiant de spécification dans le code. Contrat de rendu : `div[data-misa-anti-robot]` avec `data-sitekey`, `data-action`, `data-language` (fr par défaut), `data-response-field-name` (= `NomChampJeton`), `data-message-case-non-cochee` (RTMP052), `data-message-service-indisponible` (RTMP054) ; zone `role="status"` (messages client) ; zone `role="alert"` (erreur `ModelState["AntiRobot"]` encodée) ; `<noscript>` (RTMP055) ; aucun `<script>` rendu (le script client charge `api.js?render=explicit`). Preuve rouge PRV-04-01 obtenue (22 tests, 20 échecs, 2 réussis). Phase verte déléguée à `dev-frontend` (« ok, avance », 2026-11-30) et appliquée : tag helper implémenté (`TagBuilder`, texte encodé) ; `Assets/ts/components/anti-robot.ts` (chargement unique de `api.js?render=explicit`, rendu explicite, blocage de la soumission sans jeton sans `disabled`, message « service indisponible » si bloqué, `reset` au nouvel essai) ; `site.ts` (initialisation si conteneur présent) ; `_anti-robot.scss` + `@use` dans `site.scss`. 0 erreur IDE. Aucune CSP existante (constat). Preuves vertes PRV-04-02 (`dotnet test`) obtenue (tous les tests verts, confirmé par l'utilisateur) et PRV-04-03 (`npm run build`) à confirmer explicitement. À reporter en TASK-05 : balise dans le `<form>` ; pas de doublon du message `AntiRobot` dans `asp-validation-summary`.

## TASK-05 — Intégration *Demande d'information générale*

> **Mise à jour 2026-12-01 :** l'utilisateur indique « TASK-04 et TASK-05 sont ok ». L'état daté du 2026-11-30 ci-dessous est historique. Le détail de PRV-05-03 reste à consigner avant la clôture formelle.

- **Objectif :** ajouter la balise dans `Etape1/Index.cshtml` (emplacement de la maquette) et l'attribut sur `IndexModel`.
- **Périmètre :** `Pages/Formulaires/DemandeInformationGenerale/Etape1/Index.cshtml`, `Index.cshtml.cs`, `Misa.PortailAnonyme.Web.Tests/Pages/Formulaires/DemandeInformationGenerale/IndexModelTests.cs`.
- **Entrées :** UC-01, UC-02 ; maquette 06.
- **Résultat attendu :** un test vérifie que `IndexModel` porte `[VerifierAntiRobot(ActionsAntiRobot.DemandeInformationGenerale)]` ; les tests existants restent verts ; le rendu est conforme à la maquette.
- **Validation :** `dotnet test`, `npm run build`, contrôle visuel.
- **Validation de cadrage :** Validée (2026-11-30, « ok, avance » utilisateur). Constat : aucun `asp-validation-summary` dans `Etape1` → pas de doublon du message `AntiRobot`, affiché par le tag helper.
- **IDs liés :** AC-01, AC-02, AC-03, AC-09, SC-01, SC-02.
- **Propriétaire :** `dev-frontend` + `dev-backend`.
- **Dépendances :** TASK-02, TASK-03, TASK-04.
- **État :** À valider (2026-11-30) — PRV-05-02 obtenue ; reste PRV-05-03 (contrôle visuel). **Écart d'autorisation :** phase verte appliquée sans accord explicite entre la preuve rouge et la phase verte ; accord donné a posteriori par l'utilisateur le 2026-11-30 (choix « 1 » : conserver). Règle retenue : accord explicite obligatoire entre rouge et vert pour chaque TASK. Historique : phase rouge livrée (`dev-backend`) : 3 tests de réflexion dans `IndexModelTests` (attribut unique, action `ActionsAntiRobot.DemandeInformationGenerale`, `Gestionnaires` vide) ; 0 erreur IDE. Preuve rouge PRV-05-01 obtenue (8 tests, 3 échecs, 5 réussis). Phase verte appliquée (2026-11-30) : `[VerifierAntiRobot(ActionsAntiRobot.DemandeInformationGenerale)]` sur `IndexModel` (`dev-backend`) ; `@using Misa.PortailAnonyme.Web.AntiRobot` et `<misa-anti-robot action="@ActionsAntiRobot.DemandeInformationGenerale"></misa-anti-robot>` dans le `<form>` d'`Etape1/Index.cshtml`, avant la ligne de soumission (`dev-frontend`). 0 erreur IDE. PRV-05-02 obtenue (219/219, build réussi). Preuve attendue : PRV-05-03 (contrôle visuel de la page). Ancienne note : attribut sur `IndexModel` (`dev-backend`) et balise `<misa-anti-robot>` dans le `<form>` d'`Etape1/Index.cshtml`, avant la ligne de soumission (`dev-frontend`).

## TASK-06 — Tests Playwright

- **Objectif :**
  - helper `tests/helpers/anti-robot.ts` (`attendreJetonAntiRobot`, `profilServeur`, `bloquerCloudflare`) ;
  - `tests/anti-robot.spec.ts` (E2E-01 à E2E-05, E2E-07, E2E-08 ; balise `@anti-robot`, `skip` selon le profil ; E2E-06 est manuel) ;
  - mise à jour de `demande-information-generale.spec.ts` (E2E-09) ;
  - scripts npm si nécessaire.
- **Périmètre :** `Misa.PortailAnonyme.Web/tests/`, `Misa.PortailAnonyme.Web/package.json` (scripts uniquement).
- **Entrées :** annexe A.4, A.5 ; profils fournis par TASK-07.
- **Résultat attendu :** suite déterministe sur le poste en P1 (clé de site de test fixée au lancement ; P2 non retenu le 2026-11-30). L'ajout d'un passage distinct en P4 est proposé, non encore validé. En DEV, la vraie paire est utilisée : seuls les scénarios compatibles s'y exécutent, les autres s'ignorent selon le profil.
- **Validation :** 3 exécutions consécutives vertes par environnement ; rapports conservés.
- **Validation de cadrage :** À valider
- **IDs liés :** AC-01, AC-02, AC-03, AC-05, AC-10, AC-12, SC-01 à SC-07, SC-11.
- **Propriétaire :** `dev-frontend`.
- **Dépendances :** TASK-05, TASK-07.
- **Cadrage préparatoire (2026-12-01, à valider) :**
  - poste : profil P1 au démarrage ; DEV : profil réel et uniquement les scénarios compatibles. Les trois rapports par environnement doivent indiquer les scénarios exécutés et ignorés ; des `skip` ne constituent pas une preuve d'exécution ;
  - E2E-06 reste un contrôle manuel ; E2E-07 couvre l'indisponibilité côté navigateur par blocage réseau ; E2E-09 adapte les parcours existants sans contourner la vérification ;
  - E2E-04 : la suppression du champ suivie de `requestSubmit()` peut être interceptée par le blocage client. Définir un POST de test sans jeton qui exerce réellement le filtre serveur et conserve les protections normales du formulaire ;
  - **E2E-05 / SC-05 :** P2 n'est plus retenu depuis l'option 2 du 2026-11-30. Après consultation de la documentation Cloudflare, la piste prioritaire proposée est un POST de test en P1 avec une réponse non vide invalide, en conservant l'antiforgery. Sa capacité à provoquer un refus réel par `siteverify` reste à vérifier : ce POST direct teste la protection serveur, pas le parcours normal du visiteur. Une valeur vide teste E2E-04 et ne provoque aucun appel Cloudflare. Le 2026-12-01, l'utilisateur a précédemment autorisé l'étude d'un hôte isolé avec vérificateur simulé ; cette option reste un repli non implémenté et ne prouve pas un refus réel Cloudflare ;
  - **SC-07 / E2E-07 :** proposer un passage distinct avec la clé de site P4 pour l'erreur du widget, le blocage de la soumission et le nouvel essai. Conserver séparément le blocage réseau, qui teste une panne différente. P4 était précédemment écarté ; son adoption et sa faisabilité sont à valider, sans modifier la décision historique ;
  - **P3 et clés invisibles :** conserver E2E-06 manuel avec P3 ; les clés de site invisibles ne sont pas prioritaires tant que le produit utilise un widget visible ;
  - **Sécurité des essais, décision du 2026-12-02 :** l'utilisateur accepte le risque d'une demande fictive et des traitements associés dans un CRM Unitaire de test. Un hôte isolé n'est pas obligatoire pour cette approche. Avant tout POST E2E-04 ou E2E-05, faire confirmer l'instance applicative et son CRM Unitaire de test, convenir de la vérification d'absence de création et de la procédure humaine en cas de création imprévue, puis obtenir une autorisation d'exécution distincte. L'absence de confirmation ne suffit pas à prouver le non-envoi ; aucun autre environnement n'est implicitement autorisé ;
  - les parcours susceptibles de transmettre une demande doivent utiliser un environnement et des dépendances de test explicitement autorisés ; aucun envoi réel au CRM n'est présumé sûr ;
  - pas de configuration sensible, secret, `.csproj` ou nouveau mécanisme de contournement en production. La preuve DEV, la revue finale et les éventuelles extensions de périmètre restent soumises à autorisation.
- **Constats de l'étude en lecture seule (2026-12-01) :**
  - `VerifierAntiRobotAttribute` résout `IVerificationAntiRobot` depuis les services de la requête ; un hôte de test distinct pourrait remplacer ce contrat sans modifier le filtre. `VerifierAntiRobotFilter` réaffiche la page et n'exécute pas le gestionnaire lorsque le résultat est `Refuse` ;
  - la suite Playwright existante pilote une application accessible en HTTP et comporte un scénario de soumission valide. L'étude n'a pas établi l'existence d'un hôte isolé ni la possibilité d'exposer un serveur de test au navigateur ; un serveur uniquement en mémoire ne suffit pas à lui seul ;
  - un futur hôte devra isoler les dépendances d'envoi CRM, prouver l'absence d'envoi, conserver l'antiforgery et permettre au navigateur d'atteindre le POST malgré le contrôle client. Son démarrage, son arrêt et les dépendances nécessaires sont à concevoir et autoriser ;
  - le refus simulé vérifie l'intégration navigateur/filtre/affichage, pas un refus réel par Cloudflare. La couverture réelle reste distincte. Aucune exécution, écriture de code ni validation de faisabilité complète n'a été effectuée.
- **Isolation CRM, étude complémentaire en lecture seule (2026-12-01) :**
  - le gestionnaire de page transmet la commande via `ISender` ; `EnvoyerDemandeInformationGeneraleCommandHandler` appelle `IEnvoiDemandeInformationGenerale.EnvoyerAsync` ; `AddInfrastructureWcf` enregistre ce contrat avec l'implémentation WCF réelle ;
  - piste à valider : un hôte de test distinct remplace tous les enregistrements de ce contrat par un faux instrumenté, sans remplacer la vérification Cloudflare. Le remplacement et l'absence d'accès au CRM réel doivent être vérifiés avant tout POST ; aucun mécanisme de contournement n'est ajouté à l'application déployée ;
  - preuve proposée : un cas positif contrôlé établit que le faux est effectivement utilisé, puis un cas de refus vérifie un compteur d'appels nul pour ce cas. L'observation doit aussi distinguer un refus réel de `siteverify` d'une indisponibilité, sans enregistrer de jeton ni de valeur sensible ; conserver l'antiforgery ;
  - le branchement du faux, son isolation, l'accès HTTP depuis Playwright et le comportement Cloudflare avec une réponse invalide ne sont pas démontrés. Aucun hôte n'a été créé et aucun test n'a été exécuté ; le cadrage de TASK-06 reste `À valider`.
- **Hôte isolé, étude du démarrage (2026-12-01) :**
  - `Misa.PortailAnonyme.Web/Program.cs` enregistre l'application, l'infrastructure et l'infrastructure WCF avant `Build()`, puis charge le catalogue de traductions avant de démarrer le pipeline. Il configure aussi la session ; ces dépendances et la validation des options doivent être prises en compte dans le futur hôte, sans présumer que son démarrage est autonome ;
  - le projet `Misa.PortailAnonyme.Web.Tests` référence le projet Web et contient xUnit et Moq, mais ne déclare pas de référence directe à `Microsoft.AspNetCore.Mvc.Testing`. La recherche ciblée de noms de fixtures/factories n'a pas établi l'existence d'un hôte d'intégration réutilisable ; une dépendance transitive éventuelle et un moyen d'exposer l'hôte au navigateur restent à vérifier ;
  - périmètre d'implémentation **proposé, non autorisé** : fichiers de test dédiés sous `Misa.PortailAnonyme.Web.Tests/` pour créer et isoler l'hôte et instrumenter le faux CRM ; fichiers Playwright sous `Misa.PortailAnonyme.Web/tests/` pour les scénarios. Les chemins précis, le cycle de vie du processus et le canal de restitution des compteurs sont à arrêter ; aucun endpoint de contournement ne doit être ajouté à l'application déployée ;
  - l'isolation du contrat CRM doit être établie avant d'accepter des requêtes, et les vérifications doivent inclure le cas positif du faux, le refus serveur et un contrôle indépendant contre l'envoi réel. L'antiforgery et le vrai vérificateur Cloudflare restent actifs ; l'observation du résultat serveur ne doit contenir aucune valeur sensible ;
  - tout besoin de modifier un fichier de projet ou de build requiert une escalade architecte et une autorisation distincte ; configuration sensible et code de production ne sont pas inclus. Aucun choix d'hébergement ni ajout de dépendance n'est validé. Aucun serveur ni test n'a été démarré ; la gate de cadrage et les preuves restent ouvertes.
- **Réévaluation documentaire (2026-12-01, à valider) :** les clés de site pilotent le widget ; les clés secrètes de test pilotent la vérification serveur. Selon la [documentation Cloudflare](https://developers.cloudflare.com/turnstile/troubleshooting/testing/), les clés secrètes de test n'acceptent que le jeton factice de test et rejettent les vrais jetons. L'application utilise la clé secrète publique « toujours valide » en mode test autorisé : choisir P4 ne sélectionne pas une clé secrète « toujours refusée ». Aucun comportement d'une valeur arbitraire invalide n'a été vérifié dynamiquement lors de cette réévaluation.
- **État :** À valider — travaux partiels consignés dans TASK-06a à TASK-06e : contrôles navigateur P1/P4 et un essai E2E-04 ont été exécutés ; le refus serveur a été observé pour E2E-04 et l'utilisateur a confirmé l'absence de création CRM. E2E-05 n'établit pas un refus Cloudflare ; une création CRM Unitaire a été rapportée lors d'un essai. Aucune nouvelle soumission sans sécurisation et autorisation distincte. Restent notamment le cadrage complet, les preuves TDD rouge/verte, les trois exécutions consécutives en local et en DEV, et les validations serveur requises.

### TASK-06a — Tranche Playwright sans envoi CRM

- **Objectif :** préparer les contrôles d'emplacement, de langue et de blocage client, sans soumission au serveur.
- **Périmètre :** créer uniquement `Misa.PortailAnonyme.Web/tests/anti-robot.spec.ts` ; lecture des tests et du composant existants. Aucun code applicatif, fichier de configuration ou autre test existant n'est modifié.
- **Entrées :** E2E-01, E2E-03, E2E-07 (panne réseau), E2E-08 ; SC-02, SC-03, SC-07 ; AC-01 et AC-05.
- **Résultat attendu :** assertions sur l'emplacement et la langue, le bouton actif, le message et le focus lors du blocage client, et l'indisponibilité réseau ; tout POST du navigateur est intercepté et bloqué, sans masquer les tentatives de POST du formulaire. P4, E2E-05 et le parcours nominal sont hors de cette tranche.
- **Validation :** diagnostics statiques de la suite créée ; exécution Playwright et preuves fonctionnelles ultérieures, uniquement après autorisation distincte et dans un environnement autorisé. Aucun `skip` ne vaut preuve d'exécution. L'absence de preuve rouge/verte laisse la tranche ouverte.
- **Validation de cadrage :** Validée — accord explicite de l'utilisateur du 2026-12-01 pour la tranche décrite et sa création, sans exécuter de test ni démarrer de serveur.
- **Propriétaire :** `dev-frontend`.
- **État :** À valider — suite créée le 2026-12-01 : emplacement, langue FR/EN, blocage client et nouvel essai après panne réseau. Les POST du navigateur sont interceptés et bloqués, avec observation distincte des tentatives visant le formulaire. Diagnostic statique de l'éditeur sans erreur sur le fichier de test ; aucun serveur, test ou build lancé, aucune preuve rouge/verte ou fonctionnelle obtenue. La visibilité de l'iframe dépend du chargement réel de Cloudflare et reste à vérifier à l'exécution autorisée.

  **Preuve ultérieure :** exécution initiale en P1 : 5 tests réussis, avec tous les POST bloqués. Après réorganisation, les résultats P1 et P4 sont consignés en TASK-06d. Ces contrôles ne prouvent ni la visibilité ni la langue réelle de l'iframe ; la preuve rouge/verte complète reste absente.

### TASK-06b — Attente anti-robot du parcours existant

- **Objectif :** attendre une réponse Turnstile avant le clic du parcours nominal existant, sans contourner la vérification.
- **Périmètre :** modification de `Misa.PortailAnonyme.Web/tests/demande-information-generale.spec.ts` et de la présente carte. Aucun autre fichier, configuration ou envoi réel.
- **Entrées :** E2E-09 ; diagnostic local du 2026-12-01 : réponse absente au clic, événement de soumission annulé, puis réponse présente après attente ; tous les POST étaient bloqués.
- **Résultat attendu :** le test attend une réponse non vide sans la journaliser avant de cliquer ; sa vérification de confirmation reste inchangée.
- **Validation :** diagnostics statiques et vérification navigateur ciblée avec tous les POST bloqués. Le test nominal réel exige une autorisation distincte et un environnement adapté ; résultat ultérieur ci-dessous.
- **Validation de cadrage :** Validée — accord explicite de l'utilisateur du 2026-12-01 pour ces deux fichiers et la validation sans envoi.
- **Propriétaire :** `dev-frontend` ; validation par `qa-validator`.
- **État :** À valider — attente ajoutée et diagnostic IDE sans erreur. Preuve locale sans envoi (2026-12-01) : dans un contrôle navigateur équivalent, tous les POST étaient interceptés ; l'attente de réponse a réussi, l'événement de soumission n'a pas été annulé et la tentative de POST du formulaire a été bloquée. Ce contrôle n'a pas exécuté le test nominal lui-même et ne prouve ni le traitement serveur ni la confirmation.

  **Preuve ultérieure :** après autorisation d'une exécution unique sur l'application locale connectée au CRM Unitaire, l'utilisateur a communiqué le résultat Playwright Chromium : 1 test nominal réussi en 15,9 secondes, y compris les assertions de confirmation et d'absence d'alerte. L'utilisateur a aussi confirmé la création d'une demande dans le CRM Unitaire ; le lien indépendant entre cette demande et l'exécution Playwright n'est pas établi. Le résultat initial du harnais n'était pas exploitable et n'a pas entraîné de relance. La preuve rouge/verte complète reste absente ; TASK-06 et sa gate globale restent ouvertes.

### TASK-06c — Échec du widget en P4

- **Objectif :** automatiser le contrôle de l'échec du widget et du nouvel essai du visiteur en P4.
- **Périmètre :** modification de `Misa.PortailAnonyme.Web/tests/anti-robot.spec.ts` et de la présente carte. Aucune configuration ni code applicatif modifié ; tous les POST du navigateur restent bloqués.
- **Entrées :** SC-07, E2E-07 ; diagnostic local du 2026-12-01 : P4 détecté, message d'indisponibilité affiché, soumission annulée, bouton actif, focus sur le widget et appel de réinitialisation observé, sans POST observé.
- **Résultat attendu :** scénario distinct de la panne réseau, exécuté seulement lorsque la clé de site P4 est active ; message, blocage client, focus et réinitialisation vérifiés sans journaliser de valeur sensible.
- **Validation :** diagnostic IDE et exécution ciblée du scénario P4 local avec tous les POST bloqués. Un scénario ignoré ne constitue pas une preuve ; ce contrôle ne démontre aucun refus côté serveur.
- **Validation de cadrage :** Validée — accord explicite de l'utilisateur du 2026-12-01 pour ces deux fichiers et l'exécution ciblée sans POST.
- **Propriétaire :** `dev-frontend` ; validation par `qa-validator`.
- **État :** À valider — scénario ajouté et exécuté le 2026-12-01 en P4 sur Chromium : 1 test réussi, aucun ignoré, code de sortie 0 ; un worker, aucun retry, trace désactivée. Les service workers et tous les POST étaient bloqués. Diagnostic IDE sans erreur. Aucune preuve rouge/verte TDD complète ni validation serveur ; la clôture globale de TASK-06 reste ouverte.

### TASK-06d — Organisation des tests anti-robot

- **Objectif :** rendre les scénarios et les clés de site publiques de test plus lisibles sans modifier les comportements vérifiés.
- **Périmètre :** `Misa.PortailAnonyme.Web/tests/anti-robot.spec.ts` et la présente carte. Aucune configuration ni code applicatif modifié ; tous les POST du navigateur restent bloqués.
- **Entrées :** scénarios existants de TASK-06a et TASK-06c ; résultats précédents en P1 et P4.
- **Résultat attendu :** scénarios regroupés et nommés clairement, clés de site publiques de test regroupées sous des constantes explicites, assertions et protections préservées.
- **Validation :** diagnostics statiques et exécution de la suite ciblée sur le profil local actif ; rapporter les scénarios ignorés sans les compter comme réussis.
- **Validation de cadrage :** Validée — accord explicite de l'utilisateur du 2026-12-01 pour ces deux fichiers et l'exécution sans POST.
- **Propriétaire :** `dev-frontend` ; validation par `qa-validator`.
- **État :** À valider — scénarios réorganisés et clé de site publique de test regroupée sous une constante nommée. Exécution locale du 2026-12-01 en P4 : 6 tests réussis, aucun échoué ni ignoré, Chromium, un worker, aucun retry, trace désactivée ; service workers et tous les POST bloqués. Après réorganisation, exécution locale en P1 : 5 tests réussis, aucun échec et 1 scénario P4 ignoré ; tous les POST étaient bloqués. Diagnostic IDE sans erreur. Le scénario ignoré ne constitue pas une preuve d'exécution en P1 ; refus serveur, visibilité et langue réelle de l'iframe non démontrés. La gate globale de TASK-06 reste ouverte.

### TASK-06e — Cadrage des refus serveur sur CRM Unitaire de test

- **Objectif :** définir une validation reproductible des refus E2E-04 et E2E-05 sur une instance applicative associée à un CRM Unitaire de test.
- **Périmètre du présent lot :** cadrage documentaire dans cette carte uniquement. Aucun code, configuration, serveur, test ou POST ; l'implémentation et l'exécution exigent une autorisation distincte.
- **Entrées :** E2E-04, E2E-05, SC-05 ; résultats des tests navigateur P1/P4. Les tests de panne réseau et P4 bloquent les POST et ne prouvent pas le refus serveur. Les études d'hôte isolé ci-dessus restent historiques et constituent une alternative, non un prérequis pour l'approche retenue.
- **Décision utilisateur du 2026-12-02 :** utiliser un CRM Unitaire de test plutôt qu'imposer un hôte dédié ou une isolation réseau indépendante ; l'utilisateur accepte le risque de création d'une demande fictive et de traitements associés. L'accord ne couvre ni l'exécution d'un POST ni un autre environnement.
- **Résultat attendu :** définir les scénarios et les preuves sans modifier les protections normales : antiforgery conservé, traitement serveur réellement atteint et vérificateur Cloudflare réel lorsque le scénario l'exige. Aucun mécanisme de contournement dans l'application déployée.
- **Stratégie de validation proposée :**
  1. avant tout POST, faire confirmer l'instance applicative et son CRM Unitaire de test, les effets acceptables et la procédure humaine en cas de création imprévue ; convenir d'une vérification indépendante de l'absence de création dans ce CRM ;
  2. E2E-04 : soumettre sans réponse anti-robot en conservant l'antiforgery, prouver que la requête atteint le filtre serveur et qu'un refus est affiché, puis vérifier qu'aucune demande n'a été créée dans le CRM de test ;
  3. E2E-05 : définir une réponse non vide permettant de vérifier un refus réel par `siteverify`, distinguer ce refus d'une indisponibilité et vérifier qu'aucune demande n'a été créée dans le CRM de test. La capacité à obtenir ce refus avec le mode test actuel reste à démontrer ; P4 ne sélectionne pas une clé secrète serveur de refus ;
  4. conserver des preuves sans jeton, secret ni donnée personnelle ; ne pas assimiler l'absence de confirmation à une preuve de non-envoi. Un refus simulé, s'il est retenu, sera identifié séparément et ne prouvera pas le refus réel Cloudflare.
- **Validation :** faire approuver séparément les scénarios, les fichiers précis, les dépendances et les opérations avant implémentation ou exécution. Toute modification d'un fichier de projet ou de build requiert une escalade architecte et une autorisation distincte.
- **Validation de cadrage :** À valider — l'approche et le risque sur CRM Unitaire de test sont acceptés par l'utilisateur le 2026-12-02 ; l'instance précise, les modalités de vérification et les scénarios restent à valider avant exécution.
- **IDs liés :** E2E-04, E2E-05, SC-05, TASK-06.
- **Propriétaire proposé :** `dev-backend` / `dev-frontend` et `qa-validator` selon les lots autorisés ; vérification CRM et éventuel nettoyage par un humain.
- **État :** À faire — aucun scénario serveur supplémentaire exécuté ; faisabilité du refus réel et preuves restent à établir. La gate globale de TASK-06 reste ouverte.

#### Préparation E2E-04 — réponse absente

- **Objectif :** vérifier le refus par le serveur d'un formulaire envoyé sans réponse anti-robot, avec l'antiforgery actif.
- **Périmètre :** modification de `Misa.PortailAnonyme.Web/tests/anti-robot.spec.ts` et de la présente carte uniquement ; aucune exécution ni modification de configuration.
- **Entrées :** E2E-04, TASK-06e et parcours existant du formulaire.
- **Scénario proposé :** ouvrir le formulaire de l'application locale reliée au CRM Unitaire de test confirmé par l'utilisateur ; soumettre une seule requête POST directement au serveur sans le champ de réponse anti-robot ; vérifier le message de refus serveur, puis faire vérifier par un humain l'absence de demande créée dans le CRM de test. L'absence de confirmation seule n'est pas une preuve de non-création.
- **Garde-fous attendus :** test désactivé par défaut et activé seulement sur demande explicite ; aucun retry automatique ; données fictives ; aucune valeur sensible dans les sorties. Avant exécution, confirmer l'instance et les modalités de vérification et de traitement humain d'une éventuelle demande créée. Un défaut peut entraîner une création CRM malgré le résultat attendu.
- **Résultat attendu :** scénario E2E-04 ajouté et désactivé par défaut ; activation et exécution ultérieures soumises à une autorisation distincte.
- **Validation :** diagnostics statiques uniquement dans ce lot ; aucune preuve d'exécution ou rouge/verte présumée. Le résultat réel et la vérification CRM restent à obtenir séparément.
- **Propriétaire :** `dev-frontend` ; vérification CRM par un humain lors d'une exécution ultérieure autorisée.
- **Validation de cadrage :** Validée — accord explicite de l'utilisateur du 2026-12-02 pour modifier les deux fichiers annoncés et préparer le scénario sans exécution.
- **État :** À valider — scénario préparé le 2026-12-02, désactivé inconditionnellement et sans retry ; trace, capture et vidéo désactivées. Le POST direct prévu conserve l'antiforgery, retire le champ de réponse configuré et vérifie la zone d'erreur serveur. Diagnostic statique de l'éditeur sans erreur sur le test. Aucun test, serveur ni POST exécuté dans ce lot ; la preuve du refus serveur, la validation rouge/verte et la vérification CRM indépendante restent à obtenir. Une activation et une exécution nécessitent une autorisation distincte et la confirmation préalable de l'instance Unitaire et de son CRM.

  **Tentatives autorisées du 2026-12-02 :** l'utilisateur confirme utiliser un CRM Unitaire depuis son poste et précise la cible locale. Le premier lancement a été arrêté avant exécution car l'origine configurée pour Playwright ne correspondait pas à l'origine locale attendue. Le second a été arrêté avant exécution : une redirection de la navigation initiale pourrait changer l'origine avant le POST ; aucune redirection effective n'a été constatée. Aucun test ni POST exécuté ; le `skip` inconditionnel a été rétabli. Le besoin d'un garde-fou de destination a été identifié.

  **Garde-fou préparé :** après accord de l'utilisateur, le test vérifie l'origine locale attendue avant le POST et limite les POST interceptés à une seule soumission identifiée. Le scénario reste désactivé ; diagnostic statique sans erreur, aucun test ni POST exécuté. L'efficacité à l'exécution et la vérification CRM restent à valider.

  **Exécution ciblée du 2026-12-02 :** après confirmation du poste local et du CRM Unitaire de test et autorisation explicite, une seule exécution Chromium a donné 1 test réussi, 0 échec et 0 scénario ignoré, avec un worker et sans retry, trace, capture ni vidéo. Le test a observé l'erreur anti-robot serveur attendue après la soumission directe ; le `skip` inconditionnel a ensuite été rétabli. La vérification humaine indépendante du CRM était alors en attente ; son résultat est indiqué ci-dessous.

  **Vérification CRM :** l'utilisateur confirme le 2026-12-02 qu'aucune demande n'a été créée dans le CRM Unitaire après cet essai. La preuve rouge/verte complète et la gate globale de TASK-06 restent ouvertes.

#### Préparation E2E-05 — réponse non vide candidate au refus

- **Objectif :** préparer un test de soumission directe avec une réponse synthétique non vide candidate à un refus Cloudflare.
- **Périmètre :** modification de `Misa.PortailAnonyme.Web/tests/anti-robot.spec.ts` et de la présente carte uniquement ; aucune exécution, aucun POST et aucune modification de configuration.
- **Entrées :** E2E-05, SC-05, TASK-06e et garde-fous du scénario E2E-04.
- **Résultat attendu :** scénario désactivé inconditionnellement et sans retry, limitant la soumission à l'origine locale autorisée et à un POST identifié, avec antiforgery et données fictives ; contrôle du message serveur sans exposer de réponse sensible. Le refus réel par `siteverify` n'est pas présumé : un message de refus seul ne prouve pas que Cloudflare a répondu `success = false`.
- **Validation :** diagnostics statiques uniquement. Une future exécution requiert une autorisation distincte, la confirmation de l'instance et du CRM Unitaire, ainsi qu'une vérification humaine indépendante du journal de refus Cloudflare et de l'absence de création CRM, sans transmettre de données sensibles. La réponse candidate peut ne pas produire le refus attendu ; une demande fictive et des traitements associés restent possibles.
- **Validation de cadrage :** Validée — accord explicite de l'utilisateur du 2026-12-02 pour préparer ce scénario dans les deux fichiers annoncés, sans exécution ni POST ; TASK-00 est validée.
- **Propriétaire :** `dev-frontend` ; constat du journal et vérification CRM par un humain lors d'un éventuel essai ultérieur.
- **État :** À valider — scénario préparé le 2026-12-02, désactivé inconditionnellement et sans retry ; trace, capture et vidéo désactivées. Le test exige la clé de site publique P1, vérifie l'origine locale et l'action, conserve l'antiforgery et limite les POST à une soumission directe identifiée. Il utilise une réponse synthétique non vide et vérifie une alerte distincte du message d'indisponibilité, dont la présence est obligatoire. Diagnostic statique du test sans erreur ; aucun test, POST ni serveur exécuté dans ce lot. Le message seul ne prouve pas un refus Cloudflare : la preuve rouge/verte, le résultat de `siteverify`, la vérification CRM et la gate globale de TASK-06 restent ouverts.

  **Essai unique du 2026-12-02 :** après confirmation et autorisation de l'utilisateur, une exécution Chromium ciblée, avec un worker et sans retry, s'est soldée par un échec avant la soumission : la précondition combinée d'origine locale ou de profil P1 n'était pas satisfaite. Le contrôle ne permet pas de déterminer laquelle des deux conditions a échoué. Aucun POST direct E2E-05 n'a été envoyé ; aucun refus Cloudflare ni résultat CRM ne peut être déduit de cet essai. La désactivation inconditionnelle a été rétablie. Playwright a généré un contexte d'erreur susceptible de contenir des données de page ; il n'a pas été consulté. Tout diagnostic complémentaire ou nouvel essai exige une autorisation distincte.

  **Nouvelle tentative autorisée du 2026-12-02 :** après confirmation de P1, du redémarrage, de la cible locale et du CRM Unitaire, le lancement a échoué dès la commande de changement de répertoire PowerShell (`Push-Location` non reconnu). Aucun résultat Playwright ni preuve d'un POST n'a été obtenu. La désactivation inconditionnelle d'E2E-05 a été rétablie ; le refus Cloudflare et la vérification CRM restent à valider.

  **Exécution ultérieure et constat CRM du 2026-12-02 :** après une nouvelle autorisation, Playwright a annoncé le démarrage d'un test E2E-05, sans fournir de résultat final dans la sortie disponible. Le `skip` inconditionnel a été rétabli. L'utilisateur rapporte qu'une demande a été créée dans le CRM Unitaire et confirme que ses données fictives et son heure correspondent à cet essai ; ce constat renforce le lien avec E2E-05 sans établir à lui seul la cause technique. Le résultat de `siteverify`, l'exécution effective du filtre et le bilan Playwright restent inconnus. Le test vérifie l'alerte après le POST : ses assertions ne peuvent pas empêcher une création CRM si la soumission est acceptée. Ne pas relancer sur ce CRM avant d'avoir sécurisé l'essai et obtenu une nouvelle autorisation ; la demande et les éventuels traitements associés relèvent de la procédure humaine prévue. Aucun refus réel Cloudflare ni succès de TASK-06 n'est démontré.

  **Relance sur CRM Unitaire du 2026-12-02 :** après confirmation de la cible et acceptation explicite du risque par l'utilisateur, une exécution Chromium ciblée, avec un worker et sans retry, a échoué après la soumission : le message d'indisponibilité était absent ou vide dans le conteneur de réponse. Le `skip` inconditionnel a été rétabli. L'utilisateur confirme qu'une demande a été créée et indique avoir démarré l'application avec P1. Le statut HTTP, le résultat de `siteverify` et la cause de la création restent inconnus ; l'échec ne démontre pas un refus Cloudflare. Un contexte d'erreur Playwright a été généré sans être consulté. Le traitement de la demande relève de la procédure humaine prévue et aucune nouvelle soumission n'est autorisée par cet essai.

#### Préparation d'un test d'intégration isolé

- **Objectif :** préparer un test du filtre et de la page avec Cloudflare simulé et envoi CRM remplacé par un faux instrumenté, sans accès CRM réel.
- **Périmètre :** présente carte et, si la faisabilité est établie, un test désactivé dans le projet de tests Web. Aucune modification de configuration, de projet ou de code de production ; aucun test, serveur ni POST dans ce lot.
- **Entrées :** E2E-05, SC-05, points d'injection de `IVerificationAntiRobot` et `IEnvoiDemandeInformationGenerale`, et constat CRM ci-dessus.
- **Résultat attendu :** refus et indisponibilité vérifient chacun zéro appel au faux CRM ; un cas valide vérifie que le faux est effectivement appelé. L'antiforgery et le filtre restent actifs. L'isolation effective du CRM et l'absence d'autres accès externes doivent être établies avant toute soumission. Une réponse Cloudflare simulée ne prouve pas un refus réel par `siteverify`.
- **Validation :** diagnostics statiques de tout fichier préparé ; exécution ultérieure et accès réseau soumis à une autorisation distincte après preuve d'isolation. Si une dépendance est nécessaire mais non disponible, arrêter sans modifier les fichiers de projet.
- **Validation de cadrage :** Validée — accord explicite de l'utilisateur du 2026-12-02 pour cette préparation sans exécution, avec arrêt si une dépendance manque ; TASK-00 est validée.
- **Propriétaire :** `dev-backend` ; validation ultérieure par `qa-validator`.
- **État :** Bloqué — le projet de tests Web ne déclare pas de référence directe à `Microsoft.AspNetCore.Mvc.Testing` ou `Microsoft.AspNetCore.TestHost` ; leur disponibilité transitive n'est pas établie. La recherche de ces assemblages dans les sorties n'a retourné aucun résultat et ne prouve pas leur absence définitive. L'hébergement, la neutralisation des dépendances de démarrage et l'isolation réseau restent à établir avant création du test. Aucun test, serveur ni POST exécuté ; aucun fichier de code ou de projet modifié dans ce lot.

## TASK-07 — Configuration et secrets *(humain / Plateforme — interdit aux agents)*

- **Objectif :**
  - section `AntiRobot` par environnement (`SiteKey`, `NomSecret`, `HostnamesAutorises`) ;
  - ~~secrets de test dans le Key Vault DEV~~ — retiré le 2026-11-30 (option 2 : secret public fourni par le code en mode test) ;
  - `localhost` dans `HostnamesAutorises` de `appsettings.Development.json` et dans le widget Cloudflare legacy partagé ;
  - widget *Managed* réel et vrai secret pour Test, Acceptation et Production ;
  - profils de lancement locaux si retenus ; pour le profil « hote DEV » : entrée `hosts` vers `127.0.0.1` et certificat valide pour `misa-dev-9b-internet-iac.lautorite-dev.ca` (Q-08) ;
  - variables du pipeline.
- **Exigences à transmettre à la story de mise en production (backlog, numéro à préciser) :**
  1. `ASPNETCORE_ENVIRONMENT` fixé explicitement dans chaque environnement ; DEV = `Unitaire` (sinon démarrage en `Production` et refus des clés de test) ;
  2. preuve : `/CacheProbe` répond sur le portail déployé en DEV (Q-04/Q-09) ;
  3. sortie HTTPS 443 vers `challenges.cloudflare.com` depuis chaque serveur (HYP-03) ;
  4. un widget Cloudflare *Managed* par environnement réel, avec ses noms d'hôte ;
  5. `SiteKey` et `NomSecret` communs (`appsettings.json`) : clé et secret du portail legacy, réutilisés en lecture seule, même nom de secret dans le coffre de chaque environnement ; `HostnamesAutorises` par environnement, déclarés aussi dans le widget legacy (10 noms d'hôte au maximum) ; après rotation, mettre à jour chaque coffre et redémarrer chaque application ;
  6. clés de test interdites dans `Fonctionnel`, `Partenaire`, `Acceptation`, `PreProduction` et `Production` (INV-03) ;
  7. si le profil « hote DEV » est utilisé avec une vraie clé, `misa-dev-9b-internet-iac.lautorite-dev.ca` déclaré dans le widget (sans effet avec les clés de test).
- **Périmètre :** fichiers de configuration, Key Vault, tableau de bord Cloudflare, fichier `hosts` et certificats du poste, pipeline. **Aucun agent.**
- **Entrées :** annexe A.4 ; décisions Q-02, Q-03, Q-04, Q-07, Q-08, Q-09.
- **Résultat attendu :** l'application démarre sur le poste et en DEV avec le profil prévu ; le validateur d'options passe.
- **Validation :** démarrage réussi ; E2E-01 vert.
- **Validation de cadrage :** À valider
- **IDs liés :** AC-06, AC-07, AC-10, UC-04, INV-02, INV-03.
- **Propriétaire :** Plateforme / Sécurité.
- **Dépendances :** TASK-00.
- **État :** En cours — 2026-11-30 : section `AntiRobot` ajoutée par l'utilisateur dans `appsettings.Development.json` du poste (`SiteKey` de test P1, `NomSecret` distinct ; contenu non lu par l'agent). Correctif CA1001 (`IDisposable`) appliqué par l'utilisateur dans `KeyVaultTurnstileSecretProvider`. Mise à jour 2026-11-30 : `SiteKey` et `NomSecret` réels (legacy) placés par l'utilisateur dans `appsettings.json` (contenu non lu par l'agent) ; plus aucun secret de test à créer (option 2). Restent : `localhost` dans `appsettings.Development.json` et dans le widget Cloudflare, configuration des autres environnements.

## TASK-08 — Vérification et revue

- **Objectif :**
  - `qa-validator` : erreurs, tests unitaires, Playwright ;
  - `reviewer` : cohérence entre la spécification et le code ;
  - `security` : secret, journaux, INV-04, INV-05 ;
  - **test manuel AC-08** avec la vraie clé en Test ou Acceptation : soumission acceptée, puis refus constaté si l'action ou le nom d'hôte ne correspond pas (résultat consigné sans jeton ni secret).
- **Périmètre :** lecture et exécution uniquement.
- **Entrées :** [traceability.md](traceability.md).
- **Résultat attendu :** chaque AC, SC, BR et INV a une preuve ; aucun statut `À valider`, `Bloqué` ou `Échoué`.
- **Validation :** gate de sortie de la matrice cochée.
- **Validation de cadrage :** À valider
- **IDs liés :** tous.
- **Propriétaire :** `qa-validator`, `reviewer`, `security`.
- **Dépendances :** TASK-06.
- **État :** À faire

## TASK-09 — Reftexts CRM *(équipe fonctionnelle)*

- **Objectif :** créer les textes FR/EN (annexe A.6) au CRM, puis remplacer les codes `RTMP` temporaires.
- **Périmètre :** Dictionnaire CRM ; puis `AntiRobotTextCodes.cs` et `MockFoundationTranslationApiClient.cs`.
- **Entrées :** Q-05.
- **Résultat attendu :** codes définitifs disponibles dans chaque environnement **avant** la bascule (sinon `InMemoryTranslationCatalog` refuse de démarrer).
- **Validation :** démarrage réussi ; textes affichés FR/EN.
- **Validation de cadrage :** À valider
- **IDs liés :** AC-03, AC-04, AC-05, AC-11.
- **Propriétaire :** équipe fonctionnelle CRM, puis `dev-backend`.
- **Dépendances :** TASK-03.
- **État :** À faire

## TASK-10 — Durcissement *(décision séparée, hors périmètre de cette SPEC)*

- **Objectif :** limitation de débit (`AddRateLimiter`, `ForwardedHeaders`) et CSP (`script-src` / `frame-src https://challenges.cloudflare.com`).
- **Périmètre :** à définir dans une SPEC dédiée.
- **Validation de cadrage :** À valider
- **État :** À faire

## TASK-11 — Mémoire et capitalisation

- **Objectif :**
  - consigner la décision « option A » dans la proposition d'architecture (§12) ;
  - documenter le pattern « anti-robot réutilisable » ;
  - mettre à jour le statut de cette SPEC.
- **Périmètre :** `projects/Scp.PortailAnonyme/` uniquement.
- **Propriétaire :** `memory-curator`.
- **Dépendances :** TASK-08.
- **Validation de cadrage :** À valider
- **État :** À faire

## TASK-12 — Résolution de la clé de site par le Key Vault (TDD)

> **Mise à jour 2026-12-01 :** l'utilisateur indique « task12 est ok ». L'état daté du 2026-11-30 ci-dessous est historique. Le détail du contrôle PRV-12-03 reste à consigner avant la clôture formelle ; la validation en DEV d'AC-13 reste dépendante du déploiement.

- **Objectif :** utiliser les vraies clés sur `localhost` et `misa-dev-9b-internet-iac.lautorite-dev.ca` sans modifier la configuration, en gardant les clés de test pour les tests (BR-11).
  - `ICleSiteAntiRobotProvider` et `CleSiteAntiRobotProvider` : clé Cloudflare (`0x`/`1x`/`2x`/`3x`) rendue telle quelle ; sinon lecture du secret nommé via le `SecretClient` existant, cache après succès, aucun cache après échec ;
  - enregistrement dans `AddInfrastructure()` ;
  - `AntiRobotTagHelper` asynchrone : clé résolue ; en cas d'échec (`RequestFailedException`, `AuthenticationFailedException`), `data-sitekey` absent et RTMP054 dans la zone `role="status"`.
- **Périmètre :**
  - `Misa.PortailAnonyme.Infrastructure/AntiRobot/ICleSiteAntiRobotProvider.cs`, `CleSiteAntiRobotProvider.cs` (nouveaux ; noms sans « Secret » pour éviter l'exclusion de contenu) ;
  - `Misa.PortailAnonyme.Infrastructure/DependencyInjection.cs` ;
  - `Misa.PortailAnonyme.Web/TagHelpers/AntiRobotTagHelper.cs` ;
  - `Misa.PortailAnonyme.Web.Tests/AntiRobot/CleSiteAntiRobotProviderTests.cs` (nouveau), `DependencyInjectionTests` (enregistrement), `Web.Tests/TagHelpers/AntiRobotTagHelperTests.cs`.
  - Exclus : configuration, `.csproj`, fichiers `*Secret*` exclus, `anti-robot.ts` (inchangé : sans `data-sitekey`, le script ne s'initialise pas).
- **Entrées :** BR-11, SC-13, AC-13 ; INV-02, INV-03 ; constat du 2026-11-30.
- **Résultat attendu :** tests verts :
  - clé réelle (`0x…`) et clé de test (`1x…`) rendues sans appel au Key Vault ;
  - nom de secret → valeur lue, un seul appel pour plusieurs rendus ;
  - échec Azure → exception propagée, pas de cache, nouvel appel au rendu suivant ;
  - tag helper : `data-sitekey` = clé résolue ; échec → `data-sitekey` absent et RTMP054 dans la zone `role="status"` ;
  - enregistrement DI du fournisseur ;
  - ni la clé ni le nom du secret dans les journaux ;
  - tests existants toujours verts.
- **Validation :** `dotnet test Misa.PortailAnonyme.Web.Tests` (preuve rouge PRV-12-01, preuve verte PRV-12-02) ; contrôle visuel avec les vraies clés sur `localhost` (PRV-12-03).
- **Validation de cadrage :** Validée (2026-11-30, « ok » utilisateur, option B2). Accord explicite requis entre la phase rouge et la phase verte.
- **IDs liés :** BR-11, SC-13, AC-13, AC-01, AC-06, INV-02.
- **Propriétaire :** `dev-backend`.
- **Dépendances :** TASK-04. Hors agent (TASK-07) : `localhost` et le nom d'hôte DEV dans le widget Cloudflare et dans `HostnamesAutorises` ; droit de lecture du secret pour le compte du poste et l'identité de l'application.
- **État :** À valider (2026-11-30) — PRV-12-01 (rouge : 246 tests, 43 échecs attendus) et PRV-12-02 (verte : 246/246) acquises ; implémentation : cache `SemaphoreSlim` + double vérification, journaux limités au type d'exception et au statut HTTP, préfixe sensible à la casse, mode test inchangé. Reste PRV-12-03 (contrôle visuel avec les vraies clés sur `localhost`).

## TASK-13 — Omission de l'adresse IP dans la vérification Turnstile

- **Objectif :** supprimer le passage et le traitement de l'adresse IP du visiteur dans le flux de vérification Turnstile.
- **Périmètre :**
  - `Misa.PortailAnonyme.Application/AntiRobot/IVerificationAntiRobot.cs` ;
  - `Misa.PortailAnonyme.Web/AntiRobot/VerifierAntiRobotFilter.cs` ;
  - `Misa.PortailAnonyme.Infrastructure/AntiRobot/TurnstileVerificationAntiRobot.cs` ;
  - tests anti-robot associés dans `Misa.PortailAnonyme.Web.Tests/AntiRobot/`, incluant `ContextePageAntiRobot.cs` ;
  - sections BR-08/BR-12, SC-14 et AC-14 de la spécification, et la présente carte ainsi que sa traçabilité.
- **Entrées :** décision utilisateur du 2026-12-02 ; `remoteip` est facultatif selon la documentation Cloudflare.
- **Résultat attendu :** le contrat et le filtre ne transportent plus l'IP ; l'implémentation ne contient plus le champ `remoteip` ni les helpers de classification IPv4/IPv6 ; le formulaire `siteverify` conserve `secret`, `response` et `idempotency_key` ; la validation existante du jeton, du nom d'hôte et de l'action demeure inchangée.
- **Validation :** tests unitaires ciblés des trois fichiers de tests concernés et diagnostics C# ; aucun appel réseau à Cloudflare, aucun test E2E/POST.
- **Validation de cadrage :** Validée — confirmation utilisateur « ok » du 2026-12-02 pour le périmètre annoncé ; routage `scp-portail-anonyme`, exclusions, `memory.root` et `memory_exclusions` vérifiés avant cette carte.
- **IDs liés :** BR-12, SC-14, AC-14, BR-03, BR-09, BR-10, INV-01, INV-05.
- **Propriétaire :** `dev-backend` ; validation ciblée par `qa-validator`.
- **Dépendances :** TASK-00 (cadrage validé).
- **État :** Réussi avec dérogation TDD — PRV-13-01 obtenue le 2026-12-02 : 88 tests ciblés réussis, 0 échec ; diagnostics C# sans erreur. La première tentative avait échoué au build avant le lancement des tests ; après le build de l'utilisateur, la relance est verte. Le code cible était déjà présent avant cette validation : aucune preuve rouge TDD n'a été obtenue. L'utilisateur accepte explicitement le 2026-12-02 de clôturer la TASK sur la preuve verte, avec cette dérogation documentée ; aucune preuve rouge historique n'est revendiquée.
