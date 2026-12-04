# Tâches — SPEC-20261016-safehtml-regressions

## TASK-001 — Auditer les impacts de `safeHtml`

- **Objectif :** produire un inventaire vérifiable des fonctionnalités affectées et regrouper les problèmes par mécanisme commun, en documentant impacts et pistes de solution sûres.
- **Périmètre :** code applicatif et tests pertinents du portail authentifié ; exclure `NE_PAS_ARCHIVER.Scp.Extranet`. Lecture seule. Aucune modification de code, configuration ou test.
- **Entrées :** signalement utilisateur ; implémentation, usages et tests autorisés de `safeHtml` ; preuves de diagnostic disponibles.
- **Résultat attendu :** `impact-analysis.md` renseigne les familles de fonctionnalités, les causes statiquement confirmées et hypothétiques, les impacts, les pistes sûres et les validations manquantes, en reflétant les changements applicatifs signalés par l’utilisateur.
- **Validation :** relier les constats aux sources et tests pertinents ; distinguer preuve statique et preuve runtime ; conserver ouverts les critères sans reproduction ou couverture suffisante.
- **Propriétaire :** agent orchestrateur (audit en lecture seule).
- **État d’exécution :** À valider — inventaire statique des 68 occurrences et matrice initiale des 59 appels documentés ; contrats individuels, validation runtime et clôture AC-005 non effectués.
- **Validation de cadrage :** Validée — l’utilisateur a autorisé la poursuite de l’audit en lecture seule et la documentation dans le paquet SPEC.
- **Preuve de validation de cadrage :** confirmations explicites antérieures (« ok »), résumées dans l’état de session.
- **Preuve d’exécution :** `impact-analysis.md` (PR-001), avec 68 occurrences décomposées en 59 appels exécutables et 9 références non appelantes, matrice des 21 fichiers, regroupement par familles et limites précisées ; inspection de la version actuelle de `AMF.Security.js` confirmant l’absence de l’ancien `alert()` et le maintien de l’appel DOMPurify.
- **Blocages / risques :** aucun test navigateur exécuté ; une recherche antérieure trop large a retourné des extraits du chemin exclu. Son contenu n’a pas été réutilisé ni reproduit, mais le respect strict du périmètre ne peut pas être déclaré.

## TASK-002 — Remplacer les sinks HTML des messages textuels

- **Objectif :** rendre les messages de validation comme du texte et supprimer l’usage inutile de `safeHtml` pour ce contrat textuel.
- **Périmètre :** `Scp.PortailAuthentifie.Web/Scripts/AMF.DivulgationTier.js`, limité aux cinq appels qui rendent `validationMessage` avec `.html(AMF.Security.safeHtml(...))`. Ne pas modifier la sélection existante entre `validationMessage` et `messageErreur` sans analyse fonctionnelle distincte.
- **Entrées :** inventaire statique PR-001 ; contrat textuel observé autour de `validationMessage` ; comportement actuel des cinq sinks.
- **Résultat attendu :** les cinq messages sont rendus avec `.text(validationMessage)` ; aucun HTML contenu dans un message n’est interprété ; les autres réponses HTML restent inchangées.
- **Validation :** obtenir une preuve TDD rouge/verte ou, si aucun test automatisé adapté n’existe, vérifier au minimum un message normal et un message contenant des métacaractères HTML ; confirmer l’absence de régression visuelle et l’absence des cinq sinks ciblés.
- **Propriétaire :** `dev-frontend`.
- **Dépendances :** TASK-001.
- **État d’exécution :** À faire.
- **Validation de cadrage :** À valider.
- **Preuve de validation de cadrage :** à obtenir avant toute délégation d’implémentation.
- **Preuve d’exécution attendue :** PR-002 — diff ciblé, résultat du test rouge/vert ou contrôle équivalent, et recherche statique des cinq appels remplacés.
- **Blocages / risques :** le contrat textuel doit être confirmé ; ne pas corriger incidentalement la variable de message utilisée par la logique existante.

## TASK-003 — Externaliser l’initialisation du détail Espace numérique

- **Objectif :** préserver les comportements du détail Espace numérique après sanitisation sans autoriser ni exécuter de script provenant du fragment AJAX.
- **Périmètre :** `Scp.PortailAuthentifie.Web/Areas/Octroi/Views/SaisieOffreInternet/DetailEspaceNumerique.ascx` et `Scp.PortailAuthentifie.Web/Scripts/Octroi/AMF.SaisieOffreInternet.js`. Extraire le bloc `<script>`, remplacer le gestionnaire `onclick` du bouton Annuler par un événement externe et transférer `IndicateurProduitServiceNumeriqueLie` par un champ passif autorisé. Ne pas élargir l’allow-list à `script`, `on*` ou à tous les attributs `data-*`.
- **Entrées :** comportement actuel du partial ; fonctions `confirmQuitEspaceNumerique()` et `recreerValidator()` ; valeur serveur `IndicateurProduitServiceNumeriqueLie` ; pattern existant d’initialisation après insertion des pièces justificatives.
- **Résultat attendu :** un initialiseur externe, idempotent et limité au conteneur restaure les datepickers, les états activé/désactivé et les événements du détail, lors du chargement initial comme après remplacement AJAX ; le partial ne dépend plus d’un script ou d’un `onclick` retiré par DOMPurify.
- **Validation :** prouver le comportement avant/après pour l’ouverture, la modification des dates, l’annulation et les deux valeurs du témoin de liaison ; vérifier qu’une seconde initialisation ne duplique pas les gestionnaires.
- **Propriétaire :** `dev-frontend`.
- **Dépendances :** TASK-001.
- **État d’exécution :** À faire.
- **Validation de cadrage :** À valider.
- **Preuve de validation de cadrage :** à obtenir avant toute délégation d’implémentation.
- **Preuve d’exécution attendue :** PR-003 — test rouge/vert ou scénario navigateur équivalent, inspection du DOM assaini et preuve d’idempotence de l’initialiseur.
- **Blocages / risques :** le mode de transport passif du booléen doit préserver fidèlement `True` et `False` ; les sélecteurs globaux existants peuvent affecter plusieurs fragments si l’initialiseur n’est pas borné au conteneur.

