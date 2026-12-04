# Tâches — SPEC-20261009-preserver-municipalite-existante

État du document : **Critères fonctionnels rapportés OK; gates automatisées et revue formelle ouvertes** (2026-10-09).

## TASK-001 — Valider le cadrage de la régression initiale
- **Objectif :** confirmer les critères observables et le périmètre avant toute modification.
- **Périmètre :** uniquement le comportement de l'initialisation dans `AMF.ValidationAdresse.Trouver.js` et son test Playwright ciblé.
- **Entrées :** symptôme utilisateur; observations statiques déjà consignées dans `specification.md`.
- **Résultat attendu :** AC-001 à AC-004 validés et scénario de test sans valeur personnelle réelle.
- **Validation :** confirmation explicite utilisateur du cadrage ci-dessus.
- **Propriétaire :** utilisateur / orchestrateur.
- **État :** Réussi.
- **Validation de cadrage :** Validée.
- **Preuve de validation :** « Oui » de l'utilisateur le 2026-10-09, en réponse au périmètre explicitement annoncé : test rouge ciblé, correction dans le seul script d'initialisation, test Playwright ciblé et création des artefacts SPEC; arrêt requis si la donnée est absente du rendu serveur.

## TASK-002 — Test rouge et correction minimale
- **Objectif :** préserver la municipalité initiale sans casser le calcul suivant une recherche.
- **Périmètre :** `AMF.ValidationAdresse.Trouver.js` et le seul test `validation-adresse-ajax.spec.ts`.
- **Entrées :** TASK-001 cadrée et validée; AC-001 à AC-004.
- **Résultat attendu :** test d'ouverture initiale échouant avant la correction, puis réussi après; scénarios de recherche existants préservés.
- **Validation :** test rouge/vert et non-régression non démontrés. Le 2026-10-09, Chromium a dépassé le blocage SSL, puis l'authentification de la fixture a échoué avant l'ouverture de la page d'adresse; la recherche n'a pas trouvé la ligne du client de test pour ce profil. La municipalité n'a pas été testée.
- **Propriétaire :** dev-frontend.
- **État :** À valider — l'utilisateur confirme manuellement le fonctionnement des critères AC-001 à AC-004 sous Chrome et Edge (2026-10-09), sans traces détaillées. La preuve automatisée rouge/vert et la non-régression ne sont pas démontrées. La preuve runner précédente reste échouée avant assertions : `ERR_CERT_DATE_INVALID`, puis l'authentification fixture ne trouve pas le profil requis.
- **Limite de preuve :** `ignoreHTTPSErrors` est temporaire et ne démontre pas une correction TLS.
- **Validation de cadrage :** À valider.
- **Preuve attendue :** `preuve-municipalite-au-chargement-initial`.

## TASK-003 — Vérifier et revoir
- **Objectif :** démontrer les critères et l'absence de fuite de données d'adresse.
- **Périmètre :** test et script de TASK-002 seulement.
- **Entrées :** code et preuve de TASK-002.
- **Résultat attendu :** statut par AC fondé sur résultats réels; valeurs d'adresse jamais copiées dans les sorties.
- **Validation :** qa-validator et reviewer en lecture seule; scénarios de recherche relancés si le runner est disponible.
- **Propriétaire :** qa-validator / reviewer.
- **État :** À valider — la revue reviewer n'a pas eu lieu. Les diagnostics statiques et la confirmation manuelle des critères par l'utilisateur sont disponibles, mais ne remplacent pas la revue formelle. La preuve Playwright précédente reste échouée avant assertions (`ERR_CERT_DATE_INVALID`, puis profil non trouvé à l'authentification fixture).
- **Validation de cadrage :** À valider.
- **Preuve attendue :** résultat de validation Playwright et revue statique ciblée.

## Gate

Gate de démarrage satisfaite : TASK-001 possède `Validation de cadrage : Validée` et la preuve correspondante. **Checkpoint du 2026-10-09 :** l'utilisateur rapporte les critères fonctionnels AC-001 à AC-004 et SC-001 à SC-003 confirmés manuellement sous Chrome et Edge; critères fonctionnels rapportés OK, sans traces détaillées. TASK-002 reste À valider, car le TDD rouge/vert automatisé n'a pas été démontré; TASK-003 reste À valider, car la revue reviewer n'a pas eu lieu. Le runner précédent a échoué avant assertions : `ERR_CERT_DATE_INVALID`, puis l'authentification fixture n'a pas trouvé le profil requis. Aucun test automatisé réussi n'est revendiqué. Toute nécessité de modifier le contrôleur, le modèle, les vues, les fixtures ou la configuration impose toutefois l'arrêt et une nouvelle autorisation.
