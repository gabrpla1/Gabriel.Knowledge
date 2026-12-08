# Décisions — SPEC-20261204-antirobot-feedback-accessibility

## DEC-001 — Mécanisme d’annonce accessible
- **État :** Retenu pour implémentation; preuve d’accessibilité à valider
- **Options :** `role="alert"`, `aria-live="polite"`, association `aria-describedby` à l’hôte.
- **Décision :** ajouter uniquement `aria-live="polite"` au message existant; ne pas ajouter simultanément de rôle assertif ni de description au widget.
- **Critères :** annonce effective, absence de double annonce avec le widget natif, compatibilité du focus et maintien du message de champ.
- **Justification :** avis lecture seule de l’architecte; une région polie est moins intrusive que `role="alert"`, et évite de cumuler les mécanismes d’annonce.
- **Preuve attendue :** test DOM et essai manuel avec lecteur d’écran disponible.

## DEC-002 — Configuration du typage Playwright
- **État :** Retenu pour implémentation; compilation à valider
- **Décision :** créer `tests/tsconfig.json` qui hérite du `tsconfig.json` de production, inclut les seuls fichiers de tests et ajoute les types Node.
- **Justification :** avis lecture seule de l’architecte; Vite utilise des entrées explicites sous `Assets`.
- **Preuve attendue :** `tsc` ciblé sur les sources, `tsc` ciblé sur les tests et `npm run build` réussis.

## DEC-003 — Tests E2E avec POST métier
- **État :** Hors périmètre
- **Décision :** ne pas exécuter les tests `E2E-04`/`E2E-05` dans cette tâche; ils nécessitent une autorisation distincte pour l’instance CRM ciblée.
