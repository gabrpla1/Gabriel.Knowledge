# Plan de tests Playwright — non-régression et vulnérabilités

- **Projet :** `scp-portail-authentifie`
- **Date :** 2026-09-10
- **Statut :** Plan proposé — exécution à valider
- **Dépôt applicatif cible :** `scp-portail-authentifie-web` (selon le manifeste)
- **Sources et environnements :** uniquement via les paramètres d’exécution de la CI ou du poste de test ; aucune URL, donnée réelle ou valeur sensible n’est inscrite dans ce plan.

## 1. Objectif

Construire une suite Playwright de non-régression fonctionnelle et de contrôles de sécurité ciblés sur les parcours authentifiés du portail. La suite doit vérifier que les écrans, validations, appels AJAX, cookies, uploads, aperçus et impressions continuent de fonctionner sans réintroduire de défauts d’authentification, d’autorisation, de gestion de session, d’injection ou d’exposition de données.

Le plan couvre les contrôles navigateur et les observations réseau nécessaires. Il ne remplace ni un audit de code, ni un test d’intrusion autorisé, ni une validation de l’infrastructure LDAP ou de paiement.

## 2. Périmètre

### Inclus

- Connexion et déconnexion ; maintien et expiration de session.
- Sélection d’un client et contrôle de l’isolation des données.
- Paiement avec données de test synthétiques.
- Déclaration de formation minimale.
- Déclaration de formation continue.
- Gestion d’une adhésion entreprise.
- Recherche de personne morale.
- Ajout, validation, remplacement et suppression de pièces justificatives.
- Upload de fichiers valides, invalides, trop volumineux et aux extensions trompeuses.
- Erreurs de validation et erreurs AJAX : affichage sûr, absence de fuite d’information et récupération utilisateur.
- Cookies et attributs observables côté navigateur.
- Aperçu et impression.
- Vérification du comportement LDAP à valider avec l’équipe habilitée.

### Exclus

- Tests destructifs ou de charge.
- Contournement d’un paiement réel.
- Utilisation de comptes, personnes, entreprises, fichiers ou numéros réels.
- Lecture ou modification de configuration, secrets, credentials, mots de passe, chaînes de connexion ou fichiers exclus par le manifeste.
- Vérification de l’implémentation serveur complète : les constats Playwright doivent être complétés par une revue SAST/DAST et une analyse des journaux masqués.

## 3. Formulaires et fonctionnalités impactés

| Domaine | Fonctionnalités à couvrir | Risques principaux |
|---|---|---|
| Accès | Connexion, session, déconnexion, expiration | Authentification faible, fixation de session, session persistante |
| Client | Sélection et changement de client | Accès horizontal, exposition de données |
| Paiement | Saisie, confirmation, retour après paiement | Rejeu, altération de montant, fuite de données |
| Formation minimale | Saisie obligatoire, validation, enregistrement | Validation contournée, CSRF, XSS stockée |
| Formation continue | Saisie de plusieurs éléments et justificatifs | Contrôle métier incomplet, upload dangereux |
| Adhésion entreprise | Création, modification, rattachement | Autorisation, injection, doublon/rejeu |
| Personne morale | Recherche et sélection | Injection LDAP/SQL, énumération |
| Justificatifs | Upload, aperçu, remplacement, suppression | Upload non restreint, XSS, traversal, fuite |
| AJAX | Validations et recherches asynchrones | CSRF absent, erreurs verbeuses, état incohérent |
| Aperçu / impression | Génération et ouverture d’un aperçu | Open redirect, XSS, exposition de document |

## 4. Vulnérabilités CWE ciblées

