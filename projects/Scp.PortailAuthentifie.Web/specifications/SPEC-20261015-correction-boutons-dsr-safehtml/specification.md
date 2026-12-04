# SPEC-20261015-correction-boutons-dsr-safehtml

**Statut :** À valider  
**Mode :** complet  
**Projet :** scp-portail-authentifie  
**Date de création :** 2026-10-15  
**Owner :** orchestrator  
**Owner team :** equipe-a  

## 1. Contexte

Après l'application de `AMF.Security.safeHtml()` aux fragments HTML injectés par AJAX, plusieurs actions du formulaire DSR ne sont plus déclenchées : `btnSelectionAdresse`, `rechAssureur1`, `rechAssureur2` et `rechAssureur3`.

La cause est la suppression des balises `<script>` et des attributs d'événement inline tels que `onclick` par la sanitisation. Les actions ne doivent donc plus dépendre de code exécutable embarqué dans une vue partielle.

La correction externalise les gestionnaires dans des fichiers JavaScript statiques, transmet les paramètres via des attributs HTML ou des champs cachés conservés par la sanitisation, puis initialise explicitement les fenêtres Telerik après injection du fragment.

## 2. Périmètre

### Inclus

- Le bouton de sélection d'adresse dans `SelectionAdresse.ascx`.
- Le chargement statique des dépendances adresse dans `SaisieDossierDsrAdministrateur.aspx`.
- Les gestionnaires adresse du formulaire dans `AMF.SaisieDossierDsr.js`.
- La génération et l'ouverture de la fenêtre de recherche personne morale dans `AMF.RecherchePersonneMorale.js`.
- Le transport de l'URL et du titre de recherche dans `PersonneMoraleGenererFenetreRecherche.ascx`.
- La vérification du comportement des trois boutons assureur en mode `Ajout`.
- La vérification du maintien du verrouillage métier en modes `Consultation`, `Modification` et `Retrait`.

### Exclus

- Toute modification de `AMF.Security.js`, de l'allowlist DOMPurify ou de `safeHtml()`.
- Toute réintroduction de `<script>` exécutable ou de `onclick` inline dans les fragments sanitizés.
- Toute modification de configuration, de secret, de chaîne de connexion ou de fichier exclu par le manifeste.
- Les handlers inline résiduels de `rechAdministrateur` et du bouton Annuler de `DetailDossierDsrAdministrateur.ascx`, qui feront l'objet d'un lot séparé si nécessaire.
- Le remplacement global de Telerik MVC ou de jQuery legacy.

## 3. Faits et hypothèses

| Élément | Statut | Preuve ou justification |
| --- | --- | --- |
| `safeHtml()` supprime les balises `<script>` des fragments injectés | Confirmé | Analyse du comportement de la sanitisation |
| `safeHtml()` supprime les attributs d'événement inline | Confirmé | Analyse du comportement de la sanitisation |
| `btnSelectionAdresse` dépendait d'un `onclick` inline ou d'un script injecté | Confirmé | Inspection de la vue et du parcours AJAX |
| Les fonctions adresse doivent être disponibles dans un fichier JavaScript statique | Confirmé | Correction appliquée dans `AMF.SaisieDossierDsr.js` |
| L'URL et le titre de la fenêtre personne morale doivent survivre à la sanitisation | Confirmé | Correction appliquée avec des champs cachés |
| Les fenêtres Telerik doivent être initialisées après injection du fragment | Inféré fortement | Compatibilité avec le rendu dynamique observé |
| L'ouverture pouvait survenir avant la fin de la génération AJAX de la fenêtre | Confirmé | Erreur runtime `urlInitiale.indexOf` sur une valeur `null`, observée le 2026-10-15 |
| `safeHtml()` supprime l'élément `<iframe>` du markup Telerik injecté | Confirmé | `iframe` n'est pas présent dans les balises autorisées de `AMF.Security.js` |
| Les trois boutons assureur sont actifs en mode `Ajout` | À valider | Vérification runtime attendue |
| Le verrouillage est volontaire dans `Consultation`, `Modification` et `Retrait` | Inféré | Comportement métier existant à confirmer en navigateur |
| Des sélecteurs jQuery mal fermés interrompaient le `ready` avant l'enregistrement des handlers | Confirmé | Inspection de `AMF.SaisieDossierDsr.js` : `rafraichirEtatPage()` était exécutée avant `.live("click", ...)` |

