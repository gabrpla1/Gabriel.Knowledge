# Brainstorm — SPEC-20261007-correction-upload-piece-ajax

État : **Brouillon** (2026-10-07)

## Problème
Le fragment serveur contient une initialisation inline qui est retirée par `safeHtml`. Le fragment est néanmoins inséré, mais son span de fichier reste caché et ses handlers inline ne sont pas liés.

## Options

1. **Réautoriser scripts ou handlers inline.** Rejetée : contourne le contrôle qui protège les sinks DOM et réintroduit le vecteur CWE-79.
2. **Insérer le fragment tel quel et exécuter ses scripts manuellement.** Rejetée : réintroduit l'exécution de code provenant de la réponse et rend la frontière de confiance ambiguë.
3. **Conserver le fragment assaini et initialiser les contrôles depuis un module JS de confiance à partir de métadonnées explicites.** Recommandée : séparation nette markup/comportement; nom rendu avec `.text()`; handlers liés après insertion.
4. **Remplacer entièrement la réponse HTML par une réponse JSON puis construire les éléments via DOM APIs.** Option potentiellement plus robuste à terme, mais plus invasive; à envisager seulement si l'examen du contrat existant montre que l'option 3 ne permet pas une solution sûre.

## Proposition
Privilégier l'option 3 et limiter le changement aux deux flux AJAX ciblés. Garder `safeHtml` sur les fragments, déplacer l'initialisation dans les scripts existants, et transmettre uniquement les propriétés nécessaires sous forme de données explicites. Ne pas faire confiance à un identifiant ou une valeur non validée lors de la sélection DOM.

## Risques / inconnues
- Le contrat exact de l'action de nouvelle instance et celui de la réponse d'upload restent à repérer.
- L'appel actuel au plugin upload après l'insertion doit être conservé et vérifié.
- Les tests automatisés peuvent ne pas couvrir le comportement DOM; si absent, documenter le contrôle manuel sans créer de nouvelle infrastructure non autorisée.
- Le cycle de suppression peut dépendre de la cle de contexte; la préserver sans l'exposer dans les logs.

## Décision
**À valider** : confirmer l'option 3 après inspection du contrat serveur et validation de TASK-001.
