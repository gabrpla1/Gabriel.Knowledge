# Reftextes — formulaire d'information générale (Information)

- **SPEC :** `SPEC-20261009-information-identification`
- **Date de vérification :** 2026-11-03
- **Nature :** inventaire des identifiants de ressources (`L######`, `M######`) appelés par le code. Ce n'est pas une décision métier.
- **Statuts :** `Confirmé` = identifiant lu dans le code source; `À valider` = libellé français absent du dépôt (stocké en base ou dans la bibliothèque de ressources partagée).
- **Appels :** `Ressource.ObtenirTexte("<ID>")` dans les vues; `Commun.Ressources.ObtenirTexte(Messages.<constante>)` dans le contrôleur.

## Sources

| Rôle | Source |
| --- | --- |
| Contrôleur | [InformationController.vb](../../../../../Misa/Misa/App/Scp/Scp.PortailAnonyme/Scp.PortailAnonyme.Web/Controllers/InformationController.vb) |
| Constantes de messages | [Messages.vb](../../../../../Misa/Misa/App/Scp/Scp.PortailAnonyme/Scp.PortailAnonyme.Web/Helpers/Messages.vb) |
| Vues | [Views/Information](../../../../../Misa/Misa/App/Scp/Scp.PortailAnonyme/Scp.PortailAnonyme.Web/Views/Information) |

Les fichiers exclus par le manifeste (`web.config`, `app.config`, `Parameters.xml`, `appsettings*.json`, `.env*`, `Secrets/**`, `Configuration/**`) n'ont pas été consultés. Les fichiers `bin/*.xml` ont été ignorés.

Vue `PieceJustificative` : héritée de `PieceJustificativeController` et située hors de `Views/Information`; elle n'est pas inventoriée ici.

## 1. Contrôleur — constantes de messages

| ID | Constante `Messages` | Usage dans `InformationController.vb` | Clé `ModelState` | Statut |
| --- | --- | --- | --- | --- |
| `M002452` | `M001_TELEPHONE_NON_VALIDE` | Au moins un des deux numéros de téléphone (`EstTelephoneValide`) | `""` (erreur générale) | Confirmé |
| `M000068` | `M002_CAPTCHA_NON_VALIDE` | Captcha invalide | `ErrCaptcha` | Confirmé |
| `M002792` | `M003_PIECE_NON_VALIDE` | Réponse absente à la question sur les pièces justificatives (`ExistePieceJustificativeValide`) | `""` (erreur générale) | Confirmé |
| `M002807` | `M008_ERREUR_CREATION_DEMANDE` | Service sans numéro de demande (`EnvoyerDemande`) | `ErrCreationDemande` | Confirmé |
| `L000365` | `TITRE_SECTION_IDENTIFICATION` | Titre de la section Identification (vue `Identification.aspx`) | — | Confirmé |

Résultat utilisateur après `M002807` : le contrôleur ajoute l'erreur, mais la redirection vers `Confirmation` reste observée dans le code. Ce point est déjà signalé dans `specification.md` et reste `À valider`.

## 2. Vues — `Views/Information`

| Fichier | Identifiants `ObtenirTexte` | Statut |
| --- | --- | --- |
| `Identification.aspx` | `L000365` (via `Messages.TITRE_SECTION_IDENTIFICATION`, ligne 37); `L003407` (astérisque des téléphones, ligne 72); `L000667` (titre de la deuxième section, ligne 139); `L004060` (question sur les pièces justificatives, ligne 185); `L002010` (choix Oui, ligne 192); `L002011` (choix Non, ligne 200); `L004071` (bouton Poursuivre, ligne 204) | Confirmé |
| `Confirmation.aspx` | `L000381` (ligne 10); `M002936` (message avec `String.Format`, ligne 13); `L000951` (bouton Quitter via `Html.Misa.BoutonImage`, ligne 26) | Confirmé |
| `Impression.aspx` | `L000381` (ligne 9); `M002936` (message avec `String.Format`, ligne 12) | Confirmé |

Les libellés générés par `LabelFor` et `ValidationMessageFor` dépendent des métadonnées du modèle `DemandeRenseignementFormulaire`. Ils ne sont pas inventoriés ici.

## 3. Limites