## TASK-004 — Externaliser le détail Produit ou service numérique et sécuriser la fenêtre Prêteur

- **Objectif :** restaurer les événements, widgets et la sélection de prêteur du détail Produit ou service numérique sans assouplir la sanitisation des fragments AJAX.
- **Périmètre :** `Scp.PortailAuthentifie.Web/Areas/Octroi/Views/SaisieOffreInternet/DetailProduitServiceNumerique.ascx`, `Scp.PortailAuthentifie.Web/Scripts/Octroi/AMF.SaisieOffreInternet.js` et, seulement si nécessaire pour consommer le nouveau contrat passif, `Scp.PortailAuthentifie.Web/Scripts/AMF.RecherchePersonneMorale.js`. Externaliser le bloc `<script>` et les gestionnaires inline ; transporter l’URL de sélection par une valeur passive ; créer ou initialiser la fenêtre Telerik et son `iframe` depuis du JavaScript de confiance.
- **Entrées :** comportement actuel du partial ; fonctions `onAjouterPreteurClick()`, `confirmQuitProduitService()`, `OuvrirFenetreSelectionPreteurHypothecaire()` et `FermerFenetreSelectionPreteurHypothecaire()` ; URL serveur de sélection ; helper Telerik Window existant.
- **Résultat attendu :** un initialiseur externe et idempotent restaure datepickers, verrouillages, événements, grille et fenêtre de sélection après insertion assainie ; l’URL provient du serveur sous forme passive ; aucun `iframe`, script ou attribut événementiel n’est ajouté à l’allow-list globale.
- **Validation :** prouver l’ajout et la suppression d’un prêteur, l’ouverture et la fermeture de la fenêtre, la navigation contrôlée de l’iframe, l’annulation et l’absence de gestionnaires dupliqués après plusieurs chargements.
- **Propriétaire :** `dev-frontend`.
- **Dépendances :** TASK-001.
- **État d’exécution :** À faire.
- **Validation de cadrage :** À valider.
- **Preuve de validation de cadrage :** à obtenir après validation du choix d’emplacement de la fenêtre Telerik.
- **Preuve d’exécution attendue :** PR-004 — test rouge/vert ou scénario navigateur équivalent, DOM final de la fenêtre, preuve de provenance contrôlée de l’URL et recherche statique des scripts/handlers retirés du partial.
- **Blocages / risques :** l’emplacement de la fenêtre Telerik doit être décidé avant l’implémentation ; déplacer son initialisation peut modifier son cycle de vie ; la destination de l’iframe doit rester issue de la route serveur prévue et ne jamais accepter une URL arbitraire.

## TASK-005 — Initialiser explicitement les six fragments Offre Internet

- **Objectif :** garantir qu’après chaque `.html(AMF.Security.safeHtml(data))`, le fragment inséré reçoit les initialiseurs de confiance requis.
- **Périmètre :** `Scp.PortailAuthentifie.Web/Scripts/Octroi/AMF.SaisieOffreInternet.js`, limité aux six insertions des fonctions `onRowSelectEspaceNumerique()`, `onRowSelectProduitServiceNumerique()`, `afficherEspaceNumerique()`, `afficherProduitServiceNumerique()`, `onAjouterEspaceNumeriqueClick()` et `onAjouterProduitServiceNumeriqueClick()`.
- **Entrées :** initialiseurs produits par TASK-003 et TASK-004 ; fonction `recreerValidator()` ; pattern sanitize → insert → initialiser déjà utilisé par les pièces justificatives.
- **Résultat attendu :** chacune des six insertions appelle immédiatement l’initialiseur correspondant sur son conteneur réel, puis rétablit la validation dans un ordre déterministe ; aucune exécution de script extrait du HTML n’est introduite.
- **Validation :** couvrir les six chemins de chargement ; vérifier l’ordre insertion → initialisation → validation, l’idempotence et l’absence de double liaison après sélections successives.
- **Propriétaire :** `dev-frontend`.
- **Dépendances :** TASK-003 et TASK-004.
- **État d’exécution :** À faire.
- **Validation de cadrage :** À valider.
- **Preuve de validation de cadrage :** à obtenir après définition des contrats des deux initialiseurs.
- **Preuve d’exécution attendue :** PR-005 — matrice des six points d’insertion vers l’initialiseur appelé, plus résultats des scénarios de rechargement successif.
- **Blocages / risques :** l’appel actuel à `recreerValidator()` dans `complete` peut s’exécuter après un échec AJAX ; son ordre et sa portée doivent être conservés ou corrigés uniquement avec une preuve fonctionnelle.

