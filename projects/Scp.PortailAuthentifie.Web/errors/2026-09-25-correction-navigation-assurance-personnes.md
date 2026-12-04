# Correction de navigation — Assurance de personnes après Divulgations

- **Statut :** accepted
- **Projet :** `scp-portail-authentifie`
- **Owner team :** non précisée
- **Créé le :** 2026-09-25
- **Vérifié le :** 2026-09-25
- **Supersedes :** null

## Contexte

Le test Playwright du fichier `Scp.PortailAuthentifie.Web/Scp.PortailAuthentifie.Playwright/specs/intranet/DeclarationAnnuellePratiquesComm/assurance-personnes.spec.ts` devait accéder au menu **Assurance de personnes** dans le parcours authentifié.

## Cause

Le menu **Pratiques commerciales** est accessible après le parcours **Dossier client > Divulgations**. Une recherche directe de **Pratiques commerciales** avant l’ouverture de **Divulgations** ne respecte pas l’état de navigation attendu pour atteindre **Assurance de personnes**.

## Correction validée

Le test clique désormais sur **Divulgations** après **Dossier client**, puis recherche et utilise **Pratiques commerciales** dans ce contexte de navigation avant d’accéder à **Assurance de personnes**.

## Receipt de validation

| Date | Vérification | Résultat |
| --- | --- | --- |
| 2026-09-25 | Diagnostics statiques `get_errors` | Aucune erreur |
| 2026-09-25 | `playwright --list` | Réussi |
| 2026-09-25 | Exécution fonctionnelle du scénario | Non lancée |

## Impact et limites

- Le correctif concerne uniquement le test Playwright indiqué ci-dessus.
- Aucun catalogue partagé, fichier de configuration, secret ou donnée sensible n’est concerné.
- Le chemin legacy `NE_PAS_ARCHIVER.Scp.Extranet` est hors périmètre et n’a pas été utilisé.
- La validation fonctionnelle du scénario reste à réaliser dans un environnement de test autorisé.

## Classification des faits

- **Confirmé :** ordre de navigation corrigé ; `get_errors` sans erreur ; `playwright --list` réussi le 2026-09-25.
- **À valider :** exécution fonctionnelle du scénario.
