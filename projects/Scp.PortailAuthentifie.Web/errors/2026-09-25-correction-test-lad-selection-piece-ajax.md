# Correction du test LAD — sélection de la pièce après reconstruction AJAX

- **Statut :** accepted
- **Projet :** `scp-portail-authentifie`
- **Owner team :** non précisée
- **Créé le :** 2026-09-25
- **Vérifié le :** 2026-09-25
- **Supersedes :** null

## Contexte

Le test LAD du fichier `Scp.PortailAuthentifie.Web/Scp.PortailAuthentifie.Playwright/specs/intranet/DemandeInstitutionDepots/demande-institution-depots.spec.ts` utilisait des locators globaux. Après la reconstruction AJAX, cette portée ne permettait pas de sélectionner correctement la pièce justificative attendue.

## Cause

La reconstruction AJAX modifie le contexte DOM de la pièce justificative. Une recherche globale ne garantit donc ni la sélection des cases requises, ni l'association entre le mode électronique sélectionné, sa ligne de pièce justificative et le champ de téléversement correspondant.

## Correction validée

Le test :

1. sélectionne les cases requises ;
2. recherche un mode électronique visible et activé ;
3. récupère la ligne `.ligne-piece-justificative` via l'ancêtre du radio sélectionné ;
4. cible `input.fileUpload` dans cette ligne uniquement ;
5. vérifie le lien du fichier après le téléversement.

Cette structure limite les sélections au sous-arbre DOM de la pièce associée au radio choisi et reste adaptée à la reconstruction AJAX.

## Receipt de validation

| Date | Vérification | Résultat |
| --- | --- | --- |
| 2026-09-25 | Diagnostics statiques `get_errors` | Réussi |
| 2026-09-25 | `npx tsc --noEmit` | Réussi |
| 2026-09-25 | `playwright --list` | Réussi |
| 2026-09-25 | Exécution fonctionnelle du scénario | Non relancée : elle peut créer ou transmettre une demande |

## Impact et limites

- Le correctif concerne uniquement le test Playwright indiqué ci-dessus.
- Aucun fichier de configuration, secret ou donnée sensible n'est requis par cette correction.
- La validation fonctionnelle complète reste à effectuer dans un environnement et avec des données de test autorisés, après confirmation que le scénario ne créera ni ne transmettra une demande réelle.

## Classification des faits

- **Confirmé :** cause liée aux locators globaux après reconstruction AJAX ; stratégie de sélection corrigée ; validations statiques réussies le 2026-09-25.
- **À valider :** exécution fonctionnelle contrôlée du scénario.
