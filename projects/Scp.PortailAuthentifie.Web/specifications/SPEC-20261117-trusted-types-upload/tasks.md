# Tâches — SPEC-20261117-trusted-types-upload

## TASK-001 — Confirmer la sérialisation de l’espace insécable par DOMPurify

- **Objectif :** établir la représentation de l’espace insécable à la sortie du décodeur puis après DOMPurify.
- **Périmètre :** chaîne de traitement de `safeTextHtml()` pour le message M002984; aucune modification de code dans cette tâche.
- **Entrées :** réponse upload; vérifications DevTools avant et après `DOMPurify.sanitize()`.
- **Résultat attendu :** confirmer que l’entité devient U+00A0 avant sanitisation puis que DOMPurify sérialise le caractère sous la forme `&nbsp;`.
- **Validation :** comparer uniquement les booléens présence d’entité / présence U+00A0 aux deux étapes.
- **Propriétaire :** utilisateur (preuve navigateur).
- **État d’exécution :** Réussi.
- **Validation de cadrage :** Validée.
- **Preuve de validation de cadrage :** approbation explicite utilisateur pour le correctif ciblé et les mises à jour documentaires.
- **Preuve d’exécution :** PR-001 — l’utilisateur a confirmé après DOMPurify `contientEntity: true`, `contientEspaceInsecable: false`; avant DOMPurify, `entreeContientEntity: true`, `espaceInsécableApresDecodage: true`.
- **Limite :** cette preuve confirme la sérialisation, pas l’absence ou la présence de l’exception Trusted Types dans un rejeu hors debugger.

## TASK-002 — Préserver l’espace insécable sérialisé avant l’encodage final

- **Objectif :** reconvertir la sérialisation textuelle `&nbsp;` de DOMPurify en U+00A0 avant l’encodage générique final, afin que l’espace reste un espace à l’affichage.
- **Périmètre :** `Scp.PortailAuthentifie.Web/Scripts/AMF.Security.js`, fonction `safeTextHtml()` uniquement; aucun autre fichier applicatif.
- **Entrées :** preuve PR-001; pipeline actuel decode → DOMPurify → encodage final.
- **Résultat attendu :** la sortie destinée au sink contient U+00A0, ne contient pas `&amp;nbsp;`, et conserve l’encodage des autres caractères spéciaux.
- **Validation :** test rouge/vert ou contrôle équivalent pour l’entrée avec espace insécable; vérifier aussi le texte contenant `&`, `<` et `>` reste encodé et que le balisage n’est pas interprété.
- **Propriétaire :** `dev-frontend`, avec revue sécurité.
- **Dépendances :** TASK-001.
- **État d’exécution :** À faire.
- **Validation de cadrage :** Validée.
- **Preuve de validation de cadrage :** preuve PR-001 fournie et choix ciblé approuvé explicitement par l’utilisateur (« Oui » après déclaration du fichier applicatif, des artefacts documentaires et des risques).
- **Preuve d’exécution attendue :** PR-002 — résultats des contrôles, diff ciblé et revue de sécurité.
- **Risques :** ne remplacer que l’entité exacte `&nbsp;` produite par le sanitizer; préserver l’encodage final. `safeHtml()` et la politique Trusted Types restent hors périmètre.

## TASK-003 — Vérifier séparément l’erreur Trusted Types en fonctionnement normal

- **Objectif :** déterminer si l’exception rapportée apparaît pendant le flux normal d’upload ou seulement pendant l’inspection DevTools imbriquée.
- **Périmètre :** rejeu navigateur du téléversement, sans modification de code.
- **Entrées :** pile d’exception rapportée, incluant la frame `eval` sous `safeTextHtml()`.
- **Résultat attendu :** présence/absence de l’exception dans la Console pendant un rejeu sans point d’arrêt et sans appel manuel du helper.
- **Validation :** recharger la page, désactiver les points d’arrêt et refaire l’upload; rapporter uniquement le booléen de présence de l’erreur.
- **Propriétaire :** utilisateur / QA navigateur.
- **État d’exécution :** À faire.
- **Validation de cadrage :** Validée pour le diagnostic en lecture seule.
- **Preuve attendue :** PR-003 — résultat du rejeu hors debugger.
- **Note :** cette TASK ne bloque pas TASK-002 et n’autorise pas à modifier DOMPurify ou une configuration Trusted Types.
