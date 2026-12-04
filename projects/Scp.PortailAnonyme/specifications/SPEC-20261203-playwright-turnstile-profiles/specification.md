# SPEC-20261203-playwright-turnstile-profiles

- **État :** En cours — preuves partielles; les critères et tâches ouverts restent détaillés dans `tasks.md` et `traceability.md`.
- **Projet :** Scp.PortailAnonyme
- **Mode :** Complet
- **Date :** 2026-12-03

## Contexte et objectif

Permettre à Playwright de sélectionner, pour chaque scénario, un profil public Cloudflare Turnstile et d’afficher le widget correspondant sans redémarrer l’application entre les scénarios. Les cinq clés publiques et comportements attendus sont déjà décrits dans le README du portail.

Le choix par requête concerne exclusivement la clé publique rendue au widget, en environnement `Development`, lorsque le mode de vérification de test est déjà actif au démarrage. Il ne change ni le mode de vérification ni le secret côté serveur.

Les tests E2E-04 et E2E-05 sont des POST directs de contrôle (sans jeton, puis avec jeton trop long) et doivent être refusés côté serveur avant le traitement métier. Ils sont inclus sans flag dans la suite Playwright, pour l’instance locale `Development` qui est toujours reliée au CRM `Unitaire` selon la confirmation utilisateur du 2026-12-03. Les scénarios vérifient l’origine loopback et le profil `VisibleSuccess` avant tout POST. E2E-05 dépasse la longueur maximale du jeton et doit être rejeté avant `siteverify`. Les données sont synthétiques et identifiables; une régression peut créer un enregistrement à nettoyer.

## Faits et points à valider

- **Confirmé :** le Tag Helper obtient actuellement une clé de site via `ICleSiteAntiRobotProvider`.
- **Confirmé :** le mode de vérification serveur est dérivé des options `SiteKey` au démarrage.
- **Confirmé :** la spécification `SPEC-20261127-antirobot-turnstile-formulaires` définit `INV-04`, qui interdit tout changement de profil par requête.
- **Décision confirmée le 2026-12-03 :** autoriser une exception strictement réservée à `Development`, portant uniquement sur la clé publique rendue au widget et sélectionnée parmi une liste fermée de profils; le mode test doit déjà être actif au démarrage.
- **Décision confirmée le 2026-12-03 :** E2E-04 et E2E-05 sont inclus sans flag lorsqu’ils ciblent l’instance locale `Development`, toujours reliée au CRM `Unitaire` selon l’utilisateur. Aucune configuration ne sera lue ou modifiée par ce travail.
- **Précondition d’exécution :** utiliser l’instance locale `Development` du projet; le garde Playwright exige une origine loopback et le sitekey `VisibleSuccess` avant tout POST, mais n’inspecte pas la cible CRM.

## Décision de conception

Playwright transmet l’identifiant descriptif du profil dans l’en-tête `X-Turnstile-Test-Profile`. Les valeurs admises sont uniquement celles du mapping fermé suivant :

| Profil | Clé publique du widget | Comportement Turnstile attendu |
|---|---|---|
| `VisibleSuccess` | `1x00000000000000000000AA` | Visible, succès |
| `VisibleFailure` | `2x00000000000000000000AB` | Visible, échec |
| `InvisibleSuccess` | `1x00000000000000000000BB` | Invisible, succès |
| `InvisibleFailure` | `2x00000000000000000000BB` | Invisible, échec |
| `InteractiveChallenge` | `3x00000000000000000000FF` | Défi interactif, validation manuelle |

La sélection s’applique uniquement lorsque les deux conditions suivantes sont remplies : l’environnement applicatif est `Development` et le mode de vérification de test est déjà actif au démarrage. Si l’une des conditions manque, l’en-tête est ignoré et le Tag Helper utilise le fournisseur existant. Un profil absent ou inconnu suit également le comportement existant. L’en-tête n’est ajouté qu’aux requêtes vers l’origine de l’application, jamais aux requêtes Cloudflare ou à une autre origine.

Dans tout environnement autre que `Development`, le `sitekey` demeure celui résolu depuis le coffre de cet environnement par le fournisseur existant; l’en-tête Playwright est ignoré. Il ne peut jamais sélectionner une clé libre, changer le secret ou le mode serveur, ni contourner la vérification.

## Use cases

### UC-01 — Sélectionner le profil du widget pour un scénario Playwright

- **Acteur :** suite Playwright.
- **Déclencheur :** ouverture d’une page protégée avec l’un des cinq identifiants descriptifs du mapping.
- **Préconditions :** application en `Development`; mode de vérification de test actif au démarrage.
- **Flux nominal :** Playwright envoie `X-Turnstile-Test-Profile`; le Tag Helper résout ce profil dans la liste fermée et rend la clé publique correspondante.
- **Alternatives :** profil absent/inconnu, mode test inactif ou environnement différent → fournisseur existant inchangé.
- **Postconditions :** seul le `data-sitekey` du widget peut varier; la vérification serveur reste inchangée.

