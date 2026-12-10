# SPEC-20261210 — Contrats applicatifs partagés

**État :** Implémentation vérifiée  
**Mode :** complet  
**Projet :** `scp-portail-anonyme`  
**Date :** 2026-12-10

## Contexte et objectif

Aligner l’organisation de `Misa.PortailAnonyme.Application` sur la règle de placement des services réutilisés par plusieurs features dans `SharedComponents`, en s’inspirant de `Misa.Activite.Application`. Préserver le comportement de validation des pièces jointes, le fonctionnement du catalogue de traductions, les durées de vie DI et les implémentations Infrastructure.

## Faits

- **Confirmé :** le projet de référence organise `GestionCourriels` et `TransmissionCourriels` sous `SharedComponents`, tandis qu’un service propre à la feature courriel demeure sous `Features/Emails/Services`.
- **Confirmé :** PortailAnonyme ne possède pas encore de dossier `Application/SharedComponents`.
- **Confirmé :** les contrats antivirus `IAntivirusScanner`, `AntivirusScanResult` et `AntivirusScanVerdict` sont sous `Application/Attachments`; la feature `ValidateAttachment` les consomme et Infrastructure fournit `IcapAntivirusScanner`.
- **Confirmé :** les contrats/types de traduction (`ITranslator`, `ITranslationCatalogLoader`, `IFoundationTranslationApiClient`, `BilingualText`) sont sous `Application/Traductions`. `ITranslator` est consommé par plusieurs composants Web; Infrastructure utilise aussi le client et le DTO du catalogue.
- **Confirmé :** les contrats `IVerificationAntiRobot` et `ResultatVerificationAntiRobot` sont consommés par Web et Infrastructure; les deux fichiers sont actuellement dans `Application/AntiRobot`.
- **Décision de cadrage utilisateur :** l’antivirus, les traductions et la capacité de validation des pièces jointes sont destinés à être partageables.
- **Décision validée par l’utilisateur :** déplacer le contrat et les types antivirus dans `Application/SharedComponents/Antivirus/` et la surface applicative cohérente de traduction dans `Application/SharedComponents/Traductions/`, y compris `IFoundationTranslationApiClient` et `BilingualText`; ces derniers sont le contrat interne et le type d’échange du catalogue d’Infrastructure. La commande/handler/résultat de validation ainsi que `AttachmentUploadPolicy` et `AttachmentValidationStatus` restent dans `Features/Attachments/Commands/ValidateAttachment/`, car ils représentent le cas d’usage CQRS.
- **Décision complémentaire validée par l’utilisateur :** déplacer les deux contrats AntiRobot vers `Application/SharedComponents/AntiRobot/`; préserver les implémentations et filtres dans leurs couches. Supprimer seulement les cinq anciens dossiers ciblés, après confirmation qu’ils sont vides.

## Vocabulaire

| ID | Terme | Définition | Statut |
|---|---|---|---|
| VOC-001 | SharedComponents | Espace des services et contrats applicatifs transversaux réutilisables par plusieurs features | Confirmé par l’utilisateur et l’exemple de référence |
| VOC-002 | Contrat applicatif | Abstraction ou type neutre consommé par une feature et implémenté/adapté par Infrastructure | Confirmé |
| VOC-003 | Slice CQRS | Commande, handler et résultat d’une opération fonctionnelle portée par une feature | Confirmé |

## Use cases

### UC-001 — Scanner une pièce jointe depuis une feature
- **Acteur :** feature Application qui valide un téléversement.
- **Déclencheur :** traitement d’une commande de validation de pièce jointe.
- **Préconditions :** politique serveur et contenu disponibles.
- **Flux nominal :** la slice Attachments valide localement le fichier, puis appelle le contrat antivirus partagé; l’adaptateur Infrastructure réalise l’échange ICAP.
- **Alternatives/erreurs :** les verdicts existants restent neutres et inchangés.
- **Postcondition :** mêmes statuts et comportement qu’avant le déplacement.

### UC-002 — Traduire une référence dans les composants Web
- **Acteur :** composant Web ou feature.
- **Déclencheur :** demande de traduction ou chargement du catalogue.
- **Préconditions :** les références nécessaires sont chargées au démarrage.
- **Flux nominal :** le consommateur utilise le contrat partagé; Infrastructure fournit le catalogue et le client.
- **Alternatives/erreurs :** comportement de traduction et erreur inchangés.
- **Postcondition :** seuls les emplacements et namespaces des contrats changent.

### UC-003 — Vérifier un jeton anti-robot
- **Acteur :** filtre Web protégeant une soumission de formulaire.
- **Déclencheur :** soumission POST d’un gestionnaire protégé.
- **Préconditions :** le jeton et l’action attendue sont fournis au port de vérification.
- **Flux nominal :** le filtre appelle le contrat AntiRobot; Infrastructure utilise son adaptateur existant.
- **Alternatives/erreurs :** les résultats neutres et les réponses HTTP actuels restent identiques.
- **Postcondition :** seul le placement du contrat change; logique et protocole conservés.

