# SPEC-20261006-amelioration-tests-playwright

- **Statut :** En cours
- **Mode :** complet
- **Date :** 2026-10-06
- **Projet :** scp-portail-authentifie
- **Bounded context :** validation end-to-end du portail authentifié
- **Objectif :** améliorer la fiabilité, la lisibilité, la couverture et la maintenabilité du projet Playwright sans modifier le périmètre fonctionnel de l'application.

## Faits et hypothèses

| Élément | Statut |
| --- | --- |
| Le projet Playwright possède des tests, fixtures, pages, scénarios, reporters et données de test. | Inféré depuis l'arborescence fournie ; à confirmer par l'audit. |
| Le projet applicatif legacy déclaré exclu ne doit pas être lu ni analysé. | Confirmé par le manifeste. |
| Les améliorations doivent préserver les parcours métier existants et éviter toute valeur sensible. | Confirmé par les règles projet. |
| Les priorités et les lots corrigés ont été précisés par l'audit; la validation des parcours métier prioritaires et des choix de dialogue/artefacts reste ouverte. | Partiellement confirmé; runtime et exigences métier à valider. |
| L'utilisateur a confirmé qu'il s'agit d'un environnement de tests avec des cas ciblés, après demande d'un environnement isolé. | Confirmé le 2026-10-06; les détails de l'environnement et des cas ne sont pas consignés ici. |

## Vocabulaire

| ID | Terme | Définition | Statut |
| --- | --- | --- | --- |
| VOC-001 | Test E2E | Test exécutant un parcours utilisateur observable dans le portail. | À valider |
| VOC-002 | Fixture | Préparation et nettoyage partagés d'un contexte de test. | Inféré |
| VOC-003 | Page Object | Abstraction des interactions et localisateurs d'une page. | Inféré |

## Cas d'utilisation

### UC-001 — Exécuter une suite Playwright fiable

- **Acteur :** développeur ou pipeline CI
- **Déclencheur :** lancement de la suite ou d'un sous-ensemble de tests
- **Préconditions :** environnement de test disponible et données non sensibles configurées
- **Flux nominal :** les tests s'exécutent de manière isolée, produisent un résultat exploitable et conservent les preuves d'échec utiles
- **Alternatives :** un prérequis manquant est signalé explicitement sans masquer l'échec
- **Postcondition :** le résultat permet d'identifier le test, l'étape et la cause probable d'un échec

## Règles et invariants

- **BR-001 :** les tests ne doivent contenir ni secret, ni credential, ni donnée personnelle réelle. **Statut : Confirmé.**
- **BR-002 :** les sélecteurs doivent privilégier les contrats UI stables et les localisateurs accessibles lorsque cela est possible. **Statut : À valider par l'audit.**
- **INV-001 :** un test ne doit pas dépendre d'un état laissé par un autre test. **Statut : À valider par l'audit.**
- **INV-002 :** les artefacts de diagnostic doivent permettre de relier un échec à un scénario et à une étape. **Statut : À valider par l'audit.**

## Scénarios

### SC-001 — Parcours nominal maintenu

- **Given** un test existant représentant un parcours fonctionnel couvert
- **When** la suite Playwright est exécutée après les améliorations
- **Then** le résultat fonctionnel attendu reste inchangé
- **And** le test reste isolé et diagnosti­quable

### SC-002 — Échec diagnostiquable

- **Given** une étape de test en échec
- **When** le reporter Playwright traite le résultat
- **Then** le rapport identifie le scénario et l'étape concernés
- **And** les artefacts autorisés de diagnostic sont disponibles sans donnée sensible

### SC-003 — Précondition indisponible

- **Given** un environnement ou une donnée de test requis indisponible
- **When** le test démarre
- **Then** l'état est signalé explicitement
- **And** aucune fausse réussite n'est produite

## Critères d'acceptation initiaux

