# Plan de clarification et de réalisation — Téléversement des pièces jointes

| Élément | Valeur |
| --- | --- |
| **Projet** | Misa.PortailAnonyme (`Misa.Phase02/App/Demande/Web/PortailAnonyme`) |
| **Date** | 2026-12-08 |
| **Statut** | Brouillon — à valider; gate d’implémentation bloquée |
| **Source de vérité** | [SPEC-20261208-televersement-pieces-jointes](../specifications/SPEC-20261208-televersement-pieces-jointes/specification.md) |
| **Proposition** | [Proposition du composant de téléversement](../architecture/2026-12-08-proposition-composant-televersement.md) |
| **Tâches** | [tasks.md](../specifications/SPEC-20261208-televersement-pieces-jointes/tasks.md) |

> Ce plan ordonne les phases, ateliers et gates. Les critères AC/SC/BR/INV, les cartes TASK et la traçabilité restent dans le paquet SPEC, qui fait foi. Les questions Q1 à Q18 et les risques S1 à S4 sont définis à la section 11 de la proposition.

## 1. Verdict de validation (2026-12-08)

| Axe | Résultat |
| --- | --- |
| Architecture cible (option B, quarantaine, fail-closed, bridge final réutilisé) | Conforme aux recommandations OWASP et Microsoft; à approuver |
| Couverture de la story | AC-001 à AC-017 tracés; aucun validé par test |
| Cohérence documentaire | Écarts D1 à D6 corrigés (preuve P-11) |
| Sécurité | S1 à S4 ouverts |
| Prêt pour l’implémentation | Non — TASK-20261208-03 à valider |

## 2. Vue d’ensemble

```mermaid
flowchart TD
    P0[Phase 0<br/>Cohérence documentaire] --> G1{Gate 1<br/>Doc cohérente}
    G1 --> P1[Phase 1<br/>Ateliers A1 à A4]
    P1 --> G2{Gate 2<br/>TASK-03 validée}
    G2 --> P2[Phase 2<br/>ADR, ports, états, contrat HTTP]
    P2 --> P3[Phase 3<br/>Spikes d'intégration]
    P3 --> G3{Gate 3<br/>Carte TASK d'implémentation validée<br/>+ autorisation}
    G3 --> P4[Phase 4<br/>Tranches T1 à T8 en TDD]
    P4 --> P5[Phase 5<br/>Vérification]
    P5 --> G4{Gate 4<br/>AC, SC, BR, INV prouvés}
    G4 --> P6[Phase 6<br/>Revue, mise en service, handoff]
```

## 3. Phase 0 — Cohérence documentaire

| Élément | Contenu |
| --- | --- |
| Objectif | Aligner SPEC, tâches, traçabilité, brainstorm et proposition. |
| Périmètre | Mémoire du projet uniquement; aucun code ni configuration. |
| Actions | Corriger D1 à D6; ajouter S1 à S4 et Q1 à Q18; produire ce plan. |
| Sortie | IDs identiques dans tous les documents; lint Markdown sans erreur. |
| État | Réussi — TASK-20261208-05, preuve P-11. |

Écarts corrigés :

| ID | Écart | Correction |
| --- | --- | --- |
| D1 | Définition de TASK-20261208-02 divergente entre SPEC et tâches; checkpoint pointant TASK-02 au lieu de TASK-03. | SPEC alignée sur `tasks.md`; checkpoint pointe TASK-03. |
| D2 | Niveaux de titres mélangés dans la section 10 de la SPEC. | Uniformisés en `###`. |
| D3 | Constats P-10 absents de la SPEC; statut d’INV-002 divergent. | Faits ajoutés à la section 2; INV-002 « À valider » partout. |
| D4 | Brainstorm sans Ultime ni bridge; questions résolues non marquées. | Options U1 à U3 ajoutées; questions annotées et reliées à Q1 à Q18. |
| D5 | Point 3 du §9 de la proposition demandant d’identifier un scanner déjà analysé. | Reformulé vers le propriétaire du helper. |
| D6 | État de dépôt Ultime sans sortie; aucune table des états terminaux. | Diagramme complété et table des états ajoutée (§4.2). |

