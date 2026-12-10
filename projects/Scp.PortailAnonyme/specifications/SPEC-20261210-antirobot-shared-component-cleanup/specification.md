# SPEC-20261210 — Contrat AntiRobot partagé et nettoyage des dossiers

**État :** Brouillon  
**Mode :** complet  
**Projet :** `scp-portail-anonyme`  
**Date :** 2026-12-10

## Contexte et objectif

Aligner le contrat applicatif AntiRobot sur le placement des contrats transversaux sous `SharedComponents`, puis supprimer les anciens dossiers devenus vides dans les slices Application ciblées. Préserver intégralement le comportement Turnstile, ses options, ses dépendances et la logique de vérification.

## Faits et décisions

- **Confirmé :** `IVerificationAntiRobot` et `ResultatVerificationAntiRobot` sont les deux seuls fichiers de `Application/AntiRobot/`.
- **Confirmé :** ces types sont consommés par Web, Infrastructure et tests.
- **Décision validée par l’utilisateur :** déplacer ces deux contrats/types vers `Application/SharedComponents/AntiRobot/` et mettre à jour uniquement leurs références de namespace.
- **Décision validée par l’utilisateur :** supprimer les anciens dossiers Attachments, Traductions et Demandes uniquement lorsqu’ils sont vides; après déplacement, supprimer aussi l’ancien dossier AntiRobot devenu vide. Même vérification pour les anciens dossiers Attachments et Demandes des tests Application.
- **Non-objectif :** déplacer l’implémentation Turnstile, les filtres/attributs Web, options, codes de messages, configurations, ou modifier le protocole et le comportement.

## Use case

### UC-001 — Résoudre la vérification AntiRobot depuis les couches consommatrices
- **Acteur :** Web et adaptateur Infrastructure.
- **Déclencheur :** résolution de `IVerificationAntiRobot` ou interprétation de son résultat.
- **Flux nominal :** chaque consommateur importe le contrat partagé; Infrastructure conserve l’implémentation Turnstile et son enregistrement DI.
- **Postcondition :** mêmes types CLR renommage de namespace uniquement; même comportement en exécution.

## Invariants

- **INV-001 :** `IVerificationAntiRobot` et `ResultatVerificationAntiRobot` sont sous `Application.SharedComponents.AntiRobot`.
- **INV-002 :** la logique, les résultats enum, les durées de vie DI et le protocole Turnstile ne changent pas.
- **INV-003 :** aucun dossier supprimé ne contient de fichier; la suppression se limite aux anciens dossiers explicitement visés.
- **INV-004 :** aucune configuration, aucun `.csproj` ni fichier solution n’est modifié.

## Critères d’acceptation

| ID | Critère observable | Priorité | Statut | Preuve attendue |
|---|---|---|---|---|
| AC-001 | Les deux contrats AntiRobot sont sous `SharedComponents/AntiRobot/`; aucun ancien namespace ne subsiste dans le code actif. | Must | À vérifier | Structure et recherche |
| AC-002 | Web, Infrastructure et tests compilent; les tests AntiRobot restent verts sans changement de comportement. | Must | À vérifier | Tests ciblés/build |
| AC-003 | Les dossiers legacy annoncés sont supprimés seulement s’ils sont vides. | Must | À vérifier | Vérification des dossiers après déplacement |
| AC-004 | Options, enregistrement DI, implémentation Turnstile et configuration restent inchangés hors usings. | Must | À vérifier | Diff/revue |

## Périmètre

- Déplacer `Misa.PortailAnonyme.Application/AntiRobot/IVerificationAntiRobot.cs` et `ResultatVerificationAntiRobot.cs` vers `Misa.PortailAnonyme.Application/SharedComponents/AntiRobot/`.
- Mettre à jour uniquement les imports/namespaces directs dans Application, Infrastructure, Web et tests.
- Supprimer les dossiers Application `AntiRobot`, `Attachments`, `Traductions`, `Demandes` et les anciens dossiers Tests `Attachments`, `Demandes` après confirmation qu’ils sont vides.
- Exclure les configurations, `.csproj`, solution, code d’implémentation et logique de sécurité.
