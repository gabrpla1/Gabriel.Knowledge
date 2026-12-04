# SPEC-20261117 — Rendu de l’espace insécable dans les messages d’upload

**Statut :** Spécification cadrée; implémentation ciblée à faire  
**Mode :** complet  
**Date :** 2026-11-17  
**Projet :** Scp.PortailAuthentifie.Web

## 1. Contexte et objectif

Un message d’erreur d’upload M002984 contenant `&nbsp;` semblait s’afficher littéralement. La vérification navigateur a confirmé que `decodeHtmlEntities()` transforme cette entité en espace insécable U+00A0 (`entreeContientEntity: true`, `entityApresDecodage: false`, `espaceInsécableApresDecodage: true`). Un second contrôle juste après DOMPurify a donné `contientEntity: true`, `contientEspaceInsecable: false` : DOMPurify sérialise donc l’espace en `&nbsp;`. L’encodage générique ultérieur de `&` le transforme en `&amp;nbsp;`, affiché littéralement.

Une erreur DOMPurify/Trusted Types a ensuite été rapportée pendant l’inspection. Sa pile inclut `eval (eval at safeTextHtml ...)`, après l’exécution d’une expression DevTools qui rappelait `safeTextHtml()` pendant qu’un point d’arrêt était dans cette fonction. Il reste à déterminer si l’exception se produit aussi dans le flux normal d’upload, sans appel de diagnostic imbriqué.

**Objectif :** préserver l’espace insécable retourné par DOMPurify au passage vers l’encodage final, afin que le message s’affiche comme texte sûr avec un espace et non l’entité littérale. L’erreur Trusted Types reste une question distincte à vérifier dans le flux normal.

**Bounded context :** rendu client des messages de validation d’upload dans le portail authentifié.

## 2. Vocabulaire et faits

| Terme | Définition | Statut |
| --- | --- | --- |
| `safeTextHtml` | Convertit un texte potentiellement enrichi en HTML encodé, destiné à un sink `.html()` | Confirmé statiquement |
| Erreur Trusted Types | Exception levée dans le chemin DOMPurify `sanitize()` par la politique Trusted Types du navigateur | Exception et pile rapportées par l’utilisateur; origine runtime à confirmer |
| Espace insécable | Caractère Unicode U+00A0 résultant du décodage de `&nbsp;` | Confirmé par le résultat DevTools |

- **Confirmé statiquement :** `safeTextHtml()` appelle `decodeHtmlEntities()`, tente ensuite DOMPurify, puis encode les caractères HTML avant de retourner la chaîne.
- **Confirmé par l’utilisateur :** l’entité en entrée est décodée en U+00A0; après DOMPurify, la chaîne contient `&nbsp;` et non U+00A0.
- **Cause confirmée :** l’encodage final de l’esperluette dans cette entité la transforme en texte littéral affichable `&amp;nbsp;`.
- **À valider :** l’exception Trusted Types en exécution normale, sans point d’arrêt ni rappel récursif depuis DevTools.
- **À valider :** résultat visuel final de M002984 après insertion dans le DOM.

## 3. Use case

### UC-001 — Afficher une erreur de validation d’upload

- **Acteur :** utilisateur du portail.
- **Déclencheur :** le téléversement d’une pièce entraîne une réponse contenant un message d’erreur.
- **Préconditions :** scripts runtime du portail chargés; upload AJAX terminé.
- **Flux nominal :** le client reçoit le message, le transforme en texte sûr, l’insère dans le résumé d’erreurs et l’affiche.
- **Alternative :** si la sanitisation lève une exception en exécution normale, le message ne doit ni casser le traitement des autres erreurs ni être injecté comme HTML non fiable.
- **Postcondition :** le message est affiché comme texte; les caractères de balisage ne sont pas interprétés.

## 4. Invariants et scénarios

- **INV-001 — Sortie sûre :** le contenu non fiable ne doit jamais être réinjecté comme HTML actif; l’encodage final avant `.html()` est conservé.
- **INV-002 — Périmètre ciblé :** ne pas modifier le contrôleur, les configurations, `safeHtml()` global, ni le dossier legacy exclu.

### SC-001 — Préserver U+00A0 au retour de DOMPurify

**Given** un message dont l’espace insécable est sérialisé par DOMPurify en `&nbsp;`  
**When** `safeTextHtml()` réalise son encodage final  
**Then** la sortie contient U+00A0 et ne contient pas `&amp;nbsp;`.

### SC-002 — Vérifier séparément l’erreur Trusted Types

**Given** le flux d’upload qui utilise `safeTextHtml()`  
**When** il est rejoué sans point d’arrêt ni rappel manuel depuis la Console  
**Then** l’erreur Trusted Types est documentée séparément selon qu’elle est ou non reproduite.

### SC-003 — Préserver la protection

**Given** un message contenant des caractères qui pourraient former du balisage  
**When** il est traité par le chemin d’affichage  
**Then** le balisage n’est pas interprété comme élément ou attribut actif.

## 5. Critères d’acceptation

| ID | Critère observable | Priorité | Statut |
| --- | --- | --- | --- |
| AC-001 | La sortie encodée par `safeTextHtml()` préserve l’espace U+00A0 sérialisé par DOMPurify, sans produire `&amp;nbsp;`. | Must | Confirmé comme défaut actuel; correctif à faire |
| AC-002 | M002984 affiche U+00A0 comme un espace et non la séquence littérale `&nbsp;`. | Must | À valider après correctif |
| AC-003 | Aucun contenu non fiable n’est interprété comme HTML actif après correction éventuelle. | Must | À valider |
| AC-004 | L’apparition de l’erreur Trusted Types dans le flux normal est vérifiée séparément; le correctif U+00A0 ne change ni la politique Trusted Types ni la sanitisation globale. | Must | À valider |

## 6. Exclusions et non-objectifs

- Modifier `safeHtml()` ou sa politique globale.
- Modifier les contrôleurs VB.NET, les vues, les ressources de messages ou la configuration.
- Modifier DOMPurify ou les directives Trusted Types du site sans preuve et autorisation distincte.
- Étendre l’allow-list de balises/attributs.
- Lire ou modifier `NE_PAS_ARCHIVER.Scp.Extranet`.

## 7. Preuves attendues

- **PR-001 — Sortie de DOMPurify observée :** contrôles navigateur fournis par l’utilisateur (`contientEntity: true`, `contientEspaceInsecable: false`); cause de sérialisation confirmée.
- **PR-002 — Validation du correctif ciblé :** diff de `safeTextHtml()` et tests/contrôles démontrant U+00A0 dans la sortie, l’absence de `&amp;nbsp;` et l’encodage sûr du balisage.
- **PR-003 — Vérification Trusted Types hors débogueur :** rejeu normal sans point d’arrêt ni appel DevTools imbriqué; reste indépendant du correctif U+00A0.

## 8. État de workflow

Le bootstrap documentaire est créé et la preuve après DOMPurify valide le cadrage de TASK-002. L’implémentation ciblée peut commencer. La TASK de reproduction Trusted Types hors debugger reste ouverte et ne bloque pas ce correctif indépendant.