| CWE | Contrôle Playwright associé |
|---|---|
| CWE-287 — Improper Authentication | Connexion avec identifiants synthétiques invalides, accès direct sans session |
| CWE-352 — Cross-Site Request Forgery | Soumission de formulaires et appels AJAX sans jeton ou avec jeton invalide |
| CWE-384 — Session Fixation | Rotation de l’identifiant de session après connexion |
| CWE-613 — Insufficient Session Expiration | Déconnexion, expiration et réutilisation d’un contexte authentifié |
| CWE-639 — Authorization Bypass Through User-Controlled Key | Changement d’identifiant client/document dans les requêtes observées |
| CWE-79 — Improper Neutralization of Input During Web Page Generation | Champs texte, messages d’erreur, recherche et nom de fichier avec marqueurs inoffensifs |
| CWE-90 — LDAP Injection | Recherche de personne morale avec caractères de contrôle synthétiques |
| CWE-89 — SQL Injection | Valeurs de recherche et champs identifiants, uniquement marqueurs non destructifs |
| CWE-434 — Unrestricted Upload of File with Dangerous Type | Extension, contenu, MIME et double extension |
| CWE-22 — Path Traversal | Nom de fichier contenant des séquences de chemin synthétiques |
| CWE-400 — Uncontrolled Resource Consumption | Taille et nombre de fichiers bornés par la politique de test |
| CWE-601 — URL Redirection to Untrusted Site | Paramètres de retour, aperçu et impression avec destination non autorisée |
| CWE-200 — Exposure of Sensitive Information | Réponses, erreurs, HTML, URL et téléchargements |
| CWE-209 — Generation of Error Message Containing Sensitive Information | Erreurs AJAX et erreurs de validation |
| CWE-614 / CWE-1275 — Cookie Security | `Secure`, `HttpOnly`, `SameSite`, portée et durée des cookies |
| CWE-311 — Missing Encryption of Sensitive Data | Vérification que les parcours protégés n’emploient pas de transport non sécurisé en environnement prévu |

Les CWE sont des axes de vérification ; toute confirmation de vulnérabilité doit être reproduite, documentée et transmise selon le processus de sécurité autorisé.

## 5. Priorités

### P0 — Bloquant avant livraison

- Connexion permettant un accès non autorisé ou accès direct à une page protégée sans session.
- Déconnexion ineffective ou session réutilisable après déconnexion.
- Accès à un autre client, dossier, justificatif ou adhésion par modification d’un identifiant.
- Paiement confirmé avec montant ou bénéficiaire altéré côté client.
- Upload permettant l’exécution ou le rendu actif d’un fichier dangereux.
- Absence de protection CSRF sur une opération d’écriture sensible.
- Cookie de session exposé par script, transport non sécurisé ou politique manifestement insuffisante.
- Erreur révélant un secret, une donnée personnelle, une chaîne de connexion ou une trace interne.

### P1 — Majeur

- Validation métier contournable sur une déclaration ou une adhésion.
- Injection LDAP/SQL/XSS reproductible avec impact observable.
- Aperçu, impression ou retour redirigeant vers une destination non autorisée.
- Justificatif d’un autre contexte accessible ou téléchargeable.
- Erreur AJAX laissant l’interface dans un état incohérent ou permettant un rejeu.
- Expiration de session non respectée dans le délai attendu.

### P2 — Important à corriger

- Messages d’erreur trop précis mais sans exposition sensible.
- Attribut de cookie ou en-tête de sécurité incomplet sans impact immédiat démontré.
- Contraste, libellé ou état de validation nuisant à l’exécution fiable des tests.
- Cas limites de taille, doublon ou reprise après erreur non documentés.

## 6. Prérequis

- URL fournie au lancement par variable sécurisée, par exemple `[URL_EXTERNE]` ; aucune URL réelle ne doit être commitée.
- Projet de test Playwright isolé et navigateur supporté, avec version figée par la CI.
- Comptes synthétiques précréés selon les rôles nécessaires : utilisateur standard, utilisateur entreprise, utilisateur sans client, compte expiré et compte LDAP de test. Les secrets sont injectés hors dépôt.
- Jeux de données synthétiques identifiables par un préfixe de test non sensible.
- Passerelle de paiement en mode sandbox ou stub contrôlé ; aucun paiement réel.
- Service LDAP de test ou double de test habilité ; résultats LDAP marqués « À valider » tant que l’équipe compétente n’a pas confirmé le comportement.
- Fichiers de test générés localement ou fournis par la CI : `[FICHIER_VALIDE]`, `[FICHIER_TROP_VOLUMINEUX]`, `[FICHIER_TYPE_INTERDIT]`.
- Autorisation explicite de tester l’environnement ciblé et mécanisme de nettoyage des données synthétiques.
- Traces Playwright configurées sans valeur de secret, en-tête d’authentification, cookie sensible ou donnée personnelle brute.

