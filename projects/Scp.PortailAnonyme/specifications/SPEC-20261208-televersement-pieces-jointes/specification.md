# SPEC — Composant réutilisable de téléversement des pièces jointes

- **ID :** SPEC-20261208-televersement-pieces-jointes
- **Date :** 2026-12-08
- **Mode :** complet
- **État :** Brouillon — proposition à valider
- **Projet :** Scp.PortailAnonyme
- **Références :** [proposition d’architecture](../../architecture/2026-12-08-proposition-composant-televersement.md)

## 1. Contexte et objectif

Le formulaire ASP.NET Core « Demande d’information générale » présente déjà un champ de fichiers, mais la réception, l’analyse antivirus et le transfert des pièces ne sont pas encore raccordés de bout en bout. La story demande un composant réutilisable qui accepte les fichiers un par un, permet au plus 5 pièces valides, affiche leur progression et leur état, et ne rend disponibles à la visualisation et à la transmission que les fichiers validés et propres au scan antivirus. Les documents doivent être déposés dans la voûte documentaire Ultime.

Cette SPEC décrit un comportement cible et les décisions à faire valider. Elle ne constitue ni une décision d’architecture acceptée ni une autorisation d’implémenter.

## 2. Faits, hypothèses et inconnues

| Élément | Statut | Source / justification |
| --- | --- | --- |
| Le formulaire actuel contient un `input type=file multiple` et une propriété `List<IFormFile> Documents`. | Confirmé | Sources du formulaire dans le dépôt Misa.Phase02; détails dans la proposition d’architecture. |
| Le code actuel prévoit 5 fichiers et calcule 50 × 1024 × 1024 octets par fichier. | Confirmé | Le code exprime donc 50 MiB (52 428 800 octets), alors que le besoin utilisateur indique 50 Mo; la convention exacte reste à valider. |
| Les pièces ne sont pas actuellement acceptées par le parcours Web : une erreur « indisponible » est ajoutée pour chaque fichier transmis et les fichiers ne sont pas ajoutés à la commande envoyée. | Confirmé | Inspection de `IndexModel.OnPostAsync`. |
| Le legacy utilise un endpoint AJAX par emplacement de pièce et appelle un helper antivirus avant les validations de nom, d’extension et de taille. | Confirmé | `PieceJustificativeController` du dépôt legacy; moteur, configuration et sémantique du paramètre antivirus non inspectés. |
| La limite agrégée n’est pas spécifiée séparément. | À valider | 5 × 50 Mo permet théoriquement jusqu’à 250 Mo de contenu, avant surcoût multipart. |
| Les formats actuels affichés sont PDF, JPG/JPEG, PNG, DOC et DOCX. | Confirmé pour l’interface actuelle; règle métier à valider | Le `accept` HTML et l’allowlist côté page les énumèrent. |
| Les critères de la story précisent les états de téléversement, validation, analyse, disponibilité, refus, aperçu, suppression et transmission. | Confirmé comme exigence fournie; preuve d’exécution absente | Liste communiquée le 2026-12-08; voir AC-001 à AC-017. |
| La destination fonctionnelle demandée est la voûte documentaire Ultime. | Confirmé comme exigence fournie; contrat d’intégration à valider | Aucun contrat Ultime ni accusé de dépôt n’est établi dans cette SPEC. |
| La maquette visuelle n’a pas pu être inspectée par l’agent. | Confirmé | La PNG est signalée comme ignorée par VS Code; le lecteur disponible ne peut pas rendre le PDF. Les choix visuels restent à valider avec la maquette. |
| Le bridge existant `EnvoiDemandeAnonymeWcf` appelle `IReceptionDemandeAnonyme.ExecuterAsync` et mappe des références de pièce, sans renseigner `Document.Contenu`. | Confirmé | Preuve P-10; aucun nouveau bridge n’est requis pour la soumission finale. |
| Le binding `NetTcpBinding` du client WCF limite les messages à 4 MiB. | Confirmé | Preuve P-10; ce bridge ne peut pas transporter des pièces de 50 Mo et ses quotas ne doivent pas être augmentés à cette fin. |
| La route `POST /api/demandes-anonymes` accepte des références de pièce fournies par le client sans vérifier leur appartenance ni leur état. | Confirmé dans le code inspecté | Preuve P-10; risque de rattachement d’un document étranger (CWE-639). Exposition publique de la route à confirmer. |
| Le contrat et le transport de `IContexteSaisieService`, ainsi que le producteur des références `IdContexteDetail`/`IdDocumentGid`, sont inconnus. | À valider | Implémentation externe aux sources consultées; voir les questions Q11 à Q14 de la proposition. |

