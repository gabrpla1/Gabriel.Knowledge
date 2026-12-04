# SPEC-20261007-correction-upload-piece-ajax

- **État :** le 2026-10-07, en réponse à la liste des scénarios encore ouverts, l'utilisateur a confirmé : « Tous le scenarios fonctionnent ». Cette confirmation est considérée comme validation fonctionnelle utilisateur de l'ensemble des scénarios et critères de cette SPEC. Les étapes détaillées et les traces par scénario ne sont pas fournies; elle ne constitue pas une exécution de tests par l'agent. Les preuves Chrome/Edge précédemment rapportées restent distinctes. Conformité statique également confirmée par QA et reviewer.
- **Date :** 2026-10-07
- **Mode :** complet
- **Projet :** Scp.PortailAuthentifie.Web

## 1. Contexte

Après l'ajout AJAX d'une pièce justificative, son nom de fichier et l'action de suppression restent masqués jusqu'au rafraîchissement de la page. L'analyse statique a établi que le fragment retourné contient une initialisation JavaScript inline, alors que `AMF.Security.safeHtml` assainit le fragment avant insertion et retire le script. Le span est initialement masqué et son affichage est normalement activé par cette initialisation.

- **Acteur :** utilisateur du portail qui ajoute une pièce justificative.
- **Bounded context :** saisie des pièces justificatives et téléversement dans le portail authentifié.
- **Confirmé :** l'insertion AJAX utilise `safeHtml`; l'initialisation inline est présente dans la vue; `safeHtml` ne permet pas les scripts.
- **Inféré :** l'absence d'initialisation après insertion explique le nom et le bouton de suppression invisibles.
- **Confirmé :** l'action de répétition retourne un fragment HTML; la réponse d'upload retourne le HTML du groupe, dont les modèles contiennent les métadonnées nécessaires.
- **Confirmé :** le client consultait des propriétés absentes (`pieceAjoutee`, `idPiece`) alors que le contrôleur retourne une liste `piecesAjoutee`; une réponse de validation peut contenir des messages sans faire échouer le transport AJAX.
- **Confirmé lors de la réévaluation :** toute modification du helper global `ListeMsgErreur` et du bundle minifié a été annulée; `AMF.Commun.js` et `AMF.Scripts.min.js` sont restaurés et ne comportent aucun changement de cette correction.
- **Confirmé :** le gestionnaire local `gererMessagesErreurUpload` dans `AMF.SectionTelechargement.js` crée le `ul` si nécessaire, insère les textes avec `.text()`, marque uniquement ses propres éléments `li.amf-upload-validation-error`, efface uniquement ces éléments et recalcule les classes à partir des lignes restantes. Les autres erreurs du résumé sont conservées.
- **Confirmé :** `uploadDone` transmet au gestionnaire la liste filtrée des messages d'upload à afficher.
- **Confirmé par revue statique le 2026-10-07 :** les callbacks `fail` et `processfail` rejoignent l'affichage générique d'erreur; les messages serveur sont traités par le gestionnaire local appelé depuis `uploadDone`.
- **Confirmé le 2026-10-07 :** le changement final de gestion du résumé est limité à `AMF.SectionTelechargement.js`; aucun changement n'est conservé dans le helper global ni le bundle minifié.
- **Confirmé par l'utilisateur le 2026-10-07 :** essais fonctionnels Chrome et Edge réussis pour le flux nominal de pièce; ces essais précèdent le correctif du résumé d'erreurs et ne valident pas AC-005.
- **Confirmé par l'utilisateur le 2026-10-07 :** après le correctif recentré sur le module d'upload et la restauration du helper/bundle globaux, il rapporte comme réussis dans Chrome et Edge l'ajout de plusieurs pièces, des formats permis et non permis, la suppression d'un fichier téléversé et l'ouverture d'un fichier ajouté. Il avait aussi indiqué auparavant « fonctionne maintenant ». Il s'agit de preuves rapportées par l'utilisateur, pas de tests exécutés par l'agent. Les étapes exactes et les résultats détaillés par fichier ne sont pas fournis.
- **Confirmé par l'utilisateur le 2026-10-07 :** en réponse directe à la liste des scénarios encore ouverts, « Tous le scenarios fonctionnent ». Cette validation générale couvre le nom/affichage/suppression, les formats valides et invalides, le bouton répétable s'il est distinct, le rafraîchissement, le fragment hostile/XSS, les erreurs locales/serveur/transport et la conservation des autres erreurs. Les étapes détaillées et les résultats par scénario ne sont pas fournis; aucun test n'est revendiqué comme exécuté par l'agent.

## 2. Vocabulaire

