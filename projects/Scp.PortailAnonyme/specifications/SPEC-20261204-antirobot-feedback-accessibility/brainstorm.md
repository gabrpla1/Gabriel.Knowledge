# Brainstorm — SPEC-20261204-antirobot-feedback-accessibility

## Problème

L’erreur anti-robot est ajoutée dynamiquement à une zone de validation, puis le focus va au widget. La revue a relevé que les technologies d’assistance pourraient ne pas être averties du message. Les tests ne couvrent pas encore explicitement l’effacement après l’arrivée du jeton. Le README et le diagnostic TypeScript des tests ont aussi des lacunes.

## Options pour l’annonce accessible

1. **`role="alert"`** — annonce immédiate, potentiellement intrusive et susceptible de doublonner l’annonce ou le focus du widget.
2. **`aria-live="polite"` sur la zone existante** — annonce sans interrompre une lecture en cours; solution candidate, à valider avec les tests et les technologies d’assistance prises en charge.
3. **Association `aria-describedby` du widget à la zone** — relie le texte à l’élément focalisé; exige de confirmer la sémantique du conteneur Turnstile et la gestion d’identifiants uniques si plusieurs composants sont rendus.

**Proposition :** évaluer d’abord `aria-live="polite"` sur le `span.text-danger` existant, sans `role="alert"`, et confirmer qu’elle n’entre pas en conflit avec le focus programmatique ou les messages natifs Turnstile. Décision finale : **À valider par l’architecte** (TASK-001).

## Effacement après réussite

- Ajouter un test qui déclenche le callback de réussite après l’affichage du message.
- Vérifier que le texte s’efface et qu’aucune soumission ne part automatiquement.
- Garder le refus serveur inchangé lorsque le jeton absent/invalide parvient au serveur.

## Typage TypeScript

- Le `tsconfig.json` production inclut uniquement `Assets/ts/**/*`; l’éditeur signale pourtant `node:crypto` dans le Playwright spec.
- Option candidate : fichier de configuration TypeScript dédié aux tests, avec types Node, sans élargir les sources produites par Vite.
- Ne pas modifier le fichier de configuration avant avis architectural et vérification de la réussite CLI déjà rapportée.

## README

- Ajouter les projets Web.Tests et Infrastructure.Wcf.Tests à la table de structure.
- Remplacer l’affirmation que le projet de tests couvre seulement Application.
- Distinguer les commandes .NET, Playwright sans POST et E2E POST.
- Clarifier la baseURL Playwright (`1284` par défaut) par rapport à l’URL du profil de lancement (`51612`) et expliquer comment la surcharger sans démarrer une instance externe.

## Risques et critères de choix

- Priorité : annonce compréhensible, pas de double annonce, maintien du focus et absence d’auto-soumission.
- La validation Playwright nécessite un serveur local actif; l’échec précédent était un refus de connexion.
- Les tests E2E POST métier restent hors périmètre, même si le serveur local est disponible.
