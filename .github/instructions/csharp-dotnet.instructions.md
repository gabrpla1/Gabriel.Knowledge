---
name: C# et bonnes pratiques .NET
description: "À appliquer lors de la création ou modification de fichiers C# : conventions de code .NET, compatibilité du projet et fin de fichier."
applyTo: "**/*.cs"
---

# C# et bonnes pratiques .NET

- Terminer chaque fichier C# par un saut de ligne après son dernier contenu, y compris après l’accolade fermante finale : le fichier ne doit pas se terminer directement par `}`. Ne pas ajouter de ligne vide supplémentaire et respecter les fins de ligne déjà utilisées dans le fichier.
- Respecter le framework cible, les dépendances, `.editorconfig` et les conventions architecturales déjà adoptées par le projet. Ne pas introduire d’API ou de syntaxe plus récente que ne le permet le framework cible.
- Conventions de nommage : écrire en PascalCase les classes, interfaces, énumérations, enregistrements et méthodes; préfixer les interfaces par `I` et terminer les méthodes asynchrones par `Async`. Nommer les méthodes booléennes comme des prédicats (`Is...`, `Has...`, `Can...`, etc.) lorsque c’est approprié et commencer les méthodes d’action par un verbe clair. Écrire les paramètres et variables locales en camelCase. Nommer en anglais les identifiants purement techniques (adaptateurs, providers/verifiers, helpers, fonctions et méthodes); conserver en français les concepts et contrats métier, sans imposer l’anglais aux termes métier. Le nom du fichier principal doit correspondre au type public principal; nommer les classes de tests avec le suffixe `Tests` et aligner leur fichier sur leur classe. Garder les noms des fichiers de requête et de filtre cohérents avec leur type principal et l’opération concernée. Cette convention n’entraîne aucun renommage massif de l’existant. Ne pas traduire ni modifier par simple harmonisation les noms publics imposés par un contrat ou un framework, le binding ou la configuration, une API ou un protocole, ni les noms métier établis. Tout renommage ou refactorisation doit être explicitement demandé, mettre à jour les références permises et être validé par un build et les tests pertinents.
- Utiliser l’injection de dépendances et les mécanismes de durée de vie existants; gérer correctement les ressources libérables. Éviter les accès synchrones bloquants à des opérations asynchrones.
- Garder le code cohérent, ciblé et testable. Valider les données aux frontières pertinentes, traiter les erreurs sans les masquer et éviter les abstractions ou dépendances superflues.
- Pour tout changement de comportement, ajouter ou adapter des tests selon les pratiques du projet.
- Documenter les méthodes publiques et les classes avec des commentaires XML appropriés, en respectant les conventions de documentation du projet.
- Respecter les conventions de mise en forme et d’indentation définies dans le projet, notamment pour les accolades, les espaces et les sauts de ligne.
- Éviter les directives `using` inutiles et organiser les `using` de manière cohérente selon les conventions du projet.
- Rédiger les commentaires en français, clairs et concis, avec des phrases complètes, en respectant les conventions de documentation du projet.
- Un commentaire explique le pourquoi (règle métier, contrainte, choix non évident), pas le quoi : ne pas paraphraser le code.
- Privilégier un commentaire placé sur la ou les lignes au-dessus du bloc concerné plutôt qu’un commentaire inline en fin de ligne (`code; // commentaire`).
- Pour une explication qui couvre plusieurs lignes, regrouper le tout dans un seul commentaire multiligne en répétant `//` sur chaque ligne, plutôt que de multiplier les commentaires d’une ligne. Éviter `/* ... */`, sauf pour désactiver temporairement du code.
- Ne pas laisser de code commenté dans les fichiers livrés.
- Réserver `///` (XML) à la documentation des types et membres publics.
- Appliquer la même préférence multiligne à la documentation XML : placer `<summary>` et `</summary>` sur leurs propres lignes, avec le texte entre les deux, plutôt que d’écrire `/// <summary>texte</summary>` sur une seule ligne.
- Les fichiers doivent être organisés de manière cohérente, avec des espaces et des sauts de ligne appropriés pour améliorer la lisibilité.
- Les noms des espaces de noms doivent refléter la structure du projet et suivre les conventions de nommage PascalCase.
- Respecter les conventions du projet pour les blocs de code, sans imposer de style particulier aux déclarations d’espaces de noms.
- Les classes et interfaces doivent être regroupées dans des espaces de noms cohérents avec leur fonctionnalité et leur emplacement dans le projet.
