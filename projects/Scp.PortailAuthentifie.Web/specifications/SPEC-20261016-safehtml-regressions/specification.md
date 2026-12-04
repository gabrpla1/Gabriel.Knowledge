# SPEC-20261016 — Régressions liées à SafeHtml

**Statut :** Analyse statique documentée ; validation d’exécution et revue du périmètre à valider  
**Mode :** complet  
**Date :** 2026-10-16  
**Projet :** Scp.PortailAuthentifie.Web

## 1. Contexte et objectif

**Signalement utilisateur :** une correction de vulnérabilité a introduit ou généralisé une fonction `safeHtml` destinée à empêcher l’injection de code/script. Plusieurs fonctionnalités ne fonctionnent plus depuis cette correction.

L’audit doit recenser les fonctionnalités concernées, établir les causes communes appuyées par des preuves, qualifier les impacts et documenter des pistes de correction qui préservent la protection contre les injections. Il est en lecture seule : aucun correctif applicatif n’est dans le périmètre.

**Bounded context concerné :** rendu et interactions de l’interface du portail authentifié, en particulier les fragments HTML chargés par AJAX.

## 2. Vocabulaire

| Terme | Définition de travail | Statut |
| --- | --- | --- |
| `safeHtml` | Helper `AMF.Security` assainissant le HTML via DOMPurify et une liste blanche. L’ancienne alerte détectant les blocs `<script>` a été retirée. | État actuel confirmé statiquement |
| Régression | Fonctionnalité observablement dégradée ou cassée après l’introduction/modification de `safeHtml`. | Lien causal côté runtime à valider |
| Contexte de sortie | Emplacement où une donnée est rendue (texte HTML, attribut, URL, etc.) ; le traitement sûr dépend du contexte. | Confirmé (principe de sécurité) |

## 3. Faits, hypothèses et limites

- **Confirmé statiquement :** 68 occurrences textuelles recensées : 59 appels exécutables dans 21 fichiers JavaScript appelants et 9 références non appelantes. Les appels couvrent notamment le rendu AJAX mutualisé, l’offre Internet, les dossiers DSR, la qualification, les pièces justificatives, les flux d’assurance/expertise, la sécurité, les communications et les périodes probatoires.
- **Confirmé statiquement :** les 21 fichiers appelants sont tous présents dans `impact-analysis.md`. Treize appels disposent d’une couverture précise et d’une tâche directe, un appel d’une couverture conditionnelle et 45 appels d’une couverture initialement générique.
- **Confirmé statiquement :** l’ancienne version de `AMF.Security.safeHtml` affichait un `alert()` lorsqu’une réponse contenait un bloc `<script>`. L’utilisateur a retiré cette alerte ; elle est absente de la fonction actuelle, qui continue d’assainir par DOMPurify avec sa liste blanche.
- **Confirmé statiquement :** les partials Offre Internet contiennent des scripts et gestionnaires en ligne nécessaires à l’initialisation de contrôles et sont injectées après `safeHtml`.
- **Confirmé statiquement le 2026-10-19 :** un audit complémentaire des 324 fichiers `*.ascx` du projet applicatif autorisé a relevé 66 balises `<script>` sans `src` (dont deux blocs `runat="server"`), 76 lignes de gestionnaires événementiels inline et 101 lignes actives distinctes selon la recherche combinée. Ces totaux constituent un inventaire lexical, pas 101 régressions.
- **Confirmé statiquement le 2026-10-19 :** la corrélation réponse AJAX → `safeHtml` → ASCX établit une perte de comportement dans les familles Transmission de communications, Formation, Experts en règlement de sinistre, État de compte/paiement et Période probatoire. Les scripts et attributs `on*` correspondants sont exclus par la politique DOMPurify actuelle.
- **Confirmé statiquement le 2026-10-19 :** `Consulter.Paiement.ascx` contient du JavaScript inline, mais son flux contrôleur rend la vue complète `Consulter`; aucun passage de ce fragment par `safeHtml` n’a été trouvé. Il s’agit d’une dette distincte, pas d’une régression `safeHtml` démontrée.
- **Contexte d’exécution confirmé par l’utilisateur le 2026-10-19 :** l’environnement visé est un DEV partagé entre équipes et le changement ne doit pas être déployé en production. **État du code au 2026-10-19 :** `safeHtmlDiagnostic()` conserve l’assainissement, `safeHtmlBypass()` retourne le HTML original après diagnostic, et l’indicateur temporaire route actuellement `safeHtml()` vers le bypass. La policy DOMPurify reste définie mais n’est pas appliquée au résultat des appels ordinaires pendant l’activation du bypass. Le code ne peut pas garantir le processus de livraison.
- **À valider :** absence de dialogue dans le navigateur ; effet de la sanitisation et chaque symptôme fonctionnel ; attributs de validation MVC réellement produits ; réponse serveur exacte pour les flux d’upload ; résultat des tests.
- **Non-objectifs :** modifier le code, supprimer ou contourner l’assainissement, affaiblir les contrôles anti-injection, examiner le dossier exclu, ou modifier la configuration.

## 4. Cas d’utilisation

### UC-001 — Diagnostiquer les régressions de rendu

- **Acteur :** analyste technique.
- **Déclencheur :** signalement de fonctionnalités cassées après la correction de sécurité.
- **Préconditions :** routage et exclusions du projet validés ; analyse limitée au dépôt applicatif autorisé et à ses tests.
- **Flux nominal :** localiser la fonction et ses usages ; relier chaque usage à une fonctionnalité ; examiner tests et comportements observables ; regrouper les cas par mécanisme commun ; documenter preuves, impacts et options sûres.
- **Alternatives :** si un comportement ne peut être reproduit ou attribué, le marquer `À valider` et préciser la preuve manquante.
- **Postconditions :** rapport traçable, sans modification applicative et sans contournement de sécurité.