## 4. Phase 1 — Ateliers de clarification (TASK-20261208-03)

| Atelier | Participants | Questions | Livrable | Dépendances |
| --- | --- | --- | --- | --- |
| A1 — Règles produit | Produit, UX | Q1 à Q6 | Règles, textes FR/EN et maquette validés | Aucune |
| A2 — Contrat CRM | Propriétaire CRM, architecture | Q7 à Q10, S1 | Mapping des champs WCF et producteur de chaque valeur; statut de la route API | Aucune |
| A3 — Documents | Propriétaires du service de contexte et d’Ultime, architecture | Q11 à Q14 | Système de référence (U1, U2 ou U3) et contrats obtenus | A2 pour Q13 |
| A4 — Sécurité et exploitation | Sécurité, exploitation | Q15 à Q18, S2 à S4 | Politique scanner, limites HTTP, stockage de quarantaine, rétention, Data Protection | A1 pour Q2 |

**Gate 2 — critères de sortie :**

- chaque question Q1 à Q18 a une réponse écrite et un décideur nommé;
- S1 à S4 ont une décision (corriger, accepter, reporter) signée par la sécurité;
- AC-001 à AC-017 sont stabilisés dans la SPEC (libellés et seuils définitifs);
- TASK-20261208-03 passe à « Réussi » avec la preuve des décisions.

**Risque :** l’atelier A3 dépend d’équipes externes; sans contrat Ultime ni contrat de contexte, la Phase 2 ne peut pas démarrer.

## 5. Phase 2 — Décision d’architecture et contrats

| Livrable | Contenu | Emplacement prévu |
| --- | --- | --- |
| ADR bridge documentaire | Réutiliser `EnvoiDemandeAnonymeWcf` pour `Executer`; choisir l’adaptateur documentaire (contexte, Ultime ou les deux) et son transport. | `decisions/` du projet |
| Ports Application | `IAntivirusScanner`, `IDocumentGateway` (contexte ou Ultime), `ITeleversementStore` (états et métadonnées), `IQuarantaineStorage`. | Section de la SPEC ou annexe |
| Machine d’états | Table de la §4.2 de la proposition confirmée, avec la décision Q5. | SPEC |
| Contrat HTTP | Routes, codes, format d’erreur, identifiant opaque, idempotence, antifalsification, limitation de débit. | SPEC |
| Traçabilité | Chaque AC relié à un port, un endpoint et un test prévu. | `traceability.md` |

**Sortie :** ADR acceptée par l’architecture et la sécurité; SPEC passée de « Brouillon » à « Validée ».

## 6. Phase 3 — Spikes d’intégration

Autorisation séparée requise; environnement de test seulement; aucune donnée réelle.

| Spike | Objectif | Preuve attendue | Questions fermées |
| --- | --- | --- | --- |
| SP1 | Appeler le service documentaire retenu | Création, lecture et suppression d’un document de test | Q11 à Q13 |
| SP2 | Appeler le scanner retenu | Résultats pour un fichier sain, le fichier EICAR et un scanner indisponible | Q15 |
| SP3 | Réception CRM avec des références documentaires | Numéro de demande obtenu et pièce visible côté CRM | Q7 à Q9 |
| SP4 | Limites d’hébergement | 50 Mo acceptés, 50 Mo + 1 octet refusés, sur chaque couche (proxy, IIS ou Kestrel) | Q1, Q17 |

**Gate 3 — critères de sortie :** spikes concluants; carte TASK d’implémentation créée dans `tasks.md` avec `Validation de cadrage : Validée`, périmètre de fichiers, exclusions et preuves attendues; autorisation explicite de l’utilisateur.

## 7. Phase 4 — Tranches verticales en TDD

