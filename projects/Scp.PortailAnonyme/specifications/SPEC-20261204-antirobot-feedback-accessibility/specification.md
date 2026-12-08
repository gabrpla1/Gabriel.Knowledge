# SPEC-20261204-antirobot-feedback-accessibility

- **État :** Brouillon
- **Mode :** complet
- **Domaine :** application — Portail anonyme
- **Contexte :** la revue anti-robot a relevé un risque d’annonce insuffisante de l’erreur aux lecteurs d’écran, des vérifications manquantes du retrait du message après réussite, un README obsolète sur les projets de tests et des diagnostics d’éditeur incomplets pour les tests Playwright.
- **Autorisation :** l’utilisateur a autorisé la création de cette SPEC et la mise en œuvre de ces améliorations le 4 décembre 2026. Aucune exécution de POST E2E métier n’est incluse.

## Vocabulaire

| Terme | Définition | Statut |
|---|---|---|
| Feedback anti-robot | Message de validation unique du champ : « Le champ Vérification anti-robot est obligatoire ». | Confirmé |
| Annonce dynamique | Information rendue perceptible aux technologies d’assistance lorsque le message apparaît ou disparaît. | Confirmé |
| Profil de test Turnstile | Profil local sélectionné par le mécanisme de test existant, sans changer les règles serveur. | Confirmé |

## Cas d’utilisation

### UC-001 — Envoyer le formulaire sans jeton
- **Acteur :** visiteur du portail.
- **Déclencheur :** soumission sans jeton Turnstile.
- **Préconditions :** formulaire rendu avec le composant anti-robot.
- **Flux nominal :** le client annule la soumission, affiche et annonce le message unique, puis place le focus sur le widget.
- **Postcondition :** aucune requête métier n’est transmise par la soumission client bloquée.
- **Alternative serveur :** un jeton absent ou invalide reçu au serveur reste refusé; le message est affiché dans le rendu du champ.

### UC-002 — Jeton obtenu après erreur client
- **Acteur :** visiteur du portail.
- **Déclencheur :** Turnstile émet un jeton après affichage de l’erreur.
- **Postcondition :** le texte d’erreur est effacé; l’envoi n’est jamais déclenché automatiquement.

### UC-003 — Maintenir les consignes du dépôt
- **Acteur :** développeur.
- **Déclencheur :** lecture des instructions du projet.
- **Postcondition :** le README distingue les tests .NET des tests Playwright et reflète leurs périmètres et URL locales.

## Règles et invariants

- **BR-001 — Message unique :** toute erreur affichée du champ anti-robot utilise le texte français validé ou sa traduction existante; aucun ancien message spécifique à une cause ne réapparaît.
- **INV-001 — Refus serveur :** toute vérification non valide reste bloquante et le gestionnaire métier ne s’exécute pas.
- **INV-002 — Sécurité du rendu :** le message serveur est encodé en HTML; aucune valeur sensible n’est rendue ou journalisée.
- **INV-003 — Pas de soumission automatique :** la réception tardive d’un jeton efface seulement l’erreur et ne soumet pas le formulaire.
- **BR-002 — Accessibilité :** l’apparition du message doit être annoncée sans ambiguïté aux technologies d’assistance; le mécanisme choisi est validé par revue et tests ciblés.
- **BR-003 — Tests :** les tests Playwright non-POST et les E2E avec POST métier sont documentés et distingués; les E2E POST ne sont pas exécutés dans cette tâche.

## Critères d’acceptation

