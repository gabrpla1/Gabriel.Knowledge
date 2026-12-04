---
name: mvc-grid-hierarchy-migration
description: >
  Migre les Grids hiérarchiques (DetailView / Grid dans Grid) Telerik MVC 2013
  vers Telerik UI for ASP.NET MVC 2026 via DetailTemplate / ClientDetailTemplate.
---

## Métadonnées de compatibilité et d'activation

- Domaine : `application` uniquement ; profil recommandé : `implementation`.
- Compatibilité : Telerik MVC 2013 vers Telerik UI for ASP.NET MVC 2026, en
   contexte MVC 5/VB.NET.
- Activer seulement pour une hiérarchie Telerik MVC legacy vers Kendo UI MVC.
- Pour une investigation strictement en lecture seule, appliquer les garde-fous
   globaux sans routage préalable. Pour toute écriture ou lecture mémoire,
   valider `project-memory-routing` et lire seulement les éléments ciblés.
   Ne pas activer pour une tâche de gouvernance.

# Référence API
Le Grid wrapper supporte DetailTemplate, ClientDetailTemplateId/Handler et HasDetailTemplate.

# Règles
- Les Name() des grids enfants doivent être uniques (suffix avec la clé parent).
- Lazy-load recommandé: charger le grid enfant à l’ouverture du détail.

# Étapes
1) Détecter le pattern legacy:
   - DetailView / detail row
   - grid enfant rendu via Template() ou inline
2) Choisir stratégie:
   A) DetailTemplate + Partial (préférée)
   B) ClientDetailTemplateId si logique très JS
3) Extraire le grid enfant:
   - créer _ChildGrid.cshtml
   - injecter ParentId dans le context
4) Assurer Name unique:
   - childGrid_#=Id# (ou équivalent)
5) Validation:
   - expand/collapse
   - read enfant déclenché correctement
   - paging/sort/filter enfant