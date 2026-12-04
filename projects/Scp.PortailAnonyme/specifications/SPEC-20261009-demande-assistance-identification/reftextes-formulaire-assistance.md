# Reftextes — formulaire d'assistance (DemandeAssistance)

- **SPEC :** `SPEC-20261009-demande-assistance-identification`
- **Date de vérification :** 2026-11-03
- **Nature :** inventaire des identifiants de ressources (`L######`, `M######`) appelés par le code. Ce n'est pas une décision métier.
- **Statuts :** `Confirmé` = identifiant lu dans le code source; `À valider` = libellé français absent du dépôt (stocké en base ou dans la bibliothèque de ressources partagée).
- **Appels :** `Ressource.ObtenirTexte("<ID>")` dans les vues; `ObtenirTexte(...)` et `Commun.Ressources.ObtenirTexteCommun(...)` dans le contrôleur et les vues.

## Sources

| Rôle | Source |
| --- | --- |
| Contrôleur | [DemandeAssistanceController.vb](../../../../../Misa/Misa/App/Scp/Scp.PortailAnonyme/Scp.PortailAnonyme.Web/Controllers/DemandeAssistanceController.vb) |
| Constantes de messages | [Messages.vb](../../../../../Misa/Misa/App/Scp/Scp.PortailAnonyme/Scp.PortailAnonyme.Web/Helpers/Messages.vb) |
| Gabarit | [DemandeAssistance.Master](../../../../../Misa/Misa/App/Scp/Scp.PortailAnonyme/Scp.PortailAnonyme.Web/Views/Shared/DemandeAssistance.Master) |
| Utilitaire de traitement | [UtilisateurAnonyme.vb](../../../../../Misa/Misa/App/Scp/Scp.PortailAnonyme/Scp.PortailAnonyme.Web/Utilitaires/UtilisateurAnonyme.vb) |
| Vues | [Views/DemandeAssistance](../../../../../Misa/Misa/App/Scp/Scp.PortailAnonyme/Scp.PortailAnonyme.Web/Views/DemandeAssistance) |

Les fichiers exclus par le manifeste (`web.config`, `app.config`, `Parameters.xml`, `appsettings*.json`, `.env*`, `Secrets/**`, `Configuration/**`) n'ont pas été consultés. Les fichiers `bin/*.xml` ont été ignorés.

## 1. Gabarit partagé

| ID | Usage | Statut |
| --- | --- | --- |
| `L010679` | Titre H1 du formulaire (`DemandeAssistance.Master`); identifiant aussi passé comme texte de `Traitement` dans `UtilisateurAnonyme.vb` | Confirmé |
| `L011229` | Pied de page (copyright) | Confirmé |
| `L011230` | Pied de page (copyright, second élément) | Confirmé |
| `L012360` | Lien vers la politique de confidentialité | Confirmé |

## 2. Contrôleur — messages

| ID | Constante `Messages` | Usage dans `DemandeAssistanceController.vb` | Statut |
| --- | --- | --- | --- |
| `M003526` | `M009_CHAMP_REQUIS` | Champ requis (lignes 431 et 435), formaté par les libellés ci-dessous | Confirmé |
| `L011279` | (littéral) | Paramètre de `M003526`, clé `ResultatAttendu` (ligne 432) | Confirmé |
| `L010713` | (littéral) | Paramètre de `M003526`, clé `ResumeSituation` (ligne 436) | Confirmé |
| `L011271` | `M010_REPONSE_OBLIGATOIRE` | Consentement, clé `Consentement` (ligne 455) | Confirmé |
| `M000068` | `M002_CAPTCHA_NON_VALIDE` | Captcha, clé `ErrCaptcha` (ligne 491) | Confirmé |
| `M003620` | `M011_ERREUR_SOUMETTRE_DEMANDE` | Erreur de soumission, clé `SoumettreDemande` (ligne 496) | Confirmé |
| `M003532` | (littéral) | Message de retour avec numéro de demande, `String.Format` (ligne 545) | Confirmé |
| `M002807` | `M008_ERREUR_CREATION_DEMANDE` | Erreur de création, clé `ErrCreationDemande` (ligne 551) | Confirmé |

Résolution dynamique : les libellés des listes déroulantes (salutation, langue de communication, province, entités ciblées) passent par `ObtenirTexte(e.IDTexteValeur.Name)` dans `ObtenirListeDeroulante`. Les identifiants ne sont pas fixes dans le code.