## 4. Vocabulaire

| ID | Terme | Définition | Synonyme/ambiguïté | Statut |
| --- | --- | --- | --- | --- |
| VOC-001 | Fragment sanitizé | HTML retourné par AJAX puis passé à `AMF.Security.safeHtml()` avant injection | Vue partielle AJAX | Confirmé |
| VOC-002 | Sélection d'adresse | Fenêtre Telerik `ValidationAdresseWindow` ouverte depuis `btnSelectionAdresse` | Recherche d'adresse | Confirmé |
| VOC-003 | Recherche assureur | Fenêtre Telerik `FenetreRecherchePersonneMorale` utilisée par les boutons assureur | Recherche personne morale | Confirmé |
| VOC-004 | Mode Ajout | Mode de création d'un dossier DSR | Création | À valider runtime |

## 5. Cas d'utilisation

### UC-001 — Sélectionner une adresse

- **Acteur :** utilisateur authentifié du formulaire DSR.
- **Déclencheur :** clic sur `btnSelectionAdresse`.
- **Préconditions :** le formulaire administrateur est chargé ; les scripts statiques sont disponibles.
- **Flux nominal :**
  1. Le handler délégué reconnaît la classe `selection-adresse`.
  2. Le préfixe d'adresse et le type d'adresse sont lus dans les attributs autorisés.
  3. La fenêtre `ValidationAdresseWindow` est initialisée si nécessaire.
  4. La fenêtre de sélection est ouverte.
  5. L'adresse sélectionnée est inscrite dans le formulaire.
- **Postcondition :** l'adresse choisie est affichée dans le formulaire sans navigation native inattendue.

### UC-002 — Rechercher un assureur

- **Acteur :** utilisateur authentifié du formulaire DSR.
- **Déclencheur :** clic sur `rechAssureur1`, `rechAssureur2` ou `rechAssureur3`.
- **Préconditions :** le formulaire est en mode permettant la recherche ; le fragment de recherche est injecté par AJAX.
- **Flux nominal :**
  1. Le fragment est nettoyé avec `AMF.Security.safeHtml()`.
  2. L'URL et le titre sont lus dans les champs cachés autorisés.
  3. La fenêtre Telerik est initialisée explicitement.
  4. La recherche personne morale s'ouvre pour le bouton assureur concerné.
- **Postcondition :** la fenêtre de recherche est visible et le résultat peut être sélectionné.

### UC-003 — Respecter les restrictions de mode

- **Acteur :** utilisateur authentifié du formulaire DSR.
- **Déclencheur :** affichage du formulaire dans un mode métier donné.
- **Précondition :** les règles existantes de disponibilité des boutons sont appliquées.
- **Flux nominal :** les boutons restent utilisables en mode `Ajout` et restent verrouillés lorsqu'ils doivent l'être dans les modes existants.
- **Postcondition :** le correctif technique ne modifie pas la règle métier de disponibilité.

## 6. Règles et invariants

- **BR-001 :** aucun comportement utilisateur ne doit dépendre d'un `<script>` ou d'un `onclick` fourni par un fragment soumis à `safeHtml()`.
- **BR-002 :** `btnSelectionAdresse` doit utiliser un handler statique délégué.
- **BR-003 :** les paramètres nécessaires à la sélection d'adresse doivent être transportés par des attributs HTML conservés par la sanitisation.
- **BR-004 :** l'URL et le titre de la recherche personne morale doivent être transportés par des champs cachés non exécutables.
- **BR-005 :** les fenêtres Telerik générées dynamiquement doivent être initialisées après l'injection sanitizée.
- **BR-006 :** la disponibilité métier existante des boutons assureur doit rester inchangée.
- **BR-007 :** une demande d'ouverture reçue avant la fin de la génération AJAX doit être différée jusqu'à la disponibilité de l'URL et de l'instance Telerik.
- **BR-008 :** les iframes nécessaires aux fenêtres Telerik doivent être créées côté JavaScript statique après la sanitisation si le fragment les contenait.
- **BR-009 :** dans un callback jQuery, les éléments DOM natifs doivent être enveloppés avec `$()` avant l'utilisation d'une méthode jQuery telle que `.val()`.
- **BR-010 :** l'initialisation de la page ne doit pas interrompre l'enregistrement des handlers délégués à cause d'un sélecteur jQuery mal formé.
- **INV-001 :** l'allowlist de `safeHtml()` ne doit pas être élargie pour autoriser les scripts ou les handlers inline.
- **INV-002 :** aucune valeur sensible ne doit être ajoutée au HTML, au JavaScript ou à la spécification.
- **INV-003 :** les fragments AJAX doivent continuer à être injectés via `AMF.Security.safeHtml()`.