## Règles et invariants

- **BR-001 :** un contrat transversal utilisé par plusieurs features est placé sous `Application/SharedComponents/<capacité>/`.
- **INV-001 :** la commande, le handler, le résultat et les politiques propres à la validation restent dans la slice `Features/Attachments`.
- **INV-002 :** les contrats et noms publics sont conservés; seuls les namespaces/chemins internes de l’application sont réorganisés.
- **INV-003 :** les implémentations concrètes et l’enregistrement DI restent dans Infrastructure; aucun changement de durée de vie ou de comportement.
- **INV-004 :** aucune configuration, aucun `.csproj`, fichier solution, contrat HTTP/WCF, logique ICAP ni protocole n’est modifié. Les seuls changements autorisés dans les fichiers adaptateurs/ICAP et leurs tests sont les imports/namespaces rendus nécessaires par le déplacement des contrats.
- **INV-005 :** le déplacement des contrats AntiRobot ne change ni le comportement, ni les durées de vie DI, ni les noms de types publics.

## Scénarios

- **SC-001 :** Given la slice de validation de pièce jointe, When elle demande un scan, Then le même contrat et le même adaptateur Infrastructure sont utilisés.
- **SC-002 :** Given un composant Web demandant une traduction, When il résout le contrat partagé, Then le texte et la culture obtenus restent identiques.
- **SC-003 :** Given les projets dépendants, When Application, Infrastructure, Web et leurs tests compilent, Then aucune référence vers les anciens namespaces ne subsiste.
- **SC-004 :** Given une soumission protégée, When le filtre utilise le contrat AntiRobot déplacé, Then le verdict et le flux de réponse restent identiques.

## Critères d’acceptation

| ID | Critère observable | Priorité | Statut | Preuve attendue |
|---|---|---|---|---|
| AC-001 | Les contrats antivirus sont sous `SharedComponents/Antivirus/` et leurs consommateurs utilisent le namespace correspondant. | Must | Vérifié | P-02 : structure, recherche sans ancien namespace et tests Infrastructure |
| AC-002 | Les contrats de traduction sont sous `SharedComponents/Traductions/`; l’implémentation concrète reste en Infrastructure. | Must | Vérifié | P-02 : structure, références alignées, compilation Web/Infrastructure |
| AC-003 | La slice de validation reste sous `Features/Attachments/Commands/ValidateAttachment/` et conserve sa logique. | Must | Vérifié | P-02 : revue du diff et tests Application |
| AC-004 | Les consommateurs Application, Infrastructure, Web et tests compilent; le comportement et la configuration restent inchangés. | Must | Vérifié | P-02 : suites ciblées, recherche des anciens namespaces et revue |
| AC-005 | Les contrats AntiRobot sont sous `SharedComponents/AntiRobot/` et tous leurs consommateurs utilisent le nouveau namespace. | Must | Vérifié | P-04 : recherche, tests et compilation |
| AC-006 | Les anciens dossiers ciblés sont supprimés uniquement après confirmation qu’ils sont vides. | Should | Vérifié | P-04 : vérification physique avant/après |

## Périmètre proposé

- Déplacer les trois contrats antivirus de `Misa.PortailAnonyme.Application/Attachments/` vers `Misa.PortailAnonyme.Application/SharedComponents/Antivirus/`.
- Déplacer les quatre contrats/types de `Misa.PortailAnonyme.Application/Traductions/` vers `Misa.PortailAnonyme.Application/SharedComponents/Traductions/`.
- Mettre à jour uniquement les `using`/namespaces nécessaires dans Application, Infrastructure, Web, les tests unitaires et le test d’intégration (sans activer l’opt-in ICAP).
- Déplacer `IVerificationAntiRobot.cs` et `ResultatVerificationAntiRobot.cs` vers `Misa.PortailAnonyme.Application/SharedComponents/AntiRobot/`; adapter seulement les imports nécessaires dans Infrastructure, Web et Web.Tests.
- Supprimer uniquement les anciens dossiers confirmés vides : Application `Attachments`, `Demandes`, `Traductions`; Application.Tests `Attachments`, `Demandes`; supprimer le dossier source `AntiRobot` seulement après déplacement de ses fichiers et confirmation qu’il est vide. Ne pas supprimer un dossier non vide ni modifier les projets/solutions/configurations.
- Ne pas modifier le corps des adaptateurs Infrastructure, le code ICAP, la slice CQRS Attachments, les politiques/statuts métier, les configurations ou les projets.

## Questions ouvertes

- Aucune sur le périmètre livré. Les deux tests ICAP opt-in restent ignorés par défaut; aucun échange ICAP externe n’a été exécuté.
