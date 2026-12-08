# Tâches — SPEC-20261208-televersement-pieces-jointes

État global : **À valider** — les critères de la story sont documentés, mais la SPEC, les décisions Ultime et toute implémentation restent à valider.

## TASK-20261208-01 — Analyser le flux legacy et le parcours actuel

- **Objectif :** établir le chemin de sélection, de téléversement, d’analyse antivirus et de transmission, puis comparer au formulaire Razor Pages actuel.
- **Périmètre :** fichiers source ciblés du dépôt legacy Scp.PortailAnonyme et du formulaire DemandeInformationGenerale du dépôt Misa.Phase02; aucune configuration ni donnée téléversée.
- **Entrées :** proposition antirobot existante, vues/contrôleurs/scripts liés aux pièces, page Razor et modèles associés.
- **Résultat attendu :** faits confirmés, limites de l’inspection et risques de réutilisation du pattern.
- **Validation :** chaque constat est rattaché à un fichier/symbole; le contrat d’appel antivirus est décrit et l’implémentation, les délais et la politique de panne restent explicitement inconnus; la chaîne de contexte/document est distinguée de la création des identifiants.
- **Propriétaire :** analyse documentaire.
- **État :** Réussi.
- **Validation de cadrage :** À valider; aucune implémentation déléguée.
- **Preuve :** section « Analyse du legacy et état actuel » de la proposition d’architecture.

## TASK-20261208-02 — Produire la proposition réutilisable

- **Objectif :** proposer UX, états de la story, contrat du composant, scan/quarantaine, intégration Ultime/WCF, sécurité, limites, risques et critères de test.
- **Périmètre :** paquet SPEC et nouveau document daté sous la mémoire canonique du projet.
- **Entrées :** TASK-20261208-01, besoin de 5 fichiers / 50 Mo, critères AC-001 à AC-017 communiqués le 2026-12-08, destination Ultime, règles de routage confirmées et références OWASP/Microsoft.
- **Résultat attendu :** proposition argumentée, états UX, diagrammes, critères traçables, référence à la maquette disponible, sources publiques et décisions à valider.
- **Validation :** revue documentaire, cohérence des faits source et validation métier/sécurité avant toute réalisation.
- **Propriétaire :** architecture / produit à désigner.
- **État :** Réussi pour la mise à jour documentaire; validation produit/architecture/sécurité toujours ouverte.
- **Validation de cadrage :** À valider par les parties prenantes.
- **Preuve :** `projects/Scp.PortailAnonyme/architecture/2026-12-08-proposition-composant-televersement.md`.

## TASK-20261208-03 — Décider les paramètres de mise en œuvre

- **Objectif :** statuer sur les unités et le comptage, formats et aperçu, quota agrégé, états d’erreur, stratégie antivirus, panne scanner, intégration et suppression Ultime, rétention, session anonyme et mapping WCF.
- **Périmètre :** décisions listées dans la SPEC et la proposition (Q1 à Q18, S1 à S4); aucun code ni configuration.
- **Entrées :** AC-001 à AC-017, questions ouvertes de la proposition et validation des équipes produit, architecture, sécurité, exploitation, propriétaire CRM, propriétaire du service de contexte et propriétaire Ultime.
- **Résultat attendu :** critères AC/SC approuvés, exigences opérationnelles définies et décision d’architecture sur le bridge documentaire.
- **Validation :** décision explicite des propriétaires concernés; seuils d’infrastructure validés par exploitation.
- **Propriétaire :** À désigner.
- **État :** À valider.
- **Validation de cadrage :** À valider.
- **Preuve :** décision approuvée à produire par les responsables; P-10 consigne les faits observés sur le bridge WCF actuel et les inconnues du service documentaire.

## TASK-20261208-04 — Consolider la story et sa traçabilité

- **Objectif :** intégrer dans la SPEC les critères fonctionnels fournis, les scénarios, les états UX et la destination Ultime.
- **Périmètre :** spécification, tâches, traçabilité et proposition d’architecture sous la mémoire canonique; aucun code ni configuration.
- **Entrées :** critères communiqués le 2026-12-08 et constats déjà documentés sur le scanner legacy et le mapping WCF.
- **Résultat attendu :** 17 AC fonctionnels avec scénarios/preuves attendues, décisions ouvertes explicites et références de traçabilité cohérentes.
- **Validation :** aucun critère fourni omis; cohérence des IDs dans les quatre documents; lint Markdown sans erreur.
- **Propriétaire :** analyse documentaire.
- **État :** Réussi — critères et traçabilité documentés; aucune implémentation.
- **Validation de cadrage :** Validée par l’autorisation utilisateur de mettre à jour ces quatre documents; cette validation ne couvre aucune implémentation.
- **Preuve :** P-08 dans `traceability.md` et résultat de validation Markdown.

## TASK-20261208-05 — Valider la documentation et planifier la clarification

- **Objectif :** relire la proposition et le paquet SPEC, corriger les incohérences, consigner les questions et risques ouverts et produire un plan de clarification et de réalisation.
- **Périmètre :** SPEC, tâches, traçabilité, brainstorm, proposition d’architecture et `plans/2026-12-08-plan-televersement-pieces-jointes.md`; aucun code ni configuration.
- **Entrées :** TASK-20261208-01 à TASK-20261208-04, P-10 et guide Redis/session du projet.
- **Résultat attendu :** documents cohérents, questions Q1 à Q18, risques S1 à S4 et plan par phases avec gates.
- **Validation :** IDs identiques dans tous les documents; lint Markdown sans erreur.
- **Propriétaire :** analyse documentaire.
- **État :** Réussi — documentation corrigée et plan produit; aucune décision métier prise.
- **Validation de cadrage :** Validée par l’autorisation utilisateur du 2026-12-08; aucune implémentation autorisée.
- **Preuve :** P-11 dans `traceability.md`.

## Gate d’implémentation

**Bloquée jusqu’à validation de TASK-20261208-03.** Les ateliers et gates menant à cette validation sont décrits dans le [plan de clarification et de réalisation](../../plans/2026-12-08-plan-televersement-pieces-jointes.md). Aucune délégation dev-backend/dev-frontend, aucune modification de code et aucune configuration de limites serveur ne sont incluses dans l’autorisation actuelle. Les AC-001 à AC-017 restent à vérifier par tests après décisions et implémentation. Une carte d’implémentation devra préciser le périmètre et les preuves attendues après validation des décisions.
