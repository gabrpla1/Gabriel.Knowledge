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

- **Objectif :** statuer sur les unités et le comptage, formats et aperçu, quota agrégé, états d’erreur, service ICAP et mapping des verdicts, délai/reprise scanner, intégration et suppression Ultime, rétention, session anonyme et mapping WCF.
- **Périmètre :** décisions listées dans la SPEC et la proposition (Q1 à Q18, S1 à S4); aucun code ni configuration.
- **Entrées :** AC-001 à AC-025, questions ouvertes de la proposition et validation des équipes produit, architecture, sécurité, exploitation, propriétaire CRM, propriétaire du service de contexte et propriétaire Ultime.
- **Résultat attendu :** critères AC/SC approuvés, exigences opérationnelles définies et décision d’architecture sur le bridge documentaire.
- **Validation :** décision explicite des propriétaires concernés; mapping ICAP et politique de panne validés par sécurité/exploitation; seuils d’infrastructure validés par exploitation.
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

## TASK-20261209-06 — Spécifier la validation antivirus Application/Infrastructure

- **Objectif :** spécifier les politiques de validation par formulaire, le contrat antivirus Application, l’adaptateur ICAP Infrastructure, le fail-closed et les tests attendus.
- **Périmètre :** mise à jour de la SPEC, du brainstorm, de ce fichier et de la traçabilité; code futur limité à Application, Infrastructure et tests dédiés. Web, stockage/quarantaine, Ultime, WCF et configuration exclus.
- **Entrées :** cadrage utilisateur du 2026-12-09; BR-010 à BR-012, INV-006, SC-014 à SC-019 et AC-018 à AC-025.
- **Résultat attendu :** contrat de scan découplé d’ICAP, mapping limité aux réponses documentées, erreurs sûres et plan de tests unitaires, simulés et d’intégration contrôlée.
- **Validation :** revue des responsables Application, Infrastructure et sécurité; confirmer service ICAP, mapping, timeout, politique de reprise/annulation, politiques par formulaire et autorisation des tests d’intégration.
- **Propriétaire :** responsables Application/Infrastructure et sécurité à désigner.
- **État :** Réussi pour le cadrage documentaire; aucun code ni test exécuté.
- **Validation de cadrage :** Validée par le périmètre explicite transmis le 2026-12-09; cette validation n’autorise pas d’élargir la tranche à la story de contexte.
- **Preuve :** P-12 dans `traceability.md`.

## TASK-20261209-07 — Valider un fichier et le scanner par antivirus