Constantes de `Messages.vb` non appelées par ce contrôleur : `M002452` (`M001_TELEPHONE_NON_VALIDE`), `M002792` (`M003_PIECE_NON_VALIDE`), `L002154` (`M004_DEMANDE_NON_TRAITEE`), `L000376` (`M006_PIECE_NON_PRESENTE`), `M002276` (`M007_PIECE_NON_AJOUTEE`), `L000365` (`TITRE_SECTION_IDENTIFICATION`), `L001656` (`TITRE_SECTION_PIECE_JUSTIFICATIVE`). La constante `MESSAGE_NON_PERMIS` contient un texte français littéral, sans identifiant de ressource.

## 3. Vues — `Views/DemandeAssistance`

| Fichier | Identifiants `ObtenirTexte` |
| --- | --- |
| `Identification.aspx` | `L010707`, `L010713`, `L010772`, `L010774`, `L010776`, `L010763`, `L010703`, `L010705`, `L010741`, `L010821`, `L010829`, `L010817`, `L010737`, `L010819`, `L011082`, `L011003`, `L010997`, `L011001`, `L011013`, `L011027`, `L011086`, `L011650`, `L011651`, `L011652`, `L011698`, `L011699`, `L011704`, `L011705`, `L011706`, `L011707`, `M003519`, `L000342`, `L000343`, `L000951` |
| `_PartialIdentification.ascx` | `L010785`, `L010789` |
| `_PartialListeEntiteVisee.ascx` | `L010793` |
| `_PartialDemandeur.ascx`, `_PartialEntiteVisee.ascx`, `_PartialSituationSuite.ascx`, `_PartialRecapitulatif.ascx`, `_PartialPieceJustificative.ascx`, `_SoumettreDemande.ascx`, `_PartialConsentement.ascx` | `L010999` (message de focus d'erreurs, commun) |
| `_PartialSituation.ascx` | `L010833`, `L010715`, `L010717`, `L010705`, `L010703`, `L010997`, `L011005`, `L010825`, `L010827`, `L010819`, `M003513`, `M003521` |
| `_PartialSituationSuite.ascx` | `L011278`, `L011009`, `L011011` |
| `_PartialConsentement.ascx` | `L011084`, `L010735`, `L010760`, `L011080`, `L012367`, `M003523` |
| `_PartialPieceJustificative.ascx` | `L010797`, `M003517` |
| `_PartialGoupePieceJustificative.ascx` | `L000351` |
| `_PartialTelechargement.ascx` | `L000357`; `L994096` via `Commun.Ressources.ObtenirTexteCommun` |
| `_PartialLignePieceJustificative.ascx` | Dynamique : `ObtenirTexte(piece.IDTexteNom.Name)` |
| `_PartialRecapitulatif.ascx` | `L010785`, `L010791`, `L010687`, `L010787`, `L011037`, `L010745`, `L010793`, `L010756`, `L010721`, `L011039`, `L010758`, `L010795`, `L011279`, `L010774`, `L011070`, `L010735`, `L010760`, `L010797`, `L011072`, `L011015`, `L011017`, `L011019`, `L011021`, `L011259`, `L011260`, `M003523` |
| `Impression.aspx` | `L010943`, `L010945`, `L002209` |

## 4. Limites

- Les identifiants absents de l'export transmis restent `À valider`. Les identifiants de la section 5 ont été fournis depuis `amf_reftextes` (export CRM du 2026-11-03).
- Les textes générés par `LabelFor`, `ValidationMessageFor` et les métadonnées du modèle ne sont pas inventoriés.
- Les fichiers `bin/*.xml` ne sont pas une source de vérification.

## 5. Valeurs anglais / français (export `amf_reftextes`)

Source : export CRM `amf_reftextes` fourni le 2026-11-03. Statut : `Valeur fournie`. Les textes sont reproduits tels quels (balises HTML incluses).

| ID | Anglais (`amf_valeuranglais`) | Français (`amf_valeurfrancais`) |
| --- | --- | --- |
| L010679 | Make a complaint | Formuler une plainte |
| L010687 | Address | Adresse |
| L010703 | Next step | Étape suivante |
| L010705 | Return to previous step | Revenir à l’étape précédente |
| L010707 | Identification | Identification |
| L010713 | Summary of events | Résumé de la situation |
| L010715 | Provide the contact information of the firms or individuals that are the subject of your complaint. You can provide the names of up to 5&nbsp;firms or individuals.<br><br>If you do not know their contact details, provide as much information about them as possible. | Veuillez fournir les coordonnées des entreprises ou des individus visés par votre plainte. Vous pouvez saisir un maximum de 5&nbsp;entreprises ou individus.<br><br>Si vous ne connaissez pas les coordonnées, donnez le maximum d’information connue. |
| L010717 | Add a firm or individual | Ajouter une entreprise ou un individu |
| L010721 | Name of firm or individual | Nom de l’entreprise ou de l’individu |
| L010735 | Granted | J’accorde |
| L010737 | If your complaint is being made to resolve a situation between you and the firm or representative involved, it cannot be processed if you do not grant your authorization.<br />&nbsp;<br />Your authorization is not required if you are reporting a situation to the Authority. | Si votre plainte a pour but de régler une situation entre vous et l’entreprise ou le représentant, elle ne pourra pas être traitée si vous refusez d’accorder l’autorisation.<br />&nbsp;<br />Votre autorisation n’est pas requise si vous signalez une situation à l’Autorité. |
| L010741 | Submit form | Envoyer le formulaire |
| L010745 | Language of communication | Langue de communication |
| L010756 | Firm or individual that is the subject of the complaint | Entreprise ou individu visé |
| L010758 | Contact information | Coordonnées |
| L010760 | Refused | Je refuse |
| L010763 | Add a person | Ajouter une personne |
| L010772 | Documents | Documents |
| L010774 | Authorization | Autorisation |
| L010776 | Confirmation and submission | Confirmation et transmission |
| L010785 | Individual | Personne |
| L010787 | Phone no. | Numéro de téléphone |
| L010789 | Parties involved | Acteurs liés |
| L010791 | Same address as Individual (1) | Même adresse que la Personne (1) |
| L010793 | Entity that is the subject of the complaint | Entité ciblée par la demande |
| L010795 | Summary of events | Résumé de la situation |
| L010797 | Relevant documents | Documents pertinents |
| L010817 | Authorization | Autorisation |
| L010819 | Exit | Fermer |
| L010821 | Confirmation of transmission | Confirmation de transmission |
| L010825 | Contact information | Coordonnées |
| L010827 | AMF registration number | Numéro d’inscrit à l’Autorité |
| L010829 | Documents | Documents |
| L010833 | Information about the firms or individuals that are the subject of this complaint | Identifiez les entreprises ou les individus visés par cette plainte |
| L010943 | Reference number | Nº de référence |
| L010945 | Date of transmission | Date de transmission |
| L010997 | All fields are mandatory unless otherwise indicated. | Tous les champs sont obligatoires, sauf indication contraire. |
| L010999 | The form contains the following errors: | Le formulaire contient les erreurs suivantes&nbsp;: |
| L011001 | If two&nbsp;people are making a complaint for the same situation, add the other person's contact information: | Si vous êtes deux&nbsp;personnes à formuler une plainte pour une même situation, ajoutez également les coordonnées de cette autre personne&nbsp;: |
| L011003 | Please provide your name(s) and contact information so we can get in touch with you (e.g., if we need additional information). | Veuillez entrer votre nom et vos coordonnées pour que nous puissions vous contacter si, par exemple, nous avons besoin de plus d’information. |
| L011005 | If your complaint covers more than one firm or individual, provide the information you have about them, as well: | Si votre plainte vise plus d’une entreprise ou d’un individu, ajoutez également les informations que vous possédez sur ceux-ci&nbsp;: |
| L011009 | What are the circumstances that prompted you to make this complaint? Clearly summarize them by trying to answer the questions Who? What? and When? If you need to attach any documents, you may do so at the next step. | Résumez clairement la situation qui vous amène à formuler une plainte. Décrivez les faits et tentez de répondre aux questions Qui? Quoi? Quand? Au besoin, vous pourrez joindre des documents à la prochaine étape. |
| L011011 | What outcome are you hoping for? | Quel résultat souhaitez-vous obtenir? |
| L011013 | {0}/{1} characters | {0}/{1} caractères |
| L011015 | Handling of your information | Traitement de vos informations |
| L011017 | The AMF reviews all complaints received by it and analyzes the received information as part of its supervisory activities.<br><br><b>If you have any questions, please contact the AMF Information Centre toll free at <a href="tel:1877525-0337">1 877 525-0337</a>.</b> | L’Autorité examine toutes les plaintes qu’elle reçoit et analyse l’information reçue dans le cadre de ses activités de surveillance. <br><br><b>Si vous avez des questions, communiquez avec notre Centre d’information au numéro sans frais&nbsp;: <a href="tel:1877525-0337">1 877 525-0337</a>.</b> |
| L011019 | The AMF handles all personal information it collects in accordance with the requirements of the <i>Act respecting access to documents held by public bodies and the protection of personal information</i> (the "Act").<br><br>Your personal information will, at all times, be accessible only to personnel at the AMF who are authorized to have access to it in the performance of their duties. It will be used solely for the purpose of processing the complaint or report made by you and only for the time during which such complaint or report is being processed. Any release of personal information, if required, will be made in compliance with the requirements of that Act and other applicable laws. Subject to the restrictions and conditions set out in the Act, you have a right of access and a right of correction with respect to the personal information about you. | L’Autorité traite tous les renseignements personnels qu’elle recueille en conformité avec les exigences de la <i>Loi sur l’accès aux documents des organismes publics et sur la protection des renseignements personnels.</i><br><br>En tout temps, vos renseignements personnels ne seront accessibles, à l’Autorité, qu’aux personnes autorisées dans l’exercice de leurs fonctions. Ils seront utilisés uniquement pour les fins et la durée de traitement de votre plainte ou du signalement que vous avez fait. Ils seront communiqués, s’il y a lieu, en conformité avec les exigences de cette loi et des autres lois applicables. Sous réserve des restrictions et modalités prévues à la loi, vous disposez de droits d’accès et de rectification à l’égard des renseignements personnels qui vous concernent. |
| L011021 | Confidentiality | Traitement confidentiel |
| L011027 | Return Assistance and Complaints | Retour Assistance et plainte |
| L011037 | E-mail | Courriel |
| L011039 | AMF registration number | Numéro d’inscrit à l’Autorité |
| L011070 | Your response | Votre réponse |
| L011072 | No attached documents. | Aucun document joint. |
| L011080 | If you have any questions about this authorization, contact the AMF Information Centre at <a href="tel:1877525-0337">1 877 525-0337</a>. | Si vous avez des questions concernant cette autorisation, communiquez avec notre Centre d’information au <a href="tel:1877525-0337">1 877 525-0337</a>. |
| L011082 | Information about who is making this complaint | Identifiez les personnes qui formulent cette plainte |
| L011084 | Authorization | Autorisation |
| L011086 | Confirm the information to be sent to us | Confirmez les informations à nous transmettre |
| L011229 | © 2020, Autorité des marchés financiers. All rights reserved. | ©&nbsp;2020, Autorité des marchés financiers. Tous droits réservés. |
| L011230 | Information Centre: <a href="tel:1877525-0337">1 877 525-0337</a> | Centre d’information&nbsp;: <a href="tel:1877525-0337">1 877 525-0337</a> |
| L011259 | Printing the complaint summary | Impression du résumé de la plainte |
| L011260 | The information provided in this form is confidential and will not be included in the e-mail confirming receipt of your complaint. If you would like to retain a copy of the information you are about to submit to us, please print this page before submitting your form. | Parce qu'elles sont confidentielles, les informations transmises par ce formulaire ne se trouveront pas dans le courriel de confirmation de réception de votre plainte. Si vous souhaitez conserver les informations que vous vous apprêtez à nous transmettre, veuillez imprimer dès maintenant cette page avant d'effectuer l’envoi de votre formulaire. |
| L011271 | You must provide an answer | Vous devez fournir une réponse. |
| L011278 | Summarize events | Résumez la situation |
| L011279 | Outcome hoped for | Résultat attendu |
| L011650 | We’re sorry, but your session has expired. | Désolé, votre session est expirée. |
| L011651 | You have been logged off due to inactivity. Please log in again to complete the form. | En raison d’un délai d’inactivité, la connexion s’est terminée. Veuillez vous reconnecter pour remplir le formulaire. |
| L011652 | Start over | Recommencer |
| L011698 | Are you still there? | Êtes-vous toujours là ? |
| L011699 | Your session appears to be inactive. Do you want to continue completing this form? | Votre session semble inactive. Voulez-vous continuer de remplir ce formulaire ? |
| L011704 | This window will close automatically in {0} min {1} sec. | La fenêtre du formulaire sera fermée automatiquement dans {0} min {1} sec. |
| L011705 | Continue | Continuer |
| L011706 | Log out | Quitter |
| L011707 | You have been logged off. Please log in again to complete the form. | La connexion s’est terminée. Veuillez vous reconnecter pour remplir le formulaire. |
| M003513 | If you don't have the full contact details, you can indicate the street or city, for example. | Si vous ne connaissez pas les coordonnées complètes, vous pourriez indiquer la rue ou la ville, par exemple. |
| M003517 | If necessary, you may attach up to 10&nbsp;supporting documents when submitting your complaint.<br><br>If you are unable to scan them, you can take a picture of them with a cell phone.<br><br>If we need additional documents, we will contact you. | Au besoin, ajoutez les documents pertinents au dépôt de votre plainte. Vous pouvez joindre jusqu’à 10&nbsp;fichiers.<br><br>Si vous êtes dans l’impossibilité de les numériser, vous pouvez les prendre en photo à l’aide d’un appareil mobile.<br><br>Si nous avons besoin de documents supplémentaires, nous communiquerons avec vous. |
| M003519 | <ul><li>The file size per attached document must be less than {0}&nbsp;megabytes to be accepted.</li><li>The following file extensions are allowed: {1}.</li><li>You may attach up to {2}&nbsp;files.</li></ul> | <ul><li>La taille maximale d’un fichier acceptée est de {0}&nbsp;mégaoctets.</li><li>Les extensions de fichier acceptés sont&nbsp;: {1}.</li> <li>Vous pouvez joindre jusqu’à un maximum de {2}&nbsp;fichiers.</li></ul> |
| M003521 | You may provide any of the numbers below:<ul><li>Certificate no.;</li><li>NRD no.;</li><li>Client no.</li></ul>You can also consult the Register of firms and individuals authorized to practise. | Vous pourriez indiquer un de ces numéros&nbsp;:<ul><li>Numéro de certificat;</li><li>Numéro BDNI;</li><li>Numéro de client.</li></ul>Vous pourriez aussi consulter le Registre des entreprises et des individus autorisés à exercer. |
| M003523 | If your complaint is being made to resolve a situation between you and a firm or representative, you must grant the following authorizations to the AMF:<ul><li>I authorize the AMF to forward my complaint, together with the attached documents, if any, to the firm or representative that is the subject of the complaint.</li><li>I authorize the AMF to request that the firm or representative transfer my file to the AMF, including the personal information about me, so that the AMF may examine the file and determine whether it is appropriate to offer me free conciliation or mediation services;</li><li>I authorize the AMF to forward my complaint file to the Commission d’accès à l’information for any matter within the latter's jurisdiction.</li></ul>If you are filing this form to report an offence or a situation that seems suspicious to you, you can refuse to grant your authorization. | Si votre plainte vise à régler une situation entre vous et une entreprise ou un représentant, vous devez accorder les autorisations suivantes&nbsp;:<ul><li>J’autorise l’Autorité à transmettre ma plainte ainsi que les documents qui l’accompagnent, s’il y en a, à l’entreprise ou au représentant visé par la plainte;</li><li>J’autorise l’Autorité à demander à l’entreprise ou au représentant de lui transférer mon dossier, incluant les renseignements personnels me concernant, pour que l’Autorité examine le dossier et évalue l’opportunité de m’offrir ses services gratuits de conciliation ou de médiation;</li><li>J’autorise l’Autorité à transmettre mon dossier de plainte à la Commission d’accès à l’information pour toute matière qui relève de sa compétence.</li></ul>Si votre démarche vise à signaler à l’Autorité une infraction ou une situation qui vous semble douteuse, vous pouvez refuser d’accorder cette autorisation. |
| M003526 | The '{0}' field is mandatory. | Le champ '{0}' est obligatoire. |
| M003532 | Thank you. We have received your complaint form.<br><br><b>Confirmation no.: </b>{0}<br><br>An e-mail confirming receipt will be received by you shortly.<br><br>We will contact you in the next few days with more information about the processing of your complaint.<br><br> | Merci, nous avons bien reçu votre formulaire de plainte.<br><br><b>N° de demande&nbsp;: </b>{0}<br><br>Vous recevrez sous peu un courriel de confirmation de réception.<br><br>Nous communiquerons avec vous dans les prochains jours pour vous donner plus d’information à l’égard de son traitement.<br><br> |
| M003620 | Sorry, a problem has occurred during your session and we are unable to receive your information. Please keep your session window open and contact the AMF Information Centre now (1-877-525-0337), or try again later. | Désolé, un problème s’est produit pendant votre session qui nous empêche de recevoir vos informations. Conservez votre fenêtre ouverte et communiquez maintenant avec notre Centre d’information (1 877 525-0337), ou recommencez un peu plus tard. |

Identifiants de la liste sans valeur fournie (restent `À valider`) : `L012360`, `M000068`, `M002807`, `L000342`, `L000343`, `L000951`, `L012367`, `L000351`, `L000357`, `L994096`, `L002209`.

## Vérification documentaire

Mapping établi par lecture du code source, sans build ni test. Aucun secret, chaîne de connexion ni donnée personnelle n'est reproduit.
