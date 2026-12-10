# SPEC — Composant réutilisable de téléversement des pièces jointes

- **ID :** SPEC-20261208-televersement-pieces-jointes
- **Date :** 2026-12-08
- **Mode :** complet
- **État :** Brouillon — proposition à valider
- **Projet :** Scp.PortailAnonyme
- **Références :** [proposition d’architecture](../../architecture/2026-12-08-proposition-composant-televersement.md)

## 1. Contexte et objectif

Le formulaire ASP.NET Core « Demande d’information générale » présente déjà un champ de fichiers, mais la réception, l’analyse antivirus et le transfert des pièces ne sont pas encore raccordés de bout en bout. La story demande un composant réutilisable qui accepte les fichiers un par un, permet au plus 5 pièces valides, affiche leur progression et leur état, et ne rend disponibles à la visualisation et à la transmission que les fichiers validés et propres au scan antivirus. Les documents doivent être déposés dans la voûte documentaire Ultime.

Cette SPEC décrit le comportement cible et les décisions encore ouvertes pour la story globale; elle ne constitue pas une décision d’architecture acceptée pour cette story. La tranche limitée à la validation d’un fichier a été autorisée et implémentée sous TASK-20261209-07, sans clôturer les décisions ni les travaux de la story globale.

### Périmètre de la tranche antivirus

La story globale de pièces jointes demeure décrite dans cette SPEC, mais la tranche de développement demandée porte uniquement sur la validation d’un fichier dans Application et Infrastructure :

- Application : contrat de scan indépendant d’ICAP, verdicts, politique `AttachmentUploadPolicy` fournie côté serveur par l’appelant, validation par fichier (taille et extension), puis appel au scan.
- Infrastructure : options ICAP liées par DI à la section `Antivirus:Icap`, adaptateur client ICAP et enregistrement DI; aucune valeur d’environnement n’est ajoutée au dépôt.
- Tests : tests unitaires Application, tests de protocole ICAP avec un serveur simulé et deux tests d’intégration opt-in dans le projet de tests existant. Les tests réels sont ignorés par défaut et n’acceptent qu’un environnement explicitement marqué non-production. Ils lisent les paramètres du service depuis l’environnement du processus; aucun endpoint n’est inscrit dans le dépôt et aucun contenu n’est persisté. Aucun code de production Web n’est ajouté.

Sont hors de cette tranche : stockage ou modification du contexte de saisie, composant/page Web, session/persistance des pièces, quarantaine ou cache, APIs publiques de documents, Ultime, WCF/CRM, intégration à la page métier existante et modification des fichiers ou valeurs réelles de configuration. `AttachmentUploadPolicy` expose `MaxFileSizeBytes` et `AllowedExtensions`; cette tranche valide la taille et l’extension d’un fichier. Le nombre maximal de pièces n’est pas porté par la politique : le futur flux de téléversement/contexte, qui connaît les pièces acceptées, applique cette limite (BR-001).

## 2. Faits, hypothèses et inconnues

| Élément | Statut | Source / justification |
| --- | --- | --- |
| Le formulaire actuel contient un `input type=file multiple` et une propriété `List<IFormFile> Documents`. | Confirmé | Sources du formulaire dans le dépôt Misa.Phase02; détails dans la proposition d’architecture. |
| Le code actuel prévoit 5 fichiers et calcule 50 × 1024 × 1024 octets par fichier. | Confirmé | Le code exprime donc 50 Mio (52 428 800 octets). L’incertitude historique « 50 Mo » est levée pour le formulaire discuté par ARB-004 du 2026-12-09 (§12.2); aucune généralisation aux autres formulaires/policies. |
| Les pièces ne sont pas actuellement acceptées par le parcours Web : une erreur « indisponible » est ajoutée pour chaque fichier transmis et les fichiers ne sont pas ajoutés à la commande envoyée. | Confirmé | Inspection de `IndexModel.OnPostAsync`. |
| Le legacy utilise un endpoint AJAX par emplacement de pièce et appelle un helper antivirus avant les validations de nom, d’extension et de taille. | Confirmé | `PieceJustificativeController` du dépôt legacy; moteur, configuration et sémantique du paramètre antivirus non inspectés. |
| La limite agrégée n’est pas spécifiée séparément. | À valider | 5 × 50 Mo permet théoriquement jusqu’à 250 Mo de contenu, avant surcoût multipart. |
| Les formats actuels affichés sont PDF, JPG/JPEG, PNG, DOC et DOCX. | Confirmé pour l’interface actuelle; règle métier à valider | Le `accept` HTML et l’allowlist côté page les énumèrent. |
| Les critères de la story précisent les états de téléversement, validation, analyse, disponibilité, refus, aperçu, suppression et transmission. | Confirmé comme exigence fournie; preuve d’exécution absente | Liste communiquée le 2026-12-08; voir AC-001 à AC-017. |
| Le scan antivirus de la tranche ciblée utilise ICAP; le contrat applicatif et l’adaptateur relèvent respectivement d’Application et d’Infrastructure. | Confirmé pour le cadrage de cette tranche le 2026-12-09 | Décision de périmètre demandée par l’utilisateur. Le mapping projet a été approuvé le 2026-12-09; la conformité du produit/service ICAP concret reste à valider. |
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
| Analyse antivirus | Contrôle du contenu par le service antivirus approuvé par l’organisation. | Besoin confirmé; ICAP retenu comme protocole cible de la tranche, contrat du service à valider |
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
| BR-002 | Maximum de 50 Mo par fichier; un fichier strictement supérieur est refusé avec un message indiquant la limite, tandis qu’un fichier à la limite peut poursuivre les contrôles. | Formulation historique conservée; décision actuelle ARB-004 (§12.2) : 52 428 800 octets (50 Mio), libellé conforme, pour le formulaire discuté seulement; voir AC-036 / SC-030. |
| BR-003 | Les formats permis sont une allowlist métier; tout autre format est refusé avec une erreur explicite. L’allowlist actuelle affiche PDF/JPG/JPEG/PNG/DOC/DOCX. | Résultat requis confirmé; formats précis à valider par métier et sécurité. |
| BR-004 | Les contrôles client améliorent l’expérience, mais toutes les limites et vérifications sont réappliquées côté serveur. | Recommandation de sécurité. |
| BR-005 | Un fichier n’est ni « Disponible », ni visualisable, ni transmissible avant validation serveur et résultat antivirus propre. Recommandation : attendre aussi la confirmation de son dépôt dans Ultime avant de le déclarer « Disponible ». | Besoin confirmé; séquence Ultime et fail-closed à valider. |
| BR-006 | L’indisponibilité ou l’erreur du scanner ne vaut jamais résultat propre. | Recommandation sécurité; distinction entre erreur temporaire et refus définitif à valider. |
| BR-007 | La suppression d’une pièce disponible la retire de la liste et libère une place. | Besoin confirmé; suppression logique/physique dans Ultime à valider. |
| BR-008 | Le bouton « Transmettre » est désactivé et le serveur refuse la soumission tant qu’un fichier est en téléversement, validation, analyse ou dépôt documentaire. | Besoin confirmé; le dépôt Ultime comme état transitoire est une précision à valider. |
| BR-009 | Les pièces sont facultatives. Une pièce définitivement refusée n’est pas jointe et ne bloque pas la transmission lorsqu’aucun autre traitement n’est en cours. | Confirmé par la story. |
| BR-010 | Une politique serveur propre à chaque formulaire définit le nombre maximal de fichiers, la taille maximale par fichier et les extensions permises. Les valeurs concrètes restent à valider; une valeur envoyée par le navigateur ne fait pas autorité. | Capacité de configurer les règles par formulaire demandée; valeurs métier à valider. |
| BR-011 | Application refuse un fichier absent/vide, trop volumineux ou d’extension non permise avant d’appeler le scanner. Le contrôle de type/signature réel, complémentaire à l’extension, reste à définir selon les formats retenus. | Tranche historique sans contrôle de nom; ordre cible complété par BR-018 / ARB-002 (§12.2), sans modification rétroactive des preuves de TASK-07. Signature à valider. |
| BR-012 | Seul un verdict explicitement propre permet l’acceptation. Le mapping cible approuvé est `204` → `Clean` et `200` avec `X-Violations-Found` non vide → `Infected`, sous confirmation de la sémantique par le service. Tout autre résultat vaut `Unavailable`; options désactivées par défaut jusque-là. | Mapping cible approuvé; conformité du service réel à confirmer. |
| INV-001 | Un identifiant de téléversement appartient à une seule session/formulaire et ne peut pas être deviné ou réaffecté à une autre demande. | Recommandation. |
| INV-002 | Le domaine et le WCF ne reçoivent que les références de document nécessaires, générées ou vérifiées côté serveur, jamais le contenu brut du fichier ni un identifiant CRM fourni par le client sans contrôle. | À valider — le mapping actuel n’envoie pas `Document.Contenu`, mais la route API accepte des références client non vérifiées; producteur des identifiants à confirmer. |
| INV-003 | Tout contenu temporaire non rattaché à une demande est supprimé après une durée de rétention approuvée. | Durée à valider. |
| INV-004 | Seule une pièce « Disponible » peut être visualisée; la consultation ne change pas l’état de la pièce ni le formulaire. | Confirmé par la story; stratégie de visualisation sûre à concevoir. |
| INV-005 | Une pièce « Disponible » correspond à un document effectivement enregistré dans Ultime et à une référence liée à la session/formulaire. | Exigence Ultime confirmée; contrat d’accusé de dépôt à valider. |
| INV-006 | L’adaptateur ICAP d’Infrastructure ne décide pas des règles par formulaire, ne persiste pas le fichier et ne transforme pas une erreur de protocole en verdict propre. | Cadrage proposé pour la tranche Application/Infrastructure; à valider en revue technique. |
| INV-007 | Le journal de diagnostic du scanner ICAP ne contient que des catégories d’échec (configuration, délai, connexion avec code de socket, réponse invalide ou interrompue, réponse non concluante, erreur inattendue). Le lecteur de réponse ajoute des messages `Debug` limités au code de statut, à des compteurs et à une raison fixe de rejet. Il n’inclut jamais l’hôte, le port, le chemin de service, le nom ni le contenu du fichier, ni nom ou valeur d’en-tête. | Garde-fou de sécurité retenu lors de la revue du 2026-12-10; à valider avec la sécurité. |

