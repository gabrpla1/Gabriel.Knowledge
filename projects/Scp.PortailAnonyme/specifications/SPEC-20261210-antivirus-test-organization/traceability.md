# Traçabilité — SPEC-20261210-antivirus-test-organization

**État :** Validé — changements et validations ciblés terminés.

## Preuves

- **P-01 — Inventaire et revue d’architecture (2026-12-10) :** les sept fichiers sous `Misa.PortailAnonyme.Web.Tests/Antivirus` ont été classés ; les tests du handler sont déjà dans Application.Tests ; les deux projets de destination existaient dans l’arbre de travail, mais n’étaient pas enregistrés dans la solution. La revue d’architecture lecture seule confirme le placement des tests ICAP opt-in dans Application.TestsIntegration et des suites simulées/configuration/helpers dans Infrastructure.Tests. Elle confirme que le test opt-in cible directement le scanner et ne teste pas le handler Application.
- **P-02 — Déplacement/build/tests ciblés :** les projets de tests ont été ajoutés à la solution, les namespaces alignés et aucune référence antivirus n’est restée dans Web.Tests. `dotnet test` a réussi pour Infrastructure.Tests (31 réussis) et Application.Tests (13 réussis). Le build de Application.TestsIntegration a réussi ; 2 tests opt-in ont été ignorés par défaut, sans connexion au service ICAP.
- **P-03 — Garde opt-in :** indicateurs d’environnement d’opt-in absents ; exécution d’intégration : 2 tests ignorés et 0 échec.

| ID | Exigence / tâche | Code ou projet concerné | Test/contrôle | Preuve | Statut |
|---|---|---|---|---|---|
| TASK-001 | Inventorier et classer les tests antivirus | `Web.Tests/Antivirus`, `Application.Tests`, solution | Recherche ciblée et revue architecture | P-01 | Réussi |
| TASK-002 | Répartir les tests et enregistrer les projets dédiés | Projets de test, références et solution | Builds/tests ciblés + contrôle opt-in | P-02, P-03 | Réussi |
| AC-001 | Placer chaque test dans le projet approprié et vider Web.Tests des tests antivirus | `Application.TestsIntegration/Antivirus`, `Infrastructure.Tests/Antivirus`, `Web.Tests` | Recherche finale ciblée | P-02 | Réussi |
| AC-002 | Projets de destination valides et tests exécutables | Projets/solution | Builds et tests ciblés | P-02, P-03 | Réussi |
| AC-003 / INV-001 | Aucun changement de comportement de production | Code de production exclu | Revue du périmètre modifié et tests existants | P-02 | Réussi |
