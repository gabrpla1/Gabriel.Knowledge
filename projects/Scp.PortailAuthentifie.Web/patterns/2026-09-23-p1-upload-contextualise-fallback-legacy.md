---
project_id: scp-portail-authentifie
created_at: 2026-09-23
verified_at: 2026-09-23
owner_team: null
status: accepted
supersedes: 2026-09-23-playwright-upload-piece-justificative-locator.md
---

# Pattern P1 — Upload contextualisé par ligne documentaire

## Règle

**Confirmé :** l’upload d’une pièce justificative doit cibler le champ de
fichier dans la ligne documentaire concernée :
`.ligne-piece-justificative` puis `input.fileUpload:visible`. Le scénario doit
sélectionner la pièce et son mode de transmission avant d’attendre la
visibilité du champ.

La fixture accepte un `Locator` explicite lorsqu’un scénario connaît la ligne
à utiliser. Sans locator fourni, elle recherche d’abord un champ visible dans
les lignes documentaires.

## Fallback legacy et risque résiduel

**Confirmé :** un fallback global vers le premier `input.fileUpload:visible`
reste présent uniquement pour les variantes legacy qui ne rendent aucune ligne
`.ligne-piece-justificative`.

**Risque résiduel :** ce fallback ne permet pas de garantir l’association avec
la bonne pièce si plusieurs champs globaux sont visibles. Il doit être retiré
ou remplacé dès qu’un conteneur fonctionnel contextualisé est confirmé pour la
variante concernée. Il ne doit jamais prendre le dessus lorsqu’un locator de
ligne est fourni.

## Vérification statique

- `utils/upload-locators.ts` privilégie les lignes documentaires et isole le
  fallback legacy.
- `fixtures/upload.fixture.ts` accepte un locator optionnel et échoue si
  aucun champ visible n’est disponible.
- Les specs P1 ciblent le locator depuis la ligne de la pièce sélectionnée.

## Qualification

- **Confirmé :** structure des locators, propagation du locator et fallback
  explicitement identifié relus le 2026-09-23.
- **Inféré :** le ciblage par ligne réduit les uploads associés à une mauvaise
  pièce lorsque plusieurs champs sont présents.
- **À valider :** exécution sur une variante legacy sans ligne, puis sur un
  formulaire multi-pièces, avec vérification du ciblage et de l’absence de
  sélection ambiguë.

## Périmètre et sécurité

Aucun nom de fichier réel, contenu de document, identifiant client ou donnée
sensible n’est consigné. Aucun dépôt applicatif hors de la suite Playwright
n’est concerné.

## Receipt

| Date | Agent/team | Vérification | Référence non sensible |
|---|---|---|---|
| 2026-09-23 | `memory-curator` | Locators, fixture et usages P1 relus statiquement | `utils/upload-locators.ts`, `fixtures/upload.fixture.ts`, `specs/**` |