- Les libellés de la section 4 proviennent de l'export OData `amf_reftextes` du 2026-11-03. Les identifiants absents de cet export restent `À valider`.
- Les paramètres de `String.Format` de `M002936` ne sont pas détaillés ici.
- Le fichier `specification.md` indique encore certaines clés comme « ID non résolu » (`M001_TELEPHONE_NON_VALIDE`, `M002_CAPTCHA_NON_VALIDE`, `M003_PIECE_NON_VALIDE`, `M008_ERREUR_CREATION_DEMANDE`, `TITRE_SECTION_IDENTIFICATION`). Ce mapping les résout via `Messages.vb`; `specification.md` n'a pas été modifié.

## 4. Valeurs anglais / français (export `amf_reftextes`)

Source : export OData `amf_reftextes` fourni le 2026-11-03 (35 identifiants demandés, 35 trouvés; statut `Valeur fournie`). Les valeurs `L003407` et `M002452` proviennent de l'extraction précédente `D:\Documentation\reftextes_extract.txt`, absente de cet export. Les retours à la ligne du JSON ont été remplacés par des espaces; les textes HTML sont reproduits en sous-section 4.1.

| ID | Anglais (`amf_valeuranglais`) | Français (`amf_valeurfrancais`) |
| --- | --- | --- |
| L000365 | Identification | Identification |
| L000667 | Question | Question |
| L004060 | Do you have supporting documents to include? | Souhaitez-vous inclure des pièces justificatives? |
| L002010 | Yes | Oui |
| L002011 | No | Non |
| L004071 | Continue | Poursuivre |
| L000381 | Confirmation of delivery | Confirmation de transmission |
| L000951 | Quit | Quitter |
| L004059 | In this section, you can select the supporting documents you want to attach to your application or request. | Cette section vous permet de sélectionner les pièces justificatives que vous souhaitez- joindre à votre demande. |
| L000375 | The file name extension for the support document {0} cannot be processed by the AMF's computer system. | L'extension du nom de fichier pour la pièce justificative « {0} » ne peut être traitée par le système informatique de l'Autorité. |
| L000374 | A technical error occured during the download. Please begin again. | Une erreur technique est survenue durant le téléchargement. S'il vous plaît, veuillez recommencer. |
| L000371 | The maximum size of a supporting document is {0} MB. | La taille maximale d'une pièce justificative est de {0} Mo. |
| L000399 | The file « {0} » is refused, because the antivirus software has detected it as suspect. Please attach a compliant file. | Le fichier « {0} » est refusé, car il est considéré comme suspect par l'antivirus. Veuillez joindre un fichier conforme. |
| M000026 | Mandatory field | Champ obligatoire |
| M000064 | Voir 4.1 (HTML) | Voir 4.1 (HTML) |
| M000065 | IMPORTANT: Not all the information entered will be saved. Do you wish to continue? | ATTENTION, tous les renseignements saisis ne seront pas conservés. Désirez-vous continuer? |
| M000066 | Voir 4.1 (HTML) | Voir 4.1 (HTML) |
| M000068 | The cryptogram entered is not valid. | Le cryptogramme saisi n'est pas valide. |
| M000181 | The number must be in the following format: 999 999-9999. | Le numéro saisi doit respecter le format 999 999-9999. |
| M000209 | The e-mail addresses you entered do not match. Please enter them again. | Les adresses de courriel que vous avez entrées sont différentes. Veuillez les saisir de nouveau. |
| M000245 | The e-mail address is not valid.  Please correct. | Le courriel n'est pas valide. Veuillez le corriger. |
| M000257 | The file “{0}” cannot be found. Please use the Browse button to find the supporting document. | Le fichier « {0} » est introuvable. Veuillez parcourir à nouveau cette pièce justificative. |
| M000304 | Attention: Not all of the information entered during this step will be saved. Do you wish to continue? | ATTENTION, tous les renseignements saisis lors de cette étape ne seront pas conservés, désirez-vous continuer? |
| M002069 | The telephone number must be in the following format: 999 999-9999 (Canada or USA) or +99999999999 (international). For an extension, add x 999999. | Le numéro saisi doit respecter le format 999 999-9999  (Canada ou USA) ou +99999999999 (international). Pour un numéro de poste, ajouter x 999999. |
| M002710 | "File “{0}” is refused because its name contains one or more unauthorized characters: “{1}”. Please rename your file." | Le fichier « {0} » est refusé car son nom contient un ou plusieurs caractères non autorisés : « {1} ». Veuillez renommer votre fichier. |
| M002779 | You cannot use the period character consecutively (..) in the middle of a file name. | Vous ne pouvez pas utiliser le caractère point consécutivement (..) au milieu d'un nom de fichier. |
| M002780 | You cannot use the period character at the beginning of a file name. | Vous ne pouvez pas utiliser le caractère point au début d'un nom de fichier. |
| M002781 | You cannot use the period character at the end of a file name. | Vous ne pouvez pas utiliser le caractère point à la fin d'un nom de fichier. |
| M002782 | You cannot use an underscore character (_) at the beginning of a file name. | Vous ne pouvez pas utiliser un caractère de soulignement (_) au début d'un nom de fichier. |
| M002783 | You cannot use a file or folder name ending with one of the following strings: .files; _files; -Dateien; _fichiers; _bestanden; _file; _archivos; -filer; _tiedostot; _pliki; _soubory; _elemei; _ficheiros; _arquivos; _dosyalar; _datoteke; _fitxers; _failid; _fails; _bylos; _fajlovi; _fitxategiak. | Vous ne pouvez pas utiliser un nom de fichier ou de dossier se terminant avec l'une des chaînes suivantes: .files; _files; -Dateien; _fichiers; _bestanden; _file; _archivos; -filer; _tiedostot; _pliki; _soubory; _elemei; _ficheiros; _arquivos; _dosyalar; _datoteke; _fitxers; _failid; _fails; _bylos; _fajlovi; _fitxategiak. |
| M002792 | You must answer the question: Do you have supporting documents to include? | Vous devez répondre à la question« Souhaitez-vous inclure des pièces justificatives? ». |
| M002793 | The time for entering your information has expired. Please re-enter the information. | Le délai accordé pour saisir votre demande s’est écoulé. Veuillez réessayer. |
| M002806 | Voir 4.1 (HTML) | Voir 4.1 (HTML) |
| M002807 | Sorry, an error has occurred. | Désolé, une erreur s'est produite. |
| M002936 | Voir 4.1 (HTML) | Voir 4.1 (HTML) |
| L003407 | You must enter at least one telephone number. | Vous devez nous fournir au moins un des deux numéros de téléphone. |
| M002452 | You must enter at least one telephone number. | Vous devez nous fournir au moins un des deux numéros de téléphone. |

