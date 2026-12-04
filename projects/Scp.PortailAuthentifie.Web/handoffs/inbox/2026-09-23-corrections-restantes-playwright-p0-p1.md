# Handoff — Corrections restantes Playwright P0 + fondations P1

- **Créé par :** `memory-curator`
- **Statut :** `active`
- **Owner :** `null`
- **Owner team :** `null`
- **Créé le :** 2026-09-23
- **Vérifié le :** 2026-09-23
- **Revu le :** `null`
- **Supersedes :** `null`
- **Dépôt concerné :** `Scp.PortailAuthentifie.Playwright`
- **Périmètre mémoire :** `projects/Scp.PortailAuthentifie.Web`

## Métadonnées de contrôle

Ce handoff est un suivi entrant des réserves du lot P0 + fondations P1. Il ne
constitue pas une autorisation de modifier le code applicatif et ne couvre pas
le périmètre legacy explicitement exclu.

## État de validation

- **Confirmé :** TypeScript est OK.
- **Confirmé :** la découverte Playwright est OK avec 229 tests répartis dans
  65 fichiers.
- **Confirmé :** le runtime Playwright n’a pas été exécuté dans ce lot.
- **Confirmé :** le worker reste unique jusqu’à l’isolation de l’état métier.
- **Inféré :** les réserves ci-dessous doivent être traitées avant de conclure
  à la stabilité runtime ou d’activer le parallélisme.

## Réserves à suivre

| Sujet | Qualification | Action attendue | Critère de clôture |
|---|---|---|---|
| Fallback `PLAYWRIGHT_EXTRANET_URL` vers `PLAYWRIGHT_BASE_URL` | À valider | Décider si le fallback est autorisé par scénario et le rendre observable uniquement par un état de présence | Règle documentée, préflight cohérent et absence de valeur exposée |
| Artefacts de paiement | À valider | Déterminer les artefacts nécessaires, leur cycle de vie et leur absence de données sensibles | Artefacts identifiés, nettoyés et validés sans donnée bancaire réelle |
| Acceptation globale des dialogues | À valider | Vérifier chaque dialogue attendu et limiter l’acceptation au contexte qui le justifie | Aucun dialogue métier inattendu n’est masqué par un handler global |
| Locators globaux d’upload | À valider | Auditer les uploads restants et remplacer les ciblages globaux par un locator contextualisé lorsque nécessaire | Chaque upload vise la ligne ou le composant fonctionnel attendu |

## Règles de reprise

1. Maintenir un worker unique pendant la correction des réserves.
2. Exécuter d’abord le préflight sans afficher les valeurs des variables.
3. Après chaque correction, distinguer découverte, compilation/diagnostics et
   exécution runtime.
4. Ne pas transformer une découverte réussie en preuve d’exécution réussie.
5. Ne pas consigner de secret, token, credential, URL interne, identifiant réel,
   donnée bancaire ou donnée personnelle.

## Gate de validation restante

| Vérification | Statut |
|---|---|
| TypeScript | ✅ OK |
| Découverte Playwright | ✅ 229 tests / 65 fichiers |
| Exécution runtime | ⏳ Non exécutée |
| Fallback d’URL | ⏳ À valider |
| Artefacts de paiement | ⏳ À valider |
| Dialogues | ⏳ À valider |
| Locators d’upload | ⏳ À valider |
| Isolation de l’état métier | ⏳ À valider avant parallélisme |

## Receipts

| Date | Agent/team | Vérification ou résultat | Référence non sensible |
|---|---|---|---|
| 2026-09-23 | `memory-curator` | Capitalisation des résultats de session | Diagnostics TypeScript et découverte Playwright |