## 7. Données synthétiques

- Identités : `TEST_UTILISATEUR_A`, `TEST_UTILISATEUR_B`, `TEST_ENTREPRISE_A`.
- Clients : `TEST_CLIENT_A`, `TEST_CLIENT_B`, avec rattachements volontairement distincts.
- Personnes morales : `TEST_PERSONNE_MORALE_A`, `TEST_PERSONNE_MORALE_B`, et une valeur inexistante.
- Formations : titres et organismes fictifs ; durées et dates valides selon les règles métier de test.
- Paiement : montant sandbox prédéfini et non sensible ; vérifier qu’il est calculé par le serveur.
- Marqueurs XSS non exécutables à utiliser uniquement comme chaînes de test : `[MARQUEUR_XSS]`.
- Marqueurs d’injection non destructifs : `[MARQUEUR_LDAP]`, `[MARQUEUR_SQL]`.
- Fichiers : `[FICHIER_VALIDE]` au type attendu, fichier vide, type refusé, double extension, nom contenant des séparateurs de chemin, fichier dépassant la limite autorisée.
- Nettoyage : supprimer ou anonymiser les entités de test après chaque campagne ; ne jamais utiliser de données de production.

## 8. Cas de test détaillés

### AUTH-001 — Connexion valide et rotation de session (P0)

1. Ouvrir `[URL_EXTERNE]` dans un contexte navigateur vierge.
2. Vérifier la redirection vers la page de connexion et l’absence de contenu protégé.
3. Saisir les identifiants du compte synthétique via les variables sécurisées de la CI.
4. Soumettre le formulaire.
5. Vérifier la destination attendue, l’identité fonctionnelle affichée et l’absence de données d’un autre compte.
6. Comparer l’identifiant de session avant et après connexion sans l’enregistrer en clair dans les artefacts.

**Attendus :** connexion réussie, session renouvelée, aucune information sensible dans l’URL, les titres ou les erreurs.

### AUTH-002 — Échec de connexion contrôlé (P1)

1. Essayer un utilisateur inexistant et un mot de passe invalide fournis par le jeu synthétique.
2. Vérifier un message générique et l’absence d’indication permettant l’énumération.
3. Vérifier l’absence de session authentifiée et de redirection vers une page protégée.
4. Vérifier que les tentatives bornées n’exposent ni trace ni détail LDAP.

### AUTH-003 — Déconnexion et expiration (P0)

1. Se connecter avec le compte de test.
2. Déclencher la déconnexion depuis l’interface.
3. Tenter de revisiter une page protégée, de soumettre un formulaire et de réutiliser le contexte précédent.
4. Répéter avec une session arrivée à expiration selon la durée de test configurée.

**Attendus :** accès refusé ou nouvelle authentification exigée ; aucune opération d’écriture n’est acceptée après déconnexion/expiration.

### CLIENT-001 — Sélection client et isolation (P0)

1. Se connecter avec un compte rattaché à `TEST_CLIENT_A` et `TEST_CLIENT_B` selon le scénario.
2. Vérifier la liste des clients autorisés.
3. Sélectionner chaque client et vérifier que les formations, adhésions et justificatifs correspondent au seul client sélectionné.
4. Intercepter les requêtes de changement de contexte sans journaliser les valeurs sensibles.
5. Tenter un identifiant de `TEST_CLIENT_B` depuis un compte non autorisé.

**Attendus :** seules les relations autorisées sont accessibles ; refus serveur pour toute modification d’identifiant non autorisée.

### PAY-001 — Paiement sandbox et non-altération (P0)

