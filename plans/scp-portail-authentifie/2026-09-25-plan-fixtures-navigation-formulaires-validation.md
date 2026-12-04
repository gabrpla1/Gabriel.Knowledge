# Plan détaillé — Fixtures de navigation, formulaires et validation continue

- **Projet :** `scp-portail-authentifie`
- **Date :** 2026-09-25
- **Statut :** proposé — prêt pour exécution après validation technique
- **Périmètre applicatif :** `Scp.PortailAuthentifie.Playwright`
- **Périmètre d’écriture du présent document :** dossier de plans uniquement
- **Données sensibles :** aucune valeur réelle, URL d’environnement, donnée client, carte, cookie ou secret ne doit être inscrite dans ce plan.

## 1. Objectif

Améliorer la réutilisabilité des tests Playwright en :

1. isolant la navigation des menus par canal ;
2. conservant un parcours Intranet neutre par défaut ;
3. factorisant les étapes communes des formulaires ;
4. représentant explicitement les variantes métier ;
5. vérifiant après chaque modification que les tests existants continuent de fonctionner.

La factorisation doit réduire les duplications sans créer une fixture monolithique qui imposerait le même parcours à toutes les fonctionnalités.

## 2. État initial confirmé

- La suite contient 70 fichiers de specs dans `specs/`.
- Les fixtures sont déjà composées avec `mergeTests`.
- La navigation Extranet dispose déjà de `other-requests.fixture.ts`.
- La navigation Intranet et plusieurs accès spécialisés sont regroupés dans `intranet.fixture.ts`.
- Les étapes documentaires et de paiement sont partiellement factorisées dans `utils/generic-form-steps.ts`.
- La transmission est partiellement factorisée dans `fixtures/submission.fixture.ts`.
- La compilation TypeScript actuelle réussit avec `npx tsc --noEmit`.
- La configuration contient un motif `test-2.spec.ts` sans fichier correspondant.
- Les tests contiennent des `skip` conditionnels dépendant de l’état de l’environnement.

## 3. Décisions de conception

### 3.1 Navigation par canal

Créer des fixtures ou helpers séparés pour les parcours Intranet et Extranet.

- Ne pas fusionner les menus des deux canaux dans une fixture générique paramétrée.
- Conserver l’accès Intranet neutre comme comportement par défaut.
- Ouvrir « Autres demandes » uniquement sur demande explicite du scénario.
- Préserver les méthodes publiques existantes pendant la migration pour limiter les régressions.

### 3.2 Formulaires composables

La majorité des formulaires partage un flux technique commun, mais pas nécessairement les mêmes règles métier.

Le socle sera composé d’étapes indépendantes :

1. ouvrir le formulaire ;
2. sélectionner le type de demande ;
3. saisir la description ;
4. continuer vers les justificatifs ;
5. téléverser les justificatifs visibles ;
6. continuer vers le paiement ;
7. sélectionner explicitement le mode de paiement si nécessaire ;
8. saisir les coordonnées si elles sont affichées ;
9. accepter la déclaration ;
10. transmettre ou payer et transmettre ;
11. vérifier la confirmation.

Les scénarios particuliers conserveront leur logique spécifique : paiement carte, paiement BDNI, DPA, réexamen, formulaires avec confirmations legacy et parcours séquentiels.

### 3.3 Validation continue obligatoire

Aucun lot de modification ne sera considéré comme terminé sans validation :

- compilation TypeScript ;
- découverte des tests ;
- tests de fumée ciblés ;
- suite fonctionnelle concernée ;
- contrôle des tests conditionnellement ignorés ;
- vérification de l’absence de données sensibles dans les artefacts.

## 4. Périmètre des fichiers potentiellement concernés

### Fixtures

- `fixtures/intranet.fixture.ts`
- `fixtures/other-requests.fixture.ts`
- nouvelle fixture de navigation Intranet spécialisée
- nouvelle fixture de flux de formulaire
- `fixtures/generic-request.fixture.ts`
- `fixtures/submission.fixture.ts`
- `fixtures/submission-upload.fixture.ts`
- `fixtures/payment-submission-upload.fixture.ts`

### Helpers

- `utils/generic-form-steps.ts`
- nouveau helper de navigation commun si nécessaire
- nouveau helper de téléchargement commun si la factorisation des communications est incluse dans un lot ultérieur

### Scénarios à migrer progressivement

- scénarios Intranet « Autres demandes » ;
- scénarios de navigation simples ;
- scénarios génériques avec justificatifs ;
- scénarios avec paiement ;
- scénarios Extranet partageant les mêmes étapes ;
- scénarios spécialisés DPA, communications et réexamen en dernier.