## 3. Vocabulaire

| Terme | Définition | Statut |
| --- | --- | --- |
| Pièce jointe | Fichier associé à un formulaire avant sa transmission. | Confirmé |
| Quarantaine | Stockage temporaire privé d’un contenu qui n’est pas encore autorisé à être consommé ou transmis. | Recommandation |
| Analyse antivirus | Contrôle du contenu par le service antivirus approuvé par l’organisation. | Besoin confirmé; intégration cible à valider |
| Téléversement propre (`Clean`) | Fichier dont les validations requises sont réussies, dont l’analyse antivirus est positive et qui peut être associé au formulaire. | Recommandation |
| En traitement | État transitoire couvrant téléversement, validation, analyse antivirus et, sous réserve de confirmation, dépôt dans Ultime. | Inféré des critères; libellés et transitions à valider |
| Disponible | Pièce validée, propre au scan et proposée comme consultable/supprimable; la confirmation du dépôt Ultime est proposée comme précondition technique. | Exigence fournie; précondition Ultime à valider |
| Refusé définitivement | Fichier non accepté, non joint au formulaire et n’occupant plus de place; il ne bloque pas la transmission si aucun autre fichier n’est en traitement. | Confirmé comme exigence fournie |
| Voûte Ultime | Destination documentaire obligatoire pour les pièces acceptées. | Exigence confirmée; API, identifiant retourné et cycle de vie à valider |
| Identifiant de téléversement | Référence opaque, temporaire et liée à une session de formulaire; elle ne donne pas un accès public au contenu. | Recommandation |

## 4. Cas d’utilisation

### UC-001 — Ajouter une pièce

- **Acteur :** personne remplissant un formulaire public.
- **Déclencheur :** sélection d’un fichier.
- **Préconditions :** formulaire actif; moins de 5 pièces valides et de places réservées par des traitements en cours; protections de session et antifalsification établies. La réservation d’une place pendant un traitement est proposée pour éviter le dépassement concurrent.
- **Flux nominal :** l’utilisateur ajoute un fichier à la fois; chaque ligne affiche son nom et son état. Le bouton d’ajout se désactive à la capacité maximale. Une pièce devient « Disponible » après validation, scan propre et, sous réserve de confirmation, dépôt réussi dans Ultime.
- **Alternatives :** fichier trop volumineux, format non autorisé, dépassement du nombre maximal, erreur de téléversement, contenu refusé, indisponibilité du scanner ou d’Ultime, session expirée ou interruption réseau. Le message identifie la pièce sans exposer de détail antivirus interne; une pièce refusée n’est pas jointe et peut être remplacée.
- **Postcondition :** seules les pièces « Disponibles », rattachées à cette session et enregistrées dans Ultime selon le contrat approuvé, peuvent être visualisées ou transmises.

### UC-002 — Retirer une pièce

L’utilisateur supprime une pièce « Disponible » de la liste avant la transmission. Elle cesse d’être jointe et une place est libérée. Le serveur invalide la référence; la suppression ou l’archivage du document dans Ultime suit le contrat et les règles de rétention à valider. Une suppression d’interface seule n’est pas suffisante.

### UC-003 — Visualiser une pièce disponible

L’utilisateur ouvre l’action « Visualiser » d’une pièce « Disponible ». La consultation ne modifie ni l’état de la pièce ni les autres données du formulaire. Une pièce en téléversement, validation, analyse, dépôt Ultime ou refusée n’est pas consultable.

### UC-004 — Transmettre le formulaire