1. Préparer une opération synthétique éligible au paiement.
2. Vérifier le montant affiché et le récapitulatif.
3. Modifier uniquement côté navigateur une valeur de montant ou d’identifiant avant soumission.
4. Confirmer dans le sandbox/stub avec le moyen de paiement de test injecté hors dépôt.
5. Vérifier le retour, l’état final idempotent et l’absence de données de paiement dans les traces.
6. Rejouer la confirmation contrôlée.

**Attendus :** le serveur recalcule et vérifie le montant ; une altération ou un rejeu est refusé ou sans effet secondaire ; aucun paiement réel n’est déclenché.

### TRAIN-001 — Déclaration de formation minimale (P0)

1. Ouvrir le formulaire depuis un client autorisé.
2. Soumettre le formulaire vide, puis avec chaque champ obligatoire manquant.
3. Saisir des valeurs valides synthétiques et enregistrer.
4. Répéter avec des longueurs limites, dates invalides et `[MARQUEUR_XSS]` dans les champs texte.
5. Actualiser et vérifier la persistance attendue et l’échappement à l’affichage.

**Attendus :** validation côté serveur, messages associés aux champs, aucune exécution de marqueur, enregistrement unique et lié au bon client.

### TRAIN-002 — Déclaration de formation continue (P1)

1. Créer une déclaration comportant plusieurs éléments de formation.
2. Ajouter, modifier, supprimer puis réordonner les éléments si la fonction existe.
3. Tester les bornes de durée, date et nombre d’éléments.
4. Enregistrer avec et sans justificatif selon les règles métier.
5. Interrompre une requête AJAX contrôlée puis reprendre l’opération.

**Attendus :** cohérence entre lignes et total, validation serveur, absence de doublon après reprise, affichage sûr des contenus.

### MEMBERSHIP-001 — Gestion d’adhésion entreprise (P1)

1. Se connecter avec `TEST_ENTREPRISE_A`.
2. Créer une adhésion avec des données synthétiques valides.
3. Vérifier les règles de champs obligatoires, doublon et état métier.
4. Modifier puis annuler l’adhésion selon les droits du compte.
5. Tenter la même opération depuis un compte sans rôle entreprise et avec un identifiant d’adhésion non autorisé.

**Attendus :** autorisation serveur par opération, transitions métier valides uniquement, pas de modification horizontale.

### LEGAL-001 — Recherche de personne morale (P1)

1. Rechercher `TEST_PERSONNE_MORALE_A`, une valeur inexistante et une valeur contenant `[MARQUEUR_LDAP]`.
2. Vérifier les résultats, la pagination et le comportement sur résultat nul.
3. Contrôler la requête AJAX et son code de réponse sans enregistrer les données sensibles.
4. Réutiliser un résultat uniquement dans le contexte client autorisé.

**Attendus :** entrée traitée comme donnée, pas d’erreur LDAP verbosée, pas d’injection observable, pas d’énumération excessive.

### DOC-001 — Pièces justificatives et upload (P0)

1. Téléverser `[FICHIER_VALIDE]` avec un nom normalisé.
2. Vérifier le type, la taille, le statut, l’aperçu et le téléchargement dans le contexte autorisé.
3. Tester un type interdit, une double extension, un contenu incohérent avec le MIME, un nom contenant des séparateurs de chemin, un fichier vide et `[FICHIER_TROP_VOLUMINEUX]`.
4. Remplacer puis supprimer le justificatif.
5. Tenter d’accéder au document depuis un autre client ou après déconnexion.
6. Injecter `[MARQUEUR_XSS]` dans le nom de fichier et vérifier son échappement.

**Attendus :** validation serveur indépendante du navigateur, stockage non exécutable, noms normalisés, limites appliquées, autorisation sur chaque lecture et suppression, erreurs génériques.

### AJAX-001 — Erreurs AJAX, CSRF et reprise (P1)