## 5. Invariants de sécurité

- **INV-001 — Protection conservée :** aucune conclusion ou piste ne doit recommander la réactivation d’un rendu HTML non fiable ou un affaiblissement général de l’assainissement. Exception temporaire expressément acceptée par l’utilisateur pour l’environnement de développement partagé ; pendant que `SAFE_HTML_TEMPORARY_BYPASS_ENABLED` vaut `true`, cet invariant n’est pas satisfait pour `safeHtml()` et le risque XSS est actif. Désactivation/retrait obligatoire avant toute livraison ; ce garde n’est pas techniquement imposé par le code.
- **INV-002 — Analyse bornée :** aucun accès au dossier `NE_PAS_ARCHIVER.Scp.Extranet` ni à des fichiers de configuration sensibles. Statut : non satisfait strictement ; une recherche antérieure trop large a retourné des extraits du dossier exclu. Aucun extrait n’est reproduit ni réutilisé dans les livrables ; l’incident est déclaré.

## 6. Scénarios d’audit

### SC-001 — Usage et fonctionnalité reliés à une preuve

**Given** un appel à `safeHtml` ou une fonctionnalité signalée dans le périmètre autorisé  
**When** l’audit en retrace le flux de données et le rendu  
**Then** le rapport référence les fichiers/symboles pertinents, la fonctionnalité, les éléments observés et le statut de preuve, sans déclarer une cause non démontrée.

### SC-002 — Piste de correction sans perte de protection

**Given** une régression dont le mécanisme est étayé  
**When** une piste de solution est documentée  
**Then** elle traite le contexte d’usage concerné et maintient la prévention des injections ; toute hypothèse ou validation requise reste explicitement indiquée.

## 7. Critères d’acceptation

| ID | Critère observable | Priorité | Statut initial |
| --- | --- | --- | --- |
| AC-001 | Chaque fonctionnalité affectée identifiée est reliée à un usage/code ou à une preuve de test, avec le niveau de certitude explicite. | Must | Partiellement documenté ; exhaustivité et runtime à valider |
| AC-002 | Les cas sont regroupés par causes communes démontrées ou hypothèses séparées ; symptômes, impacts et solutions sûres sont distingués. | Must | Regroupement statique documenté ; revue/runtime à valider |
| AC-003 | Les recommandations préservent les contrôles anti-injection et signalent les incertitudes ou tests requis. | Must | Non satisfait dans le DEV partagé tant que le bypass global est actif ; revue de sécurité et vérification du pipeline de livraison à valider |
| AC-004 | L’analyse ne modifie pas le code et n’inclut aucun contenu du dossier exclu. | Must | Cette mise à jour documentaire n’a modifié aucun code ; le retrait de l’alerte est un changement utilisateur distinct. Une recherche antérieure a retourné des extraits exclus, non réutilisés ni reproduits ; conformité stricte non confirmée |
| AC-005 | Chacun des 59 appels exécutables possède un contrat de contenu, une décision (`.text()`, conserver `safeHtml`, initialiser extérieurement ou `À valider`), une TASK et une preuve ou validation manquante nommée ; les neuf non-appels sont explicitement exclus du périmètre fonctionnel. | Must | Matrice initiale des 21 fichiers produite ; décisions exhaustives et PR-018 à valider |
| AC-006 | Les ASCX contenant du JavaScript actif sont distingués entre rendu complet, fragment effectivement injecté via `safeHtml` et corrélation encore inconnue ; aucune occurrence lexicale n’est déclarée régression sans chaîne de rendu. | Must | PR-019 partielle : cinq familles confirmées, `Consulter.Paiement` écarté du flux `safeHtml`, sinks mutualisés de TASK-010 encore à corréler |

## 8. TASK et preuve attendue

Voir `tasks.md` pour `TASK-001` à `TASK-021`. **PR-001 — Inventaire des usages et matrice d’impact SafeHtml** réconcilie les 68 occurrences et fournit la classification initiale. **PR-002 à PR-017** qualifient ou corrigent les familles autorisées. **PR-018** constitue la gate de clôture occurrence par occurrence. **PR-019** complète l’inventaire depuis les ASCX vers leurs chaînes de rendu. **PR-020** ajoute le diagnostic ; **PR-021** sépare le diagnostic sûr du bypass temporaire demandé pour le DEV partagé. Aucun statut `Réussi` n’est permis sans la preuve nommée correspondante.

## 9. Risques

- Confondre encodage HTML contextuel et assainissement de HTML riche.
- Déduire une causalité de la proximité temporelle sans reproduction ni historique probant.
- Recommander une solution qui rétablit une capacité d’injection ou crée un autre contexte dangereux.
- Les tests ou l’exécution navigateur peuvent ne pas être accessibles dans cet environnement ; le rapport doit alors séparer constats statiques et comportements restant à valider.

## 10. Checkpoint

Phase courante : audit ASCX PR-019 documenté ; TASK-021 implémentée statiquement avec diagnostic séparé et bypass global actif à la demande de l’utilisateur dans le DEV partagé. Cette exception désactive la protection de `safeHtml()` contre le XSS ; elle ne doit pas être livrée. TASK-010 et les contrats restants demeurent ouverts. Phase suivante : tester le comportement dans le navigateur, corréler les sinks restants, puis retirer/désactiver le bypass après les corrections cas par cas et avant toute livraison. TASK-021 et AC-003 restent ouverts jusqu’aux preuves requises. L’incident de recherche hors périmètre reste décrit dans le rapport.
