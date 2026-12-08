# SPEC-20261204-antirobot-feedback-accessibility-docs

- **État :** Brouillon
- **Mode :** complet
- **Projet :** `scp-portail-anonyme`
- **Propriétaire :** équipe Portail Anonyme (à confirmer)
- **Date :** 2026-12-04

## Contexte et objectif

Le composant Turnstile du formulaire public doit conserver le refus serveur fail-closed et présenter un seul message applicatif : « Veuillez compléter la vérification anti-robot pour envoyer votre demande. » La revue précédente a relevé un risque d’annonce insuffisante du message aux lecteurs d’écran, une couverture de test navigateur à confirmer, une documentation de tests obsolète et des diagnostics TypeScript insuffisants pour les tests Playwright.

## Faits et hypothèses

- **Confirmé :** les erreurs serveur anti-robot utilisent le code RTMP052 et le texte français exact indiqué ci-dessus; le message anglais correspondant est « Please complete the anti-robot verification to submit your request. ».
- **Confirmé :** l’absence de jeton bloque l’envoi côté client; tout résultat serveur non valide reste refusé.
- **Confirmé :** les tests .NET ont réussi (265 tests); les scénarios Playwright précédents n’ont pas atteint l’application, en raison d’un refus de connexion.
- **Confirmé :** le Tag Helper rend déjà le message dans une région `aria-live="polite"`; les tests vérifient l’attribut et l’absence de `role="alert"`/`role="status"`.
- **Confirmé :** le test Playwright stub local vérifie déjà que le callback efface le message sans nouvelle soumission ni POST.
- **Décision d’architecture :** conserver les deux `tsconfig.json`; le projet dédié aux tests inclut `tests/**/*.ts` et hérite des options strictes. Ne pas modifier les configurations TypeScript. Ajouter une commande dédiée qui vérifie les sources et tests avec `tsc --noEmit`.
- **À valider :** la région live répond au besoin d’annonce sans répétition dans les technologies d’assistance cibles; aucune revue avec lecteur d’écran n’a encore été réalisée.

## Vocabulaire

| Terme | Définition | Statut |
| --- | --- | --- |
| Jeton valide | Réponse Turnstile acceptée par le vérificateur serveur | Confirmé |
| Feedback anti-robot | Message de validation affiché à côté du widget | Confirmé |
| Refus fail-closed | Toute vérification absente, invalide ou indisponible bloque le gestionnaire protégé | Confirmé |

## Use cases

### UC-001 — Soumission sans jeton

- **Acteur :** personne utilisant le formulaire public.
- **Déclencheur :** soumission sans jeton Turnstile valide.
- **Préconditions :** le formulaire contient le composant anti-robot.
- **Flux nominal :** le navigateur bloque l’envoi, affiche le message de champ obligatoire, l’annonce de façon accessible et place le focus conformément au choix validé.
- **Postconditions :** aucune soumission métier n’est effectuée; le message reste visible jusqu’à correction.

### UC-002 — Jeton obtenu après un refus client

- **Acteur :** personne complétant le défi Turnstile.
- **Déclencheur :** callback de réussite du widget après l’affichage du message.
- **Postconditions :** le message de validation est effacé; aucun envoi automatique n’est déclenché.

### UC-003 — Réponse serveur non valide

- **Acteur :** serveur du formulaire.
- **Déclencheur :** jeton absent ou vérification refusée/indisponible.
- **Postconditions :** le gestionnaire métier n’est pas exécuté; ModelState expose le même message et les données déjà saisies sont conservées.

## Règles et invariants

- **BR-001 :** tous les échecs de vérification demeurent bloquants; aucun code client ne peut autoriser un jeton refusé par le serveur.
- **BR-002 :** un seul texte applicatif est utilisé pour les erreurs de champ : RTMP052, sans réintroduire les anciens messages distincts.
- **INV-001 :** aucun jeton n’est synthétisé, accepté depuis une source autre que le widget attendu, ni soumis automatiquement après un callback.
- **INV-002 :** les textes insérés dans le HTML demeurent encodés.
- **INV-003 :** les tests E2E qui envoient un POST métier ne sont pas exécutés sans autorisation et validation d’environnement distinctes.

## Scénarios Given / When / Then

### SC-001 — Envoi bloqué et annoncé

- **Given** un formulaire chargé avec le widget anti-robot et sans jeton valide
- **When** la personne soumet le formulaire
- **Then** l’envoi est annulé, le message exact est visible et il est annoncé de manière accessible sans doublon
- **And** aucun POST métier n’est effectué.

### SC-002 — Réussite du widget