## TASK-006 — Préserver les attributs MVC passifs de validation

- **Objectif :** empêcher DOMPurify de retirer les métadonnées passives nécessaires à l’affichage des messages de validation MVC.
- **Périmètre :** `Scp.PortailAuthentifie.Web/Scripts/AMF.Security.js`, limité à l’ajout nominatif de `data-valmsg-for`, `data-valmsg-replace` et `data-valmsg-summary` dans `ALLOWED_ATTR`. Conserver `ALLOW_DATA_ATTR: false` et ne modifier aucun autre réglage DOMPurify.
- **Entrées :** usages confirmés par jQuery Validation, Telerik MVC et les scripts applicatifs ; échantillon de HTML généré par les partials concernés.
- **Résultat attendu :** les trois attributs nommés survivent à `safeHtml`, les attributs `data-*` non autorisés restent supprimés et la validation unobtrusive retrouve ses conteneurs de messages.
- **Validation :** écrire ou adapter un test de sanitisation positif pour les trois attributs et négatif pour un attribut `data-*` arbitraire, puis vérifier un formulaire dynamique avec erreur de champ et résumé de validation.
- **Propriétaire :** `dev-frontend`, avec revue `security`.
- **Dépendances :** TASK-001 ; validation préalable d’un échantillon réel montrant que ces attributs sont retirés dans un flux concerné.
- **État d’exécution :** À faire.
- **Validation de cadrage :** À valider.
- **Preuve de validation de cadrage :** à obtenir après confirmation runtime du besoin ; ne pas implémenter sur la seule hypothèse statique.
- **Preuve d’exécution attendue :** PR-006 — tests positif/négatif de sanitisation, HTML avant/après et résultat de validation unobtrusive.
- **Blocages / risques :** changement transversal appliqué à tous les appels de `safeHtml` ; une extension générique de l’allow-list créerait une surface d’attaque inutile.

## TASK-007 — Retirer les comportements inline du partial de téléchargement

- **Objectif :** éliminer la dépendance résiduelle du téléchargement aux scripts et événements inline tout en réutilisant les initialiseurs de confiance déjà présents.
- **Périmètre :** `Scp.PortailAuthentifie.Web/Views/Shared/SectionTelechargement.ascx`, `Scp.PortailAuthentifie.Web/Scripts/AMF.SectionTelechargement.js` et, uniquement si un comportement ne peut pas être réutilisé tel quel, `Scp.PortailAuthentifie.Web/Scripts/AMF.PieceJustificative.js`. Ne pas modifier les contrats serveur ni les autres pages de téléchargement.
- **Entrées :** bloc `<script>` et gestionnaires `onclick` du partial ; fonctions `lierEvenementsInstancesPieceJustificative()`, `initialiserInstancesPieceJustificative()` et `bindPieceJustificatives()` déjà appelées après insertion.
- **Résultat attendu :** le partial ne dépend plus d’un script ou d’un attribut événementiel supprimé par DOMPurify ; les fonctions existantes assurent l’initialisation au chargement initial et après remplacement de section.
- **Validation :** comparer ajout, génération, remplacement et suppression d’une pièce avant/après ; vérifier qu’un remplacement répété ne duplique pas les handlers et que les autres consommateurs du partial restent inchangés.
- **Propriétaire :** `dev-frontend`.
- **Dépendances :** TASK-001 ; peut être exécutée après TASK-005 pour réutiliser le même pattern validé.
- **État d’exécution :** À faire.
- **Validation de cadrage :** À valider.
- **Preuve de validation de cadrage :** à obtenir après inventaire des valeurs serveur actuellement consommées par le bloc inline.
- **Preuve d’exécution attendue :** PR-007 — test rouge/vert ou scénario navigateur équivalent, recherche statique du script/handlers retirés et preuve de non-régression sur un remplacement de section.
- **Blocages / risques :** les callbacks existants couvrent déjà une partie du comportement ; éviter de réécrire ou de doubler cette logique.

## TASK-008 — Exécuter la validation fonctionnelle et de sécurité ciblée

