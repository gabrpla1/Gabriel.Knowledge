# Tâches — SPEC-20261210-antivirus-test-organization

## TASK-001 — Cadrer l’inventaire et le placement des tests antivirus

- **Objectif :** identifier les tests antivirus, leur projet actuel, leur classification et leurs dépendances ; confirmer le placement demandé.
- **Périmètre :** lecture ciblée de `Misa.PortailAnonyme.Web.Tests`, des projets de tests candidats et de la solution ; aucun changement de code pendant cette tâche.
- **Entrées :** demande utilisateur ; routage et exclusions du projet validés ; SPEC-20261210.
- **Résultat attendu :** inventaire des tests, destinations existantes/absentes, plan de déplacement testable et risques d’exécution.
- **Validation :** références antivirus recensées dans le périmètre autorisé ; classification unitaire/intégration justifiée par les dépendances observées.
- **Propriétaire :** orchestrateur.
- **État d’exécution :** Réussi.
- **Validation de cadrage :** Validée.
- **Preuve de cadrage :** P-01 dans `traceability.md` : inventaire des sept fichiers antivirus du Web.Tests, présence des tests handler dans Application.Tests, absence des deux projets de destination dans la solution et revue d’architecture lecture seule.

## TASK-002 — Déplacer et répartir les tests antivirus

- **Objectif :** sortir les tests antivirus de Web.Tests et les organiser dans les deux projets dédiés demandés.
- **Périmètre :** déplacer `IcapAntivirusScannerIntegrationTests` dans `Misa.PortailAnonyme.Application.TestsIntegration`; déplacer `IcapAntivirusScannerTests`, `IcapScannerConfigurationTests`, `IcapRequestCapture`, `IcapTestRequestReader`, `LoopbackIcapServer` et `CapturingLogger` dans `Misa.PortailAnonyme.Infrastructure.Tests`; créer un logger local pour le projet d’intégration; créer les deux projets, ajouter leurs références de dépendances et les entrées de solution; ajuster les namespaces. Ne pas modifier le code de production ni les assertions/comportements des suites existantes. Les tests antivirus Application.Tests restent en place.
- **Entrées :** SPEC-20261210, résultat TASK-001/P-01, projets .NET 10 ciblés, autorisation utilisateur explicite et revue d’architecture.
- **Résultat attendu :** aucun test antivirus dans Web.Tests; tests ICAP simulés/configuration dans Infrastructure.Tests; test ICAP opt-in dans Application.TestsIntegration; les deux projets sont compilables et inclus dans la solution.
- **Validation :** compiler les projets de tests; exécuter les tests ICAP simulés/configuration et les tests antivirus Application existants; vérifier que les tests opt-in demeurent ignorés par défaut et qu’aucune cible externe n’est contactée; compiler la solution si l’environnement le permet.
- **Propriétaire :** orchestrateur / implémentation backend.
- **État d’exécution :** Réussi.
- **Validation de cadrage :** Validée — demande initiale et « ok » couvrent ces deux destinations, le déplacement/création des projets et les références de solution; revue d’architecture P-01 confirme le placement sans élargir le test opt-in.
- **Preuve :** P-02 : projets enregistrés dans la solution, tests antivirus retirés de Web.Tests, namespaces alignés ; Infrastructure.Tests (31 réussis), Application.Tests (13 réussis), builds ciblés réussis. P-03 : 2 tests ICAP opt-in ignorés par défaut, 0 échec.

## Gate d’implémentation

Gate satisfaite pour TASK-002 : TASK-001 et TASK-002 terminées ; preuves P-01, P-02 et P-03 consignées. La suite intégrée Application→Infrastructure reste hors périmètre.