### Configuration

- `playwright.config.ts` uniquement pour supprimer le motif fantôme `test-2.spec.ts`, après confirmation qu’aucun fichier ne doit être créé à sa place.

Aucun fichier `.env`, `.env.local`, fichier de secrets, configuration sensible ou dossier exclu ne doit être lu ou modifié.

## 5. Plan d’exécution par lots

### Lot 0 — Baseline et garde-fous

**Objectif :** disposer d’une référence avant toute refactorisation.

Actions :

1. vérifier la compilation TypeScript ;
2. inventorier les specs découvertes par Playwright ;
3. relever les tests passés, échoués, ignorés et les durées ;
4. identifier les scénarios utilisant la navigation Intranet spécialisée ;
5. vérifier que les artefacts locaux sont ignorés par Git ;
6. confirmer l’usage exclusif de données synthétiques et de variables injectées hors dépôt.

Critères de sortie :

- baseline enregistrée sans valeur sensible ;
- aucune modification fonctionnelle ;
- liste des scénarios à migrer validée.

### Lot 1 — Extraire la navigation Intranet

**Objectif :** déplacer le menu dans une fixture dédiée sans modifier le parcours neutre.

Actions :

1. conserver `openHome()` et `login()` dans la fixture Intranet commune ;
2. extraire l’accès à « Autres demandes » dans un helper ou une fixture spécialisée ;
3. fournir une méthode explicite telle que `openOtherRequests()` ou `loginOtherRequests()` ;
4. maintenir temporairement une façade de compatibilité si des specs existantes l’utilisent ;
5. migrer les specs par petits groupes ;
6. vérifier qu’une spec neutre ne passe jamais implicitement par le menu spécialisé.

Validation après chaque groupe :

- `npx tsc --noEmit` ;
- découverte Playwright ;
- un test Intranet neutre ;
- un test Intranet « Autres demandes » ;
- comparaison des URLs, étapes et résultats attendus.

### Lot 2 — Créer le flux de formulaire composable

**Objectif :** proposer une API de test par étapes, sans imposer toutes les étapes à chaque formulaire.

Actions :

1. créer une fixture de flux de formulaire ;
2. exposer des méthodes indépendantes pour l’identification, les documents, le paiement, les coordonnées et la transmission ;
3. réutiliser les fonctions sûres déjà présentes dans `generic-form-steps.ts` ;
4. éviter les actions implicites pendant l’initialisation de la fixture ;
5. documenter les préconditions et les effets de chaque méthode ;
6. conserver les helpers bas niveau lorsque des scénarios ont besoin d’un contrôle fin.

Validation :

- test d’un formulaire sans documents ;
- test d’un formulaire avec documents ;
- test d’un formulaire avec paiement facultatif ;
- vérification qu’un paiement absent ou obligatoire provoque le comportement attendu ;
- vérification qu’aucun bouton n’est cliqué deux fois.

### Lot 3 — Déclarer les variantes métier

**Objectif :** éviter les `if` dispersés et les hypothèses cachées.

Définir des options synthétiques et typées pour :

- documents : aucun, facultatifs, obligatoires ;
- paiement : aucun, facultatif, obligatoire ;
- transmission : transmission simple ou paiement et transmission ;
- coordonnées : absentes, facultatives, obligatoires ;
- confirmation : standard ou legacy.

Règles :

- un mode de paiement métier doit être fourni explicitement ;
- la sélection automatique du premier mode ne doit être conservée que pour les tests qui la justifient ;
- aucun identifiant sensible ne doit être placé dans les options ;
- les règles métier non communes restent dans les specs ou helpers spécialisés.

### Lot 4 — Migrer les scénarios représentatifs

Ordre recommandé :

1. navigation Intranet ;
2. formulaire simple sans upload ni paiement ;
3. formulaire avec upload ;
4. formulaire avec paiement ;
5. formulaire Extranet équivalent ;
6. formulaire avec variante métier ;
7. scénarios séquentiels et spécialisés.

Pour chaque scénario migré :

1. conserver le même identifiant de cas ;
2. conserver les mêmes données synthétiques ;
3. remplacer uniquement la préparation répétée ;
4. vérifier le même résultat fonctionnel ;
5. comparer les étapes et les requêtes essentielles ;
6. ne pas modifier les sélecteurs métier sans preuve de nécessité.

### Lot 5 — Factoriser les téléchargements et coordonnées

Lot optionnel après stabilisation du flux de formulaire.

Actions :