Note : `L003407` a une valeur fournie, mais ce texte est identique à `M002452` (message d'erreur des téléphones), alors que `L003407` est utilisé comme astérisque. À confirmer avant usage.

### 4.1 Valeurs HTML (verbatim)

**M000064 — anglais**

```text
Use this form to send an information request to the AMF. Complete the information in the “Question” section, then go to step 2.
</BR></BR>
If you refuse or fail to provide us with the requested information and/or documents, we will not be able to process your request.<br><br>
<b>Rights of access and correction</b><br>
You may examine the personal information concerning you, obtain a copy of it or request that it be corrected if it is inaccurate, incomplete or equivocal, or if the collection, release or keeping of the information is not authorized under the <i>Act respecting Access to documents held by public bodies and the Protection of personal information</i>, CQLR, c. A-2.1. If you have any questions on this topic, please visit the AMF website at <a href="https://lautorite.qc.ca/en/general-public/about-the-amf/information-access" target="_blank">Information Access | AMF (lautorite.qc.ca).</a>
```

**M000064 — français**

```text
Ce formulaire vous permet de transmettre une demande d'information à l'Autorité des marchés financiers. Remplissez les informations de la section « Question », puis passez à la deuxième étape de la demande d'information.
</BR></BR>
Nous vous informons que si vous refusez ou omettez de nous fournir les renseignements et/ou documents demandés, nous serons dans l’impossibilité de procéder au traitement de votre demande.<br><br>
<b>Droits d’accès et de rectification</b><br>
Vous pouvez consulter les renseignements personnels vous concernant, en obtenir une copie ou demander qu’ils soient rectifiés s’ils sont inexacts, incomplets ou équivoques, ou si leur collecte, leur communication ou leur conservation ne sont pas autorisées par la <i>Loi sur l’accès aux documents des organismes publics et sur la protection des renseignements personnels</i>, RLRQ, c. A-2.1. Pour toute question à ce sujet, nous vous invitons à consulter notre site Web à l’adresse suivante : <a href="https://lautorite.qc.ca/grand-public/a-propos-de-lautorite/acces-a-linformation" target="_blank">Accès à l'information | AMF (lautorite.qc.ca).</a>
```

**M000066 — anglais**

```text
<strong>Important note for individuals and businesses registered for amf e-services</strong></BR> If you are an individual or business who already has an <a href="https://www.lautorite.qc.ca/en/professionals/e-services">AMF E-Services account</a>, you must submit requests for information using the option available in your client file. By accessing your account directly, you avoid creating a second account under your name which does not correspond to your professional profile. </BR></BR> <strong>Information request reserved for the general public</strong></BR> You can use the Request for information to submit a question directly to the AMF Information Centre. Complete the sections below then type the cryptogram in the box. You will receive a reply from us as soon as possible.<br><br>If you refuse or fail to provide us with the requested information and/or documents, we will not be able to process your request.<br><br>
<b>Rights of access and correction</b><br>
You may examine the personal information concerning you, obtain a copy of it or request that it be corrected if it is inaccurate, incomplete or equivocal, or if the collection, release or keeping of the information is not authorized under the <i>Act respecting Access to documents held by public bodies and the Protection of personal information</i>, CQLR, c. A-2.1. If you have any questions on this topic, please visit the AMF website at <a href="https://lautorite.qc.ca/en/general-public/about-the-amf/information-access" target="_blank">Information Access | AMF (lautorite.qc.ca).</a>
```

**M000066 — français**

```text
<strong>Attention aux individus et entreprises inscrits aux services en ligne de l’AMF.</strong></BR> Tout individu ou entreprise qui détient déjà un <a href="https://www.lautorite.qc.ca/professionnels/services-en-ligne"> compte dans les services en ligne </a> de l’Autorité, doit faire sa demande d’information par l’option fournie dans son dossier client. Accéder directement à votre compte évite de créer un second compte à votre nom qui ne correspond pas à votre profil professionnel. </BR></BR> <strong>Demande d’information générale réservée au grand public</strong></BR> Par le biais de la demande d’information générale, vous pouvez envoyer une question directement à un agent de notre Centre d’information. Vous obtiendrez une réponse dans les meilleurs délais. Remplissez les rubriques ci-dessous et inscrivez le cryptogramme dans la case appropriée.<br><br>Nous vous informons que si vous refusez ou omettez de nous fournir les renseignements et/ou documents demandés, nous serons dans l’impossibilité de procéder au traitement de votre demande.<br><br>
<b>Droits d’accès et de rectification</b><br>
Vous pouvez consulter les renseignements personnels vous concernant, en obtenir une copie ou demander qu’ils soient rectifiés s’ils sont inexacts, incomplets ou équivoques, ou si leur collecte, leur communication ou leur conservation ne sont pas autorisées par la <i>Loi sur l’accès aux documents des organismes publics et sur la protection des renseignements personnels</i>, RLRQ, c. A-2.1. Pour toute question à ce sujet, nous vous invitons à consulter notre site Web à l’adresse suivante : <a href="https://lautorite.qc.ca/grand-public/a-propos-de-lautorite/acces-a-linformation" target="_blank">Accès à l'information | AMF (lautorite.qc.ca).</a>
```

**M002806 — anglais**

```text
<strong>Credit Card</strong> –For security reasons, do not enter any credit card numbers in the Description box.
```

**M002806 — français**

```text
<strong>Carte de crédit</strong> – Pour des raisons de sécurité, n’indiquez pas de numéro de carte de crédit dans la boîte Description.
```

**M002936 — anglais**

```text
We have received your request for information.<br><br> We will get back to you as soon as possible.<br><br> Please quote the number shown below on all correspondence with us relating to this request.<br><br> <span class='texte-gras'>Request No.: </span>{0}<br><br> <span class='texte-gras'>Your request: </span>{1}<p>{2}<br><br>
```

**M002936 — français**

```text
Nous confirmons avoir reçu votre demande d’information générale.<br><br> Nous vous répondrons dans les meilleurs délais.<br><br> Veuillez utiliser le numéro ci-dessous pour toute communication avec nous relativement à cette demande.<br><br> <span class='texte-gras'>N° de demande : </span>{0}<br><br> <span class='texte-gras'>Votre demande : </span>{1}<p>{2}<br><br>
```

## Vérification documentaire

Mapping établi par lecture du code source, sans build ni test. Aucun secret, chaîne de connexion ni donnée personnelle n'est reproduit.
