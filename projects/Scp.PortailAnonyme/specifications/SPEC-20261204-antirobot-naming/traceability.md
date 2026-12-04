# Traçabilité — SPEC-20261204-antirobot-naming

État : À valider — preuve de build/tests et recherche ciblée disponibles; contrôle des contrats et attribution des changements préexistants encore ouverts.

| ID | Fichier/symbole prévu | Contrôle/preuve attendue | État |
|---|---|---|---|
| AC-01 / BR-01 | Types et méthodes techniques ciblés Infrastructure, Web, TypeScript et tests; contrats métier Application préservés | Inspection des noms de types/fichiers ciblés et de la table de renommages; PREUVE-02 | Réussi pour les types/fichiers contrôlés; revue exhaustive des méthodes à confirmer |
| AC-02 / INV-01 | Références de code et tests, incluant pages et inscriptions DI autorisées | Build net10.0 réussi, diagnostics sans erreur et recherche ciblée d’anciens symboles sans résultat; PREUVE-01/02 | Réussi |
| AC-03 / BR-03 / BR-04 / INV-02 | Noms JSON/Cloudflare, API/framework, profils, en-tête, `data-*`, options et valeurs métier | Inspection du diff et tests existants de contrats/profils; PREUVE-02 | À valider |
| AC-04 / SC-04 | Tests unitaires anti-robot pertinents | Build net10.0 réussi; 270 tests réussis, 0 échec, 0 ignoré; PREUVE-01 | Réussi |
| AC-05 / INV-03 | Fichiers de configuration, ignorés, générés et hors périmètre | Contrôle de la liste des fichiers modifiés et absence d’E2E/POST/appels externes; PREUVE-02 | À valider |
| TASK-01 | Lot de renommage | Cadrage approuvé; PREUVE-01/02 ci-dessous; AC-03 et AC-05 encore ouverts | À valider |

## Preuves d’exécution

- **PREUVE-01 :** exécution des tests du projet Web sur net10.0 avec sortie isolée; compilation réussie et 270 tests réussis, 0 échec, 0 ignoré. Une première tentative a rencontré le verrou de DLL du processus Web déjà en cours; la sortie isolée a permis la validation sans arrêter ce processus.
- **PREUVE-02 :** recherche ciblée des anciens identifiants sans résultat dans le périmètre accessible; diagnostics IDE sans erreur; comparaison des noms de types/fichiers anti-robot ciblés concluante. La revue des contrats externes et du diff reste à confirmer, car plusieurs changements préexistants sont mélangés à l’état Git.
- **Revue QA :** verdict favorable mais partiel sur la cohérence visible des fichiers/types et références accessibles. Une requête de recherche initiale trop large a retourné des lignes isolées de déclarations dans des fichiers explicitement exclus; aucun contenu de ces fichiers n’a été ouvert ou transmis, et la revue s’est arrêtée sur ce périmètre. Ce contrôle ne certifie pas séparément AC-01 à AC-05.
- **Limite :** aucune exécution Playwright/E2E, aucun POST métier et aucun appel Cloudflare/CRM.