- **Objectif :** associer à chaque modification une preuve runtime et de non-régression, sans considérer l’inspection statique comme suffisante.
- **Périmètre :** tests existants pertinents sous `Scp.PortailAuthentifie.Playwright` et contrôles statiques des fichiers modifiés par TASK-002 à TASK-007. Lecture/exécution par `qa-validator` ; aucune écriture de test ou de rapport par cet agent. Toute création ou adaptation de test doit faire l’objet d’un lot d’implémentation explicitement autorisé.
- **Entrées :** PR-002 à PR-007 ; scénarios et critères ouverts de la SPEC ; environnement de test autorisé et sans donnée sensible.
- **Résultat attendu :** chaque comportement modifié possède un résultat nommé `Réussi`, `Échoué`, `Bloqué` ou `À valider` ; les échecs sont reproductibles sans secret ; aucune tâche n’est déclarée réussie sans preuve rouge/verte ou validation équivalente autorisée.
- **Validation :** exécuter les scénarios texte, Offre Internet, validation MVC et téléchargement applicables ; contrôler les erreurs statiques ; vérifier l’absence de `script`, `on*`, `iframe` ou `data-*` arbitraire nouvellement autorisés.
- **Propriétaire :** `qa-validator`.
- **Dépendances :** chaque sous-validation dépend de la TASK d’implémentation correspondante ; la validation globale dépend de TASK-002 à TASK-007.
- **État d’exécution :** À faire.
- **Validation de cadrage :** À valider.
- **Preuve de validation de cadrage :** à obtenir avec la liste exacte des tests à exécuter et l’environnement autorisé.
- **Preuve d’exécution attendue :** PR-008 — matrice TASK → scénario/test → résultat → preuve non sensible.
- **Blocages / risques :** aucun test navigateur n’a encore été exécuté ; un environnement indisponible ou une donnée de test sensible maintient les critères concernés à `À valider` ou `Bloqué`.

## TASK-009 — Revoir la sécurité et clôturer la traçabilité

- **Objectif :** confirmer que les correctifs restaurent les fonctionnalités sans réintroduire les vulnérabilités neutralisées par `safeHtml`, puis relier chaque résultat aux critères de la SPEC.
- **Périmètre :** revue en lecture seule des fichiers effectivement modifiés, de PR-002 à PR-018 et de la politique finale de `AMF.Security.safeHtml`; mise à jour ultérieure de `traceability.md` et des statuts documentaires uniquement après autorisation explicite de ce lot documentaire.
- **Entrées :** diffs autorisés, preuves de validation, décisions sur Telerik/iframe, qualifications PR-010 à PR-017, matrice PR-018 et résultats de TASK-008.
- **Résultat attendu :** revue sans constat bloquant, écarts documentés, critères reliés à leurs fichiers/symboles/tests et tâches clôturées uniquement lorsque toutes leurs preuves sont présentes.
- **Validation :** faire vérifier par `reviewer` la qualité et la non-régression, et par `security` l’absence d’assouplissement dangereux ; maintenir ouvert tout critère sans preuve ou avec statut `À valider`, `Bloqué` ou `Échoué`.
- **Propriétaire :** `reviewer` et `security`; orchestration documentaire par l’agent orchestrateur.
- **Dépendances :** TASK-008, TASK-018 et toutes les tâches d’implémentation réellement retenues.
- **État d’exécution :** À faire.
- **Validation de cadrage :** À valider.
- **Preuve de validation de cadrage :** à obtenir avant la revue détaillée et avant toute mise à jour d’un autre artefact documentaire.
- **Preuve d’exécution attendue :** PR-009 — conclusions des deux revues, confirmation de la réconciliation PR-018 et matrice de traçabilité mise à jour dans un lot documentaire autorisé.
- **Blocages / risques :** une preuve absente ou un statut ouvert interdit la clôture ; les profils DOMPurify par type de contenu restent une amélioration architecturale distincte et ne doivent pas élargir ce lot sans nouvelle autorisation.

## TASK-010 — Cartographier les neuf sinks AJAX mutualisés

- **Objectif :** déterminer le contrat réel de chaque usage de `AMFSubmit`, `AMFCustomSubmit` et `AMFSyncGet` avant de choisir texte, HTML passif ou partial interactif.
- **Périmètre :** les neuf appels de `safeHtml` dans `Scp.PortailAuthentifie.Web/Scripts/AMF.Commun.js` et leurs appelants autorisés ; lecture et qualification uniquement dans cette carte.
- **Entrées :** matrice PR-001 ; paramètres `data.Resultat`, `data.Erreur`, `idResultat` et `idErrorSummary` ; endpoints et partials associés.
- **Résultat attendu :** une ligne de décision par sink indiquant source, contrat, constructions attendues, initialiseur requis, validation et statut de preuve.
- **Validation :** totaliser exactement neuf sinks ; ne convertir aucune valeur en texte et ne modifier aucune politique tant que son contrat n’est pas prouvé.
- **Propriétaire :** agent orchestrateur avec `reviewer`; `dev-frontend` seulement dans un futur lot d’implémentation autorisé.
- **Dépendances :** TASK-001.
- **État d’exécution :** À faire.
- **Validation de cadrage :** À valider.
- **Preuve de validation de cadrage :** à obtenir avant la cartographie détaillée des appelants.
- **Preuve d’exécution attendue :** PR-010 — matrice des neuf sinks mutualisés et décisions `conserver`, `.text()`, `initialiser` ou `À valider`.
- **Blocages / risques :** très forte portée transversale ; un même helper transporte des contrats hétérogènes.

## TASK-011 — Qualifier les huit fragments de transmission de communications

