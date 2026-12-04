# Brainstorm — profils Playwright Turnstile

## Besoin

Pouvoir choisir le profil Cloudflare Turnstile approprié à chaque scénario Playwright sans relancer l’application entre les profils.

## Options

1. **Configuration par démarrage** : profil unique par instance; simple, mais impose un redémarrage ou plusieurs instances.
2. **En-tête de sélection à portée limitée** : Playwright transmet `X-Turnstile-Test-Profile` avec l’un des cinq identifiants descriptifs du mapping; le Tag Helper ne rend la clé publique correspondante qu’en `Development` et si le mode test est actif dès le démarrage. Le serveur conserve son mode, son secret et son mécanisme de vérification.
3. **Remplacement HTML dans Playwright** : pas de changement serveur, mais fragile et ne teste pas le rendu fourni par l’application.

## Proposition

Option 2 est retenue et autorisée par l’utilisateur le 2026-12-03, avec liste fermée de profils descriptifs et profil inconnu traité comme absent. Hors de `Development`, le sitekey reste résolu depuis le coffre de l’environnement par le fournisseur existant. Les scénarios Playwright de widget n’envoient aucun POST; E2E-04/-05 envoient les seuls POST de contrôle et sont inclus sans flag dans la suite locale `Development`, reliée au CRM `Unitaire`. Ils vérifient l’origine loopback et le profil `VisibleSuccess` avant soumission; E2E-04 retire le jeton et E2E-05 dépasse la longueur maximale de jeton pour forcer un refus local avant `siteverify`. Les données sont synthétiques et le défi interactif reste manuel.

## Décision et risques résiduels

L’utilisateur a accepté l’exception étroite à `INV-04` : seule la clé publique du widget varie, uniquement en `Development` et avec le mode test déjà actif au démarrage. `INV-04` reste applicable au profil de vérification serveur, au mode, au secret et à tout contournement.

Risque résiduel E2E : le code Playwright valide l’origine locale et le profil `VisibleSuccess`, mais ne détecte pas le CRM connecté. Par convention confirmée par l’utilisateur, l’instance `Development` cible CRM `Unitaire`; ne pas lancer ces tests contre une autre instance. Si un POST de contrôle atteignait le gestionnaire métier par régression, un enregistrement synthétique pourrait être créé et devrait être nettoyé. L’ancienne E2E-05 à jeton non vide a échoué après POST; vérifier/nettoyer le CRM avec le marqueur synthétique avant de lancer les scénarios révisés.
