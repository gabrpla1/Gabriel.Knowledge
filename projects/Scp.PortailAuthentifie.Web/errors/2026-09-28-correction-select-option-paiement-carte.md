# Correction `selectOption` — option de paiement carte indisponible

- **Statut :** accepted
- **Projet :** `scp-portail-authentifie`
- **Owner team :** non précisée
- **Créé le :** 2026-09-28
- **Vérifié le :** 2026-09-28
- **Supersedes :** null

## Symptôme

L'appel Playwright `selectOption` expirait parce que l'option de paiement par carte de crédit n'était pas encore disponible au moment de la sélection.

## Cause racine

La disponibilité de l'option dépend du chargement et de la mise à jour asynchrone du contrôle de paiement. La sélection pouvait donc intervenir avant que l'option soit visible et activée.

## Correction validée

Dans `Scp.PortailAuthentifie.Playwright/fixtures/payment.fixture.ts`, la sélection attend désormais par sondage que l'option de paiement ciblée soit visible et activée avant d'appeler `selectOption`.

Cette attente synchronise la sélection avec l'état réellement utilisable du contrôle et évite l'expiration prématurée de l'opération.

## Receipt de validation

| Date | Vérification | Résultat |
| --- | --- | --- |
| 2026-09-28 | Diagnostics TypeScript | Réussi |
| 2026-09-28 | Compilation locale | Réussie |
| 2026-09-28 | Test fonctionnel runtime | Non exécuté ; validation à réaliser dans un environnement autorisé |

## Impact et limites

- Le correctif concerne uniquement la fixture Playwright de paiement indiquée ci-dessus.
- Aucun identifiant de paiement, secret, token, cookie, credential, valeur de paiement ou URL interne n'est consigné.
- La validation statique est réussie ; elle ne constitue pas une preuve d'exécution fonctionnelle.
- La validation runtime reste à effectuer dans un environnement autorisé.

## Classification des faits

- **Confirmé :** expiration de `selectOption` liée à l'indisponibilité temporaire de l'option ; attente par sondage de la visibilité et de l'activation avant sélection ; diagnostics TypeScript et compilation locale réussis le 2026-09-28.
- **À valider :** comportement fonctionnel runtime dans un environnement autorisé.