## 7. Scénarios Given/When/Then

### SC-001 — Ouverture de la sélection d'adresse

**Given** le formulaire administrateur est affiché en mode `Ajout`  
**When** l'utilisateur clique sur `btnSelectionAdresse`  
**Then** le handler statique est exécuté  
**And** `ValidationAdresseWindow` est ouverte  
**And** aucune navigation ou soumission native inattendue n'est déclenchée.

### SC-002 — Recherche des trois assureurs

**Given** le formulaire DSR est affiché en mode `Ajout`  
**When** l'utilisateur clique successivement sur `rechAssureur1`, `rechAssureur2` et `rechAssureur3`  
**Then** la fenêtre `FenetreRecherchePersonneMorale` est ouverte pour chaque bouton  
**And** l'URL de recherche est récupérée depuis le champ caché  
**And** le titre localisé est conservé.

### SC-003 — Conservation de la protection XSS

**Given** un fragment de recherche personne morale est retourné par AJAX  
**When** le fragment est injecté dans le DOM  
**Then** il passe par `AMF.Security.safeHtml()`  
**And** aucun script inline du fragment n'est exécuté  
**And** le fonctionnement repose uniquement sur les fichiers JavaScript statiques.

### SC-005 — Clic pendant la génération AJAX

**Given** la fenêtre personne morale est encore en cours de génération AJAX  
**When** l'utilisateur clique sur un bouton assureur  
**Then** la demande d'ouverture est mise en attente  
**And** aucune méthode `indexOf` n'est appelée sur une URL `null`  
**And** la fenêtre s'ouvre après la réception et l'initialisation du fragment.

### SC-006 — Création sûre de l'iframe adresse

**Given** le markup de `ValidationAdresseWindow` a été nettoyé par `safeHtml()`  
**And** l'élément `iframe` du fragment a été supprimé  
**When** l'utilisateur clique sur `btnSelectionAdresse`  
**Then** un iframe de confiance est créé dans le contenu de la fenêtre  
**And** son URL est définie uniquement après validation du GUID retourné par le service adresse  
**And** la fenêtre Telerik s'ouvre avec le contenu de validation.

### SC-007 — Synchronisation de la salutation

**Given** l'utilisateur modifie la liste `PersonneRessource.IdSalutation`  
**When** le handler jQuery `change` est exécuté  
**Then** la valeur de l'élément sélectionné est lue avec `$(this).val()`  
**And** la valeur est recopiée dans le champ caché correspondant  
**And** aucune erreur `this.val is not a function` n'est levée.

### SC-008 — Enregistrement effectif du handler adresse

**Given** le script statique DSR est chargé sur la page administrateur  
**When** le callback `ready` initialise l'état de la page  
**Then** les sélecteurs jQuery utilisés par cette initialisation sont valides  
**And** l'enregistrement délégué de `.selection-adresse` est atteint  
**And** un clic sur `btnSelectionAdresse` appelle `OuvrirFenetreSelectionAdresse()`.

### SC-004 — Respect des modes verrouillés

**Given** le formulaire est affiché en mode `Consultation`, `Modification` ou `Retrait`  
**When** l'utilisateur observe les boutons assureur  
**Then** leur état respecte le verrouillage métier existant  
**And** le correctif ne les réactive pas à tort.

## 8. Critères d'acceptation