| ID | Terme | Définition | Statut |
|---|---|---|---|
| VOC-001 | Fragment AJAX | HTML partiel renvoyé pour une pièce ajoutée ou mise à jour | Confirmé |
| VOC-002 | Métadonnées d'upload | Valeurs nécessaires à l'affichage et aux actions, notamment le nom du fichier et le contexte de document | À valider |
| VOC-003 | Initialisation cliente | Code JavaScript de confiance exécuté explicitement après insertion du fragment assaini | Confirmé |

## 3. Cas d'utilisation

### UC-001 — Afficher une pièce téléversée sans rechargement
- **Acteur :** utilisateur authentifié.
- **Déclencheur :** téléversement réussi via la fenêtre de pièces justificatives.
- **Préconditions :** pièce sélectionnée et réponse d'upload acceptée.
- **Flux nominal :** le client assainit et insère le HTML; initialise ensuite la pièce via des données explicites; affiche le nom comme texte et rend disponible l'action supprimer.
- **Postconditions :** nom et suppression sont visibles et fonctionnels sans rafraîchissement.
- **Alternative :** si l'assainissement ne conserve pas un fragment utilisable ou si les métadonnées requises manquent, aucune donnée non assainie n'est injectée et une erreur visible ou un comportement sûr est conservé.

### UC-002 — Ajouter une instance répétable de pièce
- **Acteur :** utilisateur authentifié.
- **Déclencheur :** activation du bouton d'ajout d'une instance.
- **Préconditions :** type de pièce permettant les répétitions.
- **Flux nominal :** le fragment assaini est inséré; ses contrôles sont initialisés par du JavaScript externe au fragment; le contrôle d'upload reste opérationnel.
- **Postconditions :** la nouvelle instance peut être utilisée sans exécuter de script inline.

### UC-003 — Signaler un téléversement invalide

- **Acteur :** utilisateur authentifié.
- **Déclencheur :** la validation locale rejette un fichier avant l'envoi, le serveur rejette ou avertit un fichier téléversé, ou le transport AJAX échoue.
- **Préconditions :** une tentative d'upload a été envoyée.
- **Flux nominal :** les erreurs serveur sont affichées dans le résumé par le gestionnaire local; les avertissements restent distincts. Un rejet local ou un échec de transport affiche un message générique. La suppression d'une erreur d'upload ne retire pas les erreurs de validation étrangères à l'upload; les textes sont ajoutés de manière sécurisée.
- **Postconditions :** l'utilisateur reçoit un message exploitable; les rapports associés ciblent les pièces via leurs identifiants explicites.

## 4. Règles et invariants

- **BR-001 — Confirmé :** toute réponse HTML AJAX reste passée par `AMF.Security.safeHtml` avant insertion.
- **INV-001 — Confirmé :** aucune réponse serveur n'est rendue exécutable en réautorisant les balises script, les gestionnaires inline ou un équivalent.
- **INV-002 — Confirmé :** le nom de fichier est affiché comme texte (API `.text()` ou équivalent sûr), jamais comme HTML.
- **BR-002 — Confirmé :** les métadonnées strictement nécessaires proviennent des champs du modèle rendu et sont encodées comme attributs; aucune donnée de contexte n'est ajoutée aux journaux.

## 5. Scénarios

### SC-001 — Upload réussi
**Étant donné** une pièce affichée dans la fenêtre, **quand** son téléversement AJAX réussit, **alors** le nom et le lien de suppression deviennent visibles sans rechargement, et la suppression garde son comportement.
**État de validation :** Réussi — confirmé par l'utilisateur le 2026-10-07 dans sa confirmation générale de l'ensemble des scénarios; étapes détaillées non fournies.

### SC-002 — Instance répétable
**Étant donné** une pièce permettant une instance répétable, **quand** l'utilisateur l'ajoute puis téléverse un fichier, **alors** les contrôles d'upload et l'affichage de pièce fonctionnent sans script inline.
**État de validation :** Réussi — confirmé par l'utilisateur le 2026-10-07 dans sa confirmation générale de l'ensemble des scénarios; étapes détaillées non fournies.

### SC-003 — Contenu hostile
**Étant donné** un fragment contenant une balise ou un attribut exécutable, **quand** le fragment est inséré, **alors** le contenu exécutable est neutralisé et le nom de fichier est toujours traité comme texte.
**État de validation :** Réussi — confirmé par l'utilisateur le 2026-10-07 dans sa confirmation générale de l'ensemble des scénarios; étapes détaillées non fournies.

### SC-004 — Rafraîchissement
**Étant donné** une pièce téléversée, **quand** la page est rafraîchie, **alors** le nom et l'action de suppression restent visibles et cohérents avec l'état serveur.
**État de validation :** Réussi — confirmé par l'utilisateur le 2026-10-07 dans sa confirmation générale de l'ensemble des scénarios; étapes détaillées non fournies.

## 6. Critères d'acceptation

