# SPEC-20261016-diagnostic-bouton-adresse-ajax

**Statut :** Brouillon — validation fonctionnelle à confirmer  
**Mode :** complet  
**Projet :** scp-portail-authentifie  
**Date :** 2026-10-16  
**Owner :** orchestrator

## 1. Contexte et objectif

Le fragment HTML d’un formulaire d’employé non certifié est retourné par AJAX et injecté avec `AMF.Security.safeHtml()`. Le bouton « Obtenir une adresse » ne retrouve pas son comportement antérieur après cette sanitisation.

Objectif : confirmer la cause et cadrer une solution qui conserve le comportement de sélection d’adresse sans affaiblir la protection DOM XSS. Cette spécification ne donne pas autorisation de modifier le code.

## 2. Périmètre

### Inclus pour le diagnostic

- Le flux AJAX d’insertion du détail employé dans `Scripts/Octroi/AMF.ExpertReglementSinistreDeclaration.js`.
- Le fragment `Areas/Octroi/Views/ExpertReglementSinistreDeclaration/DetailEmployeExpertReglementSinistre.ascx` et le contrôle d’adresse partagé appelé par ce fragment.
- L’appel à `AMF.Security.safeHtml()` et le comportement attendu du bouton d’adresse et de sa fenêtre Telerik.

### Non inclus sans nouvelle autorisation

- Toute modification du code applicatif, des tests, de `AMF.Security.js` ou de l’allowlist DOMPurify.
- Toute autorisation d’attributs d’événement, de scripts exécutables ou de code provenant du fragment AJAX.
- Toute configuration sensible ou chemin exclu du manifeste.
- La correction de l’initialisation de datepicker, visible dans le fragment mais non signalée comme symptôme principal ; à confirmer séparément.

## 3. Faits, hypothèses et vocabulaire

| ID | Élément | Statut | Justification |
| --- | --- | --- | --- |
| VOC-001 | Fragment AJAX sanitizé | Confirmé | Réponse HTML traitée par `safeHtml()` avant injection |
| VOC-002 | Bouton de sélection d’adresse | Confirmé | Le HTML fourni contient un bouton « Obtenir une adresse » avec un `onclick` inline |
| BR-001 | `safeHtml()` n’autorise pas les scripts ni les attributs `onclick` | Confirmé | La liste de balises/attributs autorisés dans `AMF.Security.js` les exclut |
| BR-002 | Le fragment contient aussi des scripts et un iframe nécessaires à l’initialisation Telerik | Confirmé | Présents dans le HTML fourni ; les scripts/iframes ne sont pas autorisés par l’allowlist observée |
| BR-003 | Le flux AJAX de déclaration utilise `safeHtml(data)` | Confirmé | Inspection de `AMF.ExpertReglementSinistreDeclaration.js` |
| BR-004 | Le script statique de déclaration n’enregistre pas, dans son contenu inspecté, le handler adresse indiqué dans le fragment | Confirmé | Inspection du fichier ; à vérifier contre tout autre script chargé par la page avant une correction |
| BR-005 | Le `onclick` et les scripts supprimés expliquent l’absence de réaction ou d’initialisation de la fenêtre | Inféré fortement | Cohérent avec le HTML fourni et les règles d’assainissement ; preuve runtime encore absente |
| BR-006 | L’initialisation datepicker embarquée dans le fragment peut également être supprimée | Inféré fortement | Le fragment contient un bloc `<script>` d’initialisation |

## 4. Cas d’utilisation

### UC-001 — Ouvrir la sélection d’adresse depuis un fragment AJAX

- **Acteur :** utilisateur du formulaire d’employé non certifié.
- **Déclencheur :** clic sur « Obtenir une adresse » après affichage/insertion du fragment.
- **Préconditions :** le fragment a été inséré avec succès ; les dépendances statiques nécessaires sont disponibles.
- **Flux nominal attendu :** un gestionnaire JavaScript statique reçoit le clic, récupère les paramètres d’adresse conservés dans des attributs non exécutables, puis ouvre la fenêtre de validation initialisée.
- **Alternatives/erreurs :** si la fenêtre ou ses dépendances ne sont pas prêtes, l’action échoue de manière contrôlée et ne provoque ni exception ni soumission/navigation inattendue.
- **Postcondition :** le parcours de sélection d’adresse fonctionne sans script inline provenant de la réponse.

## 5. Règles et invariants

- **BR-007 :** le comportement du bouton doit être fourni par du JavaScript statique, et non par un attribut `onclick` ou un `<script>` du fragment AJAX.
- **BR-008 :** le code statique, les dépendances et l’initialisation de la fenêtre/iframe doivent être disponibles après chaque insertion AJAX.
- **INV-001 :** ne pas élargir l’allowlist pour accepter des scripts, des handlers inline ou du contenu exécutable non fiable.
- **INV-002 :** continuer à passer le fragment AJAX par `AMF.Security.safeHtml()`.
- **INV-003 :** ne pas modifier les comportements métier non concernés ni les fichiers exclus/sensibles.

