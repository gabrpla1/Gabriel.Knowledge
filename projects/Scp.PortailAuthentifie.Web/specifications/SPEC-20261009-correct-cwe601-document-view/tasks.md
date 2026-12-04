# TASKS — SPEC-20261009-correct-cwe601-document-view

État global : **Bloqué**

## TASK-001 — Cadrer et corriger le flux CWE-601 de consultation de pièce

- **Objectif :** empêcher que la valeur de clé de session des pièces justificatives puisse influencer la destination ouverte, tout en conservant l'ouverture légitime du document.
- **Périmètre :** conserver `Scripts/AMF.PieceJustificative.js` comme source et l'appel existant; appliquer la validation du format de clé document (32 caractères hexadécimaux) et l'encodage du paramètre dans `Scripts/AMF.Commun.js` au constructeur d'URL document. Ne pas changer `ouvrirFenetre` global. Regénérer `Scripts/AMF.Scripts.min.js` par `MinifyTask` si requis. Examiner les usages pertinents et tests disponibles; aucune modification de test incluse sans autorisation distincte. Exclure le flux Telerik d'obtention d'adresse, le projet legacy exclu et toute configuration.
- **Entrées :** signalement Fortify source `.val()` → `afficherFormulaire` → `afficherFormulaireSelonNom` → `ouvrirFenetre` → `window.open`; règles INV-001 à INV-004; scénarios SC-001 à SC-004.
- **Résultat attendu :** navigation à destination fixe, paramètre de clé encodé et validé selon le format confirmé, absence de destination contrôlée par l'entrée, autres consommateurs inchangés, sources et bundle cohérents.
- **Validation :** utiliser le signalement Fortify existant comme preuve rouge; après correction, exécuter une nouvelle analyse Fortify et vérifier la disparition de cette source-à-sink. Vérifier AC-001 à AC-004, les consommateurs des helpers, les diagnostics, la compilation/génération `MinifyTask` et le comportement sous bundle minifié. Réutiliser les tests disponibles sans les modifier; si une régression automatisée dédiée est requise, demander au préalable l'autorisation d'étendre le périmètre aux tests.
- **Propriétaire :** dev-frontend; security/reviewer pour revue de sécurité et de régression.
- **État d'exécution :** Bloqué — protection source implémentée; bundle et réanalyse Fortify en attente.
- **Validation de cadrage :** Validée.
- **Preuve de validation de cadrage :** confirmation explicite de l'utilisateur (« ok ») le 2026-10-09 en réponse à la demande de validation de cette carte et du périmètre.
- **Preuve d'implémentation :** validation de longueur exacte (32), format hexadécimal et encodage ajoutés dans `AMF.Commun.js`; revue statique sécurité sans contrôle de destination par `query`; diagnostics, `node --check` et `git diff --check` rapportés passés par dev-frontend.
- **Blocages de validation :** `MinifyTask` écrit également le CSS et cette écriture n'est pas autorisée; bundle minifié non régénéré. Réanalyse Fortify et test runtime non exécutés. La tâche reste ouverte.