| ID | Critère observable | Priorité | Scénarios liés | Statut |
| --- | --- | --- | --- | --- |
| AC-001 | L'audit produit un inventaire des risques et doublons du projet Playwright sans lire le chemin exclu. | Must | SC-001 | Réussi — inventaire de 75 specs, AUD-003 relève les fonctions d'environnement répétées, le doublon de test unitaire du reporter a été supprimé et le chemin exclu n'a pas été lu. |
| AC-002 | Les améliorations retenues sont reliées à des tests ou contrôles reproductibles. | Must | SC-001, SC-002 | Partiellement vérifié — les contrôles unitaires et le typecheck ont réussi. La tentative QA Playwright a fourni une sortie partielle sans résultat final ni code de sortie. Un résumé agrégé distinct fourni ensuite par l'utilisateur rapporte 729 tests (396 passed, 292 failed, 38 skipped, 3 did not run; durée affichée 2.1h); l'utilisateur estime les catégories conformes à ses attentes, sans vérification test par test ni détail des causes. Ce résumé n'est pas un résultat QA récupéré par l'agent. Voir « Résumé agrégé de l'exécution déclarée ». |
| AC-003 | Les échecs de test restent diagnostiquables via les rapports et artefacts autorisés. | Should | SC-002 | Partiellement vérifié — les tests unitaires du reporter ont réussi, mais aucun rapport runtime exploitable n'a été fourni. Le résumé agrégé déclaré par l'utilisateur (voir section dédiée) dénombre 292 failed et 3 did not run sans en préciser les causes; il ne permet donc pas de vérifier la diagnostiquabilité des échecs. Rapports/artefacts runtime non validés. |
| AC-004 | Aucun secret ou fichier de configuration sensible n'est introduit ou modifié. | Must | SC-003 | À valider |

## Périmètre prévisionnel

- Projet : `Scp.PortailAuthentifie.Playwright`
- Fichiers potentiellement concernés après validation du plan : configuration Playwright, scripts npm, fixtures, page objects, scénarios, specs, reporters et documentation de test.
- Hors périmètre : `NE_PAS_ARCHIVER.Scp.Extranet`, configuration sensible, application métier non nécessaire à l'analyse et refonte fonctionnelle du portail.

## Résultats de l'audit initial

Audit statique réalisé le 2026-10-06 sur le projet Playwright autorisé. Le
chemin exclu n'a pas été lu. La validation TypeScript via les diagnostics de
l'espace de travail ne signale aucune erreur.

### Points positifs confirmés

- Le préflight par canal est centralisé dans `utils/environment-preflight.ts`
  et ne restitue pas les valeurs des variables.
- Les fixtures spécialisées et les helpers de canal sont déjà séparés ; les
  patterns mémorisés de factorisation et de fixture intranet neutre sont
  respectés.
- Les sélecteurs utilisent fréquemment les rôles, labels et `data-testid`.
- Les traces, captures et vidéos sont désactivées dans plusieurs suites qui
  manipulent des données de paiement ; les fichiers d'environnement et les
  artefacts locaux sont ignorés par Git.

### Risques et opportunités priorisés

| ID | Constat | Priorité | Proposition |
| --- | --- | --- | --- |
| AUD-001 | La configuration force `workers: 1` et `fullyParallel: false`, alors que trois projets navigateur sont déclarés. | Must | Définir des commandes smoke/full et documenter les suites séquentielles avant toute parallélisation. |
| AUD-002 | Le premier inventaire avait relevé des attentes génériques; le re-scan ciblé après approbation n'a trouvé aucun `waitForTimeout`, `networkidle` ou `force: true` dans fixtures/pages/specs/utils. | Réconcilié — pas de changement dans ce lot | Ne pas appliquer de remplacement mécanique; reprendre uniquement si de nouveaux cas sont confirmés. |
| AUD-003 | Des fonctions de lecture d'environnement sont répétées dans plusieurs specs et fixtures. | Should | Étendre le préflight centralisé avec des helpers typés, sans changer le contrat des variables. |
| AUD-004 | Certains skips dynamiques étaient insuffisamment documentés. | Must | Traitement partiel : 14/14 appels relevés portent une annotation `expected-skip` générique; le reporter bloque les annotations absentes/invalides. Revue statique seulement; découverte/runtime à valider. |
| AUD-005 | Le scénario de signalement d'incident garde un état entre ses tests sériels, désormais encapsulé dans une fixture worker-scoped `incidentContext`. | Réconcilié — encapsulé, dépendance sérielle maintenue | Conserver l'exécution sérielle; aucune refonte du scénario n'est faite dans ce lot. |
| AUD-006 | L'audit initial signalait `test-2.spec.ts`, mais la relecture architecturale et celle du fichier courant le 2026-10-06 confirment que ce motif n'est pas dans `testMatch`. | Clos — constat obsolète | Aucun changement de configuration requis ; maintenir l'inventaire aligné sur le fichier courant. |
| AUD-007 | Des suites non sensibles désactivent également tous les artefacts de diagnostic. | Should | Limiter la désactivation aux scénarios qui saisissent réellement des données sensibles et conserver les traces rédigées ailleurs. |
| AUD-008 | Plusieurs handlers acceptent automatiquement les dialogues sans vérifier leur contenu. | Should | Introduire un helper de dialogue attendu et échouer sur un message inattendu. |

