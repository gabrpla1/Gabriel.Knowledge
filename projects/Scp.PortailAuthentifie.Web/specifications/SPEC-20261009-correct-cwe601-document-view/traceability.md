# Traçabilité — SPEC-20261009-correct-cwe601-document-view

État : **À valider**

| ID | Code / symbole prévu | Test ou contrôle prévu | Preuve attendue | Statut |
| --- | --- | --- | --- | --- |
| AC-001 / SC-001 | `afficherFormulaireSelonNom` dans `Scripts/AMF.Commun.js` | source inspectée; aucun test runtime | PR-001 — route fixe, validation/encodage présents | À valider |
| AC-002 / SC-002 / INV-001 / INV-002 | constructeur d'URL document dans `Scripts/AMF.Commun.js` | revue sécurité après longueur exacte; Fortify non relancé | PR-001 — entrée contrainte statiquement; acceptation Fortify inconnue | À valider |
| AC-003 / SC-003 / INV-003 | consommateurs existants de `afficherFormulaire` et `ouvrirFenetre` | recherche statique; diagnostics et contrôles syntaxiques rapportés; tests non exécutés | PR-002 — sink global inchangé; régression runtime non prouvée | À valider |
| AC-004 / SC-004 / INV-004 | `Scripts/AMF.Scripts.min.js` | génération `MinifyTask` bloquée car elle écrit également le CSS | PR-003 — bundle non régénéré | Bloqué |
| TASK-001 | code de la TASK; tests existants en lecture seule | finding Fortify initial → correction partielle; Fortify/runtime en attente | PR-001 à PR-003; diagnostics source sans erreur | Bloqué |
