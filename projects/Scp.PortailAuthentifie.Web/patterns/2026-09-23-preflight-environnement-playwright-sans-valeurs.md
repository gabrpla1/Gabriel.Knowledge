# Pattern — Préflight d’environnement sans exposition des valeurs

- **Date de vérification :** 2026-09-23
- **Projet :** `scp-portail-authentifie`
- **Statut :** `accepted`
- **owner_team :** `null`
- **created_at :** 2026-09-23
- **verified_at :** 2026-09-23
- **review_due :** `null`
- **supersedes :** `null`
- **Périmètre :** préflight et configuration d’exécution des tests Playwright

## Règle

**Confirmé :** effectuer un préflight avant l’exécution afin de vérifier la
présence des variables obligatoires, sans jamais afficher leur valeur.

Le préflight doit :

1. maintenir une liste explicite des noms de variables obligatoires ;
2. détecter l’absence ou la valeur vide avant le lancement des scénarios ;
3. échouer rapidement avec un message indiquant uniquement le nom de la
   variable manquante et l’action attendue ;
4. limiter les logs à des états de présence, par exemple `présente` ou
   `absente` ;
5. ne jamais imprimer, concaténer dans un rapport ou persister les valeurs,
   chemins sensibles, tokens ou identifiants associés.

## Variables suivies

**Confirmé :** les variables `PLAYWRIGHT_BASE_URL` et
`PLAYWRIGHT_EXTRANET_URL` font partie du périmètre de suivi de la configuration
Playwright.

**À valider :** la liste complète des variables obligatoires et la règle
fonctionnelle applicable à chacune doivent être arrêtées avant de considérer le
préflight comme une garantie exhaustive.

## Qualification de la règle de fallback

**À valider :** le fallback de `PLAYWRIGHT_EXTRANET_URL` vers
`PLAYWRIGHT_BASE_URL` ne doit être conservé que s’il est explicitement accepté
pour le scénario concerné. Le préflight doit rendre ce choix visible dans son
statut, sans exposer les valeurs, et signaler toute variable réellement
requise qui reste absente.

## Prévention des régressions

- Ne pas journaliser un objet de configuration complet.
- Ne pas afficher les valeurs dans un message d’erreur, une trace ou un
  artefact de test.
- Ne pas transformer une variable facultative en obligation implicite sans
  documenter la règle.
- Ne pas utiliser le fallback pour masquer une configuration extranet
  incomplète.

## Validation disponible

**Inféré :** le pattern est cohérent avec une exécution Playwright soumise à un
préflight sécurisé. Le runtime n’ayant pas été exécuté dans le lot courant,
son comportement en conditions réelles reste à confirmer.

Aucun secret, token, credential, URL interne ou valeur d’environnement n’est
consigné dans cette entrée.