### UC-02 — Vérifier le refus serveur E2E-04 et E2E-05 en Development

- **Acteur :** opérateur de la suite Playwright.
- **Déclencheur :** exécution des tests Playwright contre l’instance locale `Development`.
- **Préconditions :** mode test actif au démarrage; sitekey `VisibleSuccess` rendu; origine loopback; environnement Development relié au CRM Unitaire; données synthétiques.
- **Flux nominal :** E2E-04 envoie un POST sans jeton; E2E-05 envoie un jeton de plus de 2048 caractères. Les deux conservent l’antiforgery et vérifient l’erreur anti-robot rendue par le serveur.
- **Alternatives :** origine ou sitekey inattendu → arrêt avant POST; échec d’une assertion après POST → vérifier le CRM, car une régression peut avoir atteint le gestionnaire métier.
- **Postconditions :** le filtre refuse les deux demandes; le jeton trop long est rejeté sans appel à `siteverify`. Tout enregistrement synthétique éventuel est repérable par le marqueur E2E et doit être nettoyé.

## Règles métier et invariants

- **BR-01 — Liste fermée :** seuls les cinq identifiants descriptifs et leur mapping exact ci-dessus sont reconnus. Une valeur de requête n’est jamais interprétée comme une clé.
- **BR-02 — Clé hors Development :** hors de `Development`, le `sitekey` provient du coffre de l’environnement via le fournisseur existant; l’en-tête est ignoré.
- **BR-03 — Garde du mode test :** dans `Development`, le profil de requête n’est appliqué que si le mode test est déjà actif au démarrage; l’en-tête ne peut pas activer ce mode. Depuis le 2026-12-04 (décision confirmée par l’utilisateur), `ConfigurationAntiRobotDeveloppement.ImposerCleSiteDeTestEnDeveloppement` impose au démarrage, uniquement en `Development`, le sitekey de test `VisibleSuccess` (source de configuration en mémoire ajoutée en dernier), ce qui active le mode test; hors `Development`, la configuration est inchangée.
- **BR-04 — Cible des E2E à POST :** E2E-04 et E2E-05 sont inclus sans flag d’activation CRM et doivent être exécutés uniquement contre l’instance locale `Development`, reliée au CRM `Unitaire`.
- **BR-05 — Données E2E :** les POST de contrôle utilisent uniquement des données synthétiques, sans donnée personnelle réelle. E2E-04 envoie un jeton absent; E2E-05 un jeton supérieur à 2048 caractères. Le résultat attendu est un refus avant le gestionnaire métier et, pour E2E-05, avant `siteverify`; tout enregistrement éventuel est repérable et nettoyé.

- **INV-01 :** l’en-tête `X-Turnstile-Test-Profile` n’accepte que les cinq identifiants descriptifs de la liste fermée.
- **INV-02 :** la sélection par requête d’une clé publique de widget n’est effective qu’en `Development` et si le mode test est déjà actif au démarrage (imposé par le code en `Development` depuis le 2026-12-04, jamais par l’en-tête).
- **INV-03 :** hors de `Development`, la clé du widget est résolue par le fournisseur existant; l’en-tête est sans effet.
- **INV-04 :** l’en-tête ne modifie jamais le mode serveur, le secret de vérification, le mécanisme `siteverify` ou les règles d’acceptation/refus; il ne permet aucun contournement.
- **INV-05 :** seuls E2E-04 et E2E-05 envoient un POST vers le formulaire; les scénarios de widget n’en envoient aucun.
- **INV-06 :** E2E-04/-05 exigent une origine loopback et la clé de site `VisibleSuccess` avant tout POST. Chaque test ne peut transmettre qu’un POST vers le formulaire, avec antiforgery; la cible d’exécution est l’instance locale Development/CRM Unitaire.
- **INV-07 :** le défi du profil `InteractiveChallenge` reste manuel; aucun jeton, secret ou donnée réelle n’est inscrit dans les journaux ou la documentation.

## Scénarios Given/When/Then

