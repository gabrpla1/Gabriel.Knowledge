# Tâches — SPEC-20261008-correction-recherche-adresse-ajax

État du document : **En cours**.

## TASK-001 — Cadrer le flux AJAX et les règles de municipalité
- **Objectif :** identifier le flux de recherche d'adresse, confirmer la cause probable et fixer les critères sans affaiblir la protection XSS.
- **Périmètre :** scripts et vues de validation d'adresse, tests Playwright pertinents, paquet SPEC centralisé.
- **Entrées :** rapport utilisateur et précédent SPEC-20261007-correction-upload-piece-ajax.
- **Résultat attendu :** flux et règles actuelles documentés; cause liée au cycle du fragment AJAX; AC/SC testables.
- **Validation :** inspection du retour `_ActionRecherche`, des sélecteurs et de l'initialisation; preuve de cadrage utilisateur.
- **Propriétaire :** orchestrateur.
- **État :** Réussi — inspection statique ciblée terminée le 2026-10-08.
- **Validation de cadrage :** Validée.
- **Preuve :** l'utilisateur a autorisé le 2026-10-08 la création de la SPEC et la correction du code et des tests dans le périmètre annoncé (« ok »); le manifeste routé permet le paquet SPEC. Le flux constaté dans les vues/scripts confirme le sujet à traiter.

## TASK-002 — Initialiser le fragment d'adresse assaini
- **Objectif :** rétablir le remplissage et les changements de municipalité après retour AJAX sans exécuter du code fourni par la réponse.
- **Périmètre :** code applicatif de validation d'adresse nécessaire uniquement et un test Playwright ciblé dans le dossier MiseAJourCoordonnees, si le parcours permet une fixture sûre; aucune modification de configuration, des helpers globaux ou du projet legacy exclu.
- **Entrées :** SPEC AC-001 à AC-004; TASK-001 validée; comportement actuel de `AMFSubmit` et `AMF.Security.safeHtml`.
- **Résultat attendu :** initialisation cliente de confiance après insertion; code postal/recherche, changement de rue et règle d'ambiguïté opérationnels; `safeHtml` conservé.
- **Validation :** test rouge avant implémentation, puis test vert; contrôle statique des sinks XSS et tests de non-régression pertinents.
- **Propriétaire :** dev-frontend; demande d'escalade si un changement backend/global devient nécessaire.
- **État :** À valider — correction locale implémentée; exécution Playwright non disponible dans cette session.
- **État :** À valider — la recherche nominale est rapportée fonctionnelle dans Chrome et Edge; validation des autres scénarios et exécution Playwright encore ouvertes.
- **Validation de cadrage :** Validée.
- **Preuve de validation de cadrage :** autorisation explicite « ok » le 2026-10-08 couvrant SPEC, code et tests; TASK-001 documente les observations et la limite de périmètre.
- **Preuve statique :** initialisation réappelable définie dans `AMF.ValidationAdresse.Trouver.js`; événements délégués liés après remplacement; `AMFSubmit` conserve l'appel à `AMF.Security.safeHtml`. Diagnostics éditeur sans erreur sur les deux scripts JavaScript. Test `validation-adresse-ajax.spec.ts` étendu, mais non exécuté.
- **Validation utilisateur — AC-001/SC-001 :** le 2026-10-08, l'utilisateur rapporte que la recherche fonctionne maintenant dans Chrome et Edge. Les étapes/traces ne sont pas détaillées; AC-002 à AC-004 et l'exécution Playwright restent à valider.

## TASK-003 — Vérifier et revoir
- **Objectif :** démontrer AC-001 à AC-004 et l'absence de régression ou contournement XSS.
- **Périmètre :** test Playwright d'adresse et revue statique des seuls fichiers de la correction.
- **Entrées :** implémentation de TASK-002.
- **Résultat attendu :** chaque critère porte un résultat et une preuve nommée; les validations non exécutées restent À valider.
- **Validation :** test Playwright ciblé dans l'environnement explicitement configuré, diagnostics statiques, revue QA/reviewer; aucune configuration ni donnée sensible lue ou imprimée.
- **Propriétaire :** qa-validator / reviewer.
- **État :** À faire.
- **Validation de cadrage :** Validée.
- **Preuve de validation de cadrage :** périmètre de test et de revue inclus dans l'autorisation « ok » du 2026-10-08.