À la soumission, le serveur vérifie de nouveau le nombre et la taille, l’appartenance des identifiants à la session, leur expiration, le statut « Disponible » et leur absence de réutilisation. Tout traitement transitoire bloque la transmission; une pièce refusée définitivement n’est pas jointe et ne la bloque pas si aucun autre traitement n’est en cours. L’absence de pièce est permise. Les références des pièces disponibles sont raccordées au contrat de document/context detail utilisé par le WCF; les octets ne sont pas ajoutés directement au domaine ou à la commande MediatR.

## 5. Règles et invariants proposés

| ID | Règle / invariant | Statut |
| --- | --- | --- |
| BR-001 | Au plus 5 pièces valides peuvent être jointes. Recommandation : réserver une place pour chaque téléversement/validation/analyse/dépôt Ultime en cours afin d’empêcher un dépassement concurrent; un refus définitif libère la place. | Limite confirmée; méthode de comptage/réservation à valider. |
| BR-002 | Maximum de 50 Mo par fichier; un fichier strictement supérieur est refusé avec un message indiquant la limite, tandis qu’un fichier à la limite peut poursuivre les contrôles. | Besoin confirmé; nombre exact d’octets (Mo décimal ou MiB) à valider. |
| BR-003 | Les formats permis sont une allowlist métier; tout autre format est refusé avec une erreur explicite. L’allowlist actuelle affiche PDF/JPG/JPEG/PNG/DOC/DOCX. | Résultat requis confirmé; formats précis à valider par métier et sécurité. |
| BR-004 | Les contrôles client améliorent l’expérience, mais toutes les limites et vérifications sont réappliquées côté serveur. | Recommandation de sécurité. |
| BR-005 | Un fichier n’est ni « Disponible », ni visualisable, ni transmissible avant validation serveur et résultat antivirus propre. Recommandation : attendre aussi la confirmation de son dépôt dans Ultime avant de le déclarer « Disponible ». | Besoin confirmé; séquence Ultime et fail-closed à valider. |
| BR-006 | L’indisponibilité ou l’erreur du scanner ne vaut jamais résultat propre. | Recommandation sécurité; distinction entre erreur temporaire et refus définitif à valider. |
| BR-007 | La suppression d’une pièce disponible la retire de la liste et libère une place. | Besoin confirmé; suppression logique/physique dans Ultime à valider. |
| BR-008 | Le bouton « Transmettre » est désactivé et le serveur refuse la soumission tant qu’un fichier est en téléversement, validation, analyse ou dépôt documentaire. | Besoin confirmé; le dépôt Ultime comme état transitoire est une précision à valider. |
| BR-009 | Les pièces sont facultatives. Une pièce définitivement refusée n’est pas jointe et ne bloque pas la transmission lorsqu’aucun autre traitement n’est en cours. | Confirmé par la story. |
| INV-001 | Un identifiant de téléversement appartient à une seule session/formulaire et ne peut pas être deviné ou réaffecté à une autre demande. | Recommandation. |
| INV-002 | Le domaine et le WCF ne reçoivent que les références de document nécessaires, générées ou vérifiées côté serveur, jamais le contenu brut du fichier ni un identifiant CRM fourni par le client sans contrôle. | À valider — le mapping actuel n’envoie pas `Document.Contenu`, mais la route API accepte des références client non vérifiées; producteur des identifiants à confirmer. |
| INV-003 | Tout contenu temporaire non rattaché à une demande est supprimé après une durée de rétention approuvée. | Durée à valider. |
| INV-004 | Seule une pièce « Disponible » peut être visualisée; la consultation ne change pas l’état de la pièce ni le formulaire. | Confirmé par la story; stratégie de visualisation sûre à concevoir. |
| INV-005 | Une pièce « Disponible » correspond à un document effectivement enregistré dans Ultime et à une référence liée à la session/formulaire. | Exigence Ultime confirmée; contrat d’accusé de dépôt à valider. |

## 6. Scénarios Given / When / Then