- créer un helper commun de téléchargement de document ;
- injecter la navigation propre à l’Intranet ou à l’Extranet ;
- mutualiser la sélection de date et les opérations de coordonnées ;
- conserver les différences de menu propres à chaque canal.

Ce lot ne doit pas bloquer la première livraison des fixtures de navigation et de formulaire.

### Lot 6 — Nettoyage et configuration

Actions :

1. supprimer le motif `test-2.spec.ts` de `playwright.config.ts` si aucun scénario correspondant n’est requis ;
2. vérifier les imports inutilisés ;
3. vérifier les chaînes `mergeTests` ;
4. vérifier qu’aucune fixture n’impose une navigation non demandée ;
5. documenter les fixtures disponibles dans le README Playwright ;
6. contrôler les valeurs de paiement par défaut et les URLs codées en dur sans afficher leur contenu.

## 6. Stratégie de validation continue

### Gate A — Après chaque fichier modifié

- diagnostic TypeScript sans erreur nouvelle ;
- formatage et imports cohérents ;
- aucune valeur sensible ajoutée ;
- aucune référence vers le dossier exclu.

### Gate B — Après chaque fixture

- `npx tsc --noEmit` ;
- `playwright test --list` ;
- test de fumée ciblé ;
- vérification que la fixture n’exécute aucune action prématurée ;
- vérification de l’isolation du contexte et de la page.

### Gate C — Après chaque groupe de specs

- exécuter uniquement le groupe concerné dans un environnement de test isolé ;
- relever succès, échecs, `skip` et durée ;
- comparer avec la baseline ;
- analyser tout nouveau `skip` ;
- vérifier les traces et rapports sans secret, cookie ou donnée personnelle brute.

### Gate D — Avant clôture

- compilation complète ;
- découverte complète des tests ;
- exécution de la suite complète autorisée ;
- exécution des scénarios sensibles uniquement avec une autorisation et un sandbox approuvés ;
- aucun échec nouveau non expliqué ;
- aucun test neutre dépendant implicitement d’un menu spécialisé ;
- documentation des limites d’environnement et des `skip` connus.

## 7. Critères d’acceptation

### Navigation

- le parcours Intranet neutre reste inchangé ;
- « Autres demandes » est ouvert explicitement ;
- les parcours Extranet et Intranet ne partagent pas de sélecteurs ou URLs incompatibles ;
- les specs migrées conservent leurs résultats fonctionnels.

### Formulaires

- les étapes communes sont réutilisables ;
- les documents et paiements optionnels sont détectés correctement ;
- aucun paiement n’est déclenché par défaut ;
- les variantes sont explicites et typées ;
- les scénarios spécialisés gardent leur contrôle fin.

### Non-régression

- TypeScript compile sans erreur ;
- les tests sont toujours découverts ;
- aucun échec nouveau n’est introduit dans les groupes migrés ;
- les `skip` sont connus, justifiés et non masqués ;
- les temps d’exécution ne présentent pas de dégradation anormale ;
- les artefacts sont nettoyés ou masqués conformément aux règles de sécurité.

## 8. Risques et mitigations

| Risque | Mitigation |
| --- | --- |
| Fixture trop globale | API composée par étapes indépendantes |
| Menu ouvert implicitement | Navigation spécialisée appelée explicitement |
| Formulaires seulement superficiellement similaires | Options typées et migration par représentants |
| Collision de fixtures avec `mergeTests` | Vérification de chaque chaîne et compilation après chaque ajout |
| État partagé entre tests | Worker unique conservé pour les parcours concernés et nettoyage isolé |
| `skip` masquant une régression | Rapport séparé des skips connus et analyse des nouveaux skips |
| Exposition de données | Variables hors dépôt, redaction, traces conservées uniquement après contrôle |
| Régression d’un scénario legacy | Migration progressive et comparaison à la baseline |

## 9. Retour arrière

Chaque lot doit être livré comme une modification isolée et réversible.

En cas de régression :

1. arrêter la migration du groupe en cours ;
2. conserver le diagnostic sans valeur sensible ;
3. restaurer la dernière fixture ou spec validée ;
4. comparer la chaîne `mergeTests` avant/après ;
5. reprendre uniquement après identification de la cause ;
6. ne pas désactiver un test pour masquer la régression.

## 10. Résultat attendu

À la fin du chantier, les specs doivent utiliser des fixtures de navigation et de formulaire explicites, les menus doivent rester propres à leur canal, les étapes communes doivent être réutilisables et chaque modification doit être accompagnée d’une preuve que les tests existants continuent de fonctionner.

Aucun changement de code n’est inclus dans ce document. L’implémentation fera l’objet d’un lot séparé, avec validation technique et sécurité à chaque étape.
