# PAT-PLAYWRIGHT-004 — Factorisation par canal et documentation fonctionnelle

**Date de vérification :** 2026-09-23  
**Statut :** Confirmé  
**Projet :** `scp-portail-authentifie`  
**Dossier mémoire :** `projects/Scp.PortailAuthentifie.Web`  
**Périmètre :** Helpers, fixtures et documentation fonctionnelle Playwright hors code applicatif

## Règle validée

Factoriser les comportements communs dans des helpers réutilisables tout en
laissant à chaque canal la navigation qui lui est propre :

- les fixtures de coordonnées partagent `selectToday` via
  `utils/contact-preferences.ts` ;
- les fixtures de communications partagent la recherche de grille et le
  téléchargement via `utils/communications-securisees.ts`, auquel la navigation
  propre au canal est fournie comme fonction ;
- `intranet.fixture.ts` mutualise l’accès final à un client via `accessSelectedClient`
  et conserve les menus spécialisés dans les scénarios qui les requièrent.

Cette séparation évite les duplications sans imposer un parcours intranet ou
extranet à un autre canal.

## Structure documentaire fonctionnelle

Standardiser la documentation sous `Scp.PortailAuthentifie.Playwright/scenarios`
avec :

- un `README` d’orientation ;
- `assets.md` pour les ressources nécessaires ;
- `catalogue-fonctionnel.md` comme index des scénarios ;
- un `README` dédié à chaque canal, notamment Intranet et Extranet.

Chaque entrée du catalogue décrit le contexte, les critères, les étapes, les
assets, le résultat attendu et la référence automatisée correspondante.

## Vérification

Pattern confirmé le 2026-09-23. Huit tests ciblés coordonnées/communications ont
été exécutés avec un bilan de 11 tests passés et 0 échec. Les diagnostics
TypeScript ciblés ne signalent aucune erreur.

Aucun secret, URL, identifiant client, courriel ou donnée personnelle n’est
consigné ici. Aucun code applicatif ni scénario Playwright n’est modifié par
cette entrée mémoire.
