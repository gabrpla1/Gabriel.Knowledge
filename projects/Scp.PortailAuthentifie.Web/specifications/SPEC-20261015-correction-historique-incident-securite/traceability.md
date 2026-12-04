# Traçabilité — SPEC-20261015-correction-historique-incident-securite

**Statut :** À valider  
**Date :** 2026-10-15  

| ID | Fichier ou symbole | Test / validation | Preuve | Statut |
|---|---|---|---|---|
| BR-001 | `AMF.GestionIncidentSecurite.js`, gestionnaire `BoutonHistoriqueTransmission` | Vérifier l’appel `rebind()` et l’URL Telerik | P-001, P-003 | À valider runtime |
| BR-002 | `GestionIncidentSecuriteController.Index()` | Vérifier que l’action reste GET et n’est plus ciblée par le clic | P-001, P-002 | À valider runtime |
| INV-001 | `AMF.Security.safeHtml()` | Revue de l’allowlist ; aucun ajout de `script` | P-003 | Réussi |
| INV-002 | `Index.aspx`, `grilleHistoriqueTransmission` | Vérifier que la grille est rendue hors du fragment AJAX | P-001, P-003 | Réussi |
| INV-003 | `AMF.GestionIncidentSecurite.js`, injection `incident-selection-content` | Vérifier l’usage de `AMF.Security.safeHtml(data)` | P-001, P-003 | Réussi |
| UI-001 | `Index.aspx`, conteneur `detail-selection-incident-securite` | Vérifier que la grille suit le détail, ne recouvre pas les champs et reste centrée | P-001, P-004 | Réussi statique |
| SC-001 | Bouton `SubmitButton.BoutonHistoriqueTransmission` | Scénario Playwright ciblé ; aucune requête POST vers `Index` | P-002 | À valider |
| SC-002 | `DivGrilleHistoriqueTransmission`, `grilleHistoriqueTransmission` | Scénario Playwright ciblé ; grille visible et bouton `Télécharger` | P-002 | À valider |
| SC-003 | Injection de la sélection d’incident | Revue statique de la sanitisation | P-001, P-003 | Réussi |
| AC-001 | Contrat MVC `Index` GET | Test runtime ciblé | P-002 | À valider |
| AC-002 | `_RemplirGrilleHistoriqueTransmission` | `waitForRequest` et statut HTTP 200 | P-002 | À valider |
| AC-003 | `DivGrilleHistoriqueTransmission` | `toBeVisible()` et présence de `Télécharger` | P-002 | À valider |
| AC-004 | `Document/ValiderEtAfficher` ou `Document/Afficher` | Popup et réponse PDF HTTP 200 | P-002 | À valider |
| AC-005 | `AMF.Security.safeHtml` | Revue de non-régression CWE-79 | P-001, P-003 | Réussi |
| AC-006 | Périmètre applicatif autorisé | Vérification des fichiers modifiés et exclusions | P-001 | Réussi |
| TASK-001 | Cadrage de la cause | Analyse contrôleur / vue / JS / test | P-001 | Réussi |
| TASK-002 | Déplacement de la grille | Inspection `Index.aspx` et vue partielle | P-001, P-003 | Réussi |
| TASK-003 | Gestionnaire délégué | Inspection JavaScript et diagnostics | P-001 | Réussi |
| TASK-004 | Validation fonctionnelle | Exécution du scénario Playwright | P-002 | À valider |
| TASK-005 | Revue sécurité | Inspection ciblée | P-001, P-003 | Réussi |
| TASK-006 | Correction de l’alignement | Inspection de la structure HTML et des styles de conteneur | P-001, P-004 | Réussi statique |

## Preuves

- **P-001 — Diagnostics statiques :** aucune erreur signalée sur les fichiers modifiés et le test, vérifié le 2026-10-15.
- **P-002 — Exécution Playwright :** preuve attendue ; non produite dans cette session.
- **P-003 — Inspection manuelle :** la grille est dans la page principale, le détail reste sanitizé et le script inline de la vue partielle a été retiré.
- **P-004 — Contrôle de mise en page statique :** `detail-selection-incident-securite` et `incident-selection-content` contiennent les flottants ; `DivGrilleHistoriqueTransmission` est placé après le contenu de sélection avec `clear: both` et centrage relatif, vérifié le 2026-10-15.
