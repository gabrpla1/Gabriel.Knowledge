# 2026-09-10 — Résumé d'onboarding

**Projet :** Scp Portail Authentifié  
**Dossier mémoire :** `projects/Scp.PortailAuthentifie.Web`  
**Date de création :** 2026-09-10  
**Date de vérification :** 2026-09-10  
**Statut :** Migration en cours  
**Source principale :** `manifest.yaml` et documentation d'architecture autorisée

## Résumé exécutif

Scp Portail Authentifié est une application VB.NET ASP.NET MVC 5 multi-area,
issue d'un socle WebForms legacy. Le projet centralise plusieurs domaines
fonctionnels et s'appuie sur des services métier, des composants communs AMF,
une authentification Azure B2C et une interface Telerik en cours d'évolution
vers Kendo.

## Dépôts autorisés

- `Misa` : dépôt principal contenant les applications et composants communs.
- `Scp.PortailAuthentifie.Web` : application analysée sous
  `Misa/App/Scp/Scp.PortailAuthentifie.Web`.

Le périmètre d'analyse est limité aux chemins autorisés par `manifest.yaml`.

## Architecture synthétique

- Application principale ASP.NET MVC 5 organisée par Areas.
- Point d'entrée : `Global.asax` / `MvcApplication`.
- Routes MVC root et routes par Area.
- Contrôleurs, ViewModels, vues Razor et services métier organisés par domaine.
- Conteneur Unity pour l'injection de dépendances.
- NLog et `Cmn.Journalisation` pour la journalisation.
- `HttpApiServices` pour certaines intégrations applicatives.

## Technologies et composants

- Langage : VB.NET avec règles de typage strict.
- Framework actuel : .NET Framework 4.6.2 / ASP.NET MVC 5.
- Interface : Telerik MVC Extensions 2013 ; migration vers Kendo à planifier.
- Authentification : Azure B2C / OpenID Connect, à confirmer selon la branche.
- Tests : MSTest dans `Scp.PortailAuthentifie.Web.Tests`.
- Cible future déclarée : .NET 10.

## Modules et dépendances principales

- `Scp.PortailAuthentifie.Web` : application principale.
- `Scp.Demandes.Mvc` : bibliothèque satellite de classes de base, configuration,
  helpers et navigation.
- `Scp.PortailAuthentifie.Web.Tests` : tests unitaires et tests par Area.
- Dépendances métier ou techniques identifiées : entités CRM, composants communs
  AMF, services Chiffrier et journalisation centralisée.

## Flux applicatif principal

```text
Azure B2C
  -> LogonController
  -> Services/Accueil
  -> Areas MVC
  -> Services métier
  -> Entités CRM, Chiffrier et intégrations
```

## Risques principaux

- Coexistence WebForms/MVC et dépendances à `System.Web`.
- Migration Telerik MVC 2013 vers Kendo.
- Compatibilité des services et intégrations lors de la migration .NET.
- Dépendances communes et configuration multi-environnement.
- Couverture et compatibilité des tests pendant la migration.

## Périmètre explicitement exclu

Le projet `NE_PAS_ARCHIVER.Scp.Extranet` est déclaré `legacy` dans
`manifest.yaml` avec `access: none`. Il ne doit être ni lu, ni indexé, ni
analysé, ni modifié, ni transmis à un agent délégué.

## Éléments confirmés

- Identifiant projet et chemins mémoire : `manifest.yaml`.
- Application principale et dépôt autorisé : `manifest.yaml`.
- Stack VB.NET / ASP.NET MVC 5 et organisation multi-area : documentation
d'architecture autorisée.
- Politique d'exclusion legacy : `manifest.yaml` et README projet.

## Éléments à confirmer

- Version exacte des packages Telerik/Kendo par branche.
- Inventaire complet des services WCF et intégrations externes.
- Niveau de couverture réel des tests.
- Compatibilité détaillée avec la cible .NET 10.
- État des dépendances communes selon la branche analysée.

## Règles de maintenance

- Créer un nouveau résumé daté pour un nouvel onboarding complet.
- Ne jamais réutiliser un document supprimé ou explicitement exclu par `manifest.yaml`.
- Vérifier `manifest.yaml` avant toute analyse ou délégation.
- Ne jamais ajouter de secret, token, mot de passe ou chaîne de connexion.