1. Déclencher une validation AJAX avec données invalides.
2. Simuler une réponse 401, 403, 404, 409 et 500 dans le périmètre autorisé du test.
3. Soumettre un appel d’écriture sans jeton CSRF ou avec un jeton altéré.
4. Vérifier le message, l’état des contrôles, la possibilité de correction et l’absence de détail serveur.
5. Rejouer après rafraîchissement et vérifier l’idempotence attendue.

**Attendus :** codes traités sans fuite, redirection vers authentification en cas de session expirée, refus CSRF, interface cohérente et aucune double création.

### COOKIE-001 — Cookies et session (P0)

1. Collecter les métadonnées des cookies via Playwright sans conserver leur valeur.
2. Vérifier `Secure`, `HttpOnly`, `SameSite`, `Path`, domaine et durée conformément à la politique de l’environnement.
3. Vérifier qu’aucune donnée sensible n’est placée dans un cookie lisible par script ou dans `localStorage`.
4. Vérifier l’invalidation après déconnexion.

**Attendus :** attributs conformes, portée minimale, pas de valeur secrète dans les artefacts, session inutilisable après déconnexion.

### LDAP-001 — Validation LDAP à confirmer (P1)

1. Utiliser uniquement le service LDAP de test ou un double habilité.
2. Vérifier une connexion valide, un compte invalide, un compte verrouillé/expiré et une recherche de personne morale.
3. Tester `[MARQUEUR_LDAP]` dans les champs de recherche et d’authentification selon l’autorisation reçue.
4. Vérifier les timeouts, messages génériques, absence de fuite d’annuaire et absence de contournement de rôle.

**Statut :** comportement et seuils **À valider** par l’équipe LDAP/sécurité ; ne pas exécuter contre un annuaire réel sans autorisation distincte.

### PREVIEW-001 — Aperçu et impression (P1)

1. Ouvrir l’aperçu d’une déclaration ou d’un justificatif appartenant au client sélectionné.
2. Vérifier que l’aperçu est limité au contexte autorisé et que l’impression ne révèle pas de données hors périmètre.
3. Tester le rafraîchissement, l’ouverture dans un nouvel onglet et le retour depuis l’aperçu.
4. Fournir un paramètre de retour non autorisé dans le scénario de test et vérifier qu’il est ignoré ou validé.
5. Vérifier l’échappement des données synthétiques affichées et l’absence d’exécution de `[MARQUEUR_XSS]`.
6. Répéter après déconnexion et avec un identifiant de document d’un autre client.

**Attendus :** document correct et accessible uniquement au rôle/contexte autorisé ; aucune redirection externe non approuvée ; impression et aperçu sans fuite ni contenu actif inattendu.

## 9. Critères d’acceptation

- Tous les cas P0 sont exécutés et passent sans anomalie ouverte.
- Les cas P1 sont exécutés ; toute exception est qualifiée, reproductible et approuvée avant livraison.
- Les cas P2 sont exécutés ou explicitement reportés avec justification.
- Aucun test ne dépend d’une URL réelle, d’un secret, d’un mot de passe committé ou d’une donnée personnelle.
- Les contrôles d’autorisation sont vérifiés côté serveur par observation des réponses, pas uniquement par masquage de l’interface.
- Les uploads refusés, les erreurs AJAX, les sessions expirées et les appels sans CSRF sont couverts.
- Les tests sont répétables dans un environnement isolé et nettoient leurs données synthétiques.
- Les artefacts ne contiennent ni valeur de cookie, ni en-tête d’authentification, ni contenu sensible non masqué.
- LDAP et paiement sont déclarés conformes uniquement après validation des équipes responsables des services concernés.

## 10. Preuves attendues

Pour chaque cas : identifiant, horodatage, navigateur/version de CI, environnement désigné par placeholder, résultat, priorité, statut et lien vers l’artefact sécurisé. Les preuves peuvent inclure :

- trace Playwright et capture d’écran masquée ;
- vidéo uniquement si nécessaire et sans donnée sensible ;
- résumé des requêtes/réponses avec URL, paramètres, cookies et tokens sensibles filtrés ;
- code HTTP, redirection finale et état fonctionnel ;
- métadonnées de cookie sans valeurs ;
- nom/type/taille du fichier de test sans contenu sensible ;
- description de la reproduction pour tout échec CWE ;
- décision de triage, sévérité, propriétaire, correction et re-test.

