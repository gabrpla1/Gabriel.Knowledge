# Traçabilité — SPEC-20261117-trusted-types-upload

| ID | Exigence / scénario | Code ou symbole concerné | Test / validation | Preuve | Statut |
| --- | --- | --- | --- | --- | --- |
| AC-001 / SC-001 | Préserver U+00A0 sérialisé par DOMPurify avant l’encodage final | `AMF.Security.safeTextHtml()` | Contrôle d’entrée après DOMPurify et contrôle de sortie après encodage final | PR-001 confirme la cause; PR-002 à fournir | À corriger |
| AC-002 | Afficher U+00A0, pas l’entité littérale | `AMF.Security.decodeHtmlEntities()`; `AMF.Security.safeTextHtml()`; affichage `#validationSummary` | Vérification de sortie et affichage après correctif | PR-002 à fournir | À valider |
| AC-003 / SC-003 / INV-001 | Préserver le texte sûr et ne pas interpréter le balisage | Encodage final de `safeTextHtml()` avant `.html()` | Test/contrôle positif et négatif avant/après correction éventuelle | PR-002 si implémentation requise | À valider |
| AC-004 / SC-002 | Vérifier séparément l’exception Trusted Types hors debugger | `AMF.Security.safeTextHtml()`; `AMF.SectionTelechargement.gererMessagesErreurUpload()` | Rejouer sans point d’arrêt ni appel manuel du helper | PR-003 à fournir | À valider |
| TASK-001 | Confirmer la sérialisation de l’espace insécable par DOMPurify | `decodeHtmlEntities()` puis `DOMPurify.sanitize()` | Comparer les booléens avant/après DOMPurify | PR-001 fournie par l’utilisateur | Réussi |
| TASK-002 | Préserver U+00A0 et l’encodage final | `AMF.Security.js`, `safeTextHtml()` seulement | Rouge/vert ou contrôle équivalent et revue sécurité | PR-002 | À faire |
| TASK-003 | Vérifier Trusted Types hors debugger | Flux upload | Rejeu sans debugger | PR-003 | À faire |

## Limites de preuve

Le décodage initial de `&nbsp;` en U+00A0 puis sa sérialisation par DOMPurify en `&nbsp;` sont confirmés par les booléens fournis par l’utilisateur. Le retour littéral après sanitisation explique le double encodage final. L’exception Trusted Types n’est pas attribuée au flux normal : sa pile contient une frame `eval` sous `safeTextHtml`, compatible avec le rappel manuel du helper pendant un point d’arrêt. Aucun test automatisé ni rejeu hors debugger n’a été exécuté dans cette session.
