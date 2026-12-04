# Traçabilité — SPEC-20261007-correction-upload-piece-ajax

État : **Réussi — l'utilisateur confirme le 2026-10-07 « Tous le scenarios fonctionnent », en réponse à la liste des scénarios encore ouverts. Validation fonctionnelle générale de l'ensemble des AC/SC; étapes et traces détaillées non fournies. Aucun test n'est revendiqué comme exécuté par l'agent. Les preuves Chrome/Edge antérieures restent distinctes.**

| ID | Code/symbole ciblé (prévision) | Vérification/preuve attendue | État |
|---|---|---|---|
| AC-001 / SC-001 | `AMF.SectionTelechargement.uploadDone`, `afficherNomFichier`, handlers de suppression | Confirmation générale de l'utilisateur le 2026-10-07 couvrant nom/affichage/suppression; étapes et traces détaillées non fournies. Les preuves Chrome/Edge précédentes de suppression et d'ouverture restent distinctes. | Réussi — confirmé par l'utilisateur |
| AC-002 / SC-002 | `AMF.PieceJustificative.ajouterInstancePieceRepetable`, binding du plugin | Confirmation générale de l'utilisateur le 2026-10-07 couvrant l'instance répétable même si elle est un chemin distinct; étapes et traces détaillées non fournies. | Réussi — confirmé par l'utilisateur |
| AC-003 / SC-003 / INV-001 / INV-002 | `AMF.Security.safeHtml`, affichage `.text()`, absence de handlers inline dans la vue concernée | Confirmation générale de l'utilisateur le 2026-10-07 couvrant le fragment hostile/XSS. Les preuves statiques `safeHtml`/`.text()` restent distinctes; étapes et traces détaillées non fournies. | Réussi — confirmé par l'utilisateur |
| AC-004 / SC-004 | vue et modèle de la pièce au chargement complet | Confirmation générale de l'utilisateur le 2026-10-07 couvrant le rafraîchissement; étapes et traces détaillées non fournies. | Réussi — confirmé par l'utilisateur |
| AC-005 / UC-003 | `gererMessagesErreurUpload`, appel depuis `uploadDone` | Confirmation générale de l'utilisateur le 2026-10-07 couvrant les erreurs locales/serveur/transport et la conservation des autres erreurs. Les vérifications statiques restent distinctes; étapes et traces détaillées non fournies. | Réussi — confirmé par l'utilisateur |
| AC-005 / UC-003 | `processfail` / `fail` → affichage générique | Confirmation générale de l'utilisateur le 2026-10-07 couvrant les erreurs locales/transport; l'analyse statique de `processfail` et `fail` reste une preuve distincte. Étapes et traces détaillées non fournies. | Réussi — confirmé par l'utilisateur |
| Non-régression résumé | `gererMessagesErreurUpload` | Confirmation générale de l'utilisateur le 2026-10-07 couvrant la conservation des autres erreurs. QA/reviewer confirment séparément le comportement statique; étapes et traces runtime détaillées non fournies. | Réussi — confirmé par l'utilisateur |
| TASK-001 | action de contrôleur et contrat AJAX | lecture ciblée confirmant les fragments HTML et les métadonnées déjà disponibles | Réussi |
| TASK-002 | fichiers JS/vue/serveur réellement concernés | Confirmation générale utilisateur du 2026-10-07 couvrant tous les scénarios/AC de la tâche. Étapes et traces détaillées non fournies; aucun test n'est revendiqué comme exécuté par l'agent. QA/reviewer et preuves Chrome/Edge antérieures restent distincts. | Réussi — confirmé par l'utilisateur |
| TASK-004 | `Scripts/AMF.SectionTelechargement.js` — `gererMessagesErreurUpload` | Confirmation générale utilisateur du 2026-10-07 couvrant erreurs et conservation des autres erreurs. Étapes et traces détaillées propres à la tâche non fournies; preuves statiques distinctes. | Réussi — confirmé par l'utilisateur |
| TASK-003 | suite tests et vérification navigateur | Confirmation générale utilisateur du 2026-10-07 couvrant tous les scénarios de la SPEC. Étapes et traces détaillées non fournies; aucun test n'est revendiqué comme exécuté par l'agent. Revue statique QA/reviewer et preuves Chrome/Edge antérieures restent distinctes. | Réussi — confirmé par l'utilisateur |
| Périmètre restauré | `AMF.Commun.js`, `AMF.Scripts.min.js` | Confirmé : les modifications temporaires ont été annulées; les deux fichiers sont restaurés et ne comportent aucun changement conservé pour cette correction. Le rendu et le nettoyage du résumé relèvent du gestionnaire local dans `AMF.SectionTelechargement.js`. | Confirmé statiquement |