## 6. Scénarios Given / When / Then

- **SC-001 — Limite de quantité :** Given 4 pièces valides ou en cours avec une place réservée, When la cinquième est ajoutée, Then elle occupe la dernière place et « Ajouter des fichiers » est désactivé; aucun sixième traitement ne démarre. Un refus définitif libère sa place.
- **SC-002 — Limite de taille :** formulation historique « 50 Mo » conservée par BR-002 / AC-003; décision actuelle ARB-004 : Given un fichier à 52 428 800 octets (50 Mio), When les contrôles précédents sont satisfaits, Then il poursuit les contrôles; au-delà, refus avec libellé conforme à 50 Mio. Portée limitée au formulaire discuté; frontières détaillées dans SC-030.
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
- **SC-014 — Politique serveur :** Given une `AttachmentUploadPolicy` de confiance fournie par le côté serveur, When un fichier est validé, Then taille maximale et extensions permises sont appliquées au fichier courant; la politique ne porte pas de limite de nombre de fichiers.
- **SC-015 — Refus avant scan :** Given un fichier absent/vide, trop volumineux ou avec une extension non permise, When Application le valide, Then le fichier est refusé et le scanner n’est pas appelé.
- **SC-016 — Verdict propre :** Given un fichier qui satisfait les règles locales, When le scanner ICAP retourne le verdict propre documenté, Then Application retourne le résultat accepté et peut poursuivre le flux appelant.
- **SC-017 — Détection :** Given un fichier qui satisfait les règles locales, When ICAP retourne un verdict de détection documenté, Then Application refuse le fichier et ne le présente pas comme propre.
- **SC-018 — Indisponibilité ou réponse inconnue :** Given un scanner qui expire, est indisponible, retourne une réponse invalide ou non reconnue, When le scan se termine, Then Application refuse l’acceptation et retourne un résultat distinct d’un fichier infecté lorsque le contrat le permet.
- **SC-019 — Annulation :** Given une demande d’analyse annulée par son appelant, When l’annulation est transmise au scanner, Then elle est propagée et le fichier n’est pas accepté.
- **SC-022 — Mapping ICAP approuvé :** Given un service non-production dont la conformité au contrat a été confirmée et les options explicites activées dans le test seulement, When il retourne `204` sans signal de détection, Then le verdict est `Clean`; When il retourne `200` avec `X-Violations-Found` non vide, Then le verdict est `Infected`; toute autre réponse ou toute sémantique non confirmée produit `Unavailable`. La vérification réelle passe par `IcapAntivirusScannerIntegrationTests`, activé seulement par opt-in explicite et sans persistance.
- **SC-020 — Retiré :** le scénario de page de démonstration est hors scope depuis le recadrage du 2026-12-09; aucune page Web n’est ajoutée.
- **SC-021 — Retiré :** le scénario de limite d’un composant de démonstration est hors scope; l’application ne suit pas le nombre de fichiers téléversés entre plusieurs requêtes dans cette tranche.

## 7. Critères d’acceptation fonctionnels de la story

