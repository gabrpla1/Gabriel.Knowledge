# SPEC-20261210 — Organisation feature-first de l’Application

**État :** Implémentation vérifiée
**Mode :** complet  
**Projet :** `scp-portail-anonyme`  
**Date :** 2026-12-10

## Contexte et objectif

Organiser les tranches de cas d’usage de `Misa.PortailAnonyme.Application` selon le pattern observé dans `Misa.Demande.Application.Features`, aligner la commande d’envoi de demande sur la convention de nommage demandée et refléter cette structure dans les tests. Préserver les contrats et comportements existants.

## Faits et hypothèses

- **Confirmé :** le projet voisin organise ses cas d’usage sous `Features/<domaine>/Commands/<opération>/`, avec commande, handler et validateur dans le même slice (`CreateDemandeCommand`, handler, validator).
- **Confirmé :** le portail anonyme place aujourd’hui sa commande de demande à `Demandes/EnvoyerDemandeInformationGeneraleCommand/` et sa validation de pièces à `Attachments/ValidateAttachment/`.
- **Confirmé :** `AntiRobot` et `Traductions` sont des ports/types de support; ils ne constituent pas les deux slices de commande visées.
- **Décision de cadrage :** déplacer `AttachmentUploadPolicy`, `AttachmentValidationStatus`, `ValidateAttachmentCommand`, `ValidateAttachmentResult` et leur handler sous `Features/Attachments/Commands/ValidateAttachment/`. Garder `IAntivirusScanner`, `AntivirusScanResult` et `AntivirusScanVerdict` dans `Application.Attachments`, car ce contrat public est consommé par Infrastructure et son implémentation est exclue du lot. Déplacer l’envoi de demande sous `Features/Demandes/Commands/Send/`.
- **Décision demandée par l’utilisateur :** nommer la commande `SendDemandeInformationGeneraleCommand`. Aligner handler, résultat, namespaces, tests et références.
- **Non-objectif :** modifier les règles métier, les signatures de données, le comportement HTTP/WCF, la configuration ou le scan antivirus.

## Vocabulaire

| ID | Terme | Définition | Statut |
|---|---|---|---|
| VOC-001 | Feature | Slice Application regroupant une capacité fonctionnelle et ses opérations CQRS | Confirmé par l’exemple voisin |
| VOC-002 | Command | Message décrivant une action demandée, suffixé `Command` | Confirmé |
| VOC-003 | Send | Opération de transmission de la demande d’information générale | Confirmé par l’utilisateur |

## Use cases

### UC-001 — Envoyer une demande d’information générale
- **Acteur :** page ou endpoint de soumission.
- **Déclencheur :** soumission valide du formulaire.
- **Préconditions :** la commande est envoyée au pipeline MediatR.
- **Flux nominal :** le handler appelle le port domaine d’envoi et retourne le numéro de demande.
- **Alternatives/erreurs :** propagation de l’annulation ou de l’erreur comme auparavant.
- **Postcondition :** résultat et effet observables inchangés; seuls les noms et emplacements changent.

### UC-002 — Valider une pièce jointe
- **Acteur :** flux serveur de validation d’un téléversement.
- **Déclencheur :** création de la commande de validation.
- **Préconditions :** politique et données de fichier fournies comme aujourd’hui.
- **Flux nominal :** validation locale puis appel au port `IAntivirusScanner`.
- **Alternatives/erreurs :** statuts existants préservés.
- **Postcondition :** comportement antivirus inchangé; types placés dans la feature Attachments.

## Règles et invariants

- **BR-001 :** nom de commande en anglais, verbe métier explicite, suffixe `Command`; le concept métier `DemandeInformationGenerale` demeure inchangé.
- **INV-001 :** handler, commande et résultat appartiennent à la même tranche CQRS et partagent le namespace de feature.
- **INV-002 :** aucun changement fonctionnel, de contrat HTTP/WCF ou de configuration.
- **INV-003 :** tous les consommateurs compilent après déplacement/renommage; aucun ancien type ou namespace supprimé ne subsiste dans le code actif.
- **INV-004 :** les slices de tests reflètent `Features/Attachments` et `Features/Demandes`; les tests Web restent sous leur couche Web.
- **INV-005 :** le namespace et les types publics du contrat antivirus restent inchangés; aucun fichier de production Infrastructure n’est modifié.

## Scénarios

- **SC-001 :** Given le formulaire d’information générale, When il soumet la demande, Then MediatR invoque le handler renommé et le même résultat est produit.
- **SC-002 :** Given une demande de validation de pièce jointe, When le handler reçoit le fichier, Then les validations et verdicts antivirus existants restent identiques.
- **SC-003 :** Given les projets de tests et Web, When les projets concernés sont compilés et les tests exécutés, Then toutes les références sont résolues et les comportements existants passent.

## Critères d’acceptation

| ID | Critère observable | Priorité | Statut | Preuve attendue |
|---|---|---|---|---|
| AC-001 | La slice d’envoi est sous `Features/Demandes/Commands/Send/` et ses noms publics sont `SendDemandeInformationGeneraleCommand`, `SendDemandeInformationGeneraleCommandHandler` et `SendDemandeInformationGeneraleResult`. | Must | Vérifié | P-02 : structure, recherche sans ancien identifiant, compilation Application/Web |
| AC-002 | La commande, son résultat et son handler de validation sont sous `Features/Attachments/Commands/ValidateAttachment/`; le contrat antivirus consommé par Infrastructure conserve ses types et namespace. | Must | Vérifié | P-02 : tests Application 13/13 et compilation des dépendances Infrastructure/Web |
| AC-003 | Les usages Web, Infrastructure, tests et enregistrement MediatR compilent; aucune configuration ni comportement fonctionnel n’est modifié. | Must | Vérifié | P-02 : Web.Tests 270/270, revue statique favorable, diff limité aux déplacements/noms/usages |

## Périmètre

- Application : cas d’usage `Attachments/ValidateAttachment/` et `Demandes/EnvoyerDemandeInformationGeneraleCommand/`.
- Application.Tests : tests des deux slices concernés et leur organisation miroir sous `Features/`.
- Références directes à ces namespaces/types dans Web, Infrastructure et tests associés.
- Exclusions : `AntiRobot`, `Traductions`, Domain, contrats WCF, UI, antivirus de production, fichiers de configuration et autres features.

## Questions ouvertes

- Aucune pour le périmètre livré. Les tests antivirus ICAP nécessitant un service externe restent non activés et ne font pas partie de cette preuve.
