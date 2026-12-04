# Brainstorm — SPEC-20261008-correction-recherche-adresse-ajax

État : **Brouillon** (2026-10-08)

## Problème

Dans la fenêtre d'adresse canadienne, les résultats de recherche sont retournés en HTML partiel et injectés via `AMFSubmit` après passage par `AMF.Security.safeHtml`. Le fragment inclut les scripts qui, au chargement initial, attachent les interactions de rue et calculent `Municipalite`; la liste de balises autorisées par le sanitizer ne comprend pas `script`.

## Options

1. **Réautoriser les scripts ou handlers inline, ou insérer le fragment non assaini.** Rejetée : contourne la protection CWE-79.
2. **Exécuter manuellement les scripts reçus dans la réponse.** Rejetée : exécute du code provenant du fragment et recrée une frontière de confiance dangereuse.
3. **Conserver le fragment assaini et initialiser ses éléments depuis un module JavaScript de confiance après remplacement.** Recommandée : reproduit le pattern de SPEC-20261007, garde l'assainissement et limite le changement au flux adresse.
4. **Remplacer le contrat HTML par du JSON puis reconstruire tout le DOM.** Non retenue en première intention : plus invasive; à reconsidérer seulement si le markup assaini ne permet pas une initialisation sûre.

## Proposition

D'abord tester la cause en test Playwright ou par reproduction contrôlée. Si confirmée, déplacer l'initialisation de `AMF.ValidationAdresse.Trouver.js` vers une fonction explicite appelable après `AMFSubmit` a inséré le fragment, sans script inline ni changement de la policy `safeHtml`. La logique d'initialisation doit traiter les sélecteurs présents, préserver la règle d'ambiguïté de municipalité et être réappelable après chaque remplacement DOM.

## Risques et questions à lever en implémentation

- Les appels `AMFSubmit` sont synchrones dans le code observé, mais le comportement et le point d'initialisation doivent être vérifiés avec le vrai DOM.
- L'action de sélection de rue remplace aussi un fragment et nécessite que ses événements soient réinitialisés.
- Un test Playwright complet peut dépendre d'un service externe de recherche d'adresses ou de données de profil; privilégier une fixture sûre sans secret ou donnée personnelle.
- Ne pas modifier `AMFSubmit` ou `AMF.Security.safeHtml` globalement pour résoudre un seul cas.

## Décision de cadrage

Piste 3 retenue pour Plan, sous réserve que le test/reproduction confirme que les scripts du fragment sont retirés et que leur absence produit la régression. Toute nécessité de toucher au helper global, au backend ou à la configuration impose un arrêt et une nouvelle autorisation.

## État après implémentation initiale — 2026-10-08

- **Mis en œuvre statiquement :** piste 3; le code de confiance expose une initialisation réappelable et les événements de rue sont délégués; `safeHtml` n'a pas été modifié.
- **À valider :** exécuter le test Playwright ciblé pour confirmer le séquencement réel et les AC-001 à AC-004. Aucun résultat runtime n'est affirmé dans cette session.