Les critères ci-dessous reprennent les exigences fournies par l’utilisateur. AC-001 à AC-017 concernent la story globale et restent sans implémentation dans cette tranche; AC-018 à AC-025 et AC-027 documentent les preuves et limites de la tranche Application/Infrastructure.

| ID | Critère observable | Scénario lié | Preuve attendue | Statut |
| --- | --- | --- | --- | --- |
| AC-001 | L’utilisateur peut ajouter des fichiers un par un jusqu’à un maximum de 5 pièces valides; les traitements en cours réservent une place selon la règle proposée afin d’éviter un dépassement. | SC-001 | Test UI et serveur d’ajout séquentiel, frontière 5/6 et traitement concurrent. | À valider — réservation à confirmer |
| AC-002 | Lorsque 5 pièces valides sont présentes, « Ajouter des fichiers » est désactivé et aucun fichier supplémentaire n’est accepté côté serveur. | SC-001 | Test d’état du bouton et tentative serveur au-delà de la limite. | À valider |
| AC-003 | Tout fichier strictement supérieur à 50 Mo est refusé avec un message indiquant que la taille maximale autorisée est de 50 Mo. Un fichier exactement à la limite poursuit les contrôles. | SC-002, SC-030 | Formulation historique conservée; décision actuelle ARB-004 et AC-036 : 52 428 800 octets (50 Mio), libellé conforme pour le formulaire discuté. Tests de frontière non exécutés dans ce lot. | Décision d’unité confirmée le 2026-12-09 (P-25); réalisation à valider |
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
| AC-018 | La validation reçoit une `AttachmentUploadPolicy` de confiance côté serveur contenant `MaxFileSizeBytes` et `AllowedExtensions`; taille et extension s’appliquent au fichier courant. Aucun compteur de fichiers n’est porté par la politique. | SC-014 | Tests handler avec policy; 11 tests Application réussis. | Partiellement vérifié — valeurs et source de la policy à valider |
| AC-019 | Taille et extension non conformes sont refusées avant le scan; le scanner n’est pas appelé pour ces fichiers. | SC-015 | Tests handler pour fichier vide, dépassement de taille et extension interdite; 11 tests Application réussis. | Vérifié côté Application |
| AC-020 | Seul le verdict ICAP documenté comme propre produit un résultat accepté. | SC-016 | Test handler avec verdict `Clean`; 11 tests Application réussis. Le mapping ICAP cible est approuvé et testé avec le serveur simulé; conformité du service réel à confirmer. | Vérifié en simulation; conformité fournisseur à valider |
| AC-021 | Un verdict de détection produit un refus sans divulguer le détail antivirus au consommateur du contrat Application. | SC-017 | Test handler avec verdict `Infected`; résultat neutre vérifié; 11 tests Application réussis. | Vérifié côté Application |
| AC-022 | Timeout, indisponibilité, réponse absente/invalide/non reconnue ou erreur de transport ne produisent jamais un verdict propre. | SC-018 | 31 tests ICAP simulés réussis, couvrant réponses invalides, connexion fermée, timeout, journal de diagnostic et binding DI en mémoire. Un test réel opt-in du 2026-12-09 a retourné `Unavailable` pour les deux contenus; la cause reste à diagnostiquer. | Vérifié en simulation; politique de reprise et conformité fournisseur à valider |
| AC-023 | L’annulation est propagée à l’adaptateur et n’est pas convertie en succès ni en détection antivirus. | SC-019 | Propagation handler→scanner et annulation ICAP couvertes par 11 tests Application et 31 tests ICAP réussis. | Vérifié par tests |
| AC-024 | L’adaptateur transmet le contenu selon le framing ICAP et le mapping projet approuvé; aucune donnée client n’est concaténée directement dans un en-tête. Le nom n’est pas transmis. Le marqueur de détection est lu dans les en-têtes ICAP externes. Le mapping n’est activé en production qu’après confirmation de conformité du service. | SC-016–SC-018, SC-022 | Framing, mapping et binding de la section DI vérifiés par 31 tests simulés; deux tests opt-in prêts pour un service non-production (dernier résultat réel : `Unavailable`, voir P-22). | Vérifié en simulation; conformité fournisseur à valider |
| AC-025 | La couverture comprend tests unitaires Application, tests de protocole Infrastructure simulés et, si autorisé, un test d’intégration en environnement non productif avec fichiers de test approuvés. | SC-015–SC-019 | 11 tests Application et 31 tests ICAP simulés réussis. Deux tests réels existent et sont ignorés par défaut; leur dernier résultat est `Unavailable` (P-22). | Tests simulés vérifiés; test réel en attente d’approbation et d’environnement |
| AC-026 | Retiré par le recadrage du 2026-12-09 : aucune page de démonstration Web ne fait partie de cette tranche. | Non applicable | Aucun fichier Web de production n’est prévu. | Retiré |
| AC-027 | Application reçoit une `AttachmentUploadPolicy` de confiance côté serveur contenant `MaxFileSizeBytes` et `AllowedExtensions`; le handler applique taille et extension au fichier courant. Aucun compteur de fichiers n’est porté par la politique. | SC-014, SC-015 | Tests handler avec policy; 11 tests Application réussis. | Partiellement vérifié — source et valeurs de la policy à valider |
| AC-028 | Chaque échec du scanner (configuration invalide, délai dépassé, erreur de connexion, réponse invalide ou non concluante, erreur inattendue) produit `Unavailable` et un avertissement français sans hôte, chemin, nom ni contenu; l’annulation de l’appelant est propagée sans journal d’échec. Le diagnostic `Debug` du lecteur (statut, compteurs, raison fixe) ne contient aucun nom ni valeur d’en-tête. | SC-018, SC-019, INV-007 | Tests `LogsTimeoutDiagnosticWithoutExposingTargetAsync`, `LogsInconclusiveResponseWhenVerdictMappingIsDisabledAsync` et `FailsClosedWhenRequiredOptionsAreMissingOrInvalidAsync`; 31 tests ICAP simulés réussis. | Vérifié en simulation; lecture des journaux contre le service réel à valider |

## 8. Critères d’acceptation documentaires

| ID | Critère observable | Preuve attendue | Statut |
| --- | --- | --- | --- |
| DOC-AC-001 | La proposition décrit le comportement réutilisable, les limites, le parcours antivirus, les erreurs, l’intégration legacy/WCF/Ultime, la sécurité et les décisions ouvertes. | Proposition d’architecture datée et présente dans la mémoire canonique. | Réalisé — contenu à valider par les parties prenantes. |
| DOC-AC-002 | L’analyse distingue clairement les faits observés, les déductions et les limites d’accès. | Sources et inconnues identifiées dans la proposition. | Réalisé — aucune validation de code exécutée. |
| DOC-AC-003 | Des diagrammes et une référence aux maquettes existantes figurent dans la proposition. | Diagrammes Mermaid et lien vers les maquettes; visuel à examiner humainement. | Réalisé partiellement — contrôle visuel des maquettes à faire. |
| DOC-AC-004 | Aucun code de production Web ni fichier de configuration n’est modifié; les tests restent dans les projets de tests existants. | Vérification du périmètre des fichiers modifiés. | Réalisé — test d’intégration opt-in ajouté au projet de tests, sans configuration ni page de production. |

