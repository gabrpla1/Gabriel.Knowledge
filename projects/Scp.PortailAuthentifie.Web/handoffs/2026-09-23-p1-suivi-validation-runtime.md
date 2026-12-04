---
project_id: scp-portail-authentifie
created_at: 2026-09-23
verified_at: 2026-09-23
owner: null
owner_team: null
status: active
supersedes: null
---

# Handoff P1 — Suivi de validation runtime Playwright

## Statut

Le lot P1 est **capitalisé et statiquement cohérent**. Le handoff reste
`active`, et non `closed`, car aucun runtime, navigateur ou environnement
distant n’a été exécuté. La clôture nécessite les critères restants ci-dessous.

## Résultats disponibles

- `PLAYWRIGHT_EXTRANET_URL` est obligatoire pour les parcours Extranet ; aucun
  fallback silencieux vers `PLAYWRIGHT_BASE_URL` n’est documenté ou implémenté
  dans le point d’entrée Extranet.
- Les specs de paiement concernées désactivent `trace`, `screenshot` et
  `video`, sans conserver d’attachment de paiement par conception.
- Les dialogues sont contrôlés par type et motif ; les dialogues inattendus
  sont rejetés et font échouer le test sans recopier leur contenu.
- Les uploads privilégient le champ de la ligne documentaire concernée ; le
  fallback global legacy est conservé comme risque résiduel explicitement
  identifié.
- La validation statique P1 rapporte TypeScript OK, découverte Playwright OK
  avec 228 tests dans 65 fichiers, vérification `git diff` OK et diagnostics
  sans erreur. Ces résultats ne constituent pas une exécution runtime.

## Critères de validation restants

1. Obtenir l’autorisation d’exécution et utiliser exclusivement un
   environnement synthétique isolé.
2. Vérifier le préflight Extranet avec configuration absente, invalide puis
   complète, sans exposer de valeur.
3. Exécuter les specs de paiement concernées et vérifier qu’aucune trace,
   capture, vidéo ou pièce jointe sensible n’est produite.
4. Provoquer, dans un cadre contrôlé, un dialogue attendu puis inattendu et
   vérifier le résultat et la non-divulgation du contenu.
5. Tester un formulaire multi-pièces et une variante legacy sans ligne afin de
   mesurer le risque du fallback global.
6. Conserver le worker unique jusqu’à preuve d’isolation de l’état métier et
   mise à jour d’une décision séparée.

## Risques résiduels

- Les contrôles statiques ne valident ni la disponibilité du navigateur ni la
  stabilité de l’application distante.
- Certains sélecteurs placeholders et variantes métier restent à confirmer.
- Le fallback legacy global peut encore sélectionner un champ ambigu dans une
  variante qui rend plusieurs champs sans ligne fonctionnelle.
- L’état métier partagé et l’absence d’isolation/nettoyage runtime empêchent
  de conclure à la stabilité ou au parallélisme.

## Handoff au prochain agent

Transmettre uniquement ce fichier, le projet `scp-portail-authentifie`, la
racine mémoire autorisée et le périmètre Playwright non sensible. Ne pas
transmettre de valeur d’environnement ni aucun chemin exclu du manifeste.

## Receipts

| Date | Agent/team | Vérification ou résultat | Référence non sensible |
|---|---|---|---|
| 2026-09-23 | `memory-curator` | Code et documentation P1 relus statiquement ; handoff maintenu actif | `README.md`, `playwright.config.ts`, `pages/extranet-entry.page.ts`, `utils/expected-dialog.ts`, `utils/upload-locators.ts` |
| 2026-09-23 | `memory-curator` | Aucun runtime, navigateur ou environnement distant exécuté pendant la capitalisation | État de validation P1 |