Chaque tranche suit : test rouge, implémentation minimale, test vert, refactorisation, puis tests de non-régression existants (`Misa.PortailAnonyme.Application.Tests`, `Misa.PortailAnonyme.Infrastructure.Wcf.Tests`, `Misa.PortailAnonyme.Web.Tests`).

| Tranche | Contenu | AC / règles | Agent | Dépend de |
| --- | --- | --- | --- | --- |
| T1 | Politique de fichiers (quantité, taille, liste de formats autorisés, signature) et machine d’états du domaine | AC-001, AC-003, AC-009, AC-010, AC-015, BR-001 à BR-003 | dev-backend | Gate 3 |
| T2 | Endpoint de téléversement en flux vers la quarantaine, antifalsification, limitation de débit, réservation de place | AC-001, AC-002, AC-004, AC-010, INV-001 | dev-backend | T1 |
| T3 | Adaptateur scanner, fail-closed, reprises bornées | AC-005, AC-016, BR-005, BR-006 | dev-backend | T2 |
| T4 | Adaptateur documentaire et accusé de dépôt | AC-006, AC-017, INV-005 | dev-backend | T3 |
| T5 | Visualisation sûre et suppression avec effet documentaire | AC-007, AC-008, BR-007, INV-004 | dev-backend | T4 |
| T6 | Composant Razor et module TypeScript partagés, accessibilité | AC-002, AC-004, AC-011, AC-012, SC-008 | dev-frontend | T2 (contrat HTTP) |
| T7 | Soumission finale : références résolues par le serveur, mapping WCF étendu et testé, correction de S1 | AC-012 à AC-015, BR-008, BR-009, INV-002 | dev-backend | T4 |
| T8 | Nettoyage des fichiers orphelins et expiration | INV-003 | dev-backend | T2 |

Contraintes communes : aucune modification de configuration par un agent (limites, endpoints, secrets); quotas du binding WCF inchangés; types générés WCF confinés à Infrastructure.

## 8. Phase 5 — Vérification

| Contrôle | Portée | Responsable |
| --- | --- | --- |
| Tests unitaires | Politique, états, mapping WCF | qa-validator |
| Tests d’intégration | Endpoints avec scanner et service documentaire simulés | qa-validator |
| Tests de bout en bout | Parcours complet du formulaire; outillage Playwright à confirmer, aucun test Playwright n’étant identifié dans `Misa.PortailAnonyme.Web.Tests` | qa-validator |
| Sécurité | SAST/Fortify, accès à la pièce d’une autre session, rejeu, EICAR, 50 Mo + 1 octet, extension falsifiée | security |
| Accessibilité | Clavier, lecteur d’écran, annonces d’état | qa-validator, UX |

**Gate 4 :** aucun AC, SC, BR ou INV sans preuve, ni au statut « À valider », « Bloqué » ou « Échoué ».

## 9. Phase 6 — Revue, mise en service et handoff

- Revue en lecture seule par `reviewer`, `security` et `architect`.
- L’exploitation applique les limites d’hébergement, le stockage de quarantaine et le trousseau Data Protection.
- Handoff et capitalisation dans la mémoire du projet par `memory-curator`.

## 10. Risques du plan

| Risque | Effet | Mitigation |
| --- | --- | --- |
| Contrats Ultime ou contexte indisponibles | Phases 2 à 4 bloquées | Escalade précoce de l’atelier A3; le front (T6) peut avancer sur un contrat HTTP simulé |
| Route API actuelle non sécurisée (S1) | Rattachement de documents étrangers | Traiter dans T7, ou plus tôt si la route est publique (Q10) |
| Limites d’hébergement inférieures à 50 Mo | Refus avant l’application | Spike SP4 avant la Phase 4 |
| Session courte (S4) | Fichiers orphelins | T8 et décision de rétention (Q17) |

## 11. Checkpoint

- **Phase courante :** Phase 0 terminée; Phase 1 à planifier.
- **Prochain pas :** convoquer les ateliers A1 à A4 et désigner les propriétaires de TASK-20261208-03.
- **Gate d’implémentation :** bloquée.