- **AC-001 :** après un upload réussi, le nom de fichier et l'action supprimer sont visibles sans rafraîchissement et leurs actions fonctionnent.
- **AC-002 :** l'ajout d'une instance répétable puis son upload initialise correctement les contrôles sans script inline.
- **AC-003 :** `safeHtml` demeure appliqué à chaque insertion concernée; les scripts/gestionnaires inline du fragment ne sont pas exécutés; le nom de fichier est rendu en texte.
- **AC-004 :** l'affichage après rafraîchissement reste correct.
- **AC-005 :** si la validation locale rejette le fichier avant l'envoi, un message est visible; en cas d'erreur serveur, chaque message apparaît dans `validationSummary`, même sans liste `ul` initiale; en cas d'échec transport/réponse illisible, un message générique est visible, sans injection de réponse brute ni suppression d'erreurs étrangères à l'upload.
- **État de validation AC-001 :** Réussi — confirmé par l'utilisateur le 2026-10-07 dans sa confirmation générale de l'ensemble des scénarios; étapes détaillées non fournies.
- **État de validation AC-002 :** Réussi — confirmé par l'utilisateur le 2026-10-07 dans sa confirmation générale de l'ensemble des scénarios, y compris le bouton répétable s'il constitue un chemin distinct; étapes détaillées non fournies.
- **État de validation AC-003 :** Réussi — confirmé par l'utilisateur le 2026-10-07 dans sa confirmation générale de l'ensemble des scénarios; les vérifications statiques de `safeHtml` et du rendu texte restent des preuves distinctes.
- **État de validation AC-004 :** Réussi — confirmé par l'utilisateur le 2026-10-07 dans sa confirmation générale de l'ensemble des scénarios; étapes détaillées non fournies.
- **État de validation AC-005 :** Réussi — confirmé par l'utilisateur le 2026-10-07 dans sa confirmation générale de l'ensemble des scénarios, couvrant rejet local, erreurs serveur/transport et conservation des autres erreurs; étapes détaillées non fournies.
- **Priorité :** AC-001 et AC-003 bloquants; AC-002 et AC-004 requis pour non-régression.

## 7. Portée

- **Code modifié :** `Scripts/AMF.PieceJustificative.js`, `Scripts/AMF.SectionTelechargement.js`, `Views/Shared/EtapePiecesJustificatives.SectionTransmission.ascx`, `Scp.Demandes.Mvc/Base/FormulaireController.T.PiecesJustificativesEtape.vb`.
- **Validation :** l'utilisateur confirme le 2026-10-07 que tous les scénarios de cette SPEC fonctionnent, couvrant l'ensemble des AC/SC, dont l'affichage, les formats, l'instance répétable, le rafraîchissement, le fragment hostile/XSS et les erreurs avec conservation des autres erreurs. Les étapes détaillées ne sont pas fournies et aucun test n'est revendiqué comme exécuté par l'agent. Les essais Chrome/Edge précédemment rapportés demeurent des preuves distinctes.
- **Tests :** tests automatisés existants dans le périmètre applicatif uniquement; pas de nouveaux artefacts de test hors conventions du projet sans validation du propriétaire.
- **Exclusions :** configuration, secrets, répertoire legacy explicitement exclu et composants non liés au parcours visé.
- **Hors périmètre :** changement global de politique DOMPurify/safeHtml, refonte générale du téléversement, modification d'autres consommateurs de safeHtml.

## 8. TASK de cadrage

### TASK-001 — Identifier et corriger l'initialisation du flux AJAX des pièces
- **Objectif :** rendre visibles et fonctionnels le nom du fichier, la suppression et les contrôles d'upload après insertion AJAX, sans désactiver la sanitisation.
- **Périmètre :** les deux flux d'insertion AJAX identifiés, la vue de pièce concernée, leur contrat serveur et les tests associés existants.
- **Entrées :** fragment HTML actuel, métadonnées serveur nécessaires, comportements du flux après rafraîchissement.
- **Résultat attendu :** initialisation cliente explicite après insertion; nom affiché via texte; suppression et upload fonctionnels; aucun script/handler inline requis.
- **Validation :** AC-001 à AC-004 et SC-001 à SC-004 vérifiés par tests automatisés disponibles et/ou preuve manuelle documentée; contrôle statique du maintien de `safeHtml`.
- **Propriétaire :** dev-frontend (coordination avec dev-backend si le contrat serveur doit changer).
- **État d'exécution :** Réussi — confirmé par l'utilisateur le 2026-10-07 dans sa confirmation générale de l'ensemble des scénarios; aucune exécution de test n'est revendiquée par l'agent et les étapes détaillées ne sont pas fournies.
- **Validation de cadrage :** Validée.
- **Preuve de validation du cadrage :** le 2026-10-07, l'utilisateur a confirmé explicitement le périmètre comprenant scripts, vue, action serveur, tests associés et artefacts SDD.