Ces constats sont des résultats statiques ; aucun test distant, navigateur ou
environnement contenant des variables réelles n'a été exécuté dans cet audit.

## Implémentation partielle — 2026-10-06

- Le skip dynamique du scénario LAD est désormais documenté avec une raison
  non sensible et l'annotation explicite `expected-skip`.
- Le reporter CI reconnaît les skips attendus déclarés statiquement ou les
  skips dynamiques portant cette annotation et une description non vide.
  Les skips dynamiques non marqués restent bloquants ; leur description n'est
  pas journalisée.
- Les 14 appels de skip dynamique relevés dans les specs sont maintenant
  précédés de cette annotation générique; les prédicats existants sont
  conservés d'après la revue statique.
- Des tests unitaires du reporter couvrent les cas acceptés/refusés et
  l'absence de fuite de description.
- Le scénario d'incident utilise déjà un contexte worker-scoped et un mode
  sériel ; aucun changement n'a été nécessaire.
- Le re-scan ciblé après approbation n'a trouvé aucune attente
  `waitForTimeout`, `networkidle` ou clic `force: true` dans
  fixtures/pages/specs/utils; aucune modification n'était requise pour ces
  motifs.
- La configuration demeure sérielle. La revue architecturale recommande de
  ne pas paralléliser tant que l'isolation métier n'est pas prouvée.
- L'ancien constat AUD-006 est clos comme obsolète après relecture de la
  configuration actuelle. Aucun changement de configuration/package n'a été
  effectué.

Contrôles unitaires/typecheck exécutés par QA le 2026-10-06 : tests unitaires
du reporter et typecheck réussis. Ces contrôles ciblés n'incluaient pas la
découverte/runtime Playwright ni l'exécution navigateur; une tentative Playwright
distincte, décrite ci-dessous, a ensuite démarré sans résultat final exploitable.
Le 2026-10-06, QA a exécuté `node --test reporters/unexpected-skips.reporter.unit.cjs`
(5 réussites, 0 échec, code de sortie 0) et `npm run typecheck` (deux
compilations TypeScript terminées sans erreur, code de sortie 0). Durant ces
contrôles ciblés, la configuration Playwright, dotenv, l'application, les
secrets et le chemin exclu n'ont pas été consultés, et aucun code ou fichier de
configuration n'a été modifié. La QA a revalidé les 14 annotations, les cinq tests unitaires et le typecheck
sans charger la configuration Playwright ni contacter l'application. La
revue lecture seule n'a relevé aucune anomalie bloquante. AUD-007 et AUD-008 restent ouverts : les
artefacts et dialogues ne seront pas modifiés sans confirmer les contraintes
de confidentialité et les motifs de dialogue attendus.

Retour utilisateur non recoupé du 2026-10-06, antérieur au partage du résumé
agrégé ci-dessous : l'utilisateur indiquait que les catégories passées,
skippées et échouées étaient conformes aux attentes. Aucun détail de commande,
compteur, erreur, sortie brute ou rapport n'avait alors été fourni; cet élément n'est pas
une exécution QA par l'agent et ne confirme pas un environnement synthétique.
Il demeure distinct des sorties QA partielles décrites ci-dessous. Les preuves
de rapports/artefacts restent à valider.