- **Objectif :** valider taille et extension selon `AttachmentUploadPolicy`, puis analyser le fichier par ICAP via un contrat Application/Infrastructure.
- **Périmètre :** Application `Attachments` (contrat, verdict, politique, commande, handler et résultat); Infrastructure `Antivirus` (options liées à `Antivirus:Icap`, client ICAP et DI); tests unitaires Application et tests de protocole Infrastructure dans les projets de tests existants. Aucun code de production Web, page, API, stockage ou contexte; aucune valeur réelle de configuration versionnée.
- **Fichiers/symboles proposés :** Application `Attachments/{IAntivirusScanner.cs, AntivirusScanResult.cs, AntivirusScanVerdict.cs, AttachmentUploadPolicy.cs}` et `Attachments/ValidateAttachment/{ValidateAttachmentCommand.cs, ValidateAttachmentCommandHandler.cs, ValidateAttachmentResult.cs, AttachmentValidationStatus.cs}`; Infrastructure `Antivirus/{IcapScannerOptions.cs, IcapAntivirusScanner.cs}` et `DependencyInjection.cs` pour enregistrer l’adaptateur. `Application/DependencyInjection.cs` n’enregistre pas le scanner.
- **Tests :** tests handler dans `Misa.PortailAnonyme.Application.Tests`; tests ICAP avec serveur local simulé et deux tests d’intégration opt-in dans le projet existant `Misa.PortailAnonyme.Web.Tests`. Ils exigent `MISA_ICAP_INTEGRATION_TESTS=1` et `MISA_ICAP_TEST_ENVIRONMENT=non-production`, lisent hôte/port/chemin depuis l’environnement et n’écrivent aucun fichier. Les paramètres réels ne doivent pas être communiqués dans le chat ni inscrits dans le dépôt. Aucun projet ou fichier de build n’est ajouté.
- **Entrées :** AC-018 à AC-025 et AC-027, mapping ICAP proposé et approuvé par l’utilisateur le 2026-12-09; conformité du service concret à ce contrat encore à confirmer par son propriétaire. Aucun secret ni valeur de connexion transmis par le client.
- **Résultat attendu :** validation par fichier sans état ni persistance, seul verdict `Clean` accepté, réponses `Infected`/`Unavailable` distinctes, annulation et timeout couverts; aucune intégration formulaire, API ou contexte.
- **Validation :** tests unitaires Application; serveur ICAP local simulé pour le framing et le mapping approuvé. Le marqueur `X-Violations-Found` doit être lu dans les en-têtes ICAP externes; toute valeur non vide signifie détection uniquement si l’option correspondante est activée. `204` signifie propre uniquement si l’option correspondante est activée. Les options sont désactivées par défaut. Test d’intégration réel uniquement après confirmation par le propriétaire que le service respecte le contrat et approbation sécurité/exploitation.
- **Propriétaire :** responsables Application/Infrastructure et sécurité à désigner.
- **État :** En cours — contrat Application, handler, adaptateur ICAP, binding DI de `Antivirus:Icap`, tests simulés et deux tests d’intégration opt-in présents. Adaptateur découpé en `IcapAntivirusScanner` (orchestration et journal), `IcapRequestWriter`, `IcapResponseReader` (décision du verdict), `IcapWireReader` (lecture bornée) et `IcapHeaderParser`; lectures tamponnées. 11 tests Application et 31 tests ICAP simulés réussis. Les deux tests réels sont ignorés par défaut; leur dernier résultat est `Unavailable` (P-22). La conformité du service concret reste à valider.
- **Validation de cadrage :** Validée par le recadrage utilisateur du 2026-12-09 et l’approbation du mapping proposé : validation du fichier uniquement, structure et noms anglais; Web, stockage et contexte exclus. L’approbation définit le contrat projet, pas la conformité du fournisseur.
- **Preuve :** P-15 pour Application; P-18/P-19 pour tests simulés et garde opt-in; P-20 pour le binding DI et les tests ICAP actualisés; P-21 pour la revue et la refonte; P-22 pour le résultat réel. La conformité du fournisseur et l’exécution réelle restent à valider.

## Gate d’implémentation

Cette gate historique concerne TASK-20261209-07 et la story initiale. L’extension documentaire du 2026-12-09 et ses nouvelles gates figurent après cette section; elle n’autorise aucun code et ne modifie pas le périmètre sans Web de TASK-07.

**Validation de fichier :** le cadrage TASK-20261209-07 est validé. La tranche Application, l’adaptateur ICAP, le binding DI vers `Antivirus:Icap`, les tests simulés et deux tests d’intégration opt-in sont présents; 11 tests Application et 31 tests ICAP simulés réussis. Les tests d’intégration sont ignorés par défaut; leur dernier résultat réel est `Unavailable`, à diagnostiquer avec le journal ajouté. Les options de mapping restent désactivées par défaut; aucune valeur réelle de configuration n’est versionnée. La conformité du service concret doit être confirmée avant activation ou test réel. Aucun composant/page Web de production, stockage, contexte ou API n’est ajouté. **Story complète des pièces jointes :** demeure bloquée jusqu’à validation de TASK-20261208-03 et des décisions de contexte, stockage, session, API, Ultime et WCF.

## Extension documentaire du 2026-12-09 — Specify/Plan

L’autorisation explicite « ok, approuvée » couvre uniquement les quatre documents existants du paquet (P-24). Elle valide la proposition d’activités documentaires, pas des données métier inconnues, des traductions inventées ou une implémentation. Les périmètres Application/Web ci-dessous sont **futurs et non autorisés à l’écriture**. Aucun scanner, configuration, build, test ou réseau n’est touché par cette intervention. Les nouveaux AC et travaux Web ne sont pas une extension rétroactive de TASK-07 ou DOC-AC-004.

