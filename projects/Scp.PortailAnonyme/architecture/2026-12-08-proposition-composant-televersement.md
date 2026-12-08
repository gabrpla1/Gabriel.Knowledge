# Proposition d’architecture — Composant réutilisable de téléversement de pièces jointes

| | |
| --- | --- |
| **Projet** | Scp.PortailAnonyme / Misa.PortailAnonyme |
| **Date** | 2026-12-08 |
| **Statut** | Proposition — décisions métier, sécurité et exploitation à valider |
| **Périmètre** | Formulaire d’information générale et réutilisation dans d’autres formulaires |
| **Spécification liée** | [SPEC-20261208-televersement-pieces-jointes](../specifications/SPEC-20261208-televersement-pieces-jointes/specification.md) |
| **Base de conception** | [Proposition antirobot des formulaires](2026-11-26-proposition-antirobot-formulaires.md) |

## Résumé de la recommandation

Proposer un composant commun qui téléverse les fichiers **un par un** vers un service serveur, puis les conserve temporairement dans une **quarantaine privée** jusqu’à la fin des validations et de l’analyse antivirus. Après acceptation, les documents doivent être déposés dans la voûte Ultime. Le composant ne les déclare « Disponibles » qu’après les contrôles requis et, selon la séquence proposée à valider, la confirmation du dépôt Ultime. La soumission finale ne transporte pas les octets : elle référence uniquement les pièces disponibles, rattachées à la session du formulaire et mappées vers les identifiants attendus par le WCF/CRM.

**Avis provisoire sur le bridge :** le projet possède déjà un adaptateur WCF pour la soumission finale CRM; il faut le réutiliser, pas en créer un second pour la même opération. En revanche, aucun service producteur de références documentaires ni aucun endpoint de téléversement opérationnel n’a été trouvé dans le code .NET ciblé. Un adaptateur documentaire distinct sera nécessaire si le service de contexte/document réutilisé est WCF; il ne faut pas présumer que ce service est WCF avant d’en obtenir le contrat. Si Ultime est le système documentaire de référence, l’adaptateur doit plutôt cibler le contrat Ultime approuvé.

Paramètres demandés pour le formulaire d’information générale : **5 fichiers maximum** et **50 Mo maximum par fichier**. Le code actuel calcule 50 × 1024 × 1024, soit 50 MiB (52 428 800 octets); l’unité exacte et le maximum agrégé doivent être confirmés. Un fichier `PendingScan`, refusé, expiré ou appartenant à une autre session ne doit jamais pouvoir être transmis.

> **Décision non prise :** le nom du produit antivirus, la durée de quarantaine, le seuil agrégé, les types permis et visualisables, le comportement si le scanner ou Ultime est indisponible, le contrat d’accusé de dépôt et de suppression Ultime, ainsi que le mécanisme de création du `ContexteDetail` restent à valider.

## 1. Sources consultées et limites

### Faits confirmés