- **Objectif :** vérifier les contrats et initialisations des paramètres, communications, documents et flux SedarPlus insérés dynamiquement.
- **Périmètre :** les huit appels de `safeHtml` dans `Scp.PortailAuthentifie.Web/Scripts/AMF.TransmissionCommunication.js` et les réponses serveur directement associées.
- **Entrées :** matrice PR-001 ; points d’insertion, initialisation datepicker existante et partials retournés.
- **Résultat attendu :** classification individuelle des huit appels et liste des scripts, événements, attributs de validation ou widgets attendus après insertion.
- **Validation :** comparer la structure avant/après sanitisation et identifier les callbacks déjà externes avant de proposer un changement.
- **Propriétaire :** agent orchestrateur avec `reviewer`.
- **Dépendances :** TASK-001.
- **État d’exécution :** À valider — les huit sinks sont reliés à leurs ASCX et des scripts/gestionnaires supprimés sont confirmés statiquement ; comportement runtime et décisions de correction non validés.
- **Validation de cadrage :** Validée pour l’analyse documentaire en lecture seule le 2026-10-19 ; aucune implémentation autorisée.
- **Preuve de validation de cadrage :** confirmation utilisateur « ok » après restitution de l’audit ASCX.
- **Preuve d’exécution attendue :** PR-011 — matrice des huit appels et scénarios de validation associés.
- **Preuve statique obtenue :** PR-019 — `ParametresTransmission`, `ParametresTransmissionSedarPlus`, `CommunicationsGenerees`, `DocumentsCommunication` et liens documentaires actifs sont injectés par les huit sinks ; DOMPurify retire scripts et attributs `on*`.
- **Blocages / risques :** les fragments peuvent avoir des contrats différents malgré un fichier appelant commun.

## TASK-012 — Qualifier les huit fragments de formation

- **Objectif :** déterminer les effets de la sanitisation sur la formation minimale, les participants et les formateurs.
- **Périmètre :** trois appels dans `Scripts/Qualification/AMF.DeclarationFormationMinimale.js` et cinq appels dans `Scripts/Qualification/AMF.DeclarationFormationContinue.js`, plus leurs partials directs.
- **Entrées :** reparsing de validation existant, sélecteurs `data-valmsg-*`, réponses et initialiseurs associés.
- **Résultat attendu :** huit décisions documentées couvrant validation, événements, widgets et idempotence après rechargement.
- **Validation :** vérifier chaque chemin ajout/modification/suppression et distinguer métadonnées perdues d’un défaut d’initialisation.
- **Propriétaire :** agent orchestrateur avec `reviewer`.
- **Dépendances :** TASK-001 et résultats utiles de TASK-006.
- **État d’exécution :** À valider — les huit sinks sont corrélés aux partials actifs ; validation navigateur et décisions d’implémentation manquantes.
- **Validation de cadrage :** Validée pour l’analyse documentaire en lecture seule le 2026-10-19 ; aucune implémentation autorisée.
- **Preuve de validation de cadrage :** confirmation utilisateur « ok » après restitution de l’audit ASCX.
- **Preuve d’exécution attendue :** PR-012 — matrice des huit appels Qualification et preuves attendues.
- **Preuve statique obtenue :** PR-019 — les trois sinks Formation minimale perdent le script de datepickers/états, les trois sinks Participant perdent l’initialisation de date, et les deux sinks Formateur perdent le gestionnaire Annuler inline.
- **Blocages / risques :** la présence de reparsing réduit certains risques sans prouver que le HTML nécessaire survit.

## TASK-013 — Qualifier les dix fragments Assurance, Experts et Certificat

- **Objectif :** classifier les partials assureur, expert en règlement de sinistre et certificat représentant avant toute externalisation d’événement.
- **Périmètre :** quatre appels de `AMF.ConditionEtProduitOffert.js`, cinq appels des deux fichiers `AMF.ExpertReglementSinistre*.js` et un appel de `AMF.CertificatRepresentant.js`.
- **Entrées :** partials associés, reparsing ou événements externes existants, HTML avant/après sanitisation.
- **Résultat attendu :** dix décisions par sink et inventaire des validations, interactions et initialiseurs à préserver.
- **Validation :** couvrir les variantes déclaration/modification et auto/habitation sans les assimiler par défaut.
- **Propriétaire :** agent orchestrateur avec `reviewer`.
- **Dépendances :** TASK-001 et résultats utiles de TASK-006.
- **État d’exécution :** En cours — cinq sinks Experts confirmés ; quatre sinks Assurance sans JavaScript actif direct dans le partial inspecté et un sink Certificat encore à qualifier.
- **Validation de cadrage :** Validée pour l’analyse documentaire en lecture seule le 2026-10-19 ; aucune implémentation autorisée.
- **Preuve de validation de cadrage :** confirmation utilisateur « ok » après restitution de l’audit ASCX.
- **Preuve d’exécution attendue :** PR-013 — matrice des dix appels et scénarios fonctionnels associés.
- **Preuve statique obtenue :** PR-019 — les deux variantes Expert imbriquent une `SelectionAdresse` active ; la variante Déclaration contient aussi un script de datepickers. Les cinq réponses passent par `safeHtml`.
- **Blocages / risques :** des événements déjà externes peuvent rendre certains appels sûrs ; ne pas ajouter de callback sans besoin démontré.

## TASK-014 — Qualifier Comptes, Adhésion et Incident

