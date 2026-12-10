# SPEC-20261210 — Organisation des tests antivirus

**État :** Implémentée — vérifications ciblées réussies  
**Mode :** complet  
**Projet :** `scp-portail-anonyme`  
**Date :** 2026-12-10

## Contexte et objectif

L’utilisateur demande de sortir les tests antivirus du projet web et de les organiser dans des projets dédiés : tests d’intégration dans `Misa.PortailAnonyme.Application.TestsIntegration` et autres tests antivirus dans `Misa.PortailAnonyme.Infrastructure.Tests`. Si ces projets n’existent pas, ils pourraient être créés. L’organisation exacte reste à confirmer par l’inspection des tests et projets existants.

## Faits et inconnues

- **Confirmé :** le périmètre applicatif visé est le dépôt PortailAnonyme de Misa.Phase02 ; le routage et les exclusions ont été validés.
- **Confirmé :** `Misa.PortailAnonyme.Web.Tests/Antivirus` contient une suite d’intégration ICAP opt-in, deux suites simulées/configuration et leurs helpers ; aucune autre référence antivirus n’a été trouvée dans Web.Tests.
- **Confirmé :** les tests du handler et du contrat Application sont déjà dans `Misa.PortailAnonyme.Application.Tests` et y restent.
- **Confirmé :** les dossiers et fichiers projet `Misa.PortailAnonyme.Application.TestsIntegration` et `Misa.PortailAnonyme.Infrastructure.Tests` existent dans l’arbre de travail, mais n’étaient pas enregistrés dans la solution.
- **Confirmé :** la suite `IcapAntivirusScannerIntegrationTests` appelle directement `IcapAntivirusScanner` contre un service ICAP explicitement marqué non-production ; elle ne passe pas par le handler Application. La déplacer sans changer ses assertions préserve sa portée actuelle.
- **Confirmé :** la revue d’architecture recommande de déplacer la suite d’intégration vers Application.TestsIntegration et les tests ICAP simulés/configuration vers Infrastructure.Tests, sans nouvelle couverture de bout en bout implicite. Les namespaces ont été alignés sur les projets de destination.
- **Confirmé :** les deux projets de destination sont enregistrés dans la solution, avec les configurations Debug/Release de la solution.
- **Non-objectif :** modifier le comportement de production de l’antivirus ou des téléversements.

## Vocabulaire

| ID | Terme | Définition | Statut |
|---|---|---|---|
| VOC-001 | Test antivirus unitaire | Test isolé d’un composant ou service de scan, sans dépendance d’exécution externe | À valider selon le code existant |
| VOC-002 | Test antivirus d’intégration | Test vérifiant l’intégration du flux applicatif avec le composant de scan | À valider selon le code existant |
| VOC-003 | Test ICAP simulé | Test du protocole et de l’adaptateur ICAP avec un serveur de boucle locale simulé | Confirmé |

## Use case

### UC-001 — Exécuter les tests antivirus depuis leur projet dédié
- **Acteur :** développeur/CI.
- **Déclencheur :** exécution des tests de la solution ou d’un projet de tests.
- **Préconditions :** tests et dépendances placés dans les projets adaptés.
- **Flux nominal :** exécuter les tests ICAP simulés/configuration depuis Infrastructure.Tests et les tests ICAP opt-in depuis Application.TestsIntegration, sans les laisser dans Web.Tests.
- **Alternatives/erreurs :** dépendance ou fixture incompatible avec la destination ; arrêter et documenter le blocage plutôt que modifier le code de production hors périmètre.
- **Postcondition :** les catégories de tests sont accessibles depuis les projets prévus et leurs contrôles passent.

## Règles et invariants

- **INV-001 — Non-régression fonctionnelle :** le déplacement ne change pas le comportement de production.
- **INV-002 — Frontière de tests :** aucun test antivirus ne demeure dans le projet de tests web après la réorganisation, sauf dépendance explicitement justifiée et validée.
- **Règle de classement :** les tests ICAP opt-in existants vont dans `Misa.PortailAnonyme.Application.TestsIntegration` comme demandé ; les tests de protocole simulé, DI/options et helpers ICAP vont dans `Misa.PortailAnonyme.Infrastructure.Tests`. Les tests unitaires du handler restent dans Application.Tests. Le test ICAP opt-in ne devient pas pour autant un test du pipeline Application complet.

## Scénarios

- **SC-001 :** étant donné les tests antivirus existants, quand la réorganisation est terminée, alors les tests d’intégration applicative sont dans le projet d’intégration et les autres tests antivirus dans le projet Infrastructure.Tests ; aucun test antivirus ne reste dans Web.Tests.
- **SC-002 :** étant donné les projets de destination, quand les tests concernés sont exécutés, alors ils compilent et passent sans changement de comportement de production.

## Critères d’acceptation

| ID | Critère observable | Priorité | Statut | Preuve attendue |
|---|---|---|---|---|
| AC-001 | Chaque test antivirus existant est recensé et placé dans le projet conforme à sa nature ; aucun ne demeure dans Web.Tests. | Must | Réussi | P-02 |
| AC-002 | Les projets dédiés existent ou sont créés uniquement si absents, sont référencés correctement, et les tests concernés passent. | Must | Réussi | P-02, P-03 |
| AC-003 | Aucun code de production ni comportement fonctionnel n’est modifié. | Must | Réussi | P-02 |

## Périmètre provisoire

- Déplacer les fichiers antivirus de `Misa.PortailAnonyme.Web.Tests/Antivirus` : `IcapAntivirusScannerIntegrationTests` vers Application.TestsIntegration ; `IcapAntivirusScannerTests`, `IcapScannerConfigurationTests` et les helpers ICAP vers Infrastructure.Tests.
- Laisser les tests du handler Application dans Application.Tests.
- Enregistrer les deux projets de tests existants dans la solution et conserver leurs références de projet/packages ; la revue d’architecture a été effectuée.
- Adapter les namespaces des fichiers déplacés et fournir un logger de test local à chacun des deux assemblies qui en a besoin.
- Exclusion : code de production, configuration sensible et fichiers exclus par le manifeste.

## Questions ouvertes

1. **Résolu :** les références des projets compilent avec le référentiel central de versions (P-02).
2. **Résolu :** les deux tests d’intégration opt-in sont ignorés par défaut sans configuration d’environnement d’opt-in (P-03).
3. La suite intégrée Application→Infrastructure reste hors périmètre ; si elle est souhaitée, elle devra être cadrée séparément.

## Checkpoint

Phase : Verify terminée pour les contrôles ciblés ; Review/Handoff non requis.  
Routage : validé via le registre et le manifeste `Scp.PortailAnonyme` ; exclusions consultées.  
Preuve de cadrage : P-01 dans `traceability.md`, incluant l’inventaire et la revue d’architecture.  
Preuves d’implémentation et de validation : P-02 et P-03 dans `traceability.md`. Les tests opt-in n’ont pas contacté de service externe.