- **SC-001 — Limite de quantité :** Given 4 pièces valides ou en cours avec une place réservée, When la cinquième est ajoutée, Then elle occupe la dernière place et « Ajouter des fichiers » est désactivé; aucun sixième traitement ne démarre. Un refus définitif libère sa place.
- **SC-002 — Limite de taille :** Given un fichier à 50 Mo, When il est téléversé, Then il poursuit les contrôles; si sa taille est strictement supérieure, le serveur le refuse et affiche que le maximum est 50 Mo. La conversion exacte en octets est à valider.
- **SC-003 — Fichier sain et dépôt Ultime :** Given un fichier conforme, When la validation et le scan sont réussis et que le dépôt Ultime est confirmé selon le contrat retenu, Then son état devient « Disponible » et les actions « Visualiser » et « Supprimer » sont activées.
- **SC-004 — Fichier refusé :** Given un fichier dont le format est interdit ou le scan est négatif, When le serveur le refuse, Then il n’est pas joint, un message explicite identifie le fichier et l’utilisateur peut en sélectionner un autre.
- **SC-005 — Scanner indisponible :** Given un fichier en quarantaine, When le scanner ne répond pas, Then le fichier ne devient pas « Disponible ». Le caractère temporaire ou définitif de cet échec, et donc le moment où il cesse de bloquer la transmission, restent à décider.
- **SC-006 — Session étrangère/expirée :** Given un identifiant non rattaché à la session courante, When il est présenté à la soumission, Then le serveur refuse la référence sans divulguer l’existence du document.
- **SC-007 — Retrait :** Given une pièce « Disponible », When l’utilisateur la supprime, Then elle est retirée des pièces jointes, sa référence devient inutilisable et une place est libérée; le retrait dans Ultime suit le contrat à valider.
- **SC-008 — Accessibilité :** Given progression, analyse ou erreur, When un lecteur d’écran est utilisé, Then le statut est annoncé, les commandes restent accessibles au clavier et les erreurs ne reposent pas uniquement sur la couleur.
- **SC-009 — Progression et transmission :** Given un fichier en téléversement, validation, scan ou dépôt Ultime, When le traitement continue, Then son nom et un indicateur d’état sont affichés, « Transmettre » est désactivé et le serveur refuse aussi une soumission directe.
- **SC-010 — Visualisation :** Given une pièce « Disponible », When l’utilisateur choisit « Visualiser », Then le contenu est consulté et l’état du formulaire et de la pièce demeure inchangé. Avant cet état, aucune visualisation n’est permise.
- **SC-011 — Erreur de téléversement et remplacement :** Given une erreur affectant un fichier, When elle survient, Then la ligne concernée et un message explicite l’identifient, le fichier ne compte pas comme pièce valide et un autre fichier peut être sélectionné.
- **SC-012 — Transmission sans pièce ou après refus :** Given aucune pièce ou uniquement des pièces refusées définitivement, When aucun traitement n’est en cours et l’utilisateur transmet, Then le formulaire est transmissible sans joindre ces fichiers. Une pièce en traitement continue de bloquer.
- **SC-013 — Destination Ultime :** Given un fichier destiné à devenir « Disponible », When le flux d’acceptation se termine, Then le document est présent dans la voûte Ultime et une référence exploitable est associée au formulaire; le contrat de confirmation et de suppression est à valider.

## 7. Critères d’acceptation fonctionnels de la story

Les critères ci-dessous reprennent les exigences fournies par l’utilisateur. Ils sont spécifiés, mais ne sont pas validés par une implémentation ou des tests dans cette tâche.