Environnement de test confirmé par l'utilisateur le 2026-10-06 : cas ciblés
dans un environnement de tests, après demande d'un environnement isolé.
Tentatives terminal QA du 2026-10-06 : la première commande `npm.cmd test` a
été lancée au mauvais dossier; la commande Set-Location a été rejetée, puis
npm s'est exécuté à la racine sans `package.json` et a retourné ENOENT. Cette
tentative n'a pas démarré Playwright. La seconde et unique tentative au bon
emplacement, préfixée par le chemin absolu du package, a démarré Playwright :
la sortie partielle annonçait 729 tests et 1 worker, affichait un premier test
réussi puis le démarrage du suivant. Le terminal n'a fourni ni fin d'exécution,
ni code de sortie, ni résumé final, ni projets/navigateurs; l'état final du
processus est non confirmé. Aucune autre tentative n'a été faite ou n'est
permise. Ces sorties ne permettent pas de qualifier la suite complète comme
réussie ou échouée. Le retour utilisateur sur la suite complète demeure
distinct et non recoupé.

## Résumé agrégé de l'exécution déclarée — 2026-10-06

Le résumé final Playwright collé par l'utilisateur annonce **729 tests** :
**396 passed**, **292 failed**, **38 skipped** et **3 did not run** (somme
cohérente : 729); durée affichée : **2.1h**. L'utilisateur estime les
résultats passés, skippés et échoués conformes à ses attentes. Cette
classification est une déclaration utilisateur, non vérifiée test par test;
aucune cause des 292 échecs ni des 3 tests non exécutés n'est fournie.
Cette preuve provient du résumé collé par l'utilisateur, et non d'un résultat
final récupéré par QA. La tentative terminal QA distincte n'a livré qu'une
sortie partielle et son code final demeure indisponible. La suite a donc été
déclarée exécutée, mais ce bilan comprenant 292 échecs ne peut pas être
présenté comme une réussite. AC-002 et AC-003 restent partiellement vérifiés;
AC-004 reste à valider.

Le résumé Playwright suggère d'évaluer la parallélisation de fichiers lents.
Il s'agit uniquement d'une piste à évaluer : aucune activation ni
recommandation de parallélisation n'est autorisée. Les workers restent
séquentiels tant que l'isolation n'est pas prouvée; aucun code ou fichier de
configuration parallèle n'a été modifié.

## Plan proposé soumis à validation

1. **Fondations et sélection** : nettoyer la sélection des specs, ajouter des
  commandes par canal/smoke/full et documenter les suites séquentielles.
2. **Stabilité** : traiter les attentes temporelles, les clics forcés et les
  skips dynamiques sur un premier lot représentatif.
3. **Isolation et diagnostic** : encapsuler l'état inter-tests, sécuriser les
  dialogues, conserver les artefacts utiles et compléter la traçabilité.
4. **Non-régression** : exécuter d'abord le typecheck et la découverte, puis
  les specs ciblées et enfin la suite autorisée dans un environnement
  synthétique isolé.

Le cadrage et l'implémentation des TASK-004 et TASK-005 ont été autorisés
explicitement le 2026-10-06. Le résumé final collé par l'utilisateur annonce
729 total (396 passed, 292 failed, 38 skipped, 3 did not run; 2.1h affichées).
L'estimation de conformité est déclarative, non vérifiée test par test, et les
causes des échecs/non-exécutions manquent; ce bilan comprenant 292 échecs ne
constitue pas une réussite et ne clôt pas les tâches. Ce résumé est distinct
du résultat QA terminal, qui demeure partiel et sans code final. La première
tentative n'a pas démarré Playwright; rapports/artefacts restent à valider.

## Preuves attendues

- inventaire de l'audit ;
- validation statique des fichiers modifiés ;
- exécution ciblée puis suite pertinente Playwright ;
- rapport d'artefacts sans données sensibles ;
- matrice de traçabilité mise à jour.

## TASK de cadrage

Voir `TASK-001` dans `tasks.md`. La validation de cadrage est requise avant toute délégation d'implémentation.