- **AC-001 — Priorité haute :** en mode `Ajout`, le clic sur `btnSelectionAdresse` ouvre `ValidationAdresseWindow`.
- **AC-002 — Priorité haute :** en mode `Ajout`, chacun des boutons `rechAssureur1`, `rechAssureur2` et `rechAssureur3` ouvre la fenêtre de recherche personne morale.
- **AC-003 — Priorité haute :** les paramètres adresse, l'URL et le titre restent disponibles après passage par `safeHtml()`.
- **AC-004 — Priorité haute :** aucune modification de `safeHtml()` ou de son allowlist n'est nécessaire.
- **AC-005 — Priorité haute :** les modes `Consultation`, `Modification` et `Retrait` conservent leur comportement de verrouillage.
- **AC-006 — Priorité moyenne :** les diagnostics statiques restent sans erreur sur les fichiers modifiés.
- **AC-007 — Priorité moyenne :** aucun fichier de configuration sensible ou composant legacy exclu n'est modifié.
- **AC-008 — Priorité haute :** un clic assureur effectué avant la fin de la génération AJAX ne provoque plus d'erreur `Cannot read properties of null (reading 'indexOf')`.
- **AC-009 — Priorité haute :** le bouton adresse recrée l'iframe supprimé par la sanitisation et ouvre la fenêtre de validation.
- **AC-010 — Priorité moyenne :** le changement de salutation ne provoque plus l'erreur `this.val is not a function`.
- **AC-011 — Priorité haute :** l'initialisation du script DSR ne lève pas d'exception avant l'enregistrement du handler `selection-adresse`.

## 9. Implémentation réalisée

- Le bouton d'adresse utilise la classe `selection-adresse` et transmet son préfixe via `name` et son type via `title`.
- Le handler adresse, les fonctions associées et l'ouverture de la fenêtre sont externalisés dans `AMF.SaisieDossierDsr.js`.
- `AMF.Adresse.js` est chargé statiquement par la page administrateur.
- L'URL et le titre de la recherche personne morale sont exposés par des champs cachés.
- `AMF.RecherchePersonneMorale.js` réinitialise explicitement la fenêtre Telerik après injection.
- `AMF.RecherchePersonneMorale.js` diffère les ouvertures anticipées jusqu'à la fin de la génération AJAX et à l'initialisation de la fenêtre.
- Les iframes `framewindow` et `iframeRecherchePersonneMorale` sont créés côté JavaScript statique lorsque `safeHtml()` les a supprimés.
- Le handler de salutation utilise `$(this).val()` pour lire la valeur de l'élément DOM.
- Les sélecteurs jQuery mal fermés dans les fonctions exécutées pendant le `ready` ont été corrigés afin que les handlers délégués soient effectivement enregistrés.
- Les boutons assureur conservent leur mécanisme métier existant.

## 10. Preuves

- **P-001 — Diagnostics statiques :** aucun diagnostic signalé sur les cinq fichiers modifiés, vérifié le 2026-10-15.
- **P-002 — Inspection statique du bouton adresse :** absence d'`onclick`, présence de `selection-adresse`, `name` et `title`, vérifiée le 2026-10-15.
- **P-003 — Inspection statique de la recherche personne morale :** champs cachés URL/titre et initialisation Telerik présents, vérifiée le 2026-10-15.
- **P-004 — Contrôle de sécurité :** `AMF.Security.js` et le comportement de `safeHtml()` n'ont pas été modifiés.
- **P-005 — Validation runtime navigateur :** à exécuter pour les quatre boutons et les modes métier ; preuve non produite dans la session actuelle.
- **P-006 — Correction statique de la condition de course :** l'ouverture est mise en attente lorsque l'URL ou l'instance Telerik n'est pas encore disponible ; aucun diagnostic signalé le 2026-10-15.
- **P-007 — Correction statique de l'iframe :** les iframes supprimés par `safeHtml()` sont recréés côté JavaScript statique avant l'ouverture des fenêtres ; aucun diagnostic signalé le 2026-10-15.
- **P-008 — Correction statique du handler de salutation :** `this.val()` est remplacé par `$(this).val()` ; aucun diagnostic signalé le 2026-10-15.
- **P-009 — Correction du blocage du `ready` :** les sélecteurs jQuery mal fermés de `AMF.SaisieDossierDsr.js` ont été corrigés ; la recherche ciblée ne trouve plus de motif mal formé et `get_errors` retourne `No errors found`, vérifié le 2026-10-15.

## 11. Checkpoint

- **Phase courante :** Verify — validation runtime à obtenir.
- **TASK suivante :** exécuter les scénarios navigateur en mode `Ajout`, puis vérifier les modes verrouillés.
- **Décision :** conserver `safeHtml()` strict et externaliser tout code exécutable.
- **Blocage :** aucune exécution navigateur n'est disponible dans la session actuelle.
- **Statut de clôture :** interdit tant que P-005 n'est pas obtenu.