- **Objectif :** classifier quatre fragments isolés susceptibles de contenir une grille Telerik, de la validation ou des interactions dynamiques.
- **Périmètre :** un appel dans chacun de `AMF.EtatComptePaiement.js`, `Argent/AMF.GestionCompteDpaModel.js`, `Securite/AMF.GestionAdhesionEntreprise.js` et `Demande/AMF.GestionIncidentSecurite.js`.
- **Entrées :** réponses et partials directs ; grille ou gestionnaires externes déjà présents ; tests Playwright candidats pour l’incident.
- **Résultat attendu :** quatre contrats confirmés ou maintenus `À valider`, avec décision de conservation et initialisation éventuelle.
- **Validation :** inspecter séparément chaque fragment et ne pas déduire un contrat commun de leur regroupement documentaire.
- **Propriétaire :** agent orchestrateur avec `reviewer`.
- **Dépendances :** TASK-001.
- **État d’exécution :** En cours — État de compte/paiement confirmé affecté ; les trois autres contrats doivent être revérifiés sur leur état courant.
- **Validation de cadrage :** Validée pour l’analyse documentaire en lecture seule le 2026-10-19 ; aucune implémentation autorisée.
- **Preuve de validation de cadrage :** confirmation utilisateur « ok » après restitution de l’audit ASCX.
- **Preuve d’exécution attendue :** PR-014 — quatre fiches de décision et contrôles de non-régression.
- **Preuve statique obtenue :** PR-019 — `updateMultiplePartialView()` assainit notamment `DescriptionEncaissement`, `ChoixModePaiement` et `Grille`, dont les `onchange`, `onclick` et `onblur` sont retirés.
- **Blocages / risques :** composants Telerik et callbacks déjà présents à ne pas doubler.

## TASK-015 — Qualifier les trois fragments Administrateur DSR

- **Objectif :** confirmer si la régression potentielle est limitée aux métadonnées MVC de validation ou implique d’autres structures.
- **Périmètre :** trois appels dans `Scp.PortailAuthentifie.Web/Scripts/Octroi/AMF.SaisieDossierDsr.js` et `DetailDossierDsrAdministrateur.ascx`.
- **Entrées :** constat d’absence de script/`onclick` dans le partial inspecté ; `ValidationMessageFor`; HTML MVC rendu.
- **Résultat attendu :** trois décisions documentées et liste exacte des attributs nécessaires, sans élargissement générique de l’allow-list.
- **Validation :** capturer ou tester l’HTML avant/après sanitisation, puis vérifier saisie, validation et sélection d’adresse.
- **Propriétaire :** agent orchestrateur avec `reviewer` et revue `security` si l’allow-list est concernée.
- **Dépendances :** TASK-001 et TASK-006.
- **État d’exécution :** À valider — l’état courant du partial est passif pour l’adresse (`ModePassif=True`) et ne contient plus de script/gestionnaire inline direct ; HTML runtime et validation MVC restent à contrôler.
- **Validation de cadrage :** À valider.
- **Preuve de validation de cadrage :** à obtenir avec le moyen autorisé de capturer l’HTML rendu.
- **Preuve d’exécution attendue :** PR-015 — comparaison avant/après et décisions sur les trois appels.
- **Preuve statique obtenue :** PR-019 — pattern « fragment AJAX passif » visible dans la source actuelle ; ce constat ne remplace pas la comparaison HTML ni le test fonctionnel.
- **Blocages / risques :** ne pas présenter l’absence d’attribut runtime comme confirmée à partir du seul helper Razor.

## TASK-016 — Qualifier les contrats passifs et les autres sections

- **Objectif :** décider si l’instruction générique, la structure ESM et le formulaire de période probatoire doivent rester HTML ou devenir texte/DOM structuré.
- **Périmètre :** un appel dans chacun de `AMF.FormulaireGenerique.js`, `Esm/AMF.GestionLiens.Detail.js` et `PeriodeProbatoire/DeclarationPostulant/AMF.ChoixPeriodeProbatoire.js`.
- **Entrées :** contrat serveur de l’instruction, valeurs lues dans le fragment ESM, reparsing de la période probatoire.
- **Résultat attendu :** trois décisions explicites : `.text()`, `safeHtml` passif, partial interactif avec initialiseur, ou `À valider`.
- **Validation :** comparer balisage, champs et valeurs avant/après ; tester les métacaractères si le contrat devient textuel.
- **Propriétaire :** agent orchestrateur avec `reviewer`.
- **Dépendances :** TASK-001.
- **État d’exécution :** En cours — Période probatoire confirmée affectée ; Formulaire générique et ESM restent à qualifier.
- **Validation de cadrage :** Validée pour l’analyse documentaire en lecture seule le 2026-10-19 ; aucune implémentation autorisée.
- **Preuve de validation de cadrage :** confirmation utilisateur « ok » après restitution de l’audit ASCX.
- **Preuve d’exécution attendue :** PR-016 — trois fiches de contrat et décision de sink.
- **Preuve statique obtenue :** PR-019 — `LectureFormulaire.ascx` attache le bouton Ouvrir dans un script inline supprimé par le sink `AMF.ChoixPeriodeProbatoire.js`.
- **Blocages / risques :** convertir une instruction riche ou une structure de transport en texte casserait le comportement attendu.

## TASK-017 — Statuer sur le sink autonome de recherche de personne morale

