# Tâches — SPEC-20261016-adresse-administrateur

## TASK-001 — Cadrer l’investigation

- **Objectif** : établir le périmètre sûr et vérifiable du diagnostic.
- **Périmètre** : mémoire ciblée et fichiers applicatifs associés à `SaisieDossierDsrAdministrateur`, `Administrateur.Adresse` et `safeHtml`; exclusion absolue de `NE_PAS_ARCHIVER.Scp.Extranet` et des configurations sensibles.
- **Entrées** : demande utilisateur du 2026-10-16, manifeste du projet, SPEC.
- **Résultat attendu** : routage, exclusions, critères et preuves attendues définis.
- **Validation** : autorisation utilisateur explicite et routage manifeste validé.
- **Propriétaire** : orchestrateur SDD.
- **État** : Réussi.
- **Validation de cadrage** : Validée.
- **Preuve de cadrage** : accord « Oui » reçu le 2026-10-16; `path_base`, préfixe, `memory.root`, `exclusions` et `memory_exclusions` cohérents.

## TASK-002 — Localiser la chaîne d’interaction

- **Objectif** : relier le bouton rendu à son gestionnaire et à l’action attendue.
- **Périmètre** : vues, scripts, contrôleurs, modèles et helpers ciblés hors chemins exclus.
- **Entrées** : UC-001, SC-001, AC-001.
- **Résultat attendu** : cartographie rendu → sélecteur → événement → action.
- **Validation** : références exactes de fichiers et symboles.
- **Propriétaire** : dev-frontend en analyse lecture seule.
- **État** : Réussi.
- **Validation de cadrage** : Validée.
- **Preuve de cadrage** : TASK-001.
- **Preuve d’exécution** : chaîne AJAX → `safeHtml` → suppression du contenu actif → gestionnaire délégué → garde silencieuse `tWindow` documentée dans les fichiers ciblés. L’absence effective de `$.fn.tWindow` reste à observer dans le navigateur.

## TASK-003 — Évaluer `safeHtml` et les corrections antérieures

- **Objectif** : déterminer si l’assainissement ou l’encodage neutralise le bouton, son sélecteur ou son gestionnaire.
- **Périmètre** : implémentation et usages ciblés de `safeHtml`, sans configuration ni donnée sensible.
- **Entrées** : INV-001, INV-002, AC-002.
- **Résultat attendu** : hypothèses testées et cause retenue ou écartée.
- **Validation** : preuve statique et scénario reproductible proposé.
- **Propriétaire** : security et dev-frontend en lecture seule.
- **État** : Réussi.
- **Validation de cadrage** : Validée.
- **Preuve de cadrage** : TASK-001.
- **Preuve d’exécution** : allowlist DOMPurify et éléments retirés vérifiés; les alternatives qui réautorisent `onclick`, `script` ou l’injection brute sont rejetées.

## TASK-004 — Proposer et faire revoir la solution définitive

- **Objectif** : définir le correctif minimal et ses validations sans modifier le code.
- **Périmètre** : proposition, tests et non-régression uniquement.
- **Entrées** : résultats TASK-002 et TASK-003, AC-002, AC-003.
- **Résultat attendu** : solution recommandée, alternatives écartées, risques et tests.
- **Validation** : revue lecture seule et cohérence sécurité.
- **Propriétaire** : orchestrateur, reviewer et qa-validator.
- **État** : Réussi.
- **Validation de cadrage** : Validée.
- **Preuve de cadrage** : TASK-001.
- **Résultat provisoire** : déplacer les hôtes Telerik et toutes les dépendances actives dans la page parente; rendre la partielle passive et conserver les gestionnaires externes délégués.
- **Revue** : direction approuvée sous réserve d’un propriétaire unique de l’initialisation Telerik et de la validation navigateur.

## TASK-005 — Implémenter le cycle Telerik sûr pour le détail administrateur

- **Objectif** : rendre les actions Adresse, Recherche administrateur et Annuler fonctionnelles après injection AJAX, tout en gardant `safeHtml` strict.
- **Périmètre autorisé** : page `SaisieDossierDsrAdministrateur.aspx`, partial `DetailDossierDsrAdministrateur.ascx`, le mode passif ciblé du partial partagé `Areas/Octroi/Views/Shared/SelectionAdresse.ascx`, script `AMF.SaisieDossierDsr.js`, et tests Playwright dédiés si un emplacement de test applicable existe.
- **Exclusions** : `AMF.Security.js`, configurations sensibles, autres consommateurs du partial partagé sans raison démontrée, `NE_PAS_ARCHIVER.Scp.Extranet`, fichiers système/build.
- **Entrées** : UC-001, INV-001, INV-002, SC-001, AC-001 à AC-003; revue statique frontend/sécurité/QA.
- **Résultat attendu** : fragment administrateur passif; hôtes Telerik et dépendances prêts dans la page parente; handlers externes délégués et idempotents; pas de double initialisation; diagnostic non silencieux si un prérequis manque.
- **Validation** : tests ciblés, diagnostics, puis scénario navigateur adresse après chargement initial, ajout et sélection; contrôles XSS sans réouvrir `onclick`/`script`/`iframe` dans l’allowlist.
- **Propriétaire** : dev-frontend.
- **État** : Réussi.
- **Validation de cadrage** : Validée.
- **Preuve de cadrage** : autorisation « ok, tu peux avancer » du 2026-10-16 couvrant cette tranche; portée et exclusions ci-dessus; approbation de la conception sous réserves QA et reviewer.
- **Preuve d’implémentation** : page parente avec fenêtres Telerik; partielle administrateur en mode passif; `SelectionAdresse` conservant le mode actif par défaut; handlers délégués et initialiseur après les trois injections AJAX.
- **Revue** : reviewer sans défaut statique bloquant; réserve runtime levée par la validation manuelle rapportée ci-dessous.
- **Validation** : QA statique favorable; diagnostics éditeur sans erreur sur les fichiers ciblés; parcours fonctionnel complet confirmé par l’utilisateur dans Edge et Chrome le 2026-10-16.
- **État résiduel** : aucun blocage connu pour le périmètre de cette TASK. Les tests automatisés/build n’ont pas été exécutés.
- **Historique — 2026-10-16, avant les correctifs complémentaires** : le problème persistait après le premier correctif; la cause runtime n’était pas encore identifiée. Cette réserve est levée par les correctifs ultérieurs et la validation manuelle Edge/Chrome.
- **Preuve finale** : PREUVE-NAVIGATEUR-001 — l’utilisateur confirme avoir parcouru le cycle complet dans Edge et Chrome; résultat fonctionnel, rapporté le 2026-10-16.