| ID | Critère observable | Scénario lié | Preuve attendue | Statut |
| --- | --- | --- | --- | --- |
| AC-001 | L’utilisateur peut ajouter des fichiers un par un jusqu’à un maximum de 5 pièces valides; les traitements en cours réservent une place selon la règle proposée afin d’éviter un dépassement. | SC-001 | Test UI et serveur d’ajout séquentiel, frontière 5/6 et traitement concurrent. | À valider — réservation à confirmer |
| AC-002 | Lorsque 5 pièces valides sont présentes, « Ajouter des fichiers » est désactivé et aucun fichier supplémentaire n’est accepté côté serveur. | SC-001 | Test d’état du bouton et tentative serveur au-delà de la limite. | À valider |
| AC-003 | Tout fichier strictement supérieur à 50 Mo est refusé avec un message indiquant que la taille maximale autorisée est de 50 Mo. Un fichier exactement à la limite poursuit les contrôles. | SC-002 | Tests à la limite et à la limite + 1 octet; convention Mo à trancher. | À valider — octets à préciser |
| AC-004 | Pendant le téléversement, le nom du fichier et un indicateur de chargement sont visibles; la transmission est impossible. | SC-009 | Test UI de progression et tentative de POST final pendant le téléversement. | À valider |
| AC-005 | Pendant la validation ou l’analyse antivirus, le fichier reste en traitement, n’est pas visualisable et ne peut pas être transmis. | SC-005, SC-009, SC-010 | Tests de transitions et de refus de visualisation/soumission en état transitoire. | À valider |
| AC-006 | Après téléversement, validation et résultat antivirus positif, le fichier devient « Disponible » et les actions « Visualiser » et « Supprimer » sont activées; la confirmation Ultime est proposée comme précondition et reste à confirmer. | SC-003, SC-013 | Test du flux complet et de l’accusé de dépôt Ultime. | À valider — contrat Ultime |
| AC-007 | « Visualiser » permet de consulter une pièce disponible sans modifier l’état de la pièce ou du formulaire. | SC-010 | Test d’aperçu et vérification de l’état avant/après. | À valider — formats/visionneuse |
| AC-008 | La suppression d’une pièce disponible la retire des pièces jointes et libère une place parmi les 5 autorisées. | SC-007 | Test suppression, compteur et possibilité d’ajouter une nouvelle pièce. | À valider — effet dans Ultime |
| AC-009 | Un format non autorisé est refusé et un message d’erreur explicite est affiché. | SC-004 | Tests serveur et UI pour un format permis et interdit. | À valider — allowlist |
| AC-010 | Une erreur de téléversement identifie le fichier concerné, affiche une erreur et ne le compte pas comme pièce jointe valide. | SC-011 | Test erreur fichier par fichier et compteur des pièces valides. | À valider |
| AC-011 | Après un refus, l’utilisateur peut sélectionner un autre fichier pour remplacer le fichier refusé. | SC-004, SC-011 | Test du remplacement après refus sans perdre les autres pièces. | À valider |
| AC-012 | « Transmettre » est désactivé tant qu’au moins un fichier est en téléversement, validation ou analyse antivirus; le serveur applique la même règle. Si le dépôt Ultime est une phase distincte, son état en cours bloque également la transmission. | SC-009 | Tests UI et serveur pour chaque état transitoire. | À valider |
| AC-013 | Le formulaire peut être transmis lorsque tous les traitements sont terminés et qu’aucun fichier n’est en état transitoire. | SC-012 | Test de soumission avec pièces disponibles et sans traitement actif. | À valider |
| AC-014 | Les pièces étant facultatives, le formulaire peut être transmis sans fichier lorsqu’aucun traitement n’est en cours. | SC-012 | Test de soumission sans pièce. | À valider |
| AC-015 | Un fichier définitivement refusé n’est pas joint et ne bloque pas la transmission si aucun autre fichier n’est en traitement. | SC-012 | Test de soumission avec une pièce refusée et sans pièce valide. | À valider — terminalité d’erreur |
| AC-016 | Aucun fichier ne peut être visualisé ou considéré comme disponible avant la réussite des validations et du scan antivirus. | SC-005, SC-010 | Tests négatifs pour téléversement, validation et analyse en cours, refus et scanner indisponible. | À valider |
| AC-017 | Toute pièce acceptée est enregistrée dans la voûte documentaire Ultime et reliée au formulaire par une référence exploitable. | SC-003, SC-013 | Test d’intégration Ultime, preuve de dépôt et de résolution de référence. | À valider — API/identifiant Ultime |

## 8. Critères d’acceptation documentaires

