---
project_id: scp-portail-authentifie
created_at: 2026-09-23
verified_at: 2026-09-23
owner_team: null
status: accepted
supersedes: null
---

# Pattern P1 — Dialogues contrôlés et rejet des dialogues inattendus

## Règle

**Confirmé :** un handler de dialogue n’accepte qu’un dialogue de type
`confirm` dont le message correspond au motif attendu par le scénario. Tout
autre dialogue est rejeté, puis le test échoue avec un message qui ne
recopie pas le contenu potentiellement sensible du dialogue.

Les scénarios déclarent leur motif attendu auprès du helper commun au lieu
d’accepter indistinctement tout dialogue navigateur.

## Vérification statique

`utils/expected-dialog.ts` vérifie le type et le motif, appelle `dismiss()` en
cas d’écart et lève une erreur générique sans journaliser le message. Les specs
concernées importent ce helper avec un motif adapté au parcours.

## Qualification

- **Confirmé :** comportement du helper et intégrations relus le 2026-09-23.
- **Inféré :** le rejet strict évite de masquer une alerte métier, un défaut de
  synchronisation ou un dialogue inattendu.
- **À valider :** exécution autorisée avec un dialogue conforme puis avec un
  dialogue non conforme, en vérifiant l’échec sans contenu de dialogue dans
  les logs.

## Périmètre et sécurité

Cette entrée ne contient aucun message réel issu d’un environnement, aucune
identité et aucune donnée sensible. Aucun runtime navigateur n’a été exécuté
pour cette capitalisation.

## Receipt

| Date | Agent/team | Vérification | Référence non sensible |
|---|---|---|---|
| 2026-09-23 | `memory-curator` | Helper et usages relus statiquement | `utils/expected-dialog.ts`, `specs/**` |