| ID | Critère observable | Preuve attendue | Statut |
|---|---|---|---|
| AC-001 | Après une soumission client sans jeton, l’envoi est annulé, le message exact apparaît et est annoncé, le focus suit le comportement prévu. | Test Playwright non-POST ou preuve navigateur locale; aucune requête POST métier. | À vérifier |
| AC-002 | À la réception d’un jeton valide, le message précédent est effacé sans soumission automatique. | Test du callback ou scénario Playwright contrôlé. | À vérifier |
| AC-003 | Un refus serveur conserve le refus fail-closed et rend le même message encodé. | Tests unitaires Web ciblés et test d’encodage existant. | À vérifier |
| AC-004 | Le README décrit les projets de tests présents, les commandes appropriées et les URL Playwright de façon cohérente. | Revue des rubriques de structure, tests et lancement local. | À vérifier |
| AC-005 | Les tests Playwright ont des diagnostics TypeScript appropriés, sans élargir la compilation des sources de production. | `tsc` ciblé sur les tests et `npm run build`. Toute modification de configuration attend l’avis d’architecture. | À vérifier |
| AC-006 | Compilation .NET et tests .NET de la solution restent verts. | `dotnet test Misa.PortailAnonyme.sln --framework net10.0`. | À vérifier |

## TASK de cadrage

### TASK-001 — Confirmer le mécanisme d’annonce et la validation TypeScript des tests
- **Objectif :** choisir un mécanisme d’annonce accessible qui ne duplique pas le feedback natif de Turnstile et proposer la manière la moins intrusive d’inclure les types des tests Playwright.
- **Périmètre :** revue des sources ciblées anti-robot, des tests Playwright et du `tsconfig.json`; aucune configuration de runtime ni secret.
- **Entrées :** constats de la revue lecture seule; projet configuré pour ne typer en production que `Assets/ts`.
- **Résultat attendu :** décision documentée dans cette SPEC avant les changements concernés.
- **Validation :** avis lecture seule d’architecture; tests/accessibilité ciblés; compilation TypeScript des sources et tests.
- **Propriétaire :** architect pour l’avis; orchestrateur pour la décision et la traçabilité.
- **État d’exécution :** À faire.
- **Validation de cadrage :** Validée — l’utilisateur a explicitement autorisé le paquet SPEC et la mise en œuvre de l’ensemble des améliorations décrites.

## Périmètre technique autorisé

- `Misa.PortailAnonyme.Web/TagHelpers/AntiRobotTagHelper.cs`
- `Misa.PortailAnonyme.Web/Assets/ts/components/anti-robot.ts`
- `Misa.PortailAnonyme.Web/tests/anti-robot.spec.ts`
- `Misa.PortailAnonyme.Web/tests/support/turnstile-test-profiles.ts` uniquement si requis par les tests.
- `Misa.PortailAnonyme.Web/README.md`
- `Misa.PortailAnonyme.Web/tsconfig.json` uniquement après avis architecte et si l’option retenue exige un changement.
- Tests ciblés existants sous `Misa.PortailAnonyme.Web.Tests/TagHelpers/` et `Misa.PortailAnonyme.Web.Tests/AntiRobot/`.

## Exclusions

- Aucun changement des règles de vérification serveur, de l’intégration Key Vault, des secrets ou des configurations de runtime.
- Aucun POST E2E métier; aucune donnée de formulaire réelle.
- Aucun changement hors des fichiers listés.
- Les scénarios Playwright interactifs qui ne nécessitent pas de POST ne seront exécutés qu’après configuration et confirmation d’une instance locale adaptée; ils ne constituent pas une autorisation d’accès à un service externe.

## Risques et limites

- Les annonces `role="alert"` peuvent être intrusives; `aria-live="polite"` ou une association à l’hôte focalisé doit être évaluée avant décision.
- La sélection Playwright actuelle peut viser une URL locale sans serveur en écoute; la revue précédente a observé `ERR_CONNECTION_REFUSED`.
- Les E2E POST restent hors preuve; AC-003 sera validé principalement par les tests unitaires tant qu’une revue de sûreté distincte n’autorise pas le POST navigateur.

## Checkpoint

- **Phase :** Specify / cadrage.
- **État :** SPEC créée; TASK-001 cadrée et validée; décision architecturale de l’annonce et de la configuration TypeScript à recueillir.
- **Preuves existantes :** dernier `dotnet test` a réussi avec 265 tests; build Vite précédent réussi; Playwright non concluants faute d’instance locale.
- **Prochain pas :** avis lecture seule d’architecture sur TASK-001, puis choix du mécanisme accessible et mise à jour des tests/doc.