| ID | Critère observable | Preuve attendue | Statut |
| --- | --- | --- | --- |
| DOC-AC-001 | La proposition décrit le comportement réutilisable, les limites, le parcours antivirus, les erreurs, l’intégration legacy/WCF/Ultime, la sécurité et les décisions ouvertes. | Proposition d’architecture datée et présente dans la mémoire canonique. | Réalisé — contenu à valider par les parties prenantes. |
| DOC-AC-002 | L’analyse distingue clairement les faits observés, les déductions et les limites d’accès. | Sources et inconnues identifiées dans la proposition. | Réalisé — aucune validation de code exécutée. |
| DOC-AC-003 | Des diagrammes et une référence aux maquettes existantes figurent dans la proposition. | Diagrammes Mermaid et lien vers les maquettes; visuel à examiner humainement. | Réalisé partiellement — contrôle visuel des maquettes à faire. |
| DOC-AC-004 | Aucun changement de code applicatif ni de configuration n’est inclus. | Vérification du périmètre des fichiers modifiés. | Réalisé. |

## 9. Hors périmètre et décisions à valider

- Implémenter le composant, l’API, le stockage, le scanner ou les tests.
- Choisir le produit antivirus, l’API Ultime et le contrat définitif du WCF/document store.
- Modifier `Program.cs`, `web.config`, limites serveur/proxy ou toute autre configuration.
- Décider de la rétention légale, de la taille agrégée, de la politique de reprise, du traitement des erreurs définitives ou des formats acceptés.
- Confirmer le nombre exact d’octets pour 50 Mo, la réservation d’une place pendant les états transitoires, les formats visualisables, l’accusé de dépôt Ultime et l’effet d’une suppression sur le document conservé dans Ultime.
- Valider les textes français/anglais, le rendu des maquettes et l’expérience sans JavaScript.
- Les questions détaillées Q1 à Q18 et les risques de sécurité S1 à S4 sont consignés à la section 11 de la [proposition d’architecture](../../architecture/2026-12-08-proposition-composant-televersement.md) et ordonnés dans le [plan de clarification et de réalisation](../../plans/2026-12-08-plan-televersement-pieces-jointes.md).

## 10. Carte de cadrage

### TASK-20261208-01 — Analyse et proposition

- **Objectif :** caractériser les flux actuels et produire une proposition testable de composant réutilisable.
- **Périmètre :** code de téléversement legacy et parcours Razor Pages ciblé; cette SPEC et la proposition d’architecture sous la mémoire du projet.
- **Entrées :** demande utilisateur, code source autorisé, proposition antirobot existante, références OWASP/Microsoft/W3C.
- **Résultat attendu :** description des comportements observés, architecture recommandée, diagrammes, bonnes pratiques, références et inconnues.
- **Validation :** présence de la matrice de traçabilité, revue des faits et validation des décisions par produit, architecture et sécurité.
- **Propriétaire :** équipe produit / architecture à désigner.
- **État d’exécution :** Réussi pour la production documentaire.
- **Validation de cadrage :** À valider par les parties prenantes; aucun travail d’implémentation n’est délégué.
- **Preuve :** `projects/Scp.PortailAnonyme/architecture/2026-12-08-proposition-composant-televersement.md`.

### TASK-20261208-02 — Produire la proposition réutilisable

- **Objectif :** proposer UX, états de la story, contrat du composant, scan/quarantaine, intégration Ultime/WCF, sécurité, limites, risques et critères de test.
- **Périmètre :** paquet SPEC et proposition d’architecture datée sous la mémoire canonique du projet.
- **Entrées :** TASK-20261208-01, besoin de 5 fichiers / 50 Mo, AC-001 à AC-017, destination Ultime et références OWASP/Microsoft.
- **Résultat attendu :** proposition argumentée, états UX, diagrammes, critères traçables et décisions à valider.
- **Validation :** revue documentaire, cohérence des faits source et validation métier/sécurité avant toute réalisation.
- **Propriétaire :** architecture / produit à désigner.
- **État d’exécution :** Réussi pour la production documentaire; validation des parties prenantes ouverte.
- **Validation de cadrage :** À valider par les parties prenantes.
- **Preuve :** `projects/Scp.PortailAnonyme/architecture/2026-12-08-proposition-composant-televersement.md`.

### TASK-20261208-03 — Décider les paramètres de mise en œuvre

