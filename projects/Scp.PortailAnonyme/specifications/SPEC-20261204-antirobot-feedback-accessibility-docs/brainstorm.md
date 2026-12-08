# Brainstorm — SPEC-20261204-antirobot-feedback-accessibility-docs

État : **Brouillon**

## Problème reformulé

Le champ de vérification anti-robot présente un message unifié, mais la revue n’a pas confirmé que l’ajout dynamique est annoncé par les technologies d’assistance. Le callback de succès est censé effacer le message; ce comportement n’est pas testé. La documentation et les diagnostics TypeScript des tests ne reflètent pas entièrement le dépôt actuel.

## Options pour l’accessibilité

1. **Ajouter `role="alert"` au message.** Annonce généralement immédiate, mais peut être trop interruptive et pourrait créer une répétition avec les messages natifs Turnstile ou le focus déplacé.
2. **Ajouter une région `aria-live="polite"`.** Annonce moins intrusive; nécessite de vérifier qu’une nouvelle insertion/mise à jour de texte déclenche l’annonce dans les combinaisons cibles.
3. **Associer le widget focalisable au message via `aria-describedby` et `aria-invalid`.** Relation explicite et cohérente au champ, mais le nom/ID doit être unique si plusieurs composants sont rendus; l’annonce dépend du lecteur d’écran et du déplacement du focus.
4. **Combiner association descriptive et région live.** Plus robuste en théorie, mais risque de double annonce et de markup plus complexe.

## Décision proposée

État observé : le Tag Helper contient déjà une région `aria-live="polite"`, et le formulaire déplace le focus vers le widget après le blocage. Les tests écartent `role="alert"` et `role="status"`. Conserver cette solution minimale; la revue avec technologies d’assistance reste à effectuer, car le code seul ne prouve pas l’absence de répétition.

## TypeScript des tests

La revue architecturale confirme que le projet dédié `tests/tsconfig.json` isole déjà les tests tout en héritant du mode strict; `tsc --noEmit -p tests/tsconfig.json` a réussi. Le projet racine reste inclus dans `Assets/ts`. Ne modifier aucun tsconfig. Ajouter un script `typecheck` qui vérifie explicitement les deux projets TypeScript; l’éditeur utilise déjà le projet imbriqué des tests.

## Documentation

Actualiser README avec les projets de tests présents, distinguer les tests .NET des tests navigateur, clarifier la baseURL de Playwright et garder les scénarios POST sous avertissement explicite. Aucun POST métier n’est nécessaire pour cette mise à jour documentaire.

## Risques et questions ouvertes

- La combinaison focus, association descriptive et région live peut faire annoncer le même texte deux fois selon le lecteur d’écran.
- La présence éventuelle de plusieurs widgets exige une stratégie d’IDs uniques.
- L’application locale n’était pas disponible sur la baseURL Playwright antérieure; aucun scénario navigateur n’a encore confirmé le comportement.
- La correction de `tsconfig.json` peut affecter le build Vite si son inclusion est élargie au lieu d’isoler les tests.
