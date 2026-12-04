# Brainstorm — SPEC-20261117-trusted-types-upload

**Statut :** Brouillon  
**Date :** 2026-11-17

## Reformulation

Le décodage de l’entité est vérifié et l’utilisateur a confirmé qu’après DOMPurify la valeur contient `&nbsp;`, pas U+00A0. L’encodage générique de l’esperluette explique l’affichage littéral. L’erreur Trusted Types rapportée reste un diagnostic distinct à reproduire hors de l’inspection imbriquée.

## Options

| Option | Description | Avantage | Risque / condition | Décision proposée |
| --- | --- | --- | --- | --- |
| A — Rejouer hors debugger | Désactiver les points d’arrêt et exécuter l’upload normalement, sans appeler `safeTextHtml()` depuis la Console | Distingue directement le flux applicatif de l’instrumentation de diagnostic | Nécessite un rejeu navigateur par l’utilisateur | Faire en premier |
| B — Aucun correctif | Si l’erreur ne survient que pendant l’évaluation DevTools imbriquée, clore le diagnostic sans changement de code | Évite un changement inutile dans un helper partagé de sécurité | Le message doit tout de même être vérifié dans le flux normal | Retenue conditionnellement |
| C — Repli local après exception DOMPurify | Si l’exception est reproduite en fonctionnement normal et la cause confirmée, traiter l’échec en restant sur le chemin texte et encodage existant | Limite la portée au helper utilisé par le texte d’upload | Doit prouver le maintien du traitement des balises, sauts de ligne et encodage sûr; ne pas masquer une cause environnementale sans analyse | Option à évaluer après PR-001 |
| D — Normaliser le `&nbsp;` sérialisé après DOMPurify | Reconvertir l’entité exacte en U+00A0 avant l’encodage générique final | Traite la cause observée sans désactiver la sanitisation ni élargir l’allow-list | Vérifier que la sortie conserve l’encodage des autres caractères spéciaux et qu’aucun balisage n’est interprété | Retenue; TASK-002 |
| E — Modifier la configuration/politique Trusted Types ou DOMPurify globalement | Changer la politique du site ou la bibliothèque partagée | Peut traiter une incompatibilité générale si elle est démontrée | Hors périmètre autorisé, impact transversal et sécurité; configuration interdite | Rejetée pour ce lot |

## Décision proposée

Appliquer le correctif ciblé de l’option D : préserver l’espace U+00A0 quand DOMPurify le sérialise en `&nbsp;`, avant l’encodage final. Ne pas ajouter de `catch` et ne pas modifier la politique Trusted Types dans ce lot. Rejouer ultérieurement l’upload sans point d’arrêt pour déterminer séparément si l’exception appartient au flux normal.

## Questions ouvertes

- L’erreur Trusted Types apparaît-elle lorsque l’upload est rejoué avec les points d’arrêt désactivés ?
- Le correctif conserve-t-il le texte littéral saisi comme `&nbsp;` distinct d’un espace insécable réel après le pipeline complet ?
- Le contrôle final confirme-t-il que les autres caractères HTML restent encodés ?

## Risques à conserver

- `safeTextHtml()` est un helper partagé; un changement peut affecter d’autres rendus textuels.
- Ne pas réactiver `safeHtml()` ni réduire globalement la sanitisation.
- Un fallback n’est acceptable qu’avec l’encodage final intact et une preuve que le balisage non fiable reste inerte.
