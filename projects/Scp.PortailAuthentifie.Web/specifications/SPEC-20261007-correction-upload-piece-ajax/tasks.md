# Tâches — SPEC-20261007-correction-upload-piece-ajax

État du document : le 2026-10-07, en réponse à la liste des scénarios encore ouverts, l'utilisateur a confirmé : « Tous le scenarios fonctionnent ». Cette confirmation est considérée comme validation fonctionnelle utilisateur de l'ensemble des scénarios et critères de la SPEC. Les étapes détaillées et traces par scénario ne sont pas fournies; aucun test n'est revendiqué comme exécuté par l'agent. Les preuves Chrome/Edge précédemment rapportées restent distinctes.

## TASK-001 — Cadrer les flux d'upload AJAX et leur contrat serveur
- **Objectif :** localiser le rendu du fragment et les données disponibles pour l'initialisation cliente après sanitisation.
- **Périmètre :** flux `_ActionObtenirInstancePieceRepetable`, réponse d'upload, vue `EtapePiecesJustificatives.SectionTransmission.ascx`, tests existants liés au parcours.
- **Entrées :** code client et vues déjà identifiés; recherche ciblée dans contrôleurs/services et tests autorisés.
- **Résultat attendu :** chemins réels des actions et tests, contrat de réponse établi sans lecture de configuration ni de données sensibles.
- **Validation :** inspection statique ciblée et lecture des tests pertinents; exclusions vérifiées.
- **Propriétaire :** orchestrateur / dev-backend selon découverte.
- **État :** Réussi — lecture ciblée terminée; l'action retourne le fragment de la pièce et celui d'upload contient déjà la liste HTML du groupe.
- **Validation de cadrage :** Validée.
- **Preuve :** confirmation explicite de l'utilisateur le 2026-10-07 du périmètre comprenant scripts, vue, action serveur et tests associés; investigation statique initiale a identifié le fragment et l'appel `safeHtml`.

## TASK-002 — Implémenter l'initialisation sûre du fragment
- **Objectif :** initialiser les contrôles après insertion sans scripts ou handlers inline et afficher les métadonnées comme texte.
- **Périmètre :** scripts, vue et contrat serveur minimaux uniquement.
- **Entrées :** résultats de TASK-001; TASK-001 validée.
- **Résultat attendu :** implémenter les comportements AC-001, AC-002, AC-003 et AC-005, conserver la politique `safeHtml`, utiliser un contrat explicite et afficher le rejet local du fichier avant l'envoi.
- **Validation :** tester les erreurs serveur/transport et validation locale (`processfail`), puis inspecter l'absence de contournement XSS.
- **Propriétaire :** dev-frontend; dev-backend si le contrat nécessite un changement.
- **État : Réussi — confirmé par l'utilisateur le 2026-10-07.** Sa confirmation générale « Tous le scenarios fonctionnent », donnée en réponse à la liste des cas encore ouverts, est traitée comme validation fonctionnelle de l'ensemble des AC/SC couverts par cette tâche. Les étapes détaillées et traces par scénario ne sont pas fournies; aucun test n'est revendiqué comme exécuté par l'agent. Les constats statiques QA/reviewer et les preuves Chrome/Edge antérieures demeurent distincts.
- **Validation de cadrage :** Validée.
- **Preuve de cadrage :** le périmètre de correction minimale, maintien de `safeHtml`, initialisation explicite et tests a été confirmé par l'utilisateur le 2026-10-07.
- **Preuve attendue :** sorties de tests et revue statique des sinks/handlers concernés.

## TASK-003 — Vérifier et revoir la correction
- **Objectif :** démontrer les critères d'acceptation et l'absence de régression.
- **Périmètre :** parcours upload initial, instance répétable, suppression, erreurs serveur et transport, rendu après rafraîchissement, assainissement.
- **Entrées :** correction de TASK-002.
- **Résultat attendu :** AC-001 à AC-004 avec preuves explicites; écarts restants déclarés.
- **Validation :** qa-validator puis revue lecture seule.
- **Propriétaire :** qa-validator / reviewer.
- **État : Réussi — confirmé par l'utilisateur le 2026-10-07.** « Tous le scenarios fonctionnent » répond à la liste des cas restant à valider et couvre fonctionnellement l'ensemble des scénarios/critères de la SPEC. Les étapes détaillées et traces par scénario ne sont pas fournies; aucun test n'est revendiqué comme exécuté par l'agent. La revue statique QA/reviewer et les preuves Chrome/Edge antérieures demeurent des éléments distincts.
- **Validation de cadrage :** Validée.
- **Preuve de cadrage :** les validations de non-régression et de maintien de la protection XSS sont comprises dans le périmètre confirmé par l'utilisateur le 2026-10-07.
- **Preuve attendue :** résultats de tests, erreurs statiques disponibles et checklist de sécurité.

## TASK-004 — Isoler le rendu et le nettoyage des erreurs d'upload
- **Objectif :** afficher les erreurs d'upload dans `#validationSummary` sans modifier le comportement du helper global ni supprimer les erreurs d'autres validations.
- **Périmètre :** gestionnaire local `gererMessagesErreurUpload` dans `Scripts/AMF.SectionTelechargement.js`; aucune modification de `AMF.Commun.js`, du bundle minifié ou des CSS.
- **Entrées :** messages `listeErreur` reçus par `uploadDone`; résumé rendu par la vue hôte.
- **Résultat attendu :** le gestionnaire crée au besoin la liste, ajoute les messages filtrés comme texte, marque et supprime uniquement `li.amf-upload-validation-error`, recalcule les classes selon les lignes restantes et conserve les erreurs étrangères au parcours.
- **Validation :** contrôle statique avec et sans `<ul>`, présence d'erreurs étrangères avant/après succès, remplacement des messages d'upload et insertion text-safe; test navigateur requis pour clôture.
- **Propriétaire :** dev-frontend.
- **État : Réussi — confirmé par l'utilisateur le 2026-10-07.** Sa confirmation générale couvre aussi les erreurs locales/serveur/transport et la conservation des autres erreurs. Les étapes détaillées et traces propres à TASK-004 ne sont pas fournies; aucun test n'est revendiqué comme exécuté par l'agent. Les preuves statiques QA/reviewer restent distinctes et le helper global/bundle demeurent restaurés.
- **Validation de cadrage :** Validée.
- **Preuve de validation du cadrage :** confirmation utilisateur « ok » le 2026-10-07 couvrant la lecture et la correction de `AMF.Commun.js`, du client d'upload, de la vue, du contrôleur et des artefacts SPEC.
- **Preuve statique :** `gererMessagesErreurUpload` crée le `ul` si nécessaire, marque et retire uniquement `li.amf-upload-validation-error`, conserve les autres éléments, insère les textes avec `.text()` et recalcule les classes depuis les lignes restantes; `uploadDone` transmet la liste filtrée; `fail` et `processfail` rejoignent l'affichage générique. Diagnostics sans erreur sur le fichier et revue QA/reviewer le 2026-10-07. `AMF.Commun.js` et `AMF.Scripts.min.js` sont restaurés, sans changement conservé.
- **Validation utilisateur :** « Tous le scenarios fonctionnent », le 2026-10-07, couvre le périmètre de TASK-004 et les AC/SC associés. Les étapes détaillées et traces propres à chaque cas ne sont pas documentées; aucun test n'est revendiqué comme exécuté par l'agent.