**Actualisation du 2026-12-09 :** l’autorisation exacte **« ok »** confirme uniquement ARB-001 à ARB-005 dans [la décision actuelle de la SPEC](specification.md#arbitrages-confirmés-le-2026-12-09--décision-actuelle), preuve [P-25](traceability.md#p-25) : toute occurrence de `..` refusée; ordre contenu vide → caractères interdits → point initial → point final → `_` initial → `..` → taille → extension → antivirus; première erreur par fichier sans interrompre les autres; 52 428 800 octets (50 Mio) et libellé conforme pour le formulaire discuté seulement; message d’indisponibilité antivirus distinct de l’infection sans détails techniques. Aucune liste interdite fournie (inconnue, jamais vide par défaut), aucun EN manquant, code reftext, allowlist ou stockage approuvé. Aucune autorisation de code.

## TASK-20261209-08 — Cadrer les règles de nom et le catalogue

- **Objectif :** obtenir les arbitrages métier et de localisation nécessaires à BR-013 à BR-022 et au catalogue MSG-001 à MSG-007 sans décider implicitement des inconnues.
- **Périmètre :** documentation uniquement dans les quatre fichiers existants autorisés de ce paquet; aucun code, configuration, nouveau fichier ou publication reftext. Catalogue de référence dans [specification.md](specification.md#123-catalogue-fourni--codes-logiques-documentaires-seulement).
- **Entrées :** proposition règles/messages approuvée pour documentation; sept textes FR et cinq EN fournis; constats P-24 et cinq arbitrages ARB-001 à ARB-005 confirmés le 2026-12-09 (P-25); BR-013 à BR-022, INV-008 à INV-010, SC-023 à SC-036, AC-029 à AC-042; décisions non levées TASK-20261208-03.
- **Résultat attendu :** consigner les décisions acquises P-25 (portée de `..`, ordre, première erreur/poursuite des autres fichiers, seuil/unité du formulaire discuté, distinction indisponibilité/infection); obtenir la liste EXACTE des caractères interdits, toujours inconnue et bloquante, sans la traiter comme un ensemble vide. Faire confirmer allowlist, statut/paramètres neutres, correspondances reftext réelles/publication, EN MSG-006/007 et textes `Empty`/indisponibilité/inconnu/taille FR/EN; mettre en conformité le texte MSG-002 historique « au milieu ». Les textes fournis restent des entrées exactes, pas des codes reftext inventés.
- **Validation :** décisions explicites produit/localisation sur chaque inconnue restante, cohérence des quatre documents et des relations AC/SC/TASK; P-25 prouve uniquement les cinq arbitrages, P-24 le cadrage documentaire initial. Toute inconnue non résolue conserve la gate correspondante fermée.
- **Propriétaire :** produit / localisation, avec responsables Application et Web, à désigner.
- **État d’exécution :** En cours — arbitrages partiellement obtenus (ARB-001 à ARB-005, P-25); liste exacte, reftext et traductions restent à valider. Pas Réussi.
- **Validation de cadrage :** Validée pour le cadrage documentaire seulement, preuve : autorisation humaine « ok, approuvée » après proposition d’activités règles/messages et précision du principal « mise à jour documentaire seulement, implémentation ultérieure » (P-24). Aucun succès d’exécution ou feu vert code implicite.
- **Dépendances / gate :** TASK-03 pour les décisions non levées; liste exacte et catalogue/traductions bloquent encore le cadrage technique final de TASK-09/10. Portée/ordre/unité ne sont plus ouverts pour le formulaire discuté (P-25); cycle de pièces avant TASK-11.

## TASK-20261209-09 — Prévoir Application : noms, résultats neutres et tests

- **Objectif :** compléter ultérieurement la validation locale par fichier avec les règles de nom approuvées et un résultat structuré non localisé, sans changer le scanner.
- **Périmètre futur :** handler/commande/résultat/statut de `ValidateAttachment` dans Application et tests handler du projet Application.Tests existant; aucun Web, Infrastructure/scanner, stockage ou configuration. Fichiers exacts et lot d’écriture à faire autoriser avant implémentation.
- **Entrées :** TASK-08 achevée et décisions approuvées; BR-013 à BR-019, BR-021/022, INV-008/009; SC-023 à SC-031, SC-036; AC-029 à AC-037, AC-038 pour la neutralité, AC-039 pour la minimisation, AC-041 pour la distinction validation/stockage, AC-042. Contrat actuel : unique `Status`, sans refus de nom ni paramètres dédiés.
- **Résultat attendu :** statut structuré et paramètres neutres minimaux de nom/caractères pour les seuls placeholders nécessaires; aucun texte localisé ni code reftext réel en Application, aucune journalisation des noms. Appliquer ultérieurement l’ordre exact ARB-002 / BR-018 et la première erreur par fichier (ARB-003), avec toute occurrence de `..` refusée (ARB-001), seulement après levée des blocages et autorisation code; la liste interdite inconnue ne vaut pas liste vide. Le futur appelant poursuit les autres fichiers (TASK-11). ARB-004 fixe 52 428 800 octets (50 Mio) pour le formulaire discuté, pas toutes les policies; `Accepted` reste une validation sans stockage.
- **Validation :** tests prévus positifs/négatifs des cinq règles, noms conformes, défauts multiples selon priorité approuvée, aucun scanner pour nom invalide ou contenu vide, frontières taille − 1/limite/+ 1, extension, `Infected` distinct d’indisponible/inconnu; neutralité culturelle et paramètres minimaux. Preuves TDD rouge/vert/refactor et non-régression à produire après autorisation, aucune exécutée ici.
- **Propriétaire :** responsable Application / dev-backend à désigner.
- **État d’exécution :** À faire.
- **Validation de cadrage :** À valider après TASK-08; aucune autorisation de code héritée de l’approbation documentaire.
- **Dépendances / gate :** TASK-08 et données métier bloquantes; revue du contrat et autorisation explicite d’implémentation sur fichiers précis. Ne pas modifier le scanner ni réattribuer ces travaux à TASK-07.

## TASK-20261209-10 — Prévoir Web : correspondance, traduction et rendu

- **Objectif :** préparer un traitement Web des résultats neutres, localisé FR/EN une seule fois, sans injection HTML ni exposition technique.
- **Périmètre futur :** correspondance Web résultat/reftext et présentation d’erreurs, usage de `ITranslator`, `ModelState` et du TagHelper `misa-ref-texte`, tests Web existants; ne raccorde pas encore le formulaire à la validation. Aucun code Application/scanner/configuration ni publication de catalogue non validée. Fichiers exacts à cadrer puis autoriser.
- **Entrées :** contrat Application approuvé TASK-09; décisions catalogue TASK-08; BR-019 à BR-022, INV-009; SC-023 à SC-027, SC-030 à SC-033, SC-036; AC-029 à AC-033 pour la correspondance, AC-036 à AC-039, AC-042. Double traduction actuelle constatée dans P-24; effet visuel inconnu.
- **Résultat attendu :** correspondance résultat → code reftext réel approuvé → `ITranslator` → interpolation des paramètres → `ModelState`, puis rendu texte encodé sans retraduire le message résolu. MSG-001 à MSG-007 ne servent que de codes documentaires. Réutiliser `TailleMaximaleFichier` avec libellé conforme à 50 Mio pour le formulaire discuté (ARB-004); conserver infection, indisponibilité et inconnu distincts sans détails techniques (ARB-005 pour indisponibilité/infection). Textes exacts et codes/publication non approuvés; MSG-002 « au milieu » à mettre en conformité avec toute occurrence (ARB-001). Ne pas figer une erreur permanente bloquante comme solution finale de la story.
- **Validation :** tests prévus pour chaque correspondance FR/EN et ordre/valeurs des placeholders, absence de texte localisé en Application, une seule traduction jusqu’au rendu, noms/caractères synthétiques hostiles encodés et non journalisés, aucun chemin/contenu/hôte. Textes manquants et taille exacts à valider avant assertions. Preuves TDD et rendu attendues, non exécutées.
- **Propriétaire :** responsable Web / dev-frontend et localisation à désigner.
- **État d’exécution :** À faire.
- **Validation de cadrage :** À valider; l’approbation des entrées textuelles ne valide ni leur publication ni les traductions absentes.
- **Dépendances / gate :** TASK-08, contrat stable TASK-09, correspondances et publication reftext validées, revue du chemin de rendu et autorisation code séparée. Aucun appel de `ValidateAttachmentCommand` dans le formulaire par cette seule tâche.

## TASK-20261209-11 — Prévoir le raccordement différé du formulaire

- **Objectif :** raccorder ultérieurement la validation à la gestion complète des pièces, sans perte de documents ni régression du refus non bloquant de la story.
- **Périmètre futur :** orchestration du formulaire `ValidateDocuments`/soumission, appel de `ValidateAttachmentCommand`, états et rattachement des pièces selon cycle approuvé, tests de parcours existants. Ce n’est ni une modification immédiate du formulaire ni une autorisation implicite de stockage, service documentaire, Ultime/WCF ou configuration; tout besoin d’implémentation de ces dépendances exige son propre lot autorisé.
- **Entrées :** TASK-08/09/10, décisions TASK-03 et cycle complet conservation/reprise/rattachement; BR-009, BR-022, INV-010; SC-012, SC-028, SC-034/035; AC-015, AC-040/041 et critères de story connexes. Actuellement `ValidateDocuments` ajoute toujours `PiecesJointesIndisponibles` et n’appelle pas la commande (P-24).
- **Résultat attendu :** validation et gestion des pièces cohérentes avec la story, première erreur par fichier et validation des autres fichiers poursuivie (ARB-003 / AC-035 / SC-029), une pièce définitivement refusée non jointe et non bloquante en l’absence de transitoire; aucune perte des autres pièces lors de refus ou d’erreur formulaire/envoi. `Accepted` ne signifie ni stockage ni disponibilité. Ne pas retirer `PiecesJointesIndisponibles` avant prise en charge complète; une erreur permanente `ModelState` ne constitue pas le design final d’un refus définitif.
- **Validation :** tests prévus de soumission sans pièce/après refus, refus avec état transitoire, conservation des pièces déjà acceptées et de leurs références après erreur/reprise, absence de perte silencieuse et vérification du garde avant cycle complet; non-régression AC-015 et story. Preuves d’intégration et TDD attendues, non exécutées; ce lot documentaire n’exécute rien.
- **Propriétaire :** responsables produit / Web / cycle documentaire à désigner.
- **État d’exécution :** À faire — différée.
- **Validation de cadrage :** À valider après décision du cycle des pièces; aucune implémentation autorisée.
- **Dépendances / gate :** TASK-03, TASK-08 à TASK-10, cycle pièces et dépendances documentaires réellement prises en charge, cadrage validé et autorisation code explicite. Le seul succès d’un scan ou d’une correspondance de messages ne lève pas cette gate.

## Gate du futur lot règles/messages

P-24 autorise le cadrage documentaire; [P-25](traceability.md#p-25) confirme uniquement les cinq arbitrages ARB-001 à ARB-005 le 2026-12-09, sous autorisation exacte « ok ». TASK-08 reste **En cours — arbitrages partiellement obtenus**, cadrage documentaire Validée, pas Réussi. TASK-09/10/11 restent À faire et leur cadrage À valider; aucun code autorisé. Prochains blocages : liste exacte des caractères interdits (non fournie, jamais vide par défaut), EN manquants et catalogue/reftext/textes à valider, puis allowlist et contrat technique avant autorisation code distincte. Portée/ordre/première erreur et poursuite des autres fichiers/unité du formulaire discuté/distinction indisponibilité-infection sont acquis, pas le stockage. TASK-11 attend en plus le cycle complet; TASK-07 et DOC-AC-004 conservent leurs limites historiques. Aucune preuve des 11 tests Application / 31 ICAP historiques ne valide les nouveaux AC-029 à AC-042. Reprise dans le [checkpoint inline](specification.md#126-checkpoint-inline--futur-lot-règlesmessages).
