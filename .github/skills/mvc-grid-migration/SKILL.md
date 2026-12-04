---
name: mvc-grid-migration
description: >
  Migre Html.Telerik().Grid(...) (Telerik MVC Extensions ~2013)
  vers Html.Kendo().Grid<T>() (Telerik UI for ASP.NET MVC 2026).
  Couvre colonnes, templates, encodage HTML, DataSource Ajax.
---

## Métadonnées de compatibilité et d'activation

- Domaine : `application` uniquement ; profil recommandé : `implementation`.
- Compatibilité : Telerik MVC Extensions circa 2013 vers Telerik UI for
   ASP.NET MVC 2026, en contexte MVC 5/VB.NET.
- Activer pour une migration `Html.Telerik().Grid` vers `Html.Kendo().Grid`.
- Pour une investigation strictement en lecture seule, appliquer les garde-fous
   globaux sans routage préalable. Pour toute écriture ou lecture mémoire,
   valider `project-memory-routing` et lire seulement les éléments ciblés.
   Ne pas activer pour une tâche de gouvernance.

# Pré-requis runtime (à vérifier)
- jQuery référencé avant les scripts Kendo. (Kendo ne bundle plus jQuery dans les versions récentes)
- Version jQuery compatible UI for ASP.NET MVC 2026.

# Prémisse
- Conserver les mêmes paramètres lors de la migration sans en ajouter (ex: si legacy a PageSize(10), ne pas ajouter d'autres tailles).

# Spécificités VB.NET / Kendo
- Éviter les mots réservés VB.NET dans les lambdas et variables locales (`Select`, `Class`, etc.). Exemple: préférer `.Selectable(Sub(s) s.Mode(GridSelectionMode.Single))` à un paramètre nommé `select`.
- En Kendo MVC, la configuration du pager côté grid se fait avec `PageSizes(...)` dans `.Pageable(...)`.
- Conserver strictement les mêmes valeurs legacy dans `PageSizes(...)` ou `PageSize(...)` selon l'intention initiale. Ne jamais enrichir la configuration par défaut pendant la migration.
- Détail hiérarchique: en VB.NET, ne pas passer de HTML brut à `ClientDetailTemplate("...")` (risque BC36645 selon la surcharge résolue par le compilateur). Préférer `ClientDetailTemplateId("...")` + bloc `<script type="text/x-kendo-template" id="...">...</script>`.

# Règles de migration
1) Ne pas changer les contrats serveur (routes, DTO, shape JSON).
2) Name() DOIT être unique par instance (surtout en partials et vues répétées).
3) Templates colonne:
   - Si HTML attendu → Encoded(false) sinon le Grid encode le markup par défaut.
4) Produire un plan + une checklist de validation dans la PR.
5) Utiliser les helpers de migration (ex: UtilitaireKendo) pour accélérer la conversion et réduire les erreurs humaines.
6) Migrer aussi les contrats de grille serveur vers Kendo (`DataSourceRequest`, `ToDataSourceResult`) et supprimer la dépendance Telerik sur les endpoints migrés.

# Étapes
1) Identifier le type de binding legacy (local/server vs Ajax).
2) Écrire le Grid cible Html.Kendo().Grid<T>() avec:
   - .Name(...)
   - .Columns(...)
   - .Sortable/.Filterable/.Pageable si présent avant
3) Reconstruire DataSource (Ajax recommandé):
   - .DataSource(ds => ds.Ajax().Read(...).PageSize(...)) ou `.PageSizes(...)` selon le besoin exact legacy
   - côté contrôleur, remplacer `GridCommand` / `GridAction` / `GridModel` par `DataSourceRequest` et `ToDataSourceResult`
   - conserver les mêmes routes, DTO et sémantique fonctionnelle, mais faire porter le contrat de binding sur Kendo
   - retourner un `Json(...)` compatible Kendo via `ToDataSourceResult(request)` plutôt qu'un `GridModel`
4) Migrer les templates:
   - server template => .Template(@<text>...</text>)
   - client template => .ClientTemplate("...#=...#...")
   - HTML => Encoded(false)
   - convertir les templates Telerik `<#= ... #>` vers la syntaxe Kendo `#= ... #` ou `#: ... #` selon l'encodage attendu
   - dans un template Kendo, échapper tout `#` littéral qui ne fait pas partie d'une expression (ex: `href="#"` dans un template JS doit devenir `href="\\#"`), sinon erreur `Invalid template`
   - dans les attributs HTML contenant des expressions Kendo (`onclick`, `href`, etc.), vérifier l'échappement des guillemets pour conserver une chaîne JavaScript valide
5) Utiliser les helpers Kendo ou équivalents disponibles dans le projet résolu, conformément à sa mémoire et à ses conventions, pour les patterns récurrents (ex: colonnes de grille).
6) Adapter les événements JS si la vue utilisait `ClientEvents(...)` Telerik:
   - `OnRowSelect(...)` => `.Events(Sub(e) e.Change(...))` avec récupération de la ligne via `e.sender.select()`
   - `OnDetailViewExpand(...)` => `.Events(Sub(e) e.DetailExpand(...))`
   - `data('tGrid')` => `data('kendoGrid')`
7) Pour les grilles hiérarchiques:
   - garantir un `Name()` unique pour chaque grille enfant
   - préférer un détail Kendo lazy-loadé à l'ouverture si le legacy chargeait en Ajax
   - utiliser `ClientDetailTemplateId(...)` pour le conteneur de détail et matérialiser le markup dans un script template Kendo (pas de string HTML inline dans `ClientDetailTemplate(...)` en VB)
   - dans le handler JS `DetailExpand`, conditionner l'initialisation de sous-grille sur la clé réellement transmise à l'endpoint (ex: `IdCommunication`) et pas sur un champ optionnel (ex: `Id`), sinon l'appel Ajax `_ObtenirDocuments` peut ne jamais partir
8) Validation:
   - compilation
   - smoke: paging/sort/filter + rendu templates (actions)
   - vérifier que les actions n'utilisent plus `GridCommand`, `GridModel` ni `GridAction` sur la zone migrée
   - vérifier explicitement les événements JS migrés (sélection, refresh, expand détail)
   - vérifier l'absence de BC36645 sur les appels de template de détail
   - vérifier l'absence d'erreur runtime Kendo `Invalid template` sur les colonnes/template de détail (notamment les liens `href="#"`)