# PAT-PLAYWRIGHT-002 — Ciblage explicite d’une pièce justificative pour l’upload

**Date :** 2026-09-23  
**Statut :** Confirmé — correctif Playwright validé  
**Projet :** `scp-portail-authentifie`  
**Dossier mémoire :** `projects/Scp.PortailAuthentifie.Web`  
**Branche :** Non précisée  
**Périmètre :** Tests Playwright et fixture d’upload uniquement

## Problème

Dans le formulaire legacy de pièces justificatives, cocher la pièce ne suffit
pas à rendre le scénario d’upload fiable. Le mode de transmission doit également
être sélectionné et le champ de fichier doit être recherché dans la ligne de la
pièce concernée.

Un ciblage global du premier `input` visible peut sélectionner le mauvais champ
lorsque plusieurs pièces sont présentes dans le formulaire.

## Règle validée

Pour téléverser une pièce justificative :

1. sélectionner la pièce concernée ;
2. sélectionner le mode de transmission **« Électronique »** ;
3. attendre que le champ `fileUpload` soit visible ;
4. cibler l’`input` de fichier à l’intérieur de la ligne
   `.ligne-piece-justificative` correspondant à la pièce sélectionnée ;
5. effectuer l’upload sur ce `Locator` explicite.

La fixture d’upload accepte désormais un `Locator` optionnel. Lorsqu’il est
fourni, ce locator est utilisé directement ; aucun fallback implicite vers le
premier `input` visible ne doit prendre le dessus.

## Pattern de test

```text
lignePiece = ligne correspondant à la pièce
sélectionner la pièce dans lignePiece
sélectionner « Électronique » dans lignePiece
attendre que le champ fileUpload de lignePiece soit visible
champUpload = input de fichier dans lignePiece
fixtureUpload(..., champUpload)
```

Le locator doit rester limité à la ligne de la pièce justificative concernée,
par exemple en construisant la recherche depuis
`.ligne-piece-justificative` puis en descendant vers son `input` de fichier.

## Pourquoi

La visibilité du champ dépend du mode de transmission. Le ciblage local à la
ligne garantit que le fichier est associé à la bonne pièce même lorsque le
formulaire contient plusieurs champs d’upload visibles ou rendus dans le DOM.

## Prévention des régressions

- Ne pas considérer la seule coche de la pièce comme une préparation suffisante.
- Ne pas utiliser un sélecteur global équivalent à « premier input visible ».
- Conserver le paramètre `Locator` optionnel afin de préserver les appels
génériques de la fixture tout en permettant un ciblage précis pour les pièces
justificatives.
- Vérifier explicitement la visibilité de `fileUpload` après le choix
  « Électronique ».

## Vérification

Correctif confirmé le 2026-09-23 à partir du comportement attendu du formulaire
legacy et du scénario Playwright concerné. Aucun code applicatif ni fichier de
configuration n’est concerné par ce pattern.