## 9. Hors périmètre et décisions à valider

- Implémenter le composant de téléversement de production, les nouvelles APIs documentaires, le stockage, le contexte de saisie, la soumission finale et les intégrations Ultime/WCF.
- La production de cette tranche ne met pas en œuvre le contexte de saisie, les services/API documentaires, Ultime, WCF/CRM, le stockage, la quarantaine, la soumission de la demande, le composant métier de pièces jointes ou une page Web de démonstration.
- Confirmer le produit/service ICAP et son endpoint, puis vérifier sa conformité au mapping projet approuvé; confirmer séparément l’API Ultime et le contrat définitif du WCF/document store.
- Modifier `Program.cs`, `web.config`, limites serveur/proxy ou toute autre configuration.
- Décider de la rétention légale, de la taille agrégée, de la politique de reprise, du traitement des erreurs définitives ou des formats acceptés.
- La présente tranche antivirus vise uniquement les contrats et validations Application ainsi que l’adaptateur ICAP Infrastructure. Elle ne modifie pas le Web, le cycle de vie de quarantaine/stockage, Ultime, WCF ni les configurations de déploiement. L’adaptateur ne fournit ni cache ni stockage temporaire.
- Le produit et le nom du service ICAP, son endpoint, sa conformité au mapping projet approuvé, le délai maximal, la politique d’annulation/reprise et les erreurs présentées restent à valider avec les responsables du service et de la sécurité. Les options qui autorisent l’interprétation de `204` comme propre et du marqueur comme détection doivent rester désactivées tant que cette conformité n’est pas confirmée.
- Pour le formulaire discuté, le nombre exact est confirmé par ARB-004 : 52 428 800 octets (50 Mio), sans imposer cette valeur aux autres policies/formulaires. Restent à confirmer la réservation d’une place pendant les états transitoires, les formats visualisables, l’accusé de dépôt Ultime et l’effet d’une suppression sur le document conservé dans Ultime.
- Valider les textes français/anglais, le rendu des maquettes et l’expérience sans JavaScript.
- Décision `MaxFiles` : la propriété est retirée de `AttachmentUploadPolicy` (décision du 2026-12-09). La limite de pièces (BR-001) est portée par le formulaire ou la page, qui connaît les pièces déjà acceptées.
- Recommandation position du flux : l’appelant fournit un flux positionné à 0; documenter ce contrat sur `ValidateAttachmentCommand` et, si le flux est repositionnable, ajouter un garde-fou qui le replace au début avant le scan puis avant tout stockage. Décision au raccordement du formulaire.
- Recommandation `ValidateOnStart` : ne pas l’activer tant que la fonction n’est pas raccordée, car une configuration absente bloquerait le démarrage de l’application; le comportement actuel (fail-closed avec avertissement à l’usage) reste adapté. Réévaluer lorsque le téléversement devient obligatoire par environnement.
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

- **Objectif :** statuer sur les unités et le comptage, formats et aperçu, quota agrégé, états d’erreur, service ICAP et mapping des verdicts, délai/reprise scanner, intégration et suppression Ultime, rétention, session anonyme et mapping WCF.
- **Périmètre :** décisions listées dans la SPEC et la proposition (Q1 à Q18, S1 à S4); aucun code ni configuration.
- **Entrées :** AC-001 à AC-025, questions ouvertes de la proposition et validation des équipes produit, architecture, sécurité, exploitation, propriétaire CRM, propriétaire du service de contexte et propriétaire Ultime.
- **Résultat attendu :** critères AC/SC approuvés, exigences opérationnelles définies et décision d’architecture sur le bridge documentaire.
- **Validation :** décision explicite des propriétaires concernés; mapping ICAP et politique de panne validés par sécurité/exploitation; seuils d’infrastructure validés par exploitation.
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

### TASK-20261209-06 — Spécifier la validation antivirus Application/Infrastructure

- **Objectif :** définir le contrat Application pour la validation d’un fichier selon une `AttachmentUploadPolicy` de confiance et le verdict antivirus, l’adaptateur ICAP Infrastructure, le comportement fail-closed et les preuves de test.
- **Périmètre :** cette SPEC, brainstorm, tâches et traçabilité; changements futurs limités aux projets Application, Infrastructure et tests dédiés. Web, stockage/quarantaine, Ultime, WCF et configuration d’environnement sont exclus de cette tranche.
- **Entrées :** cadrage utilisateur du 2026-12-09, BR-010 à BR-012, INV-006, SC-014 à SC-019 et AC-018 à AC-025.
- **Résultat attendu :** contrat applicatif indépendant d’ICAP, adaptateur qui mappe uniquement les réponses documentées, refus sûr en cas d’erreur et stratégie de tests par couche.
- **Validation :** revue par responsables Application, Infrastructure et sécurité; confirmer le service ICAP, ses réponses, son délai, la politique d’annulation, les valeurs de policy et les tests d’intégration autorisés.
- **Propriétaire :** responsables Application/Infrastructure et sécurité à désigner.
- **État d’exécution :** Réussi pour le cadrage documentaire; aucun code ni test exécuté.
- **Validation de cadrage :** Validée par le périmètre explicite transmis le 2026-12-09; cette validation n’autorise pas d’élargir la tranche à la story de contexte.
- **Preuve :** P-12 dans `traceability.md`.

### TASK-20261209-07 — Valider un fichier et le scanner par antivirus