- **Objectif :** statuer sur les unités et le comptage, formats et aperçu, quota agrégé, états d’erreur, stratégie antivirus, panne scanner, intégration et suppression Ultime, rétention, session anonyme et mapping WCF.
- **Périmètre :** décisions listées dans la SPEC et la proposition (Q1 à Q18, S1 à S4); aucun code ni configuration.
- **Entrées :** AC-001 à AC-017, questions ouvertes de la proposition et validation des équipes produit, architecture, sécurité, exploitation, propriétaire CRM, propriétaire du service de contexte et propriétaire Ultime.
- **Résultat attendu :** critères AC/SC approuvés, exigences opérationnelles définies et décision d’architecture sur le bridge documentaire.
- **Validation :** décision explicite des propriétaires concernés; seuils d’infrastructure validés par exploitation.
- **Propriétaire :** À désigner.
- **État d’exécution :** À valider.
- **Validation de cadrage :** À valider.
- **Preuve :** décision approuvée à produire par les responsables; P-10 consigne les faits observés sur le bridge WCF actuel.

### TASK-20261208-04 — Consolider la story et sa traçabilité

- **Objectif :** formaliser les critères fournis dans la SPEC, les états UX et la destination Ultime sans présumer d’un contrat non confirmé.
- **Périmètre :** spécification, tâches, traçabilité et proposition d’architecture sous la mémoire canonique; aucun code ni configuration.
- **Entrées :** critères de la story communiqués le 2026-12-08 et constats déjà documentés sur le scanner et le WCF.
- **Résultat attendu :** AC-001 à AC-017, scénarios liés, décisions ouvertes Ultime et matrice de traçabilité.
- **Validation :** présence de chaque critère fourni, IDs cohérents entre les quatre documents et lint Markdown sans erreur.
- **Propriétaire :** analyse documentaire.
- **État d’exécution :** Réussi — critères et traçabilité documentés; aucune implémentation.
- **Validation de cadrage :** Validée par l’autorisation utilisateur de mettre à jour ces quatre documents; aucune implémentation autorisée.
- **Preuve :** P-08 dans `traceability.md` et résultat de validation Markdown.

### TASK-20261208-05 — Valider la documentation et planifier la clarification

- **Objectif :** relire la proposition et le paquet SPEC, corriger les incohérences, consigner les questions et risques ouverts et produire un plan de clarification et de réalisation.
- **Périmètre :** SPEC, tâches, traçabilité, brainstorm, proposition d’architecture et plan sous `plans/`; aucun code ni configuration.
- **Entrées :** TASK-20261208-01 à TASK-20261208-04, P-10 et guide Redis/session du projet.
- **Résultat attendu :** documents cohérents (numérotation TASK, checkpoint, statuts), questions Q1 à Q18, risques S1 à S4 et plan par phases avec gates.
- **Validation :** IDs identiques dans tous les documents; lint Markdown sans erreur.
- **Propriétaire :** analyse documentaire.
- **État d’exécution :** Réussi — documentation corrigée et plan produit; aucune décision métier prise.
- **Validation de cadrage :** Validée par l’autorisation utilisateur du 2026-12-08; aucune implémentation autorisée.
- **Preuve :** P-11 dans `traceability.md`.

## 11. Checkpoint

- **Phase courante :** Plan — proposition et plan de clarification produits; ateliers de décision (Phase 1 du plan) en attente.
- **Faits confirmés :** le code actuel prévoit 5 fichiers et 50 MiB par fichier; l’envoi effectif est bloqué par un message « indisponible »; le legacy appelle un helper antivirus avant ses autres contrôles; le bridge `EnvoiDemandeAnonymeWcf` transmet des références sans contenu et est limité à 4 MiB; la route API accepte des références client non vérifiées.
- **Décisions ouvertes :** Q1 à Q18 et S1 à S4 de la proposition — octets correspondant à 50 Mo, quota agrégé, réservation de place, formats, aperçu DOC/DOCX, états temporaires/définitifs, scanner et panne, contrat `IContexteSaisieService`, contrat/délais/erreurs Ultime, sémantique des champs CRM, suppression/rétention, session anonyme, Data Protection, quarantaine partagée et revue des maquettes.
- **Prochain pas :** tenir les ateliers A1 à A4 du plan puis valider TASK-20261208-03. La gate d’implémentation reste bloquée; aucun changement de code ne commence sans carte TASK d’implémentation validée et autorisation distincte.
