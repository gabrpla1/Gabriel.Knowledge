# PAT-PLAYWRIGHT-001 — Fixture intranet neutre et accès explicite à « Autres demandes »

**Date :** 2026-09-23  
**Statut :** Confirmé — pattern consigné pour le correctif Playwright  
**Projet :** `scp-portail-authentifie`  
**Dossier mémoire :** `projects/Scp.PortailAuthentifie.Web`  
**Branche :** Non précisée

## Règle

La fixture Playwright intranet doit fournir une connexion neutre en passant par :

`Dossier client > Accéder en tant que client`

Elle ne doit pas ouvrir implicitement la fonctionnalité « Autres demandes ».
L’accès à cette fonctionnalité doit être encapsulé dans une méthode dédiée et
appelé uniquement par les scénarios qui en ont besoin.

## Application

- Conserver le parcours neutre dans la fixture commune.
- Ajouter ou utiliser une méthode explicite pour atteindre « Autres demandes ».
- Appeler cette méthode dans la phase de préparation des seuls scénarios concernés.
- Ne pas faire dépendre les scénarios qui n’utilisent pas cette fonctionnalité du contexte « Autres demandes ».

## Bénéfice

Ce découpage évite les effets de bord entre scénarios, rend l’intention du test
visible et conserve une fixture réutilisable pour l’ensemble des scénarios
intranet.

## Périmètre

Pattern limité aux fixtures et scénarios Playwright intranet. Aucun code
applicatif ni fichier de configuration n'est concerné.