- **Objectif :** valider taille et extension selon `AttachmentUploadPolicy`, puis analyser le fichier par ICAP via un contrat Application/Infrastructure.
- **Périmètre prévu :** Application `Attachments` (contrat, verdict, politique, commande, handler et résultat); Infrastructure `Antivirus` (options, client ICAP et DI); tests unitaires Application et tests de protocole Infrastructure dans les projets de tests existants. Aucun code de production Web, page, API, stockage ou contexte n’est inclus.
- **Structure proposée :** Application `Attachments/{IAntivirusScanner.cs, AntivirusScanResult.cs, AntivirusScanVerdict.cs, AttachmentUploadPolicy.cs}` et `Attachments/ValidateAttachment/{ValidateAttachmentCommand.cs, ValidateAttachmentCommandHandler.cs, ValidateAttachmentResult.cs, AttachmentValidationStatus.cs}`; Infrastructure `Antivirus/{IcapScannerOptions.cs, IcapAntivirusScanner.cs}` et `DependencyInjection.cs` pour enregistrer l’adaptateur. La policy constitue l’unique contrat de limites de cette tranche; le scanner reste indépendant d’ICAP côté Application.
- **Tests :** tests handler dans `Misa.PortailAnonyme.Application.Tests`; tests du protocole ICAP avec serveur local simulé et tests d’intégration réels opt-in dans `Misa.PortailAnonyme.Web.Tests`. Les tests réels utilisent `MISA_ICAP_INTEGRATION_TESTS=1` et `MISA_ICAP_TEST_ENVIRONMENT=non-production`; ils lisent `MISA_ICAP_TEST_HOST`, `MISA_ICAP_TEST_PORT` et `MISA_ICAP_TEST_SERVICE_PATH` depuis l’environnement. `MISA_ICAP_TEST_TIMEOUT_SECONDS` est facultatif (15 secondes par défaut). Le test EICAR est construit en mémoire. Aucun projet ou fichier de configuration n’est ajouté ou modifié.
- **Entrées :** AC-018 à AC-027 et mapping cible ICAP approuvé par l’utilisateur; la conformité du service concret reste à confirmer par son propriétaire. Aucun secret ni paramètre réel n’est inscrit dans le dépôt.
- **Résultat attendu :** validation par fichier réutilisable, seul verdict propre accepté, réponses infectées/indisponibles distinctes, annulation et timeout couverts; aucun état, stockage ou intégration formulaire/API.
- **Validation :** tests unitaires Application; serveur ICAP local simulé pour le protocole; test d’intégration réel uniquement après approbation sécurité/exploitation et fourniture du contrat ICAP.
- **Propriétaire :** responsables Application/Infrastructure et sécurité à désigner.
- **État d’exécution :** En cours — contrat Application, adaptateur ICAP, binding DI de `Antivirus:Icap` et tests simulés présents; 11 tests Application et 31 tests ICAP simulés réussis après compilation fraîche. Deux tests d’intégration réels sont compilés et ignorés par défaut. Aucun paramètre réel n’a été inscrit; la conformité du service reste à valider.
- **Validation de cadrage :** Validée par le recadrage utilisateur du 2026-12-09 et l’approbation du mapping cible : validation du fichier uniquement; tests dédiés permis; Web de production, stockage et contexte exclus. L’approbation du mapping cible ne constitue pas une preuve de conformité du fournisseur.
- **Preuve :** P-15 pour Application; P-18 pour les premiers tests simulés; P-19 pour le garde opt-in; P-20 pour le binding DI et les tests ICAP actualisés.

## 11. Checkpoint

- **Phase courante :** Verify — Application et adaptateur vérifiés par tests; tests ICAP réels opt-in disponibles, mais aucun service réel n’a été appelé.
- **Faits confirmés :** le code actuel prévoit 5 fichiers et 50 MiB par fichier; le legacy appelle un helper antivirus avant ses autres contrôles puis conserve un fichier accepté dans le contexte; l’adaptateur ICAP, son binding DI à `Antivirus:Icap`, ses tests simulés et les tests d’intégration opt-in sont présents; aucune valeur ICAP réelle n’est versionnée; le bridge `EnvoiDemandeAnonymeWcf` transmet des références sans contenu et est limité à 4 MiB; la route API accepte des références client non vérifiées.
- **Décisions requises avant activation réelle :** confirmer le service et son environnement non-production, sa conformité au mapping projet approuvé, les réponses d’erreur/timeout et la taille maximale supportée; autoriser le test réel avec EICAR selon les responsables sécurité/exploitation. Les questions de contexte, Ultime, WCF et rétention appartiennent à la story ultérieure.
- **Prochain pas :** après confirmation et autorisation, définir localement les variables d’environnement attendues et exécuter `IcapAntivirusScannerIntegrationTests` seul; ne pas activer les mappings en production avant preuve de conformité. Les tests simulés ne prouvent pas la conformité du scanner réel.

## 12. Extension documentaire — règles de nom et messages (2026-12-09)

### 12.1. Autorisation, tranches et constats

**Mode complet, phase Specify/Plan.** L’autorisation humaine explicite « ok, approuvée », après proposition d’activités règles/messages, couvre uniquement la documentation dans les quatre fichiers existants de ce paquet. L’intention précisée par le principal est une mise à jour documentaire seulement, avec implémentation ultérieure. Elle n’approuve ni une liste de caractères inconnue, ni des textes inventés, ni la publication du catalogue reftext, ni du code. Preuve : P-24 dans [traceability.md](traceability.md).

TASK-20261209-07 reste sans Web et sans contrôle du nom ajouté rétroactivement. Les nouveaux critères ci-dessous et les futurs travaux Web sont **planifiés**, sans extension rétroactive de TASK-07 ou de DOC-AC-004. Le scanner ne change pas. Les cartes détaillées TASK-20261209-08 à TASK-20261209-11 figurent uniquement dans [tasks.md](tasks.md) : cadrage documentaire, Application, correspondance Web/localisation, puis raccordement différé du formulaire. Le cadrage documentaire de TASK-08 reste validé; son exécution est désormais **En cours — arbitrages partiellement obtenus** par l’autorisation exacte « ok » du 2026-12-09 (P-25). TASK-09 à TASK-11 restent À faire avec cadrage À valider et sans autorisation de code.

Constats statiques vérifiés dans la conversation et transmis pour capitalisation, sans nouvelle lecture applicative ni exécution dans cette intervention :

- `ValidateDocuments` contrôle localement 5 fichiers, 50 MiB et les extensions, puis ajoute inconditionnellement `PiecesJointesIndisponibles`; aucun appel à `ValidateAttachmentCommand` n’est raccordé.
- Les messages passent par `ITranslator.T` avant `ModelState`; la vue transmet ensuite `error.ErrorMessage` au TagHelper `misa-ref-texte`, qui traduit de nouveau. La double traduction est réelle; son effet visuel n’est pas établi.
- `ValidateAttachmentResult` contient actuellement un unique `Status` parmi `Empty`, `FileTooLarge`, `ExtensionNotAllowed`, `Accepted`, `Infected`, `ScannerUnavailable`, `UnknownVerdict`. Aucun contrôle du nom n’est présent. Le contrat futur de statut/paramètres pour les noms reste à cadrer, pas à présenter comme existant.
- Les derniers nombres historiques sont 11 tests Application et 31 tests ICAP simulés; aucune nouvelle exécution n’est annoncée. Les preuves antérieures, y compris leurs nombres à leur date, sont conservées.

### 12.2. Règles et invariants complémentaires planifiés

Toutes ces exigences restent **À valider** pour leur réalisation; la confirmation des textes fournis comme entrée n’est pas une approbation de publication.

#### Arbitrages confirmés le 2026-12-09 — décision actuelle

