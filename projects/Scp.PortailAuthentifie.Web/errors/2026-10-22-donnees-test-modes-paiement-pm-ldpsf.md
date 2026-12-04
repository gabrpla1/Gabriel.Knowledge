# Données de test — modes de paiement extranet PM LDPSF (`PM_188_CHADOS`)

- **Statut :** open
- **Projet :** `scp-portail-authentifie`
- **Owner team :** non précisée (équipe données de test CRM à confirmer)
- **Créé le :** 2026-10-22
- **Vérifié le :** non vérifié (aucune exécution runtime)
- **Supersedes :** null

## Symptôme

Le test `Scp.PortailAuthentifie.Playwright/specs/extranet/AutresDemandes/payments/validation/payment-mode.spec.ts` (profil `personneMoraleLdpsf`, demande `PM_188_CHADOS`) échoue à l'assertion de liste : 5 modes reçus au lieu des 10 attendus.

- Reçus : `271f8c45-3044-e011-9712-005056902111`, `2ebcc2e1-8397-e011-87fe-005056902111`, `7aa3dc49-9533-e011-9e8c-005056902111`, `f8392462-d248-e011-a166-005056902111`, `fed2d46f-3144-e011-9712-005056902111`.
- Absents : `1a0c07f1-dd63-e111-ab62-005056902111`, `5b086ec1-a34d-ef11-b0be-0050568ca5c7` (DPA), `7aba6b05-d248-e011-a166-005056902111`, `f6a2da5a-8b16-e411-b331-005056902111`, `ffe08ea3-9533-e011-9e8c-005056902111`.

## Cause probable

Filtrage côté application, dépendant des données CRM du client de test :

- `ObtenirListeModePaiement()` (`Scp.Demandes.Mvc/Base/FormulaireController.T.CalculFraisEtape.vb`) ne retient que les modes liés au type de demande en extranet, avec `IndicDisponibleExtraNet` à vrai et statut Actif. Il retire aussi les modes à `IndicChequePersoneL` vrai si le client a l'indicateur `PMChequeRefuse`.
- `SetModePaiement()` retire le DPA (`5b086ec1`) si le client n'a pas exactement un compte DPA actif pour son NoClient.
- En extranet, la liste vient de la relation du type de demande (`RelationModePaiementPESTypeDemande`) et est filtrée sur `IndicDisponibleExtraNet`. En intranet, la liste vient de `ListeModePaiementPES` et est filtrée sur `IndicDisponibleIntranet`. Le retrait DPA intranet dépend du rôle `PESPaiementDPA` ; en extranet, il dépend des contrôles d'accès `PaiementDPALimite...` de l'utilisateur connecté, critère sans équivalent intranet.

## Correction attendue (données, hors dépôt de tests)

Pour le client `TEST_CLIENT_PM_LDPSF` :

1. Exactement un compte DPA actif pour le NoClient.
2. Les 5 modes absents liés à `PM_188_CHADOS`, avec `IndicDisponibleExtraNet` à vrai et statut Actif.
3. Pas d'indicateur `PMChequeRefuse` sur le client, sauf si le scénario l'exige.

Le test n'est pas modifié : la liste attendue de 10 modes reste conforme à `scenarios/extranet/AutresDemandes/payment-modes.md`.

## Points à vérifier

- Le premier mode attendu diffère selon les sources : `271f8c45` dans la spec extranet, `cabdd325` dans le scénario et la spec intranet.
- Le test extranet ne doit pas être réduit aux 5 modes observés sans validation métier.
- Vérifier la relation `PM_188_CHADOS` ↔ modes dans le CRM (absence probable pour les 5 modes manquants ou `IndicDisponibleExtraNet` à faux).
- Vérifier les contrôles d'accès interne `PaiementDPALimite...` de l'utilisateur extranet utilisé par le test.

## Receipt de validation

| Date | Vérification | Résultat |
| --- | --- | --- |
| 2026-10-22 | Lecture du code de filtrage et des scénarios | Réussi |
| 2026-10-22 | Exécution du test Playwright après correction des données | Non exécuté |

## Impact et limites

- Aucun identifiant de compte, secret, token, cookie, credential ou URL interne n'est consigné.
- Les GUID ci-dessus sont des identifiants de référence de modes de paiement, sans valeur d'authentification.
- La cause probable reste à confirmer par l'équipe données CRM.
