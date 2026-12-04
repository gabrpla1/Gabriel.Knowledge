---
name: telerik-mvc2013-audit
description: >
  Scanne un projet ASP.NET MVC (Razor) pour inventorier les helpers Telerik 2013
  (Grid/Menu et hiérarchies), et produit un rapport de migration.
---

## Métadonnées de compatibilité et d'activation

- Domaine : `application` uniquement ; profil recommandé : `diagnostic`.
- Compatibilité : audit de vues ASP.NET MVC/Razor utilisant les helpers Telerik
  MVC circa 2013.
- Activer pour inventorier les helpers Telerik MVC 2013 dans un dépôt autorisé.
- Une investigation strictement en lecture seule applique les garde-fous globaux
  sans routage préalable ; ne pas activer pour la gouvernance. Pour consulter la
  mémoire ou créer un rapport, valider d'abord `project-memory-routing` et
  l'autorisation documentaire correspondante.

# Procédure
1) En lecture seule, rechercher uniquement les vues explicitement ciblées et
  non sensibles, avec filtrage positif et sans indexation aveugle ; ne pas
  exécuter un script qui écrit ou dont le périmètre ne peut être vérifié.
2) Pour chaque vue trouvée, classifier:
   - Grid simple vs Grid hiérarchique (Grid dans Grid)
   - Présence de templates, events, scripts dépendants

# Sortie attendue
- Une synthèse dans la réponse : fichier, helper détecté, indices de complexité
- Une liste "Top 10" vues à migrer en priorité (simple d’abord)

# Règles
- Ne modifier aucun fichier en investigation lecture seule. Un rapport écrit
  est un artefact documentaire distinct soumis au routage canonique et à une
  autorisation explicite ; ne pas le créer dans le dépôt applicatif par défaut.
