# Tâches — SPEC-20261210-shared-components-services

## TASK-001 — Valider le cadrage SharedComponents

- **Objectif :** confirmer les groupes de contrats à déplacer, la slice CQRS à préserver et les exclusions avant toute modification de code.
- **Périmètre :** contrats Application antivirus et traduction; références directes nécessaires dans Application, Infrastructure, Web et tests. Exclure les corps d’implémentation concrète, le protocole ICAP, le comportement, la configuration, les `.csproj` et la solution; permettre les seuls ajustements d’imports/namespaces dans les adaptateurs et tests concernés.
- **Entrées :** demande utilisateur; règle SharedComponents indiquée par l’utilisateur; structure de référence `Misa.Activite.Application`; usages ciblés inspectés en lecture seule.
- **Résultat attendu :** décision sur les dossiers/namespaces `SharedComponents/Antivirus`, `SharedComponents/Traductions`, et maintien de la slice CQRS sous `Features/Attachments`.
- **Validation :** confirmation humaine de cette carte; revue d’architecture; vérification que le périmètre ne modifie ni comportement ni configurations. La revue d’architecture recommande de conserver toute la surface de traduction cohérente sous SharedComponents et d’autoriser les imports seuls dans les références ICAP.
- **Propriétaire :** orchestrateur.
- **État d’exécution :** Réussi.
- **Validation de cadrage :** Validée — confirmation utilisateur « ok » après revue d’architecture et mise à jour du périmètre.
- **Preuve :** P-01 dans `traceability.md`; chemins réels visés consignés dans la spécification et TASK-002.

## TASK-002 — Déplacer les contrats partagés

- **Objectif :** appliquer la structure SharedComponents approuvée et mettre à jour les références directes.
- **Périmètre :** les trois fichiers `Application/Attachments/*.cs`, les quatre fichiers `Application/Traductions/*.cs` et les consommateurs nécessaires dans Application, Infrastructure, Web, tests unitaires et test d’intégration. Les fichiers adaptateurs/ICAP ne peuvent recevoir que les ajustements d’imports/namespaces requis; conserver la slice CQRS et tous les corps d’implémentation.
- **Entrées :** SPEC-20261210, TASK-001 avec cadrage Validé, preuve P-01.
- **Résultat attendu :** tous les contrats ciblés sont sous leurs dossiers SharedComponents; aucun ancien namespace ne subsiste dans le code actif.
- **Validation :** tests Application, Infrastructure.Tests, Application.TestsIntegration par défaut (sans opt-in ICAP externe) et Web.Tests; compilation des dépendances; recherche des anciens namespaces; revue du diff.
- **Propriétaire :** dev-backend / dev-frontend.
- **État d’exécution :** Réussi.
- **Validation de cadrage :** Validée par TASK-001/P-01.
- **Preuve :** P-02 dans `traceability.md`.

## Gate d’implémentation

Gate satisfaite : TASK-001/P-01 a validé le cadrage; TASK-002 est vérifiée par P-02. Toute extension vers une configuration, un `.csproj`, la solution, le protocole ou le corps du code ICAP, ou un changement de comportement exigerait une nouvelle autorisation.

## TASK-003 — Déplacer les contrats AntiRobot et nettoyer les dossiers vides

- **Objectif :** placer les contrats AntiRobot partagés sous SharedComponents et supprimer les anciens dossiers ciblés, seulement s’ils sont vides.
- **Périmètre :** déplacer `Application/AntiRobot/IVerificationAntiRobot.cs` et `ResultatVerificationAntiRobot.cs` vers `Application/SharedComponents/AntiRobot/`; adapter les imports nécessaires dans Infrastructure, Web et Web.Tests; supprimer les anciens dossiers Application `Attachments`, `Demandes`, `Traductions` et le dossier source `AntiRobot` après déplacement si vides; supprimer les dossiers Application.Tests `Attachments` et `Demandes` seulement s’ils sont vides.
- **Entrées :** SPEC-20261210, résultat TASK-002/P-02, confirmation utilisateur du déplacement/nettoyage et autorisation de mettre à jour les documents SDD.
- **Résultat attendu :** nouveaux namespaces cohérents; comportement et durée de vie DI inchangés; seuls les dossiers préalablement vides sont supprimés.
- **Validation :** tests Application.Tests, Infrastructure.Tests, Web.Tests; compilation Web; recherche de l’ancien namespace; vérification physique avant/après; ne pas activer les tests ICAP externes.
- **Propriétaire :** dev-backend.
- **État d’exécution :** Réussi.
- **Validation de cadrage :** Validée — périmètre confirmé par l’utilisateur; mise à jour documentaire explicitement autorisée.
- **Preuve de cadrage :** P-03 dans `traceability.md` (confirmation utilisateur dans cette conversation).
- **Preuve d’exécution :** P-04 dans `traceability.md`.