- **SC-01 — Mapping fermé :** Given `Development` avec mode test actif, When Playwright demande chacun des cinq profils descriptifs, Then le widget rend exactement la clé publique définie dans le tableau et aucune autre valeur.
- **SC-02 — Profil absent/inconnu :** Given `Development`, When l’en-tête est absent ou contient une valeur inconnue, Then le fournisseur existant conserve son comportement et aucune valeur libre n’est rendue.
- **SC-03 — Mode test inactif :** Given `Development` avec mode réel au démarrage, When une requête fournit un profil, Then l’en-tête est ignoré et le fournisseur existant est utilisé sans changement du mode ou du secret.
- **SC-04 — Autres environnements :** Given un environnement autre que `Development`, When une requête contient l’en-tête, Then la clé résolue par le fournisseur existant est rendue et la requête ne change aucun état de vérification.
- **SC-05 — Périmètre de la suite :** Given la suite Playwright, When un scénario de widget s’exécute, Then il n’envoie aucun POST métier; E2E-04/-05 sont les seuls scénarios qui en envoient.
- **SC-06 — Refus E2E :** Given l’instance locale Development avec mode test actif et `VisibleSuccess` rendu, When E2E-04 envoie un jeton absent ou E2E-05 un jeton de plus de 2048 caractères, Then le serveur affiche l’erreur anti-robot et n’exécute pas le gestionnaire métier.
- **SC-07 — Précontrôle refusé :** Given une origine non locale ou un sitekey différent de `VisibleSuccess`, When E2E-04/-05 atteint son précontrôle, Then le test s’arrête avant tout POST.
- **SC-09 — Régression E2E :** Given l’un des POST de contrôle est accepté au-delà du filtre anti-robot, When le test observe la réponse, Then il échoue et signale le risque d’un enregistrement synthétique à nettoyer dans CRM Unitaire.
- **SC-08 — Défi interactif :** Given le profil `InteractiveChallenge`, When le widget présente le défi, Then la validation reste manuelle et Playwright ne tente pas d’automatiser sa résolution.

## Critères d’acceptation — à valider

- **AC-01 :** le mapping des cinq identifiants descriptifs rend exactement les clés publiques prévues lorsque `Development` et le mode test au démarrage sont tous deux actifs.
- **AC-02 :** profil absent/inconnu, ou mode test inactif : le fournisseur existant est utilisé et aucune valeur de requête arbitraire n’est rendue.
- **AC-03 :** hors de `Development`, la clé du widget est issue du coffre de l’environnement via le fournisseur existant et l’en-tête ne modifie ni le rendu, ni le mode ou le secret serveur.
- **AC-04 :** les scénarios de widget couvrent les profils visibles et invisibles sans POST; `InteractiveChallenge` reste une vérification manuelle.
- **AC-05 :** les scénarios widget n’envoient aucun POST; E2E-04/-05 sont intégrés à la suite sans flag CRM et vérifient l’origine loopback ainsi que le sitekey `VisibleSuccess` avant POST.
- **AC-06 :** sur l’instance locale Development/CRM Unitaire, E2E-04 (jeton absent) et E2E-05 (jeton supérieur à 2048 caractères) conservent l’antiforgery et reçoivent une erreur anti-robot avant le gestionnaire métier; E2E-05 ne déclenche pas `siteverify`.
- **AC-07 :** aucune configuration sensible n’est lue ou modifiée; aucun secret n’est ajouté au HTML, aux journaux ou à la documentation.

## Hors périmètre

- Modifier `appsettings*.json`, `launchSettings.json`, Key Vault ou tout secret.
- Changer le mode réel/test, le secret serveur, les contrôles `siteverify` ou les règles d’acceptation serveur.
- Envoyer un POST vers le formulaire depuis un scénario autre que E2E-04 ou E2E-05, ou exécuter les E2E contre une autre cible que l’instance locale Development/CRM Unitaire.
- Automatiser la résolution du défi interactif Cloudflare.

## Fichiers applicatifs proposés

- `Misa.PortailAnonyme.Infrastructure/AntiRobot/ClesTestTurnstile.cs`
- `Misa.PortailAnonyme.Web/TagHelpers/AntiRobotTagHelper.cs`
- `Misa.PortailAnonyme.Web.Tests/TagHelpers/AntiRobotTagHelperTests.cs`
- `Misa.PortailAnonyme.Web/tests/anti-robot.spec.ts`
- `Misa.PortailAnonyme.Web/README.md`

## Preuves attendues

- Tests unitaires ciblés de liste fermée, de détection d’environnement et de rendu du Tag Helper.
- Vérification TDD rouge puis verte pour le mapping, les gardes environnement/mode et les profils absent/inconnu.
- Vérification statique que l’en-tête ne choisit jamais une valeur libre et qu’il n’est appliqué qu’aux requêtes vers l’origine de l’application.
- Tests Playwright de widget sans POST; exécution uniquement contre une instance locale identifiée.
- E2E-04/-05 : preuve du blocage avant POST si l’origine ou le sitekey échoue, et du refus serveur des POST de contrôle. L’exécution cible l’instance locale Development/CRM `Unitaire`; un échec de refus peut créer un enregistrement synthétique à nettoyer.
- Défi interactif : validation manuelle, non automatisée.