## 6. Scénarios

### SC-001 — Clic après insertion du fragment

**Given** le fragment d’employé est inséré par AJAX via `safeHtml()`  
**When** l’utilisateur clique sur le bouton de sélection d’adresse  
**Then** le gestionnaire statique est exécuté  
**And** la fenêtre d’adresse initialisée s’ouvre  
**And** aucune soumission ou navigation native inattendue n’a lieu.

### SC-002 — Protection XSS maintenue

**Given** le fragment contient des attributs d’événement ou des scripts  
**When** il est traité par `safeHtml()`  
**Then** ces éléments ne sont pas exécutés  
**And** le fonctionnement ne dépend pas de leur conservation.

### SC-003 — Réinsertion du fragment

**Given** le fragment est remplacé ou réinséré par une nouvelle réponse AJAX  
**When** l’utilisateur utilise le bouton  
**Then** le handler délégué fonctionne sans enregistrement inline ni doublon de handler.

## 7. Critères d’acceptation

| ID | Critère observable | Priorité | Statut |
| --- | --- | --- | --- |
| AC-001 | Le bouton d’adresse fonctionne après insertion AJAX du fragment | Must | À valider runtime |
| AC-002 | Le bouton ne dépend ni d’un `onclick` ni d’un `<script>` de la réponse | Must | À valider |
| AC-003 | Les dépendances et l’initialisation Telerik sont disponibles après insertion | Must | À valider runtime |
| AC-004 | `safeHtml()` et son allowlist restent stricts | Must | À valider après implémentation/revue |
| AC-005 | Aucun clic ne déclenche une soumission/navigation inattendue ou une exception | Must | À valider runtime |
| AC-006 | La portée du symptôme datepicker est clarifiée sans élargir le présent lot par défaut | Should | À valider |

## 8. TASK de cadrage

### TASK-001 — Diagnostiquer la perte du comportement du bouton après sanitisation

- **Objectif :** établir la cause observable et cadrer un parcours sûr pour le bouton adresse du fragment AJAX.
- **Périmètre :** lecture ciblée du flux AJAX, du fragment d’employé, du contrôle partagé, de `safeHtml()` et du JavaScript statique associé. Aucun changement de code.
- **Entrées :** HTML fourni par l’utilisateur et fichiers applicatifs autorisés par le manifeste.
- **Résultat attendu :** cause racine probable, limites de la preuve statique, option sûre et validations restantes documentées.
- **Validation :** inspection des attributs/balises retirés, du point d’injection AJAX et des handlers disponibles ; confirmation utilisateur du périmètre de lecture et de documentation.
- **Propriétaire :** orchestrator.
- **État d’exécution :** Réussi — diagnostic statique seulement.
- **Validation de cadrage :** Validée pour le diagnostic/documentation uniquement (accord utilisateur « Ok » du 2026-10-16).
- **Preuve :** P-001.

## 9. Preuves et validations

- **P-001 — Diagnostic statique :** le HTML fourni contient un `onclick`, des scripts inline/externe et un iframe ; les règles de `safeHtml()` les excluent ; le flux de déclaration injecte le fragment via `safeHtml()`. Résultat : cause statique fortement établie ; aucun clic runtime testé.
- **P-002 — Validation runtime :** à produire après autorisation d’implémentation et exécution dans un navigateur/Playwright ; vérifier insertion AJAX, clic, ouverture de fenêtre et absence d’exception.
- **P-003 — Revue sécurité :** confirmer que l’allowlist et l’injection `safeHtml()` restent inchangées après tout correctif autorisé.

## 10. Traçabilité initiale

| ID | Fichier/symbole | Contrôle prévu | Preuve | Statut |
| --- | --- | --- | --- | --- |
| BR-001 / INV-001 | `Scripts/AMF.Security.js`, `safeHtml()` | Inspection de l’allowlist | P-001 | Confirmé statiquement |
| BR-003 | `Scripts/Octroi/AMF.ExpertReglementSinistreDeclaration.js` | Inspection des points d’injection AJAX | P-001 | Confirmé statiquement |
| AC-001 / AC-003 / AC-005 / SC-001 / SC-003 | Fragment et handler statique à déterminer | Test navigateur après autorisation | P-002 | À valider |
| AC-004 / INV-001 / INV-002 / SC-002 | `safeHtml()` et code de correction futur | Revue sécurité | P-003 | À valider |

## 11. Checkpoint

- **Phase courante :** Discover/Specify — diagnostic statique réalisé, résultat runtime absent.
- **Autorisation actuelle :** lecture ciblée et documentation seulement ; aucun changement de code.
- **Décision de sécurité :** conserver `safeHtml()` strict ; ne pas remettre les handlers/scripts inline dans le fragment.
- **Prochain pas :** faire confirmer le périmètre d’implémentation ; si autorisé, cadrer séparément les fichiers de code/tests concernés puis déléguer après validation de la TASK gate.
- **Blocage de clôture fonctionnelle :** P-002 et P-003 non produits.
