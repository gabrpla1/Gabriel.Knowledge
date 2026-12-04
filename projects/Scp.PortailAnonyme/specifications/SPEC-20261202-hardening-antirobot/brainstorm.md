# Brainstorm — SPEC-20261202-hardening-antirobot

## Options considérées

1. **Correctifs minimaux appuyés par les tests existants — retenu.** Ne pas journaliser l’objet exception; rejeter les hôtes vides au démarrage et lors de l’évaluation de réponse; ignorer les plages non globales visées par les tests; retirer seulement le compteur inutilisé. Avantage : périmètre restreint et comportement testable sans dépendance externe.
2. **Remplacer toute la classification IP par une solution exhaustive des blocs IANA.** Écarté pour cette TASK : augmente le périmètre et nécessite un choix explicite de politique, au-delà des cas couverts ici.
3. **Réarchitecturer le mode test selon la clé de site résolue de Key Vault.** À valider : requiert de confirmer le scénario de configuration et les frontières entre options, fournisseur de clé publique et fournisseur du secret. Hors périmètre courant.
4. **Réactiver les E2E serveur.** Écarté : les tests restent désactivés et les exécutions peuvent produire des effets externes; une autorisation distincte serait nécessaire.

## Décision retenue

Appliquer uniquement l’option 1 dans le périmètre de TASK-01. Les tests existants font foi pour les cas ciblés; aucune conclusion n’est tirée sur l’intégration réelle avec Cloudflare ou CRM.

## Résultat de validation — 2026-12-02

- Après ajout des parenthèses explicites au filtrage IP, les tests unitaires ciblés `AntiRobotOptionsValidatorTests` et `TurnstileVerificationAntiRobotTests` sur `net10.0` ont réussi : 112/112, 0 échec, 0 ignoré, en 1,4 s. Exécution avec `BuildProjectReferences=false`, car le serveur Web actif verrouillait la DLL de référence.
- Les parenthèses du filtrage IP constituent uniquement un regroupement explicite; aucune plage, aucun opérateur ni comportement n’a été modifié. L’inspection statique finale confirme `postAttempts` absent et `formPostAttempts` conservé; E2E-04/-05 restent inconditionnellement `skip`.
- Aucun E2E, POST, test navigateur ou appel réseau n’a été lancé. Les diagnostics IDE ciblés ne signalent aucune erreur dans `TurnstileVerificationAntiRobot.cs` après ce changement.
- Une première tentative de build complet a échoué avec MSB3027/MSB3021, la DLL de référence étant verrouillée par le serveur Web actif. Le build complet reste bloqué et n’est pas déclaré validé.
- Les tests explicites sans exception couvrent uniquement Key Vault; les autres branches reposent sur l’inspection de la source et les tests de résultat, sans assertions dédiées des journaux. Aucune validation complète du logging ni certification exhaustive IANA n’est revendiquée. Ces résultats ne valident pas une intégration réelle avec Cloudflare ou CRM.