L’autorisation utilisateur exacte **« ok »** confirme uniquement le tableau recommandé suivant, consigné par [P-25](traceability.md#p-25). Elle autorise sa documentation dans les quatre fichiers existants, pas du code.

| ID | Décision approuvée | Liens de réalisation future |
| --- | --- | --- |
| ARB-001 | Toute occurrence de `..` dans le nom est refusée, quelle que soit sa position. | BR-014, AC-030 / SC-024 |
| ARB-002 | Ordre : contenu vide → caractères interdits → point initial → point final → `_` initial → `..` → taille → extension → antivirus. | BR-018, AC-035 / SC-029, AC-042 / SC-036 |
| ARB-003 | Première erreur par fichier seulement, mais validation des autres fichiers poursuivie. | BR-018, AC-035 / SC-029; TASK-09 par fichier, TASK-11 pour la poursuite du parcours |
| ARB-004 | Limite de 52 428 800 octets (50 Mio), avec libellé conforme à cette unité, pour le formulaire discuté uniquement; aucune valeur imposée à toutes les policies ou à tous les formulaires. | BR-002, AC-003 historiques; AC-036 / SC-030 actuels |
| ARB-005 | Indisponibilité antivirus : message distinct de l’infection, sans détails techniques. | AC-037 / SC-031; textes exacts toujours à valider |

**Non-décisions :** aucune liste de caractères interdits n’a été fournie; elle est inconnue, jamais assimilée à un ensemble vide, et bloque l’implémentation complète du nom. Les textes EN manquants, textes exacts de taille/erreurs, codes reftext réels et publication du catalogue, allowlist et stockage/cycle documentaire ne sont pas approuvés. ARB-001/002 lèvent la question de portée/priorité, pas ces blocages. Les formulations historiques BR-002 / AC-003 et les textes fournis sont conservés comme historique; les décisions actuelles ci-dessus prévalent pour la cible discutée.

| ID | Règle / invariant cible | Décision ou blocage |
| --- | --- | --- |
| BR-013 | Refuser un nom contenant des caractères interdits et utiliser MSG-001 avec le nom affiché et les caractères invalides nécessaires. | Liste EXACTE inconnue, bloquante; ne pas la déduire du système de fichiers ou du legacy. |
| BR-014 | Refuser toute occurrence de `..` dans le nom, quelle que soit sa position; correspondance documentaire MSG-002. | Portée confirmée le 2026-12-09 (ARB-001); priorité ARB-002. Le texte fourni « au milieu » reste historique, sa mise en conformité et la publication restent à valider. |
| BR-015 | Refuser un point `.` au début du nom avec MSG-003. | Priorité confirmée par ARB-002; réalisation non vérifiée. |
| BR-016 | Refuser un point `.` à la fin du nom avec MSG-004. | Priorité confirmée par ARB-002; réalisation non vérifiée. |
| BR-017 | Refuser un soulignement `_` au début du nom avec MSG-005. | Priorité confirmée par ARB-002; réalisation non vérifiée. |
| BR-018 | Contenu vide → caractères interdits → point initial → point final → `_` initial → `..` → taille → extension → antivirus; première erreur par fichier, sans interrompre la validation des autres fichiers. | Ordre et traitement multi-fichiers confirmés le 2026-12-09 (ARB-002/003); complète BR-011 sans réécrire la preuve historique. Liste interdite encore inconnue et bloquante, pas un ensemble vide. |
| BR-019 | Application retourne un statut structuré et seulement les paramètres neutres nécessaires; aucun texte localisé ni code reftext réel n’y est porté. | Contrat futur des refus de nom à définir; les sept statuts actuels ne suffisent pas à exprimer ces nouveaux refus. |
| BR-020 | Le Web assure la correspondance résultat → code reftext réel validé → `ITranslator` → interpolation des paramètres → `ModelState`, avec un seul passage de traduction et un rendu texte encodé. | Correspondance et publication reftext à valider; codes MSG-001 à MSG-007 documentaires uniquement. Ne pas retraduire le texte résolu dans `misa-ref-texte`. |
| BR-021 | N’utiliser que le nom affiché et les caractères invalides requis par les placeholders; jamais chemins, contenu ou hôte; ne pas journaliser les noms. Ne jamais exposer les détails ICAP. | Séparer paramètres d’affichage minimaux et diagnostic technique; revue/test à produire. |
| BR-022 | Un refus définitif n’est pas joint et ne bloque pas en soi l’envoi sans état transitoire (AC-015). `Accepted` signifie validation réussie, pas stockage, disponibilité ou rattachement. | Cycle des pièces à décider avant raccordement; une erreur permanente dans `ModelState` n’est pas le design final du refus définitif. |
| INV-008 | Un nom refusé ne provoque aucun appel scanner. | Preuve future Application; dépend des règles de nom approuvées. |
| INV-009 | Changer la langue ne change pas le statut ni les paramètres métier; la traduction reste au Web et le nom n’est jamais interprété comme du HTML. | Preuves FR/EN et encodage attendues. |
| INV-010 | Aucun retrait de `PiecesJointesIndisponibles` avant prise en charge complète des pièces; aucune pièce ne doit disparaître silencieusement lors d’une erreur ou d’une soumission. | Gate TASK-11 : décisions de cycle, conservation, rattachement et non-régression de la story. |

Cette extension n’ajoute pas de règles sur les noms réservés, les doubles extensions ou la signature du contenu. Les inconnues historiques sur la signature ne sont ni résolues ni incluses dans ces nouvelles tâches.

### 12.3. Catalogue fourni — codes logiques documentaires seulement

Les textes ci-dessous sont les entrées fournies, reproduites exactement. MSG-001 à MSG-007 ne sont **pas** des codes reftext réels. La publication, les correspondances et les traductions manquantes restent À valider.

| Code logique | Usage / paramètres | Français fourni exact | Anglais fourni exact ou statut |
| --- | --- | --- | --- |
| MSG-001 | Caractères interdits; `{0}` = nom affiché, `{1}` = caractères invalides nécessaires | Le fichier « {0} » est refusé car son nom contient un ou plusieurs caractères non autorisés : « {1} ». Veuillez renommer votre fichier. | File “{0}” is refused because its name contains one or more unauthorized characters: “{1}”. Please rename your file. |
| MSG-002 | Texte fourni historique « au milieu »; cible ARB-001 : toute occurrence de `..`; aucun paramètre. Mise en conformité FR/EN à valider avant publication. | Vous ne pouvez pas utiliser le caractère point consécutivement (..) au milieu d'un nom de fichier. | You cannot use the period character consecutively (..) in the middle of a file name. |
| MSG-003 | Point initial; aucun paramètre | Vous ne pouvez pas utiliser le caractère point au début d'un nom de fichier. | You cannot use the period character at the beginning of a file name. |
| MSG-004 | Point final; aucun paramètre | Vous ne pouvez pas utiliser le caractère point à la fin d'un nom de fichier. | You cannot use the period character at the end of a file name. |
| MSG-005 | Soulignement initial; aucun paramètre | Vous ne pouvez pas utiliser un caractère de soulignement (_) au début d'un nom de fichier. | You cannot use an underscore character (_) at the beginning of a file name. |
| MSG-006 | Extension refusée; `{0}` = nom affiché | Le fichier « {0} » n’a pas pu être téléversé, car son format n’est pas accepté. Veuillez choisir un autre format de fichier. | Non fourni — à valider. |
| MSG-007 | `Infected`; aucun paramètre | Le fichier ne peut pas être téléversé, car il a été détecté comme potentiellement dangereux. Veuillez choisir un autre fichier. | Non fourni — à valider. |

- **Taille :** réutiliser la référence existante `TailleMaximaleFichier` via `ITranslator`; textes FR/EN exacts non inspectés et à valider, sans inventer le texte. ARB-004 confirme 52 428 800 octets (50 Mio) et un libellé conforme pour le formulaire discuté seulement.
- **`Empty`, `ScannerUnavailable`, `UnknownVerdict` :** textes et correspondances à valider, aucun libellé inventé. ARB-005 confirme un message d’indisponibilité distinct de l’infection, sans détails techniques; le verdict inconnu reste distinct selon AC-037, sans texte nouvellement approuvé. Aucune précision ICAP ne doit devenir un message utilisateur.
- **`Accepted` :** validation seulement; ne produit pas une preuve de dépôt. Les seuls paramètres de nom prévus sont ceux requis par MSG-001 et MSG-006; pas de chemins, contenu ou hôte, pas de journalisation des noms. L’interpolation précède le rendu texte encodé, sans HTML brut ni seconde traduction.

### 12.4. Scénarios complémentaires prévus

Tous les scénarios SC-023 à SC-036 sont **À valider**; preuves attendues, non exécutées.

| ID | Given / When / Then |
| --- | --- |
| SC-023 | Given un nom contenant un caractère de la liste métier exacte approuvée, When Application valide, Then refus structuré associé à MSG-001, paramètres minimaux corrects et aucun appel scanner. Jeux négatifs et positifs dépendants de cette liste. |
| SC-024 | Given un nom contenant `..` à toute position, When il est validé, Then refus sans scan selon ARB-001/002 : première erreur de priorité supérieure le cas échéant, sinon refus associé à MSG-002; couvrir milieu, début, fin et chevauchements. Texte MSG-002 à mettre en conformité avant publication. |
| SC-025 | Given un nom commençant par `.`, When il est validé, Then refus associé à MSG-003 sans scan. |
| SC-026 | Given un nom finissant par `.`, When il est validé, Then refus associé à MSG-004 sans scan. |
| SC-027 | Given un nom commençant par `_`, When il est validé, Then refus associé à MSG-005 sans scan. |
| SC-028 | Given un nom conforme (notamment point d’extension usuel ou soulignement interne, sous règles approuvées) et un contenu/taille/extension conformes, When le scanner répond propre, Then `Accepted`; la règle de nom n’interdit pas implicitement ces cas positifs et n’effectue aucun stockage. |
| SC-029 | Given plusieurs défauts par fichier et plusieurs fichiers, When la validation est répétée, Then seule la première erreur de chaque fichier est retournée dans l’ordre contenu vide → caractères interdits → point initial → point final → `_` initial → `..` → taille → extension → antivirus, et les autres fichiers continuent d’être validés (ARB-002/003). Liste interdite encore bloquante pour les assertions complètes. |
| SC-030 | Given une taille à 52 428 799, 52 428 800 ou 52 428 801 octets pour le formulaire discuté, ou une extension permise/interdite, When les règles précédentes sont satisfaites, Then les deux premières tailles poursuivent les contrôles et la troisième est refusée avant scan; Web réutilise `TailleMaximaleFichier` avec libellé conforme à 50 Mio, ou MSG-006 pour l’extension. ARB-004 n’impose aucune valeur aux autres policies/formulaires; allowlist et textes exacts FR/EN restent à valider. |
| SC-031 | Given des résultats `Infected`, `ScannerUnavailable` et `UnknownVerdict`, When Web prépare le message, Then ils restent distincts sans détails techniques; ARB-005 confirme notamment indisponibilité distincte de l’infection. Seul `Infected` utilise MSG-007, aucun des trois ne vaut acceptation; textes exacts toujours à valider. |
| SC-032 | Given chaque refus de nom, taille ou extension et les deux cultures FR/EN, When résultat → référence validée → traduction → paramètres → `ModelState` → rendu est appliqué, Then le texte et les placeholders correspondent au catalogue approuvé, avec une seule traduction. Couvrir aussi les textes de SC-031 après validation. |
| SC-033 | Given des paramètres synthétiques de noms/caractères contenant des séquences HTML hostiles, When les messages sont rendus, Then ces données restent du texte encodé, sans exécution, chemins, hôte, contenu ou nom dans les journaux. Tester le rendu même si le nom serait refusé en amont. |
| SC-034 | Given une pièce définitivement refusée et aucun traitement transitoire, When le formulaire est transmis, Then cette pièce n’est pas jointe et ne bloque pas en soi l’envoi (AC-015); ne pas figer une erreur permanente de `ModelState` comme solution finale. |
| SC-035 | Given des pièces déjà acceptées et une nouvelle pièce refusée, ou une erreur du formulaire/envoi, When le parcours reprend, Then les autres pièces et leurs références ne sont pas perdues; `Accepted` seul n’autorise pas à les déclarer stockées. Le garde d’indisponibilité reste tant que le cycle complet n’est pas pris en charge. |
| SC-036 | Given un contenu absent/vide, When la validation s’applique, Then `Empty` est la première erreur avant tout contrôle de nom (ARB-002), sans appel scanner; la validation des autres fichiers continue (ARB-003). Texte FR/EN à approuver. |

### 12.5. Critères d’acceptation complémentaires planifiés

Les preuves ci-dessous ne sont pas acquises. Tous les AC-029 à AC-042 restent **À valider**; ils n’étendent pas rétroactivement TASK-07 ni ses succès de tests.

| ID | Critère observable | Scénarios liés | Preuve attendue (non exécutée) | Statut |
| --- | --- | --- | --- | --- |
| AC-029 | La liste exacte approuvée produit le refus structuré de caractères interdits avec les paramètres MSG-001 requis seulement. | SC-023 | Décision métier sur la liste, tests de chaque caractère et contre-exemples permis. | À valider |
| AC-030 | Toute occurrence de `..` dans le nom est refusée, avec première erreur selon ARB-002. | SC-024 | ARB-001 confirmée le 2026-12-09 (P-25); tests milieu/frontières/chevauchements et texte MSG-002 conforme à valider. | Décision confirmée; réalisation à valider |
| AC-031 | Un point initial est refusé avec correspondance MSG-003. | SC-025 | Tests Application et correspondance Web. | À valider |
| AC-032 | Un point final est refusé avec correspondance MSG-004. | SC-026 | Tests Application et correspondance Web. | À valider |
| AC-033 | Un soulignement initial est refusé avec correspondance MSG-005. | SC-027 | Tests Application et correspondance Web. | À valider |
| AC-034 | Un nom invalide n’appelle jamais le scanner; un nom conforme laisse poursuivre taille, extension et scan sans stockage implicite. | SC-023 à SC-028 | Tests positifs/négatifs et vérification des appels scanner. | À valider |
| AC-035 | La première erreur par fichier respecte l’ordre exact BR-018 / ARB-002; la validation des autres fichiers continue (ARB-003). | SC-029 | Décisions confirmées le 2026-12-09 (P-25); tests défauts multiples et poursuite multi-fichiers non exécutés. Liste interdite requise pour la couverture complète. | Décisions confirmées; réalisation à valider |
| AC-036 | Pour le formulaire discuté, maximum de 52 428 800 octets (50 Mio) et libellé conforme; les extensions restent soumises à l’allowlist à valider. Le Web réutilise la référence de taille existante ou MSG-006 avec le bon nom. Aucune valeur imposée aux autres policies/formulaires. | SC-030 | ARB-004 confirmée le 2026-12-09 (P-25); tests à 52 428 799 / 52 428 800 / 52 428 801 octets, formats et textes FR/EN à valider. | Unité/seuil confirmés; réalisation et catalogue à valider |
| AC-037 | Infection, scanner indisponible et verdict inconnu restent distincts sans détails techniques ni succès implicite; ARB-005 confirme le message d’indisponibilité distinct de l’infection. | SC-031 | P-25 pour cette distinction; textes exacts, correspondances et tests de chaque statut toujours à valider. | Distinction confirmée; textes et réalisation à valider |
| AC-038 | Application ne localise pas; Web traduit une seule fois les références réelles approuvées et interpole correctement les paramètres FR/EN avant `ModelState`. | SC-023 à SC-027, SC-030 à SC-032 | Tests Application neutre, correspondance, placeholders et rendu sans double traduction; catalogue publié à valider. | À valider |
| AC-039 | Les noms/caractères sont encodés comme texte; aucun chemin, contenu ou hôte n’est exposé et aucun nom n’est journalisé. | SC-033 | Tests de rendu hostile synthétique et contrôle des paramètres/journaux. | À valider |
| AC-040 | Le refus définitif n’est pas joint et ne bloque pas en soi une soumission sans état transitoire, conformément à AC-015. | SC-034 | Tests de soumission et distinction refus/traitement, sans erreur permanente bloquante comme design final. | À valider |
| AC-041 | Le raccordement n’entraîne aucune perte de pièce et ne retire le garde d’indisponibilité qu’après prise en charge complète; validation n’est pas stockage. | SC-028, SC-035 | Décision cycle complet, tests conservation/reprise/rattachement et non-régression de la story. | À valider |
| AC-042 | Un contenu absent/vide reste `Empty` sans scan et précède le nom (ARB-002); les autres fichiers sont validés (ARB-003). | SC-036, SC-029 | P-25 pour le rang; tests Application sans scan et correspondance FR/EN après validation des textes. | Rang confirmé; textes et réalisation à valider |

### 12.6. Checkpoint inline — futur lot règles/messages

- **Date / phase :** 2026-12-09 — mode complet, Specify/Plan; ce checkpoint concerne TASK-08 à TASK-11 et ne remplace pas l’historique de la tranche ICAP.
- **État :** documentation autorisée par « ok, approuvée » (P-24), puis arbitrages ARB-001 à ARB-005 confirmés par l’autorisation exacte « ok » du 2026-12-09 ([P-25](traceability.md#p-25)); aucune implémentation autorisée ou effectuée. TASK-08 **En cours — arbitrages partiellement obtenus**, cadrage documentaire Validée; TASK-09 à TASK-11 À faire, cadrage À valider. Les réalisations des nouveaux AC/SC restent À valider, pas les cinq décisions confirmées.
- **Routage transmis validé :** projet `scp-portail-anonyme`, base `knowledge-root` physique Gabriel.Knowledge, mémoire `projects/Scp.PortailAnonyme`; préfixe Phase02 le plus spécifique et référence de compatibilité `Scp.PortailAnonyme` confirmés par le principal; `memory_exclusions` vide. Pas de relecture globale ni d’accès applicatif pour ce lot.
- **Décisions acquises :** toute occurrence de `..` refusée; ordre exact BR-018, première erreur par fichier et poursuite des autres; 52 428 800 octets (50 Mio), libellé conforme pour le formulaire discuté seulement; message d’indisponibilité antivirus distinct de l’infection sans détails techniques (ARB-001 à ARB-005).
- **Prochains blocages :** liste EXACTE des caractères interdits non fournie, inconnue et bloquante pour l’implémentation complète du nom (jamais un ensemble vide); EN MSG-006/007, catalogue/correspondances reftext réelles et publication; mise en conformité du texte fourni MSG-002, textes `Empty`/indisponibilité/inconnu et taille FR/EN. Allowlist, terminalité des erreurs et cycle de conservation/rattachement pour TASK-11 restent à valider; stockage non approuvé. Les décisions non levées de TASK-03 et de la story restent bloquantes.
- **Preuves / validations :** P-24 = approbation documentaire et constats statiques transmis; P-25 = cinq arbitrages et autorisation documentaire actuelle, pas succès de tests. Nombres historiques conservés : 11 Application / 31 ICAP simulés; nouveaux tests prévus non exécutés. Relecture croisée et diagnostics des quatre documents uniquement pour ce lot.
- **Risques / exclusions :** ne pas confondre `Accepted` et dépôt, ni refus et blocage permanent; prévenir perte de pièces et double traduction. Aucun nouveau fichier, aucune modification code/configuration/scanner, aucun test/build/réseau; aucun accès aux configurations sensibles ou au legacy exclu.
- **Prochain pas / propriétaire :** produit fournit la liste exacte des caractères interdits; localisation fait valider les EN manquants, textes/correspondances et catalogue dans TASK-08, sans rouvrir les cinq arbitrages confirmés. Responsables Application/Web font ensuite valider les cadrages TASK-09/10 et demandent l’autorisation explicite de code sur un lot précis. TASK-11 attend aussi la décision de cycle complet. Aucune délégation d’implémentation ne découle de ce checkpoint.
