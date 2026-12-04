# SPEC-20261009-preserver-municipalite-existante

- **État :** Critères fonctionnels rapportés confirmés manuellement par l'utilisateur sous Chrome et Edge; gates automatisées et revue formelle encore ouvertes.
- **Date :** 2026-10-09
- **Mode :** complet
- **Projet :** Scp.PortailAuthentifie.Web

## 1. Contexte

Lors de l'ouverture du formulaire « Obtenir une adresse » pour modifier une adresse canadienne existante, les autres champs de l'adresse apparaissent mais la municipalité est vide. Le flux de recherche par code postal a été corrigé séparément et fonctionne après recherche.

- **Acteur :** utilisateur intranet qui modifie les coordonnées d'une personne morale.
- **Bounded context :** présentation et modification d'une adresse canadienne existante dans le portail.
- **Confirmé par l'utilisateur :** adresse chargée initialement, municipalité manquante; recherche ensuite corrigée dans une autre tâche.
- **Confirmé par inspection statique :** le partial initial lie la municipalité à `Model.Municipalite`; le script d'adresse initialise les résultats au chargement et peut recalculer la valeur à partir des listes de rues/municipalités.
- **Inféré, à vérifier :** les listes initiales ne représentent pas nécessairement les mêmes résultats que ceux produits par une recherche; l'initialisation cliente peut remplacer la valeur préremplie par une valeur vide.
- **Non-objectifs :** modifier les contrôleurs, vues/partials ou données de production; changer le comportement après recherche qui fonctionne déjà; journaliser ou afficher les valeurs d'adresse réelles.

## 2. Vocabulaire

| ID | Terme | Définition | Statut |
|---|---|---|---|
| VOC-001 | Municipalité existante | Valeur déjà associée à l'adresse avant l'ouverture du formulaire | Confirmé |
| VOC-002 | Initialisation cliente | Traitement JS déclenché au chargement du formulaire ou après une recherche | Confirmé |

## 3. Cas d'utilisation

### UC-001 — Ouvrir une adresse canadienne existante
- **Acteur :** utilisateur intranet.
- **Déclencheur :** ouverture de « Obtenir une adresse » pendant la modification des coordonnées.
- **Préconditions :** l'adresse canadienne existante possède une municipalité.
- **Flux nominal :** le formulaire initial affiche l'adresse déjà enregistrée, y compris sa municipalité.
- **Postconditions :** la municipalité n'est pas effacée par l'initialisation cliente.

### UC-002 — Rechercher ou sélectionner une rue
- **Acteur :** utilisateur intranet.
- **Déclencheur :** recherche ou changement de rue.
- **Flux nominal :** la logique actuelle calcule la municipalité à partir des résultats de recherche, avec la règle existante pour « Autre ».
- **Postconditions :** la correction du flux après recherche demeure inchangée.

## 4. Règles et invariants

- **BR-001 — Confirmé :** à l'ouverture d'une adresse canadienne existante, conserver la municipalité fournie par le modèle serveur.
- **BR-002 — Confirmé :** après une recherche, appliquer la règle de sélection actuelle; une municipalité ambiguë ne doit pas être inventée.
- **INV-001 — Obligatoire :** ne pas inclure de valeur réelle d'adresse dans l'assertion, les messages d'erreur ou les logs du test.
- **INV-002 — Obligatoire :** la correction du chargement initial ne doit pas réintroduire la régression du champ après recherche.

## 5. Scénarios

### SC-001 — Municipalité préservée au chargement initial
**Étant donné** une adresse canadienne existante avec municipalité fournie par le modèle, **quand** l'utilisateur ouvre « Obtenir une adresse », **alors** le champ Municipalité est renseigné sans lancer de nouvelle recherche.

### SC-002 — Résultat de recherche conservé
**Étant donné** le formulaire d'adresse, **quand** l'utilisateur lance une recherche valide, **alors** la municipalité suit le comportement actuel des résultats.

### SC-003 — Cas « Autre » ambigu préservé
**Étant donné** des résultats de recherche où « Autre » est ambigu, **quand** la recherche est affichée, **alors** la règle existante (champ vide et éditable si ambigu) est conservée.

## 6. Critères d'acceptation

| ID | Critère observable | Priorité | Scénario | Statut |
|---|---|---|---|---|
| AC-001 | À l'ouverture initiale d'une adresse canadienne existante, Municipalité reste renseignée à partir du modèle serveur. | Must | SC-001 | Confirmé manuellement par l'utilisateur (2026-10-09; sans traces détaillées) |
| AC-002 | Le scénario de recherche corrigé continue de renseigner Municipalité. | Must | SC-002 | Confirmé manuellement par l'utilisateur (2026-10-09; sans traces détaillées) |
| AC-003 | La règle « Autre » ambigu reste vide et éditable. | Must | SC-003 | Confirmé manuellement par l'utilisateur (2026-10-09; sans traces détaillées) |
| AC-004 | Aucune valeur d'adresse réelle n'est incluse dans les assertions ou sorties du test. | Must | SC-001–SC-003 | Confirmé manuellement par l'utilisateur (2026-10-09; sans traces détaillées) |

## 7. Périmètre proposé

- **Script applicatif :** `Scp.PortailAuthentifie.Web/Scripts/AMF.ValidationAdresse.Trouver.js`.
- **Test :** `Scp.PortailAuthentifie.Playwright/specs/intranet/MiseAJourCoordonnees/validation-adresse-ajax.spec.ts`.
- **Fichiers hors périmètre :** contrôleurs, modèles, vues/partials, configuration, fixtures, chemins exclus.
- **Validation :** test rouge reproduisant l'ouverture initiale, correction JS minimale, puis test vert et non-régression des scénarios après recherche; revue statique sécurité et diagnostics.

## 8. Preuve et checkpoint

- **Preuve attendue :** `preuve-municipalite-au-chargement-initial` — résultat du test initial sur la fixture de personne morale et non-régression de la recherche, sans enregistrer les valeurs de municipalité.
- **État :** la preuve Playwright précédente reste échouée avant assertions : `ERR_CERT_DATE_INVALID`, puis l'authentification de la fixture n'a pas trouvé le profil requis. L'utilisateur rapporte que SC-001 à SC-003 et AC-001 à AC-004 fonctionnent manuellement sous Chrome et Edge (2026-10-09), sans traces détaillées. Aucun test automatisé réussi n'est revendiqué.
- **Checkpoint (2026-10-09) :** critères fonctionnels rapportés OK par l'utilisateur; gates automatisées TDD rouge/vert et revue formelle ouvertes. TASK-002 reste À valider car le test automatisé rouge/vert n'a pas été démontré. TASK-003 reste À valider car la revue reviewer n'a pas eu lieu, malgré les diagnostics statiques et la confirmation manuelle. Ne pas assimiler `ignoreHTTPSErrors` à une correction TLS et ne pas consigner de données personnelles.