- **Objectif :** distinguer le sink de résultats de recherche de son utilisation conditionnelle par la fenêtre Prêteur de TASK-004.
- **Périmètre :** l’appel de `safeHtml` dans `Scp.PortailAuthentifie.Web/Scripts/AMF.RecherchePersonneMorale.js` et son fragment de résultat direct.
- **Entrées :** création externe de la fenêtre et de l’iframe, initialisation Telerik existante, données passives attendues dans le résultat.
- **Résultat attendu :** décision autonome documentée indiquant si le sink est déjà correctement initialisé ou nécessite un correctif limité.
- **Validation :** vérifier recherche, affichage/sélection et réouverture sans gestionnaire dupliqué.
- **Propriétaire :** agent orchestrateur avec `reviewer`.
- **Dépendances :** TASK-001 ; coordonner avec TASK-004 sans l’élargir implicitement.
- **État d’exécution :** À faire.
- **Validation de cadrage :** À valider.
- **Preuve de validation de cadrage :** à obtenir avant l’analyse du fragment de résultat.
- **Preuve d’exécution attendue :** PR-017 — contrat du sink et scénario de validation.
- **Blocages / risques :** ne pas confondre la création de la fenêtre avec le contenu assaini qu’elle affiche.

## TASK-018 — Clôturer la matrice des 68 occurrences

- **Objectif :** garantir qu’aucun résultat de recherche n’est confondu avec un sink et que chaque appel exécutable possède une décision traçable.
- **Périmètre :** les 59 appels des 21 fichiers et les neuf occurrences non appelantes documentées dans PR-001 ; aucun changement applicatif.
- **Entrées :** TASK-002 à TASK-007 et PR-010 à PR-017 ; définition, export, commentaires et documentation de `safeHtml`.
- **Résultat attendu :** matrice finale de 68 lignes avec type `appel` ou `non-appel`; pour les 59 appels : contrat, décision, TASK, preuve et statut ; pour les neuf autres : nature et justification d’exclusion fonctionnelle.
- **Validation :** réconcilier les totaux 68 = 59 + 9, 21 fichiers appelants, 13 appels précisément couverts, un conditionnel et 45 initialement génériques ; aucun statut réussi sans preuve.
- **Propriétaire :** agent orchestrateur avec `reviewer`.
- **Dépendances :** TASK-002 à TASK-007 et TASK-010 à TASK-017.
- **État d’exécution :** À faire.
- **Validation de cadrage :** À valider.
- **Preuve de validation de cadrage :** à obtenir avant la clôture de l’inventaire.
- **Preuve d’exécution attendue :** PR-018 — matrice finale occurrence → contrat → décision → preuve.
- **Blocages / risques :** une occurrence non qualifiée ou une preuve absente maintient AC-005 et TASK-001 à `À valider`.

## TASK-019 — Corréler les ASCX actifs avec les sinks `safeHtml`

- **Objectif :** compléter l’inventaire orienté appels par un inventaire orienté vues, sans confondre dette JavaScript inline et régression causée par une insertion assainie.
- **Périmètre :** 324 fichiers `*.ascx` du projet applicatif autorisé, leurs endpoints et sinks `safeHtml` directement associés ; exclusion absolue de `NE_PAS_ARCHIVER.Scp.Extranet`, des configurations sensibles et de toute modification applicative.
- **Entrées :** PR-001, matrice des 21 fichiers appelants, balises `<script>`, gestionnaires `on*`, protocoles `javascript:` et compositions de partials.
- **Résultat attendu :** chaque ASCX actif pertinent est classé `rendu complet`, `injecté via safeHtml` ou `corrélation à valider`, avec famille, sink, comportement supprimé et prochaine validation.
- **Validation :** ne déclarer une régression que si la chaîne endpoint/réponse → ASCX → sink est démontrée ; conserver les effets navigateur sans reproduction à `À valider`.
- **Propriétaire :** agent orchestrateur, analyse documentaire en lecture seule.
- **Dépendances :** TASK-001 ; alimente TASK-010 à TASK-017 et la clôture TASK-018.
- **État d’exécution :** À valider — inventaire lexical terminé, cinq familles corrélées et un faux positif de causalité écarté ; sinks mutualisés et contrats isolés encore ouverts.
- **Validation de cadrage :** Validée pour l’analyse et la mise à jour documentaire le 2026-10-19.
- **Preuve de validation de cadrage :** confirmation utilisateur « ok » après restitution des résultats et annonce de la mise à jour du paquet existant.
- **Preuve d’exécution :** PR-019 — section « Audit complémentaire des vues ASCX » de `impact-analysis.md`, mises à jour TASK-011 à TASK-016 et traçabilité AC-006.
- **Blocages / risques :** une recherche lexicale ne décrit pas le HTML runtime généré par les helpers ; TASK-010 reste nécessaire pour les sinks mutualisés ; aucun test navigateur exécuté.

## TASK-020 — Journaliser temporairement les suppressions de `safeHtml`

