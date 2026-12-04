---
name: CQRS dans les projets Application
description: "À appliquer lors de la création ou modification de commandes, queries, handlers et validators CQRS dans un projet Application."
applyTo: "**/*Application/**/*.cs"
---

# Conventions CQRS dans Application

- Donner à chaque query un nom qui décrit l’opération, suivi du suffixe `Query` (par exemple `GetByCodesQuery`).
- Nommer le handler correspondant avec exactement le même nom d’opération et le suffixe `QueryHandler` (par exemple `GetByCodesQueryHandler`).
- Nommer son validateur avec exactement le même nom d’opération et le suffixe `QueryValidator` (par exemple `GetByCodesQueryValidator`).
- Appliquer la même règle aux commandes : suffixer le nom de l’opération par `Command`, `CommandHandler` et `CommandValidator` (par exemple `CreateItemCommand`, `CreateItemCommandHandler` et `CreateItemCommandValidator`).
- Garder les types associés à une query ou une commande dans le projet `Application`, conformément à l’organisation existante du projet.