- La page Razor Pages actuelle possède un formulaire `multipart/form-data` et un sélecteur multiple : [Index.cshtml](../../../../DPTI/Misa.Phase02/App/Demande/Web/PortailAnonyme/Misa.PortailAnonyme.Web/Pages/Formulaires/DemandeInformationGenerale/Etape1/Index.cshtml#L15) et [_Question.cshtml](../../../../DPTI/Misa.Phase02/App/Demande/Web/PortailAnonyme/Misa.PortailAnonyme.Web/Pages/Formulaires/DemandeInformationGenerale/Etape1/Partials/_Question.cshtml#L32).
- Le modèle contient `List<IFormFile> Documents`; le modèle de page prévoit cinq fichiers, 50 MiB par fichier et les extensions PDF, JPG/JPEG, PNG, DOC et DOCX : [DemandeInformationInputModel.cs](../../../../DPTI/Misa.Phase02/App/Demande/Web/PortailAnonyme/Misa.PortailAnonyme.Web/Pages/Formulaires/DemandeInformationGenerale/Etape1/Models/DemandeInformationInputModel.cs#L51) et [Index.cshtml.cs](../../../../DPTI/Misa.Phase02/App/Demande/Web/PortailAnonyme/Misa.PortailAnonyme.Web/Pages/Formulaires/DemandeInformationGenerale/Etape1/Index.cshtml.cs#L20).
- Le traitement actuel ajoute bien les erreurs de quantité, taille et extension; il ajoute aussi, **pour chaque fichier reçu**, l’erreur `PiecesJointesIndisponibles`. La page retourne donc avec une erreur pour les pièces, et l’objet `DemandeInformationGenerale` construit par `OnPostAsync` ne reprend pas `Input.Documents` : [Index.cshtml.cs](../../../../DPTI/Misa.Phase02/App/Demande/Web/PortailAnonyme/Misa.PortailAnonyme.Web/Pages/Formulaires/DemandeInformationGenerale/Etape1/Index.cshtml.cs#L45) et [Index.cshtml.cs](../../../../DPTI/Misa.Phase02/App/Demande/Web/PortailAnonyme/Misa.PortailAnonyme.Web/Pages/Formulaires/DemandeInformationGenerale/Etape1/Index.cshtml.cs#L78).
- Le domaine et le WCF échangent déjà une collection de métadonnées/références de pièces, pas le contenu brut : [DemandeInformationGenerale.cs](../../../../DPTI/Misa.Phase02/App/Demande/Web/PortailAnonyme/Misa.PortailAnonyme.Domain/DemandeInformationGenerale.cs) et [EnvoiDemandeAnonymeWcf.cs](../../../../DPTI/Misa.Phase02/App/Demande/Web/PortailAnonyme/Misa.PortailAnonyme.Infrastructure.Wcf/EnvoiDemandeAnonymeWcf.cs).
- Dans le legacy, le formulaire `InformationController` correspond au type `DEMINFOGEN` et hérite du contrôleur commun de pièces. Une réponse « Oui » à la question sur les pièces conduit à l’étape `PieceJustificative`; les pièces déjà ajoutées sont ensuite associées à la demande : [InformationController.vb](../../../../DPTI/Misa/Misa/App/Scp/Scp.PortailAnonyme/Scp.PortailAnonyme.Web/Controllers/InformationController.vb#L174), [InformationController.vb](../../../../DPTI/Misa/Misa/App/Scp/Scp.PortailAnonyme/Scp.PortailAnonyme.Web/Controllers/InformationController.vb#L218) et [InformationController.vb](../../../../DPTI/Misa/Misa/App/Scp/Scp.PortailAnonyme/Scp.PortailAnonyme.Web/Controllers/InformationController.vb#L259).

### Maquettes

La liste des maquettes contient un PDF et une image PNG. Le PDF n’a pas pu être rendu par les outils de lecture disponibles et VS Code signale la PNG comme ignorée par Copilot. La proposition ne prétend donc pas valider le placement ou le rendu visuel; l’image est référencée pour la revue humaine.

![Maquette de la demande d’information — référence visuelle à valider](../Maquettes/Demande-information-maquettes%20%281%29.png)

- [PDF des composants de la demande d’information](../Maquettes/demande-information-composants.pdf)
- [Image de maquette de la demande d’information](../Maquettes/Demande-information-maquettes%20%281%29.png)

## 2. Fonctionnement observé dans le formulaire legacy

### Parcours de la demande d’information générale

1. `InformationController` charge le type de demande `DEMINFOGEN` et affiche le formulaire `Identification`.
2. Si la personne répond qu’elle veut joindre des pièces, l’action conserve les données du formulaire en session et redirige vers l’étape commune `PieceJustificative`.
3. La vue partagée parcourt les groupes et emplacements de pièces fournis par les métadonnées CRM (`GroupePieceJustificative`, `NbrDocumentMin`/`NbrDocumentMax`). Le maximum est donc issu de la configuration métier CRM observée, et non d’une constante universelle de 5.
4. Chaque emplacement a un seul `<input type="file" multiple="false">`. Le script jQuery File Upload utilise `autoUpload: true` et soumet immédiatement le fichier sélectionné à l’action POST de téléversement : [_SectionTelechargement.ascx](../../../../DPTI/Misa/Misa/App/Scp/Scp.PortailAnonyme/Scp.PortailAnonyme.Web/Views/Shared/_SectionTelechargement.ascx#L31) et [AMF.SectionTelechargement.js](../../../../DPTI/Misa/Misa/App/Scp/Scp.PortailAnonyme/Scp.PortailAnonyme.Web/Scripts/AMF.SectionTelechargement.js#L34).
5. Le contrôleur récupère le fichier correspondant au nom `fileUpload{index}`, copie le flux complet dans un `Byte()`, valide le contenu puis, si les contrôles réussissent, associe le fichier à un contexte de détail. Les métadonnées restent dans la liste en session; la soumission finale appelle le service de réception avec les références de pièces.

```mermaid
sequenceDiagram
    autonumber
    actor Client
    participant UI as Vue legacy Information
    participant MVC as PieceJustificativeController
    participant AV as ValidationDocumentHelper externe
    participant CTX as GestionnaireContexte / contexte détail
    participant WCF as RéceptionDemandeAnonyme

    Client->>UI: Répond Oui aux pièces
    UI->>MVC: Redirection vers l’étape PieceJustificative
    Client->>UI: Sélectionne un fichier dans un emplacement
    UI->>MVC: POST AJAX immédiat, un fichier
    MVC->>MVC: Copie InputStream complet dans un Byte()
    MVC->>AV: ExecuterAntiVirus(nom, contenu, True)
    alt Le helper retourne Nothing
        MVC->>MVC: Vérifie nom, extension et taille
        MVC->>CTX: Ajoute contenu et métadonnées au contexte
        MVC-->>UI: Résultat Ok + affichage du nom
    else Le helper retourne un Message
        MVC-->>UI: Résultat Error + messages de validation
    end
    Client->>MVC: Transmet la demande
    MVC->>WCF: Demande avec références de pièces, pas les octets du navigateur
```

### Validation antivirus et stockage legacy

Le contrôleur commun applique l’ordre suivant dans `ValiderUpload` :

1. vérification du nom et de la présence du contenu;
2. appel à `Demandes.Mvc.Helper.ValidationDocumentHelper.ExecuterAntiVirus(nomFichier, contenu, True)`;
3. seulement si l’appel antivirus ne retourne pas de message, vérification du nom, de l’extension et de la taille à partir des règles/caches legacy;
4. détermination du type MIME à partir de l’extension autorisée, puis enregistrement des données dans le contexte de détail.

Sources : [action de téléversement](../../../../DPTI/Misa/Misa/App/Scp/Scp.PortailAnonyme/Scp.PortailAnonyme.Web/Controllers/PieceJustificativeController.vb#L142), [validation du téléversement](../../../../DPTI/Misa/Misa/App/Scp/Scp.PortailAnonyme/Scp.PortailAnonyme.Web/Controllers/PieceJustificativeController.vb#L323), [appel antivirus](../../../../DPTI/Misa/Misa/App/Scp/Scp.PortailAnonyme/Scp.PortailAnonyme.Web/Controllers/PieceJustificativeController.vb#L332), [enregistrement dans le contexte](../../../../DPTI/Misa/Misa/App/Scp/Scp.PortailAnonyme/Scp.PortailAnonyme.Web/Controllers/PieceJustificativeController.vb#L357) et [copie en mémoire du flux](../../../../DPTI/Misa/Misa/App/Scp/Scp.PortailAnonyme/Scp.PortailAnonyme.Web/Utilitaires/HelperExtension.vb#L33).

**Contrat observable de l’antivirus :** l’appel de `ValiderUpload` est `ValidationDocumentHelper.ExecuterAntiVirus(nomFichier, contenuFichier, True)` et retourne un `Commun.Base.Message`. L’appel est synchrone au niveau du contrôleur. Si le résultat est `Nothing`, le code poursuit avec les validations de nom, d’extension et de taille; si un message est retourné, il est ajouté au `ModelState` et la pièce est refusée. La signification du paramètre `True` n’est pas documentée par le code appelant. Voir [l’appel et son traitement](../../../../DPTI/Misa/Misa/App/Scp/Scp.PortailAnonyme/Scp.PortailAnonyme.Web/Controllers/PieceJustificativeController.vb#L323).

**Délais, erreurs et indisponibilité :** aucune durée maximale, aucun timeout, aucune annulation ni reprise n’est visible dans le code appelant. Aucun `Try/Catch` n’entoure l’appel dans `ValiderUpload`; une exception éventuelle n’a donc pas de traitement local distinct. Aucun état propre à l’indisponibilité du scanner n’est défini. Au niveau de l’application, seul un retour `Message` bloque explicitement la suite; un retour `Nothing` permet de continuer, sans prouver à lui seul que le moteur a effectué un scan propre. Le type de moteur, les codes/messages retournés et le comportement interne en cas de panne restent inconnus : la définition du helper n’est pas présente dans les sources legacy consultées.

Le contenu est entièrement converti en `Byte()` avant l’appel antivirus; la limite de taille est vérifiée après le scan et aucune vérification `ContentLength` préalable n’est observée dans l’action. Le scanner peut donc recevoir un contenu déjà matérialisé en mémoire et dont la taille n’a pas encore été contrôlée par cette validation applicative. Le comportement interne du helper et ses éventuelles protections restent à confirmer auprès du propriétaire de cette dépendance.

Le type MIME est choisi à partir de l’extension mise en correspondance dans le cache legacy, ce qui ne remplace pas une validation de signature/contenu. L’action `_Afficher` renvoie le document avec `Content-Disposition: inline`; le mécanisme exact de protection d’accès dépend du gestionnaire de contexte.

### Service de contexte/document et références legacy

Le point d’accès applicatif identifié est `GestionnaireContexteBase.ContexteService`, qui résout par injection `IContexteSaisieService`. En l’absence de contexte conservé dans la session, l’application crée un `ContexteSaisie` avec un `Guid.NewGuid()` puis appelle `IContexteSaisieService.Creer`; l’identifiant du contexte est ensuite repris dans `FormulaireRenseignement.IDContexte` avant l’envoi final. Voir [la résolution et la création du contexte](../../../../DPTI/Misa/Misa/App/Scp/Scp.PortailAnonyme/Scp.PortailAnonyme.Web/Helpers/GestionnaireContexteBase.vb#L44) et [l’initialisation](../../../../DPTI/Misa/Misa/App/Scp/Scp.PortailAnonyme/Scp.PortailAnonyme.Web/Helpers/GestionnaireContexteBase.vb#L102), ainsi que [l’affectation avant l’envoi](../../../../DPTI/Misa/Misa/App/Scp/Scp.PortailAnonyme/Scp.PortailAnonyme.Web/Controllers/InformationController.vb#L259).

Pour chaque emplacement, la vue partagée génère aussi un GUID de détail avec `Guid.NewGuid()` et le transmet comme `idcontextedetail`; le POST le lit comme `IdContexteDetail`. Après les validations, `GestionnaireContextePieceJustificative.AjouterPieceSaisieDetail` appelle `IContexteSaisieService.ModifierDetail` avec l’identifiant de contexte, le GUID de détail et le contenu du fichier, ainsi que son nom et son type MIME. Les mêmes gestionnaires appellent `ObtenirDetail` pour relire le contenu et `SupprimerDetail` pour le retirer. Voir [la génération côté vue](../../../../DPTI/Misa/Misa/App/Scp/Scp.PortailAnonyme/Scp.PortailAnonyme.Web/Views/Shared/_SectionTelechargement.ascx#L16), [l’écriture et la suppression du détail](../../../../DPTI/Misa/Misa/App/Scp/Scp.PortailAnonyme/Scp.PortailAnonyme.Web/Helpers/GestionnaireContextePieceJustificative.vb#L100) et [la lecture du détail](../../../../DPTI/Misa/Misa/App/Scp/Scp.PortailAnonyme/Scp.PortailAnonyme.Web/Helpers/GestionnaireContextePieceJustificative.vb#L35).

Ainsi, les GUID de contexte et de détail sont générés par l’application appelante; `IContexteSaisieService` les utilise pour créer ou modifier les objets de contexte/document, plutôt que de les générer dans les appels observés. La définition et l’implémentation DI de cette interface sont dans une dépendance hors des sources du dépôt legacy consulté : le backend de persistance, ses délais et son contrat d’erreur n’ont pas été vérifiés. Les autres champs du contrat cible (`IdUniquePiece`, `IdValidationFormulaireDivulgue`, `IdDocumentGid`) n’ont pas de producteur confirmé dans ce parcours legacy.

La vue utilise un emplacement distinct pour chaque pièce, ce qui explique le maximum dynamique CRM. Ce comportement ne doit pas être repris tel quel comme limite du nouveau composant : le nouveau besoin est cinq fichiers au total dans le formulaire d’information générale.

## 3. État du nouveau formulaire

| Élément | Comportement observé | Conséquence |
| --- | --- | --- |
| Formulaire | POST classique `multipart/form-data`. | Un envoi unique peut atteindre la limite du serveur avant que le code de page ne s’exécute. |
| Interface | Sélection multiple; `accept` affiche PDF/JPG/JPEG/PNG/DOC/DOCX. | `accept` est une indication navigateur, pas une barrière de sécurité. |
| Modèle | `List<IFormFile> Documents`. | Les fichiers sont liés au modèle de page; il faut évaluer le buffering ASP.NET Core et le stockage temporaire pour 5 × 50 MiB. |
| Règles page | Maximum 5; taille calculée en MiB; vérification d’extension. | Ces constantes sont propres à cette page et ne forment pas encore une politique commune. |
| Transmission | Le domaine a une liste de références, et le WCF mappe des identifiants de pièce. La page n’y transfère pas ses `IFormFile`. | Un composant réutilisable doit convertir le téléversement propre en référence de document compatible avec le contrat existant. |
| Disponibilité | `ValidateDocuments()` ajoute `PiecesJointesIndisponibles` pour chaque fichier. | Le parcours de fichiers est explicitement non disponible actuellement; le bouton d’ajout ne prouve pas une intégration backend opérationnelle. |
| Antivirus | Aucun appel de scanner n’a été trouvé dans le parcours Web ciblé. | Il faut définir une abstraction et l’intégration réelle avant d’accepter des pièces. |

## 4. Architecture cible proposée

### 4.1 Composant partagé

Créer un composant Razor partagé dans la zone déjà réservée aux composants partagés des formulaires, avec un module TypeScript commun. Il reçoit des paramètres déclaratifs de politique (limite de quantité, taille, types, textes et identifiant de formulaire), mais le serveur demeure la source de vérité et ne fait pas confiance aux attributs HTML ou aux données `data-*` du client.

L’interface affiche une liste de fichiers où chaque ligne comprend le nom d’affichage encodé, la taille, l’état, la progression et les actions accessibles adaptées à cet état. La sélection suivante ajoute un fichier sans effacer les précédents. À 5 pièces valides, le bouton « Ajouter des fichiers » est désactivé; le serveur reste l’autorité et refuse également tout dépassement. La réservation d’une place pendant un traitement est proposée pour éviter des téléversements concurrents qui dépasseraient la capacité; cette règle de comptage reste à confirmer.

### 4.2 Flux service/quarantaine

1. Le serveur établit un contexte de formulaire anonyme, protégé par antifalsification et par une autorisation temporaire liée à la session.
2. Le navigateur envoie chaque fichier dans sa propre requête; le serveur réserve une place parmi les cinq, impose les limites et écrit en flux vers un stockage temporaire privé.
3. Le serveur attribue un identifiant aléatoire, valide le nom d’affichage, l’extension et la signature/contenu, puis place le document en `Validation` ou `PendingScan`. Un fichier refusé est marqué comme erreur terminale, n’est pas joint et libère la place.
4. Un adaptateur `IAntivirusScanner` transmet le contenu de quarantaine au scanner approuvé. Si l’analyse est asynchrone, l’API retourne un état d’attente; un état inconnu ou indisponible ne signifie jamais « propre ».
5. Seul un résultat antivirus positif fait passer le document à `Clean`. Le contenu infecté est isolé puis supprimé ou conservé selon la procédure sécurité.
6. Après `Clean`, un adaptateur dépose le document dans Ultime. Jusqu’à la confirmation de stockage, le document demeure en traitement et ne peut pas être visualisé ou transmis. Si Ultime réalise lui-même l’analyse, son contrat doit fournir une preuve fiable de cette validation avant la disponibilité.
7. Après confirmation d’Ultime, le serveur passe le document à `Disponible` et associe la référence au formulaire. La visualisation et la suppression sont alors proposées via des opérations autorisées; la suppression doit aussi invalider la référence côté formulaire et suivre le contrat de rétention Ultime.
8. À la soumission finale, le serveur revérifie l’appartenance à la session, le statut `Disponible`, l’expiration, le nombre et l’absence de rejeu; seules les références nécessaires sont transmises au WCF. Aucun état transitoire ne peut être soumis; zéro pièce et des refus définitifs seuls n’empêchent pas la transmission.
9. Les téléversements abandonnés expirent selon la rétention approuvée; le traitement des documents déjà déposés dans Ultime suit son contrat de suppression/conservation.

```mermaid
flowchart LR
    A[Composant partagé<br/>sélection et liste] -->|POST fichier + antiforgery| B[Endpoint de téléversement]
    B --> C{Limites et validation serveur}
    C -->|quantité/taille/type invalides| D[Erreur expliquée]
    C -->|conforme| Q[Quarantaine privée<br/>nom de stockage aléatoire]
    Q --> S[Scanner antivirus]
    S -->|propre| CL[État Clean]
    S -->|infecté| RJ[Rejet + suppression/isolation]
    S -->|indisponible| ER[État ScanUnavailable<br/>reste en quarantaine]
    CL --> U[Déposer dans Ultime]
    U -->|confirmation| AV[État Disponible]
    U -->|échec ou attente| PU[État PendingUltime<br/>reste en quarantaine]
    PU -->|reprise réussie| AV
    PU -->|reprises épuisées ou expiration| UX[État UltimeUnavailable<br/>non joint, place libérée]
    UX --> UI3
    AV --> UI[UI : Visualiser / Supprimer]
    RJ --> UI2[UI : refus + sélection de remplacement]
    ER --> UI3[UI : réessayer ou recommencer]
    AV --> F[POST final : références opaques]
    F --> V{Session, statut, expiration<br/>et limites revérifiés}
    V -->|valide| M[Mapper vers références<br/>ContexteDetail / document]
    M --> W[Commande / réception WCF]
    V -->|invalide| E[Soumission refusée<br/>sans divulgation]
```

#### États proposés d’une pièce

La terminalité des états d’indisponibilité dépend de la décision Q5; la table ci-dessous est la proposition à valider.

| État | Signification | Occupe une place | Bloque la transmission | Terminal | Transitions sortantes |
| --- | --- | --- | --- | --- | --- |
| `Uploading` | Octets en cours de réception. | Oui | Oui | Non | `Validation`, `Rejected` (erreur de téléversement) |
| `Validation` | Contrôles serveur de taille, format et signature. | Oui | Oui | Non | `PendingScan`, `Rejected` |
| `PendingScan` | En quarantaine, analyse antivirus en cours. | Oui | Oui | Non | `Clean`, `Rejected`, `ScanUnavailable` |
| `ScanUnavailable` | Scanner indisponible ou résultat inconnu; reprises bornées. | Oui pendant les reprises | Oui pendant les reprises | Oui après épuisement (Q5) | `PendingScan` (reprise), `Rejected` |
| `Clean` | Scan propre, dépôt documentaire à lancer. | Oui | Oui | Non | `PendingUltime` |
| `PendingUltime` | Dépôt Ultime en cours ou en reprise. | Oui | Oui | Non | `Disponible`, `UltimeUnavailable` |
| `UltimeUnavailable` | Reprises épuisées ou expiration du dépôt. | Non | Non | Oui (Q5) | Aucune; l’utilisateur choisit un autre fichier |
| `Disponible` | Validé, propre et déposé; visualisable et supprimable. | Oui | Non | Non | `Deleted`, `Expired` |
| `Rejected` | Format, taille, contenu ou erreur définitive. | Non | Non | Oui | Aucune |
| `Deleted` | Retiré par l’utilisateur; référence invalidée. | Non | Non | Oui | Aucune |
| `Expired` | Session ou rétention expirée avant soumission. | Non | Non | Oui | Aucune |

### 4.3 Contrat HTTP indicatif

Les chemins ci-dessous sont illustratifs, pas une décision de routes.

| Opération | Résultat indicatif | Règles |
| --- | --- | --- |
| `POST` d’un fichier pour la session courante | `202 Accepted` pendant téléversement/validation/scan/dépôt Ultime; réponse d’acceptation finale seulement après les contrôles requis et l’accusé Ultime. | Une pièce par requête; réponse contenant un identifiant opaque et un état, jamais un chemin de stockage. |
| `GET` du statut d’une pièce | `200 OK`. | Vérifier le rattachement à la session; états indicatifs définis dans la table « États proposés d’une pièce » (section 4.2). |
| `GET` de visualisation | `200 OK` ou réponse de visionneuse. | Autoriser uniquement une pièce `Disponible`, liée à la session; la consultation ne modifie pas l’état ni les données du formulaire. Formats et méthode de rendu à valider. |
| `DELETE` d’une pièce | `204 No Content` ou réponse équivalente. | Retirer la pièce du formulaire et libérer une place; invalider la référence et appliquer le contrat de suppression/rétention Ultime. |
| Soumission finale du formulaire | Réponse habituelle du formulaire. | N’accepter que les références propres appartenant à cette session; rendre l’opération idempotente ou empêcher le double envoi. |

La soumission finale est refusée côté serveur tant qu’un fichier est en téléversement, validation, scan ou dépôt Ultime. En l’absence de traitement transitoire, elle reste possible sans fichier ou avec des fichiers disponibles seulement; un fichier définitivement refusé n’est jamais joint.

Réponses d’erreur à prévoir : limite dépassée, taille supérieure à 50 Mo, type non autorisé, fichier vide, identifiant hors session, session expirée, trop de requêtes, scanner indisponible et échec du dépôt Ultime. Le message identifie la pièce concernée, mais les détails d’une détection antivirus et les chemins physiques ne sont jamais renvoyés au navigateur. Les erreurs définitives n’occupent plus de place et ne bloquent pas une soumission sans autre traitement actif; une erreur temporaire conserve l’état bloquant jusqu’à résolution ou décision de terminalité.

## 5. Comportements UX recommandés

| État | Présentation proposée | Action disponible |
| --- | --- | --- |
| Aucun fichier | Bouton accessible « Ajouter des fichiers », formats et limites visibles avant sélection. | Ouvrir le sélecteur clavier/souris. |
| Capacité atteinte | Après 5 pièces valides, désactiver « Ajouter des fichiers »; aucun ajout n’est accepté côté serveur. | Supprimer une pièce disponible ou remplacer une pièce refusée; la réservation des places transitoires reste à valider. |
| Sélection invalide | Message explicite près du composant; les autres pièces acceptées restent présentes. | Sélectionner un autre fichier. |
| Téléversement | Nom du fichier, progression/indicateur de chargement et état textuel affichés. | Attendre ou réessayer selon l’état; « Transmettre » demeure désactivé. |
| Validation | État « Validation en cours »; fichier non visualisable et non transmissible. | Attendre sans perdre les champs ou les autres pièces. |
| Analyse antivirus | Texte « Analyse de sécurité en cours »; fichier non marqué disponible. | Attendre; « Transmettre » demeure désactivé. |
| Dépôt Ultime | État de dépôt en cours jusqu’à la confirmation du service. | Attendre; aucune visualisation ni soumission avant confirmation (séquence proposée à valider). |
| Disponible | Nom, taille, état « Disponible » et actions « Visualiser »/« Supprimer ». | Consulter sans changer l’état ou supprimer et libérer une place. |
| Refus ou erreur définitive | Le fichier concerné et un message explicite sont affichés; il n’est pas compté comme pièce jointe valide. Aucun détail interne de détection n’est exposé. | Choisir un autre fichier; la transmission reste possible si aucun autre traitement n’est en cours. |
| Scanner ou Ultime indisponible | Aucun état « Disponible »; afficher une erreur compréhensible et distinguer l’attente/réessai d’un refus définitif. | Réessayer ou recommencer selon la politique qui reste à valider. |
| Transmission | Désactiver le bouton pendant tout état transitoire et laisser transmettre lorsqu’il n’y a aucun traitement, y compris sans pièce ou après des refus définitifs. | Le serveur applique les mêmes gardes; joindre seulement les pièces disponibles. |

Pratiques d’accessibilité : label explicite et instructions liées au champ, navigation clavier, progression avec nom accessible et valeur, annonces `aria-live`/`role="status"`, erreurs annoncées et identifiables autrement que par la couleur, focus dirigé vers le résumé d’erreurs. La revue de la maquette doit confirmer ces éléments et les textes FR/EN.

## 6. Sécurité, antivirus et cycle de vie

### Contrôles en profondeur

- Appliquer le maximum 5 et la taille par fichier sur le serveur avant copie coûteuse; ajouter une limite agrégée/par session et des quotas de concurrence afin de protéger disque, CPU et scanner.
- Restreindre les extensions au strict besoin métier. Le `Content-Type` fourni par le navigateur n’est pas fiable; combiner allowlist, signature et validation adaptée au format. Une signature seule n’est pas suffisante.
- Générer un identifiant/nom de stockage aléatoire; conserver le nom original seulement comme donnée d’affichage validée et encodée. Ne jamais utiliser un nom fourni par le client pour construire un chemin.
- Écrire en flux plutôt que de convertir le fichier complet en `byte[]` ou de le garder en mémoire. Utiliser une zone dédiée, hors racine Web, sans droit d’exécution, avec permissions minimales; vérifier également les quotas du disque temporaire.
- Ne pas rendre les fichiers accessibles avant `Clean` et la disponibilité confirmée. Aucun accès public direct au stockage; l’action « Visualiser » passe par un handler autorisé et lié à la session, sans modifier l’état du formulaire. Valider le type et utiliser une visionneuse sûre; les formats non visualisables en ligne doivent avoir un comportement de repli défini. Appliquer `X-Content-Type-Options: nosniff` et une politique de rendu/téléchargement qui n’exécute pas de contenu actif.
- Protéger les endpoints par antifalsification, contrôle de session, identifiants opaques, durée de vie courte, limites de débit et preuve antirobot appropriée au flux.
- Enregistrer des événements d’audit minimaux (identifiant de corrélation, statut, durée, taille agrégée si nécessaire), sans contenu, jeton, nom de fichier ou donnée personnelle inutile.
- Nettoyer automatiquement les fichiers abandonnés et les objets de quarantaine selon une durée de conservation décidée par sécurité/juridique/exploitation.
- Pour les DOC/DOCX/PDF conservés ou retraités, évaluer la désinfection de contenu (CDR) et la sécurité des parseurs; l’antivirus seul ne garantit pas l’innocuité d’un fichier.

### Politique de panne du scanner

Recommandation : **fail-closed**. Une indisponibilité, un timeout, un résultat inconnu ou un format non analysable ne fait pas passer le document à `Clean`. Conserver temporairement en quarantaine avec nombre de reprises et expiration bornés, ou supprimer et demander un nouvel envoi. Le formulaire doit distinguer « rejeté » d’« analyse impossible » sans divulguer les détails internes. Les responsables doivent valider le délai de reprise et le message de support.

### Limites HTTP à vérifier

Avec 5 fichiers de 50 MiB, le maximum théorique de contenu est environ 250 MiB par formulaire, avant les champs et l’encapsulation multipart. Une requête groupée de cette taille peut dépasser des limites ASP.NET Core/IIS/proxy; même une requête individuelle de 50 MiB peut excéder des valeurs par défaut. Les limites doivent être cohérentes entre navigateur, proxy/répartiteur, IIS ou Kestrel, limites multipart, application et stockage. Cette proposition ne modifie aucun fichier de configuration; l’exploitation doit confirmer les limites avant la mise en service. Les téléversements individuels réduisent la taille d’une requête et améliorent la reprise, mais ne suppriment pas ces exigences.

## 7. Intégration avec l’antirobot et le WCF

### Antirobot

La proposition antirobot existante s’appuie sur Turnstile et précise qu’un jeton est à usage unique et valable 300 secondes. Un même jeton ne peut donc pas simplement être réutilisé pour chacun des cinq POST de fichiers. Proposition à valider : établir un contexte de formulaire protégé, valider le jeton selon le contrat antirobot décidé, puis délivrer une autorisation serveur courte et limitée à ce formulaire pour les requêtes de téléversement. Chaque requête conserve antifalsification, quota et contrôle de session; la soumission finale revérifie les pièces propres. Les seuils de limitation et le point exact de validation antirobot restent alignés sur les décisions de la proposition existante.

### Chaîne de soumission actuelle dans .NET

Deux parcours distincts sont visibles dans le code ciblé; aucun ne téléverse actuellement les octets vers un service de documents :

1. **Formulaire Razor Pages :** le modèle lie les fichiers à `List<IFormFile> Documents`. `OnPostAsync` appelle `ValidateDocuments`; pour chaque fichier, cette méthode ajoute l’erreur `PiecesJointesIndisponibles`. Si la validation échoue, l’envoi s’arrête. Si aucun fichier n’est fourni, la page construit une demande sans pièce et l’envoie. Le `DemandeInformationGenerale` construit par cette page ne reprend ni les `IFormFile`, ni les références de pièce, ni les identifiants de contexte. Voir [le modèle d’entrée](../../../../DPTI/Misa.Phase02/App/Demande/Web/PortailAnonyme/Misa.PortailAnonyme.Web/Pages/Formulaires/DemandeInformationGenerale/Etape1/Models/DemandeInformationInputModel.cs#L51) et [le traitement de la page](../../../../DPTI/Misa.Phase02/App/Demande/Web/PortailAnonyme/Misa.PortailAnonyme.Web/Pages/Formulaires/DemandeInformationGenerale/Etape1/Index.cshtml.cs#L43-L107).
2. **Route API de soumission :** `POST /api/demandes-anonymes` reçoit `EnvoyerDemandeInformationGeneraleRequest`, puis `ToCommand()` copie les champs de demande, les références de pièces et `IdContexte`/`IdContexteDetailXml` dans le domaine. `PieceJustificativeRequest` contient des identifiants, un mode, un chemin et un identifiant GID, mais pas de contenu binaire. Le filtre vérifie la forme des données et certaines plages; dans le parcours inspecté, aucun appel serveur ne vérifie que les références existent, sont propres ou appartiennent à la session/formulaire avant l’envoi. Voir [la route](../../../../DPTI/Misa.Phase02/App/Demande/Web/PortailAnonyme/Misa.PortailAnonyme.Web/Endpoints/DemandeInformationGenerale/DemandeInformationGeneraleEndpoints.cs#L7-L21), [le DTO de soumission](../../../../DPTI/Misa.Phase02/App/Demande/Web/PortailAnonyme/Misa.PortailAnonyme.Web/Endpoints/DemandeInformationGenerale/EnvoyerDemandeInformationGeneraleRequest.cs#L18-L59), [le DTO de pièce](../../../../DPTI/Misa.Phase02/App/Demande/Web/PortailAnonyme/Misa.PortailAnonyme.Web/Endpoints/DemandeInformationGenerale/PieceJustificativeRequest.cs#L8-L30) et [le filtre](../../../../DPTI/Misa.Phase02/App/Demande/Web/PortailAnonyme/Misa.PortailAnonyme.Web/Endpoints/DemandeInformationGenerale/ValidateEnvoyerDemandeInformationGeneraleRequestFilter.cs).

La route API transforme ensuite la demande en commande MediatR; son handler appelle `IEnvoiDemandeInformationGenerale.EnvoyerAsync`. L’implémentation `EnvoiDemandeAnonymeWcf` construit `ExecuterRequest`, appelle `IReceptionDemandeAnonyme.ExecuterAsync`, puis retourne le numéro de demande CRM. Cette interface et cet adaptateur forment le **bridge existant de réception finale**, pas un service de téléversement : [le handler](../../../../DPTI/Misa.Phase02/App/Demande/Web/PortailAnonyme/Misa.PortailAnonyme.Application/Demandes/EnvoyerDemandeInformationGeneraleCommand/EnvoyerDemandeInformationGeneraleCommandHandler.cs#L13-L31), [le port domaine](../../../../DPTI/Misa.Phase02/App/Demande/Web/PortailAnonyme/Misa.PortailAnonyme.Domain/IEnvoiDemandeInformationGenerale.cs), [l’adaptateur WCF](../../../../DPTI/Misa.Phase02/App/Demande/Web/PortailAnonyme/Misa.PortailAnonyme.Infrastructure.Wcf/EnvoiDemandeAnonymeWcf.cs#L6-L65) et [le contrat `Executer`](../../../../DPTI/Misa.Phase02/App/Demande/Web/PortailAnonyme/Misa.PortailAnonyme.Infrastructure.Wcf/Connected%20Services/Crm.Demandes.Anonyme.Services/Reference.cs#L5821-L5829).

### Données de contexte et champs transmis au WCF

| Niveau | Champ .NET | Champ WCF mappé | Constat sur son origine ou sa sémantique |
| --- | --- | --- | --- |
| Demande | `IdContexte` | `IDContexte` | Le legacy génère le GUID du contexte avant de le créer via `IContexteSaisieService.Creer`; aucun producteur correspondant n’est présent dans le code .NET ciblé. |
| Demande | `IdContexteDetailXml` | `IDContexteDetailXml` | Champ distinct de l’identifiant du détail de fichier; son producteur n’est pas confirmé pour le nouveau parcours. |
| Pièce | `IdContexteDetail` | `IDContexteDetail` | Le legacy génère un GUID par emplacement, puis passe ce GUID au service de contexte avec le contenu. |
| Pièce | `ModeTransmission` | `ModeTransmission` | Cast vers l’énumération du contrat généré; la signification métier des valeurs n’est pas confirmée par le code appelant. |
| Pièce | `IdUniquePiece` | `IdUniquePiece` | Champ copié; producteur et règles d’attribution inconnus dans le dépôt .NET. |
| Pièce | `IdValidationFormulaireDivulgue` | `IdValidationFormulaireDivulgue` | Champ copié; rôle et producteur restent à confirmer par le propriétaire CRM. |
| Pièce | `CheminFichier` | `CheminFichier` | Champ de référence copié; le code ne permet pas d’établir qu’il s’agit d’un chemin utilisable par le serveur CRM ni comment il est autorisé. |
| Pièce | `IdDocumentGid` | `IdDocumentGID` | Référence copiée; la relation exacte à Ultime/GID et son producteur restent à confirmer. |

Le contrat WCF généré contient aussi un modèle de base `Document` avec une propriété `Contenu` de type `byte[]`, héritée par `PieceJustificative`. Toutefois, `EnvoiDemandeAnonymeWcf.ToWcfModel(PieceJustificativeAnonyme)` n’affecte pas `Contenu`, `Url` ou `IDPieceJustificative`; il ne copie que les champs listés ci-dessus. La requête WCF construite par cet adaptateur ne transporte donc pas les octets des fichiers dans le code actuel, même si le contrat généré possède un champ binaire. La sémantique côté service de `CheminFichier` et `IdDocumentGID` n’est pas connue. Voir [le modèle WCF `Document`](../../../../DPTI/Misa.Phase02/App/Demande/Web/PortailAnonyme/Misa.PortailAnonyme.Infrastructure.Wcf/Connected%20Services/Crm.Demandes.Anonyme.Services/Reference.cs#L792-L827), [le modèle WCF de pièce](../../../../DPTI/Misa.Phase02/App/Demande/Web/PortailAnonyme/Misa.PortailAnonyme.Infrastructure.Wcf/Connected%20Services/Crm.Demandes.Anonyme.Services/Reference.cs#L875-L934) et [le mapping effectué](../../../../DPTI/Misa.Phase02/App/Demande/Web/PortailAnonyme/Misa.PortailAnonyme.Infrastructure.Wcf/EnvoiDemandeAnonymeWcf.cs#L31-L65).

Le client WCF est construit avec un `NetTcpBinding` dont les quotas visibles (`MaxBufferSize`, `MaxReceivedMessageSize` et `MaxStringContentLength`) valent 4 MiB. Cela n’établit pas à lui seul toutes les limites de requête du service, mais ne constitue certainement pas une preuve que le transport de pièces de 50 MiB est pris en charge; les valeurs ne doivent pas être augmentées pour contourner l’absence de service documentaire. Le token d’annulation est vérifié avant et après `ExecuterAsync`, mais n’est pas transmis à cet appel WCF. Les tests existants vérifient le sujet et l’indicateur de présence de pièces; ils ne couvrent pas le mapping des identifiants, le contenu binaire ni le contrat du service documentaire, et n’ont pas été exécutés dans cette analyse. Voir [l’enregistrement WCF et ses quotas](../../../../DPTI/Misa.Phase02/App/Demande/Web/PortailAnonyme/Misa.PortailAnonyme.Infrastructure.Wcf/DependencyInjection.cs#L10-L47) et [les tests du bridge actuel](../../../../DPTI/Misa.Phase02/App/Demande/Web/PortailAnonyme/Misa.PortailAnonyme.Infrastructure.Wcf.Tests/EnvoiDemandeAnonymeWcfTests.cs).

### Frontière entre le contexte legacy et la réception CRM

Dans le legacy, le contenu du fichier suit un chemin distinct de la demande finale : le contrôleur matérialise le flux en `Byte()`, applique les validations et le scan, puis `GestionnaireContextePieceJustificative` appelle `IContexteSaisieService.ModifierDetail` avec l’identifiant de contexte, l’identifiant du détail et le contenu. Le gestionnaire peut aussi relire le contenu par `ObtenirDetail` et le supprimer par `SupprimerDetail`. À l’envoi final, le contrôleur transmet au service de réception les identifiants/références de contexte et les métadonnées des pièces, plutôt que de reprendre le flux HTTP d’origine. Les détails et limites observés sont décrits à la section 2.

Le service de contexte legacy et le service WCF `IReceptionDemandeAnonyme` ont donc des responsabilités distinctes dans le parcours observé. La présence de `IContexteSaisieService` ne prouve pas qu’il s’agit lui-même d’un service WCF : son implémentation et son mécanisme de transport sont externes aux sources consultées. De même, le dépôt final Ultime exigé par la story n’est pas prouvé comme étant équivalent au stockage temporaire du contexte legacy. Il faut éviter de conserver les mêmes octets dans deux systèmes sans décision explicite sur le système de référence, la rétention et la suppression.

### Recommandation sur la création d’un bridge

| Besoin | Proposition | Statut |
| --- | --- | --- |
| Envoyer la demande finale au CRM | Garder `IEnvoiDemandeInformationGenerale` et `EnvoiDemandeAnonymeWcf`; étendre uniquement le mapping si le contrat CRM validé l’exige. Ne pas créer un second adaptateur pour la même opération `Executer`. | Réutilisation recommandée; contrat des références à valider. |
| Stocker temporairement un détail dans le service de contexte legacy | Définir un port applicatif/documentaire distinct, par exemple `IContexteDocumentGateway`, qui accepte des métadonnées et un flux serveur contrôlé, puis retourne des références générées côté serveur. Si l’implémentation confirmée est WCF, son client dédié sera un adaptateur dans Infrastructure.Wcf. | Nouveau bridge WCF conditionnel au contrat; ne pas le coder avant de confirmer l’interface et le transport. |
| Déposer et conserver le document dans Ultime | Définir un adaptateur `IUltimeDocumentGateway` sur le protocole officiellement supporté par Ultime. Ne pas réutiliser `IContexteSaisieService` en parallèle, sauf exigence CRM prouvée et stratégie de cohérence/suppression définie. | Contrat Ultime et rôle du contexte à confirmer. |

Dans tous les cas, les types générés WCF restent confinés à Infrastructure; l’Application n’expose que des ports et des références internes. Le navigateur ne choisit pas les GUID CRM ni un chemin serveur. Le serveur crée et conserve l’association session/formulaire → document téléversé → identifiants du contexte/Ultime, vérifie le scan et l’état « Disponible », puis construit lui-même la liste de références transmise au bridge final.

```mermaid
sequenceDiagram
    autonumber
    actor U as Navigateur
    participant UP as Endpoint fichier à créer
    participant APP as Service de téléversement / quarantaine
    participant DOC as Passerelle documentaire à confirmer
    participant SCAN as Scanner approuvé
    participant FORM as Endpoint final + MediatR
    participant WCF as EnvoiDemandeAnonymeWcf existant
    participant CRM as IReceptionDemandeAnonyme

    U->>UP: POST d’un fichier + antifalsification
    UP->>APP: flux + contexte de session établi côté serveur
    APP->>SCAN: contenu quarantainé
    SCAN-->>APP: résultat positif
    APP->>DOC: enregistrer le document accepté
    DOC-->>APP: référence(s) documentaire(s) créée(s)
    APP-->>U: identifiant opaque et état Disponible
    U->>FORM: soumission du formulaire + identifiant opaque
    FORM->>APP: résoudre et vérifier session, état, scan et référence
    APP-->>FORM: métadonnées WCF fiables générées/récupérées côté serveur
    FORM->>WCF: commande finale avec références, sans octets du navigateur
    WCF->>CRM: ExecuterAsync(DemandeRenseignementFormulaire)
    CRM-->>WCF: NoDemande
    WCF-->>FORM: résultat de soumission
```

Cette séparation répond à la question du bridge : **pas de nouveau bridge pour la soumission finale; oui à un adaptateur documentaire séparé seulement si le service documentaire confirmé l’exige, et pas nécessairement WCF**. Avant de choisir, obtenir le contrat de `IContexteSaisieService` ou d’Ultime, identifier lequel produit réellement les références CRM, déterminer si le contenu est persistant dans le contexte ou Ultime, et confirmer les règles de lecture, suppression, expiration et échec. Ne pas accepter les identifiants soumis par le client simplement parce qu’ils figurent dans un DTO HTTP.

## 8. Options comparées

| Option | Avantage principal | Risque/limite | Avis |
| --- | --- | --- | --- |
| POST final multipart pour tout le formulaire | Architecture la plus simple à court terme. | Requête pouvant approcher 250 MiB, limites et buffering, reprise faible, analyse bloque la soumission et sélection perdue lors d’un échec. | Alternative seulement si les plafonds agrégés sont fortement réduits et les fichiers petits. |
| Téléversement par fichier vers quarantaine avec statut de scan | Progression et reprise par fichier; statut propre exploitable; cohérent avec le WCF qui reçoit des références. | Service d’état, rétention, nettoyage et scan à opérer. | **Recommandée sous réserve de validation des décisions ouvertes.** |
| Téléversement direct vers stockage objet | Évite de faire transiter le contenu par le processus Web. | Demande un stockage/identité/pipeline antivirus et une gestion de permission temporaire; la plateforme n’est pas confirmée. | À réévaluer si l’équipe plateforme confirme ce socle. |

## 9. Plan de validation avant développement

1. Confirmer Mo/MiB et si 250 MiB agrégés sont acceptables; définir les limites serveur/proxy avec l’exploitation.
2. Confirmer formats autorisés et besoins CDR avec le métier et la sécurité.
3. Obtenir auprès du propriétaire de `ValidationDocumentHelper` le produit antivirus utilisé, l’implémentation du helper, ses délais, ses erreurs et sa politique d’indisponibilité. Le contrat d’appel legacy (nom, contenu `Byte()`, paramètre `True`, retour `Commun.Base.Message`) est déjà documenté à la section 2.
4. Obtenir le contrat et l’implémentation consultable de `IContexteSaisieService`, confirmer son transport réel (WCF ou autre), ses opérations de création/écriture/lecture/suppression, ses limites et le propriétaire du service; préciser s’il s’agit d’un stockage temporaire distinct d’Ultime.
5. Faire confirmer par le propriétaire CRM le rôle de `IDContexte`, `IDContexteDetailXml`, `IDContexteDetail`, `ModeTransmission`, `IdUniquePiece`, `IdValidationFormulaireDivulgue`, `CheminFichier`, `IdDocumentGID` et `Document.Contenu`, ainsi que les champs que la réception CRM exige réellement. Identifier pour chacun le producteur serveur.
6. Valider la maquette, les textes FR/EN, le clavier/lecteur d’écran et le comportement si JavaScript est désactivé.
7. Concevoir les tests AC-001 à AC-017 : ajout un par un et 5/6; désactivation du bouton; taille égale à 50 Mo et limite + 1 octet; format interdit; progression de chaque état; blocage UI et serveur; propre/refusé/scanner indisponible; dépôt Ultime réussi/échoué; aperçu disponible seulement; suppression et place libérée; erreur identifiée/remplacement; transmission sans pièce, après refus et pendant un traitement; session expirée/croisée; double soumission et nettoyage TTL; mapping des références WCF sans contenu non prévu.
8. Valider l’intégration antirobot sans réutiliser un jeton Turnstile à usage unique.

Aucun build, test ou changement de code n’a été réalisé dans cette tâche de proposition.

## 10. Références

- **OWASP — File Upload Cheat Sheet** : allowlist minimale, validation du type/signature, noms générés, taille, stockage isolé, antivirus/sandbox, CSRF et défense en profondeur. <https://cheatsheetseries.owasp.org/cheatsheets/File_Upload_Cheat_Sheet.html>
- **Microsoft — Upload files in ASP.NET Core** : buffering `IFormFile`, streaming, quarantaine, scan antivirus, limites multipart et limites Kestrel/IIS. Consulté le 2026-12-08; l’URL version 8 redirige vers la documentation courante, donc confirmer les valeurs selon le runtime et l’hébergement réels. <https://learn.microsoft.com/en-us/aspnet/core/mvc/models/file-uploads?view=aspnetcore-8.0>
- **OWASP — Cross-Site Request Forgery Prevention Cheat Sheet** : protection des requêtes mutantes et gestion des tokens antifalsification. <https://cheatsheetseries.owasp.org/cheatsheets/Cross-Site_Request_Forgery_Prevention_Cheat_Sheet.html>
- **CWE-434 — Unrestricted Upload of File with Dangerous Type** : classification du risque de téléversement non restreint. <https://cwe.mitre.org/data/definitions/434.html>
- **W3C — WCAG 2.2, 4.1.3 Status Messages** : rendre les messages de progression et de résultat perceptibles par les technologies d’assistance. <https://www.w3.org/WAI/WCAG22/Understanding/status-messages.html>
- **Cloudflare Turnstile — Validation serveur** : référence à vérifier avec la configuration retenue; le document antirobot interne rappelle l’usage unique et l’expiration du jeton. <https://developers.cloudflare.com/turnstile/get-started/server-side-validation/>
- **Référence interne** : [proposition antirobot des formulaires](2026-11-26-proposition-antirobot-formulaires.md), notamment les scénarios d’attente, de refus et l’usage unique du jeton.

## 11. Décisions demandées

1. Confirmer la limite de 5, la réservation d’une place pendant le traitement et l’unité exacte des 50 Mo.
2. Confirmer le quota agrégé, les formats autorisés et les formats réellement visualisables.
3. Valider les transitions d’état, les erreurs définitives et la règle permettant de transmettre après refus.
4. Valider le scan en quarantaine, le statut `Clean`, les délais de reprise et la politique d’indisponibilité.
5. Obtenir le contrat Ultime : API, identifiant de document, accusé de dépôt, délais/erreurs, visualisation, suppression et rétention; décider si le dépôt est requis avant l’état « Disponible ».
6. Confirmer si le service de contexte/document est WCF et si ses références décrivent un objet déjà stocké; valider le mapping final au WCF CRM, y compris si `Document.Contenu` doit rester vide lorsque la référence GID/contexte est utilisée.
7. Valider la protection antirobot des endpoints de téléversement, les textes FR/EN et la maquette visuelle.
8. Autoriser séparément l’implémentation et les éventuels ajustements de limites d’hébergement après acceptation de la SPEC.

### Risques de sécurité identifiés lors de la validation

| ID | Constat | Risque | Recommandation |
| --- | --- | --- | --- |
| S1 | La route `POST /api/demandes-anonymes` accepte `IdContexte`, `IdContexteDetail`, `CheminFichier` et `IdDocumentGid` fournis par le client; aucune vérification d’appartenance ou d’état n’est visible dans le parcours inspecté. | Rattachement d’un document étranger (CWE-639); manipulation de chemin si le CRM exploite `CheminFichier` (CWE-73). | Confirmer l’exposition et la protection de la route (Q10). Dans la cible, le serveur résout ces valeurs à partir d’un identifiant opaque lié à la session. |
| S2 | Le trousseau Data Protection partagé est « À valider » selon le [guide Redis et sessions](GuideRedisEtSessionsPortailAnonyme.md). | Échec des jetons antifalsification des requêtes de fichiers avec plusieurs instances Web. | Valider le trousseau partagé avant d’activer le téléversement. |
| S3 | La quarantaine n’a pas d’emplacement physique défini. | Un disque local est inaccessible aux autres instances sans affinité de session. | Choisir un stockage privé partagé ou une affinité de session (Q17). |
| S4 | La session expire après 20 minutes d’inactivité par défaut; l’état du formulaire en session est « À implémenter ». | Session expirée pendant un téléversement ou un scan; fichiers orphelins. | Ne conserver en session que des métadonnées; aligner la rétention de la quarantaine et définir le comportement à l’expiration. |

### Registre des questions à clarifier

Les constats ci-dessous décrivent uniquement le code legacy consulté. « Partiel » signifie qu’un comportement est observé, mais qu’il ne tranche pas la règle cible ou qu’une dépendance externe reste inconnue. Le service de contexte legacy n’est pas identifié comme étant Ultime.

| ID | Question | Responsable | AC / éléments bloqués | Réponse / constat du legacy | Proposition par défaut |
| --- | --- | --- | --- | --- | --- |
| Q1 | « 50 Mo » = 50 000 000 ou 52 428 800 octets? | Produit | AC-003 | **Partiel :** une limite de taille est vérifiée à partir des règles/caches legacy; la valeur exacte et son unité ne sont pas établies. | 52 428 800 (valeur du code actuel), affiché « 50 Mo » |
| Q2 | Limite agrégée des 5 fichiers? | Produit, exploitation | AC-001 | **Partiel :** le legacy utilise des emplacements et un maximum configurés par le CRM (`NbrDocumentMax`); aucune limite agrégée du nouveau composant à cinq fichiers n’est établie. | 250 Mo sous réserve d’exploitation |
| Q3 | Un fichier en traitement réserve-t-il une place? | Produit | AC-001, AC-002 | **Non établi :** le legacy téléverse immédiatement un fichier par emplacement; aucune réservation atomique contre les ajouts concurrents n’a été observée. | Oui; libérée au refus définitif |
| Q4 | Formats autorisés et formats visualisables (DOC/DOCX)? | Produit, sécurité | AC-007, AC-009 | **Partiel :** l’extension est contrôlée selon les règles/caches legacy et le type MIME est dérivé de l’extension; la liste exacte des formats et les formats visualisables restent à confirmer. | PDF et images visualisables; DOC/DOCX en téléchargement |
| Q5 | Erreurs définitives ou temporaires (scanner, Ultime)? | Produit, sécurité | AC-015, SC-005 | **Partiel :** si le helper antivirus renvoie un `Message`, la pièce est refusée; s’il renvoie `Nothing`, le traitement continue. Aucune reprise Ultime n’est observée; voir aussi Q15 pour les pannes du scanner. | Temporaire avec reprises bornées, puis définitive |
| Q6 | Textes FR/EN, revue de la maquette, parcours sans JavaScript? | Produit, UX | SC-008, DOC-AC-003 | **Non établi :** l’analyse legacy ne tranche pas les textes, la maquette cible ni le besoin sans JavaScript. | Revue UX humaine |
| Q7 | Champs de pièce réellement exigés par la réception CRM et producteur de chacun? | Propriétaire CRM | INV-002, AC-017 | **Partiel :** l’application legacy génère les GUID du contexte et du détail, puis stocke le contenu via `IContexteSaisieService`. Le producteur des autres références (`IdUniquePiece`, `IdValidationFormulaireDivulgue`, `IdDocumentGid`) et la liste complète des champs exigés restent à confirmer. | — |
| Q8 | Valeur de `ModeTransmission` (`NonDefini`, `Papier`, `PapierAVenir`, `Electronique`) pour un téléversement? | Propriétaire CRM | INV-002 | **Non établi :** la sémantique métier de ces valeurs pour le nouveau téléversement n’est pas confirmée par le parcours legacy consulté. | `Electronique` (3), à confirmer |
| Q9 | `Document.Contenu` doit-il rester vide quand une référence est fournie? | Propriétaire CRM | INV-002 | **Partiel :** le legacy transmet des références de contexte et métadonnées à la soumission finale, plutôt que les octets du POST navigateur. Cela ne confirme ni la sémantique de `Document.Contenu` dans le contrat CRM actuel ni son usage avec Ultime. | Oui |
| Q10 | La route `/api/demandes-anonymes` est-elle publique, et qui l’appelle? | Propriétaire CRM, architecture | S1, INV-001 | **Non applicable au legacy :** cette question concerne la route API du nouveau portail; son exposition doit être vérifiée dans le parcours .NET. | — |
| Q11 | Contrat, transport, opérations, limites et propriétaire de `IContexteSaisieService`? | Propriétaire du service de contexte | Décision bridge | **Partiel :** le legacy appelle `Creer`, `ModifierDetail`, `ObtenirDetail` et `SupprimerDetail`. L’implémentation, le transport, les limites et le comportement de panne sont externes aux sources consultées. | — |
| Q12 | API Ultime : identifiant, accusé de dépôt, délais, erreurs, visualisation, suppression, rétention? | Propriétaire Ultime | AC-006, AC-008, AC-017 | **Non établi :** aucun contrat Ultime ni preuve que le service de contexte legacy soit Ultime n’a été trouvé. | — |
| Q13 | `IdDocumentGID` désigne-t-il le document Ultime? (déduction à partir des types `Gid.Voute.*` du contrat) | Propriétaires CRM et Ultime | INV-005 | **Non établi :** les types `Gid.Voute.*` du contrat sont un indice, pas une preuve de l’équivalence entre `IdDocumentGID` et une référence Ultime. | — |
| Q14 | Un seul système de référence pour le contenu (options U1 à U3 du brainstorm)? | Architecture | Décision bridge | **Non tranché :** le legacy stocke le détail via son service de contexte, mais son lien avec Ultime n’est pas établi. | U1 — Ultime seul |
| Q15 | Scanner approuvé : produit, mode synchrone/asynchrone, timeout, codes d’erreur, sort d’un fichier infecté? | Sécurité | AC-005, AC-016 | **Partiel :** l’appel legacy `ExecuterAntiVirus(nom, contenu, True)` est synchrone au niveau du contrôleur; `Message` refuse et `Nothing` poursuit. Aucun timeout, `Try/Catch` local, état d’indisponibilité ou produit antivirus n’est documenté; le sens du paramètre `True` reste inconnu. | Fail-closed |
| Q16 | Désinfection de contenu (CDR) pour PDF et Office? | Sécurité | BR-003 | **Non établi :** aucune politique CDR n’a été observée dans le parcours legacy consulté. | À évaluer |
| Q17 | Limites IIS/Kestrel/proxy, stockage de quarantaine, rétention, nombre d’instances? | Exploitation | AC-003, INV-003, S3 | **Partiel :** le legacy matérialise le fichier complet en `Byte()` avant le scan et vérifie la taille après l’appel antivirus. Les limites d’hébergement, la quarantaine cible, la rétention et le nombre d’instances ne sont pas établis. | — |
| Q18 | Protection antirobot des requêtes de fichiers sans réutiliser un jeton Turnstile à usage unique? | Sécurité, architecture | AC-001 | **Non établi :** le parcours legacy consulté ne tranche pas le mécanisme proposé pour les requêtes de téléversement protégées par Turnstile. | Autorisation serveur courte après validation Turnstile |

Le déroulement des ateliers et des gates est décrit dans le [plan de clarification et de réalisation](../plans/2026-12-08-plan-televersement-pieces-jointes.md).