Gate d'implémentation franchie : cadrage validé par l'utilisateur le 2026-10-07, TASK-001 documentée et au moins une carte TASK a une preuve de cadrage.

## État d'exécution — 2026-10-07

La réponse du contrôleur fournit le fragment HTML assaini; le fragment expose des champs cachés encodés pour l'initialisation cliente. Le contrat JSON a été complété avec les identifiants explicites requis par le client. Les preuves navigateur Chrome/Edge précédemment rapportées concernent les actions qui y sont décrites. La confirmation générale utilisateur du 2026-10-07 couvre séparément tous les scénarios de cette SPEC; les étapes détaillées ne sont pas fournies et aucun test n'est revendiqué comme exécuté par l'agent.

Le 2026-10-07, en réponse directe à la liste des scénarios encore ouverts, l'utilisateur a confirmé « Tous le scenarios fonctionnent ». Cette réponse est traitée comme validation fonctionnelle utilisateur de l'ensemble des AC/SC et clôt TASK-002, TASK-003 et TASK-004. Les étapes détaillées et traces individuelles ne sont pas fournies; aucun test n'est présenté comme exécuté par l'agent. Les preuves Chrome/Edge précédemment rapportées restent exactes pour les actions qu'elles documentent, mais constituent des éléments distincts de cette confirmation générale.

### Revue statique

- **Confirmé :** `safeHtml` est conservé aux deux sinks; initialisation et handlers sont appelés au chargement et après les insertions AJAX; nom rendu par `.text()`; aucune balise script ni handler inline dans la vue `SectionTransmission`.
- **État :** les scénarios SC-001 à SC-004 sont Réussi — confirmé par l'utilisateur le 2026-10-07. Les étapes et traces détaillées ne sont pas fournies; les vérifications statiques mentionnées ci-dessous restent des preuves distinctes.
- **Corrigé statiquement :** le contrat d'upload inclut désormais `IdPiece` et `IdsPiecesAjoutees`; le client utilise les identifiants de pièces ajoutées pour les avertissements et `IdPiece` pour le rapport d'erreur ciblé.
- **État :** AC-001 à AC-005 sont Réussi — confirmé par l'utilisateur le 2026-10-07. La confirmation générale couvre affichage, erreurs et conservation des erreurs étrangères; étapes et traces détaillées non fournies. Aucun test n'est revendiqué comme exécuté par l'agent.

### Correctif du résumé d'erreurs — 2026-10-07

- **Confirmé statiquement :** les erreurs d'upload sont affichées via `gererMessagesErreurUpload`; il marque et retire uniquement `li.amf-upload-validation-error`, insère via `.text()`, recalcule les classes selon les lignes restantes et préserve les autres messages du résumé. `uploadDone` lui passe la liste filtrée; `fail` et `processfail` rejoignent l'affichage générique.
- **Confirmé statiquement :** le nom et la suppression utilisent l'initialisation cliente externe au fragment assaini; `safeHtml` demeure appliqué aux insertions concernées.
- **Preuves de revue :** diagnostics statiques sans erreur sur `AMF.SectionTelechargement.js`; QA et reviewer ont confirmé la préservation statique des `<li>` non upload.
- **Périmètre retenu :** toute modification temporaire de `AMF.Commun.js` et `AMF.Scripts.min.js` a été annulée; ces fichiers sont restaurés sans changement conservé. Aucun CSS n'est modifié. Le traitement d'erreur est local au module `AMF.SectionTelechargement.js`.
- **État :** TASK-004 et AC-005 sont Réussi — confirmé par l'utilisateur le 2026-10-07. Les preuves statiques ci-dessus restent distinctes; la confirmation ne fournit pas d'étapes ou de traces détaillées.