- **Given** le message de validation est visible après un envoi bloqué
- **When** Turnstile fournit un jeton valide via son callback
- **Then** le message est effacé
- **And** aucun envoi automatique ne se produit.

### SC-003 — Refus serveur

- **Given** les champs applicatifs sont valides et le jeton est absent ou invalide
- **When** le serveur vérifie la soumission
- **Then** la page est réaffichée avec le message RTMP052
- **And** le gestionnaire métier n’est pas exécuté.

### SC-004 — Diagnostics et documentation

- **Given** le projet dispose de tests Playwright
- **When** les sources et tests TypeScript sont vérifiés
- **Then** les sources d’assets et les tests ont des configurations de type cohérentes
- **And** le README décrit correctement les projets et commandes de test ainsi que la base URL Playwright.

## Critères d’acceptation

| ID | Critère observable | Priorité | Preuve attendue | État |
| --- | --- | --- | --- | --- |
| AC-001 | Sans jeton, le navigateur bloque l’envoi et expose le texte exact du champ | Must | Test client non-POST | Bloqué : l’instance active rend un ancien markup et le test échoue dans son prérequis `aria-live` |
| AC-002 | Le message est perceptible par lecteur d’écran sans annonce double et conserve une navigation clavier claire | Must | Revue accessibilité + test ciblé | À valider : pas de revue avec lecteur d’écran |
| AC-003 | Après callback de réussite, le message disparaît sans soumission automatique | Must | Test unitaire client ou Playwright non-POST | Bloqué : le test callback est interrompu par le prérequis `aria-live` absent du serveur actif |
| AC-004 | Tout résultat serveur non valide reste fail-closed et donne le même message; le gestionnaire métier n’est pas appelé | Must | Tests .NET ciblés | Réussi : Web.Tests, 260/260, sans recompilation |
| AC-005 | Les textes restent encodés et les anciens messages distincts ne sont pas réintroduits | Must | Tests Tag Helper/catalogue + recherche ciblée | À valider : assertions mises à jour; tests post-changement bloqués par le verrou Web |
| AC-006 | Le README décrit les projets de tests réels et les paramètres de lancement Playwright sans ambiguïté | Should | Relecture du README et comparaison aux fichiers de test/config autorisés | Réussi : README relu; trois projets .NET et URLs vérifiés |
| AC-007 | Les tests TypeScript Playwright reçoivent des diagnostics d’éditeur fiables, sans changer l’inclusion Vite des assets | Should | Vérification TypeScript dédiée + build Vite | À valider : `npm run typecheck` n’a signalé aucune erreur; build Vite non relancé |
| AC-008 | La suite .NET réussit; les Playwright non-POST sont exécutés seulement avec l’application locale disponible | Must | Résultats de commandes nommées | Bloqué : build solution empêché par les assemblys verrouillées; Playwright touche l’instance ancienne |

## Hors périmètre

- Modifier les règles de vérification, les secrets, les paramètres Turnstile ou toute configuration sensible.
- Lancer les scénarios E2E-04/E2E-05 ou tout autre test envoyant un POST métier.
- Modifier les composants legacy, les pipelines, les fichiers de projet ou les règles d’architecture sans examen et autorisation spécifiques.
- Modifier `tsconfig.json` avant l’avis de l’architecte.

## Fichiers et symboles pressentis

- `Misa.PortailAnonyme.Web/TagHelpers/AntiRobotTagHelper.cs` — rendu/attributs accessibles du message.
- `Misa.PortailAnonyme.Web/Assets/ts/components/anti-robot.ts` — état du message lors du submit et du callback Turnstile.
- `Misa.PortailAnonyme.Web.Tests/TagHelpers/AntiRobotTagHelperTests.cs` — rendu/encodage/accessibilité.
- `Misa.PortailAnonyme.Web/tests/anti-robot.spec.ts` — scénarios navigateur non-POST et refus serveur existants; aucun POST ne sera exécuté dans cette tâche.
- `Misa.PortailAnonyme.Web/README.md` — documentation des projets et tests.
- `Misa.PortailAnonyme.Web/tsconfig.json` — conservé après revue architecturale; aucun changement requis.

## Statut de cadrage

La portée générale a été autorisée par l’utilisateur le 2026-12-04. La revue architecturale confirme la séparation TypeScript actuelle et recommande un script de vérification sans changement de tsconfig. Le rendu `aria-live` et le test de callback existaient déjà. L’instance locale utilise un assemblage ancien; AC-001/003/008 restent bloqués jusqu’à l’arrêt/reconstruction/redémarrage autorisés de l’application. La vérification avec lecteur d’écran reste à valider.
