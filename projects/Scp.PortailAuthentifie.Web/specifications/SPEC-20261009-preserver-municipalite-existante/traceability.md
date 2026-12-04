# Traçabilité — SPEC-20261009-preserver-municipalite-existante

État : **Critères fonctionnels rapportés confirmés manuellement; gates automatisées et revue formelle ouvertes** (2026-10-09).

| ID | Code/symbole | Test/validation | État |
|---|---|---|---|
| SC-001 / AC-001 / BR-001 | `AMF.ValidationAdresse.Trouver.js`, initialisation `initialiserResultat()` / `chargerMunicipalite()`; test `validation-adresse-ajax.spec.ts` | Confirmé manuellement par l'utilisateur sous Chrome et Edge (2026-10-09), sans traces détaillées. La preuve runner précédente est distincte et a échoué avant assertions | Confirmé manuellement (déclaré par l'utilisateur) |
| SC-002 / AC-002 / INV-002 | `AMF.ValidationAdresse.Trouver.js`; test `validation-adresse-ajax.spec.ts` | Confirmé manuellement par l'utilisateur sous Chrome et Edge (2026-10-09), sans traces détaillées. Aucun résultat automatisé réussi revendiqué | Confirmé manuellement (déclaré par l'utilisateur) |
| SC-003 / AC-003 / BR-002 | règle client pour rue « Autre » | Confirmé manuellement par l'utilisateur sous Chrome et Edge (2026-10-09), sans traces détaillées. Aucun résultat automatisé réussi revendiqué | Confirmé manuellement (déclaré par l'utilisateur) |
| INV-001 / AC-004 | Assertion et sortie du test ciblé | Confirmé manuellement par l'utilisateur sous Chrome et Edge (2026-10-09), sans traces détaillées; la preuve runner précédente a échoué avant assertions | Confirmé manuellement (déclaré par l'utilisateur) |
| TASK-001 | `specification.md`, `tasks.md` | Validation explicite des AC et du périmètre par l'utilisateur le 2026-10-09 | Réussi |
| TASK-002 | Script JS et test Playwright autorisés | Critères fonctionnels rapportés confirmés manuellement par l'utilisateur; TDD rouge/vert automatisé non démontré. Preuve runner précédente échouée avant assertions : `ERR_CERT_DATE_INVALID`, puis authentification fixture ne trouve pas le profil requis. Ne pas revendiquer de test automatisé réussi | À valider |
| TASK-003 | Fichiers de TASK-002 | Diagnostics statiques et confirmation manuelle existent; revue reviewer non réalisée | À valider |

**Checkpoint (2026-10-09) :** critères fonctionnels SC-001 à SC-003 et AC-001 à AC-004 rapportés OK par l'utilisateur sous Chrome et Edge, sans traces détaillées. Gates automatisées et revue formelle ouvertes. La preuve précédente du runner reste un échec avant assertions (`ERR_CERT_DATE_INVALID`, puis profil de fixture introuvable à l'authentification); elle ne contredit pas le rapport manuel et n'est pas une preuve automatisée de réussite.