- **Objectif :** rendre observables, sans donnée sensible, les balises et attributs retirés par DOMPurify afin de prioriser les corrections cas par cas.
- **Périmètre :** `Scp.PortailAuthentifie.Web/Scripts/AMF.Security.js`, fonction `safeHtmlDiagnostic()` ; test existant directement associé s’il est trouvé. Aucun élargissement de l’allow-list, aucune exécution de contenu supprimé, aucune configuration.
- **Entrées :** `DOMPurify.removed` immédiatement après `sanitize()` ; politique actuelle `ALLOWED_TAGS`, `ALLOWED_ATTR`, `ALLOW_DATA_ATTR: false` et `ALLOW_UNKNOWN_PROTOCOLS: false`.
- **Résultat attendu :** si DOMPurify retire du contenu, un avertissement console limité aux catégories et noms techniques non sensibles est émis ; `safeHtmlDiagnostic()` retourne uniquement le HTML assaini ; un commentaire `TODO` indique que ce diagnostic temporaire doit être retiré ou remplacé après les corrections cas par cas. Le bypass global relève exclusivement de TASK-021.
- **Validation :** inspection statique ; diagnostic éditeur sans nouvelle erreur ; si aucun test automatisé ciblé n’existe, contrôle manuel à prévoir avec un fragment contenant une balise `script`, un attribut `onclick` et un fragment autorisé.
- **Propriétaire :** `dev-frontend`.
- **Dépendances :** TASK-019 et politique de sécurité INV-001.
- **État d’exécution :** À valider — diagnostic implémenté et diagnostics éditeur réussis ; contrôle navigateur hostile/autorisé non exécuté.
- **Validation de cadrage :** Validée le 2026-10-19.
- **Preuve de validation de cadrage :** autorisation utilisateur explicite « ok » couvrant `AMF.Security.js`, son test direct éventuel et la documentation du paquet.
- **Preuve d’exécution :** PR-020 — `safeHtmlDiagnostic()` conserve le résultat assaini, inspecte défensivement `DOMPurify.removed`, déduplique les noms techniques de balises/attributs et émet un `console.warn` sans HTML, valeur, URL ni nœud source. Policy DOMPurify inchangée ; commentaire `TODO` temporaire ajouté ; diagnostics éditeur sans erreur le 2026-10-19.
- **Blocages / risques :** bruit console et variations de structure de `DOMPurify.removed`; le diagnostic ne restaure aucune interaction et ne doit jamais devenir un mécanisme d’exécution.

## TASK-021 — Séparer diagnostic et bypass temporaire du HTML dans le DEV partagé

- **Objectif :** fournir deux fonctions explicites, une qui assainit et diagnostique et une qui diagnostique mais retourne temporairement le HTML d’origine pour restaurer le comportement legacy dans l’environnement de développement partagé pendant les corrections cas par cas.
- **Périmètre :** `Scp.PortailAuthentifie.Web/Scripts/AMF.Security.js` et les artefacts de spécification/traçabilité de cette SPEC. Aucun autre fichier applicatif, aucune configuration, aucun élargissement de l’allow-list. L’entrée `safeHtml()` existante est routée vers le bypass via un indicateur temporaire global, car tous les consommateurs existants l’utilisent.
- **Entrées :** TASK-020 ; confirmation utilisateur que l’instance concernée est un environnement DEV partagé, non destiné à la production ; autorisation explicite du bypass global affectant les autres équipes de cet environnement.
- **Résultat attendu :** `safeHtmlDiagnostic()` assainit, journalise les suppressions non sensibles et retourne le résultat sûr ; `safeHtmlBypass()` invoque le diagnostic pour observer les suppressions mais retourne le HTML original ; `safeHtml()` utilise temporairement le bypass pour restaurer les comportements existants de tous ses appelants. Commentaires très visibles signalant qu’aucun déploiement en production n’est permis et que le bypass doit être retiré après les correctifs cas par cas.
- **Validation :** revue statique des chemins diagnostic et bypass, confirmation que la policy DOMPurify reste inchangée, diagnostics éditeur sans erreur ; test manuel navigateur à effectuer avant de déclarer la tâche réussie. Vérifier aussi que le mode diagnostic retourne bien la sortie assainie.
- **Propriétaire :** `dev-frontend`.
- **Dépendances :** TASK-020.
- **État d’exécution :** À valider — fonctions séparées et routage global de développement implémentés statiquement ; scénario navigateur et vérification du pipeline de livraison non effectués.
- **Validation de cadrage :** Validée le 2026-10-19.
- **Preuve de validation de cadrage :** l’utilisateur a explicitement accepté le bypass global proposé, en confirmant qu’il s’agit du DEV partagé et qu’il ne sera pas déployé en production ; il a demandé séparément une fonction diagnostique et une fonction de bypass.
- **Preuve d’exécution :** PR-021 — `safeHtmlDiagnostic()` assainit et retourne le résultat DOMPurify ; `safeHtmlBypass()` appelle le diagnostic puis retourne l’entrée d’origine ; `safeHtml()` route vers le bypass par indicateur temporaire activé ; les trois fonctions sont exposées ; policy DOMPurify inchangée. Diagnostics éditeur sans erreur le 2026-10-19.
- **Validation restante :** test navigateur d’un fragment représentatif et confirmation opérationnelle que ce changement ne peut pas atteindre une livraison de production.
- **Blocages / risques :** pendant que l’indicateur global est actif, les contrôles XSS de `safeHtml()` sont inopérants pour tous les utilisateurs et équipes du DEV partagé ; l’absence de déploiement en production dépend du processus de livraison et n’est pas imposée par le code.