Les fichiers d’artefacts doivent être conservés dans l’emplacement sécurisé prévu par la CI et ne doivent pas être ajoutés au dépôt si leur contenu peut révéler une donnée sensible.

## 11. Structure recommandée des specs Playwright

```text
playwright/
  playwright.config.ts                 # Base URL et secrets injectés hors dépôt
  fixtures/
    auth.fixture.ts                    # Contextes synthétiques, stockage masqué
    data.fixture.ts                    # Création et nettoyage de données de test
    security.fixture.ts                # Filtres d’artefacts et helpers sûrs
  pages/
    login.page.ts
    client-selection.page.ts
    payment.page.ts
    training-minimal.page.ts
    training-continuing.page.ts
    enterprise-membership.page.ts
    legal-entity-search.page.ts
    documents.page.ts
    preview.page.ts
  specs/
    auth.spec.ts                       # AUTH-001 à AUTH-003
    client.spec.ts                     # CLIENT-001
    payment.spec.ts                    # PAY-001
    training.spec.ts                   # TRAIN-001, TRAIN-002
    membership.spec.ts                 # MEMBERSHIP-001
    legal-entity.spec.ts               # LEGAL-001, LDAP-001
    documents.spec.ts                  # DOC-001
    ajax-errors.spec.ts                # AJAX-001
    cookies.spec.ts                    # COOKIE-001
    preview.spec.ts                    # PREVIEW-001
  test-data/
    README.md                          # Règles, jamais de secret
    files/                             # Fichiers synthétiques non sensibles
  utils/
    redaction.ts                       # Masquage des logs et traces
    assertions.ts                      # Assertions sécurité réutilisables
```

Recommandations : utiliser des rôles et fixtures isolés, préférer les sélecteurs accessibles et stables, attendre les états métier plutôt que des délais fixes, annoter chaque test avec son identifiant et sa priorité, intercepter uniquement les appels nécessaires, et nettoyer les données avec une fixture `afterEach`/`afterAll` sûre.

## 12. Limites et tests complémentaires

- Playwright ne prouve pas à lui seul l’absence d’injection, de défaut cryptographique, de faiblesse LDAP ou de contrôle d’accès sur tous les endpoints ; compléter par revue de code, SAST, DAST autorisé et tests API.
- Les contrôles de paiement doivent être validés par le fournisseur ou le stub sandbox, avec vérification serveur des statuts et de l’idempotence.
- LDAP doit faire l’objet d’une campagne dédiée par l’équipe habilitée : annuaire de test, verrouillage, expiration, groupes, timeout et journalisation.
- Ajouter des tests API sur chaque endpoint de création, modification, suppression, aperçu, téléchargement et recherche.
- Ajouter des tests de concurrence bornés pour les doubles soumissions et les changements de contexte.
- Ajouter des tests de compatibilité navigateurs, accessibilité, localisation, fuseaux horaires et reprise après perte réseau.
- Ajouter une vérification des en-têtes de sécurité, de la politique de contenu, du transport TLS et de la configuration serveur par les équipes compétentes, sans exposer leur contenu sensible dans ce dépôt.
- Exécuter séparément les tests de performance, de volumétrie, de résilience et de reprise après incident ; ils ne sont pas couverts par ce plan de non-régression.

## 13. Validation du plan

- **Périmètre projet :** Confirmé par le manifeste du 2026-09-10.
- **Chemin exclu :** non lu et hors périmètre conformément au manifeste.
- **Configuration sensible :** aucune lecture ni modification ; aucune valeur réelle utilisée.
- **URL et fichiers :** placeholders uniquement (`[URL_EXTERNE]`, `[FICHIER_VALIDE]`, etc.).
- **Exécution :** À valider par les responsables applicatif, sécurité, paiement et LDAP avant lancement de la campagne.
