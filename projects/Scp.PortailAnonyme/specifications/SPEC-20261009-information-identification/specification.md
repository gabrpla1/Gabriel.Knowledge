# Mapping technique — Information / Identification

- **SPEC :** `SPEC-20261009-information-identification`
- **Vérifié le :** 2026-10-09
- **Nature :** mapping du contrat existant, destiné à préparer ultérieurement le contrat frontend-backend; ce n’est pas une spécification fonctionnelle ni une décision métier.
- **Technologie cible :** **À valider**; aucune cible n’est conçue ici.
- **Statuts :** `Confirmé` = visible dans les sources citées; `Inféré` = comportement suggéré par les helpers/framework; `À valider` = type, règle ou contrat non démontré.

## Sources et limites

- Vue : [Identification.aspx](../../../../../Misa/Misa/App/Scp/Scp.PortailAnonyme/Scp.PortailAnonyme.Web/Views/Information/Identification.aspx).
- Actions et préparation des listes : [InformationController.vb](../../../../../Misa/Misa/App/Scp/Scp.PortailAnonyme/Scp.PortailAnonyme.Web/Controllers/InformationController.vb).
- La vue est typée `Crm.Demandes.Anonyme.Entites.DemandeRenseignement.DemandeRenseignementFormulaire`; l’action POST reçoit ce type. La déclaration de cette classe et de ses propriétés n’a pas été trouvée dans les fichiers VB.NET du dépôt applicatif ciblé. Les types VB.NET réels des propriétés, nullabilités, annotations et validations d’attributs restent donc **non établis**; aucun `Required` n’est supposé.
- Les champs utilisent `Html.Amf.LabelFor` / `ValidationMessageFor`; leurs libellés dépendent des métadonnées du modèle ou de ressources externes. Les clés de textes explicites notées ci-dessous n’ont pas de définition trouvée dans les `.resx` de ce dépôt.
- Aucun partial n’est rendu directement par cette vue. Le conteneur `<form>` n’est pas déclaré dans le fichier de vue consulté; son éventuelle définition dans le layout n’est pas dans le périmètre.

## Échange observable

| Étape | Contrat constaté | Statut |
| --- | --- | --- |
| Affichage | `GET Identification(retour As Boolean = False)` retourne la vue et `FormulaireRenseignement`. Efface `ModelState`; vide la session du formulaire si `retour=False`; peuple `ListeSexe` et `ListeSujet`. | Confirmé |
| Soumission | Action `Identification(formulaire As DemandeRenseignementFormulaire, captchaValid As Boolean, captchaErrorMessage As String)` avec `<HttpPost()>` et `CaptchaValidator()`. La vue ne montre pas son enveloppe HTML; l’inclusion des champs dans la requête est confirmée par les helpers liés au modèle et le paramètre d’action, mais le mécanisme exact d’envoi depuis cette vue seule est **À valider**. | Confirmé / limite indiquée |
| Réponse invalide | Retourne `View(formulaire)` après repeuplement des listes. Conditions explicites : `ModelState.IsValid`, `EstTelephoneValide()`, captcha valide et `ExistePieceJustificativeValide()`. Les messages sont ajoutés à `ModelState`; textes exacts non résolus ici. | Confirmé |
| Réponse valide | `ExistePieceJustificative = Oui` conserve le formulaire en session puis redirige vers `PieceJustificative`; sinon `EnvoyerDemandeAnonyme()` transmet et l’action redirige vers `Confirmation`. | Confirmé |
| Transmission/erreur | Le contrôleur appelle `IReceptionDemandeAnonyme.Executer(New ExecuterRequest(FormulaireRenseignement))`. Si aucune réponse avec `NoDemande` n’est retournée, ajoute `ErrCreationDemande` au `ModelState`; le code observé continue néanmoins vers la redirection Confirmation. Aucun schéma de réponse du service n’est défini par les sources consultées. | Confirmé; résultat utilisateur à valider |
| Retour/session | `Precedent` redirige vers `Identification(retour=True)`. Après transmission, le contrôleur vide la session du formulaire et la liste de pièces. | Confirmé |

## Champs, contrôles et binding

Dans les lignes ci-dessous, le nom de propriété est le binding demandé par le helper Razor MVC; l’ID HTML résultant est généré par le helper et n’est pas remplacé explicitement, donc sa valeur rendue exacte reste **Inférée**. Le type HTML `text` est le comportement par défaut de `TextBoxFor`, non une déclaration `type` écrite dans la vue. Tous les types CLR, nullabilités et obligations de propriétés restent **non établis** faute de déclaration du modèle.

| Champ / binding | Contrôle et contraintes d’interface | Libellé / source | Validation, transformation et inclusion | Statut | Entity | Logical name | Size | Nullable |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `Prenom` | `TextBoxFor(m.Prenom)`, texte; `maxlength=50`; valeur d’affichage aussi fournie par `ViewData("Prenom")`. | `LabelFor(m.Prenom)`; libellé non résolu. | `ValidationMessageFor`; soumis comme propriété du formulaire si l’enveloppe de formulaire l’inclut. Validation serveur observable : `ModelState.IsValid` global. | Contrôle confirmé; CLR/required à valider | | | | |
| `Nom` | `TextBoxFor(m.Nom)`, texte; `maxlength=50`. | `LabelFor(m.Nom)`; libellé non résolu. | `ValidationMessageFor`; `ModelState.IsValid` global. | Contrôle confirmé; CLR/required à valider | | | | |
| `NomEntreprise` | `TextBoxFor(m.NomEntreprise)`, texte; aucune limite HTML explicite. | `LabelFor(m.NomEntreprise)`; libellé non résolu. | `ModelState.IsValid` global; longueur et règle serveur non visibles. | Contrôle confirmé; contraintes à valider | | | | |
| `TelephonePersonnel` | `TextBoxFor`; texte; `maxlength=12`, placeholder `999 999-9999`. | `LabelFor`; la note d’astérisque visible utilise `L003407`. | Sur `change`, `AMF.Types.Formatter.FormatPhoneNumber(valeur, true)`. Serveur : vérification croisée via `EstTelephoneValide()` avec le téléphone professionnel; le format accepté par cette méthode n’est pas établi. | Transformation et contrôle serveur confirmés; règle détaillée à valider | | | | |
| `TelephoneProfessionnel` | `TextBoxFor`; texte; `maxlength=22`, placeholder `999 999-9999 x 9999999`. | `LabelFor`; libellé non résolu. | Même formatage JS au changement et même validation croisée que le téléphone personnel. | Confirmé; règle détaillée à valider | | | | |
| `CodePostal` | `TextBoxFor`; texte; `maxlength=10`, classe CSS `CodePostal`. | `LabelFor`; libellé non résolu. | Aucune transformation JS dans cette vue; classe CSS seule ne prouve pas une validation ou transformation. `ModelState.IsValid` global. | Contrôle confirmé; format/required à valider | | | | |
| `AdresseCourriel` | `TextBoxFor`; texte; `maxlength=100`. | `LabelFor`; libellé non résolu. | `ValidationMessageFor`; `ModelState.IsValid` global. Syntaxe/obligation non établies. | Confirmé / À valider | | | | |
| `AdresseCourrielConfirmation` | `TextBoxFor`; texte; `maxlength=100`. | `LabelFor`; libellé non résolu. | `ValidationMessageFor`; aucune comparaison visible dans le contrôleur consulté. | Contrôle confirmé; comparaison/required à valider | | | | |
| `Sexe` | `DropDownListFor(m.Sexe)`. | `LabelFor`; options préparées dans `ObtenirListeSexe()`. | Valeurs et textes créés à partir de `Enum.GetNames(Crm.Entites.Lead.SexeValues)` (texte = valeur); `ModelState.IsValid` global. | Source confirmée; type de propriété/choix requis à valider | | | | |
| `SujetValue` | `DropDownListFor(m.SujetValue)`. | `LabelFor`; options préparées par `ObtenirListeTypeSujet()`. | Liste avec option initiale vide, puis motifs actifs, visibles PES, liés au sujet Information générale, sans motif parent, triés par `NomMotif`; valeur = identifiant, texte = `TexteNom`. `ModelState.IsValid` global. | Source confirmée; types/règles de choix à valider | | | | |
| `Question` | `TextAreaFor`; `rows=8`, `cols=80`; pas de limite HTML explicite. | `LabelFor`; texte d’instruction explicite `M002806`; titre de section `L000667`. | `ModelState.IsValid` global; longueur et validation serveur non établies. | Contrôle confirmé; contraintes à valider | | | | |
| `ExistePieceJustificative` | `RadioButtonFor`, valeurs `1`/`0`, IDs explicitement `ExistePieceJustificative_Oui` / `_Non`; groupe lié à la propriété | Question `L004060`; Oui `L002010`; Non `L002011` | Choix Oui/Non; conversion serveur via `ToEnum(Of ExistePiece)()` et contrôle `ExistePieceJustificativeValide()`. Obligatoire ou valeur par défaut non établis. | Type VB.NET non établi; validation croisée confirmée | | | | |
| Captcha | Widget Turnstile `.cf-turnstile`; pas de propriété de formulaire explicitement déclarée dans cette vue | Message serveur sous `ErrCaptcha`; la vue lit la langue depuis `Request.QueryString("langue")` | `data-language="en"` si langue vaut `en` sans casse, sinon `fr`. `data-sitekey` est lié à la clé de configuration `CaptchaPublicKey`; sa valeur n’a pas été lue ni copiée. Le filtre reçoit `captchaValid` et `captchaErrorMessage`; validation par `captchaValid`. | Contrôle/action confirmés; contrat exact du filtre et payload captcha à valider | | | | |
| Bouton Poursuivre | Helper `Html.Misa.BoutonImage`; pas de nom de propriété | Libellé `L004071` | Déclenche le POST selon le comportement de page; méthode exacte d’émission non visible dans cette vue. | Libellé confirmé; transport à valider | | | | |
| Champs cachés | Aucun `Html.Hidden`/`HiddenFor` visible dans cette vue | — | Aucun champ hidden applicatif identifié. Champs internes éventuels du captcha ou de l’enveloppe externe non inspectés. | Confirmé pour cette vue seulement | | | | |

## Listes, erreurs et effets pertinents

- `ListeSexe` : noms de `Crm.Entites.Lead.SexeValues`; `Value` et `Text` égaux au nom. `ListeSujet` : option vide initiale, puis résultats de `DemandeCache.ListeMotif` filtrés et triés dans le contrôleur. Les valeurs runtime des listes ne sont pas reproduites ici.
- Le contrôleur ajoute des erreurs pour téléphone, captcha, choix de pièce et création de demande. Les clés/messages de ressource applicables sont `M001_TELEPHONE_NON_VALIDE`, `M002_CAPTCHA_NON_VALIDE`, `M003_PIECE_NON_VALIDE`, `M008_ERREUR_CREATION_DEMANDE`; textes résolus non disponibles.
- Le GET ordinaire remet à zéro le contexte; `retour=True` le préserve. Après transmission, l’action vide le contexte et la liste de pièces. Conséquences d’une erreur de transmission sur la navigation à confirmer.

## Éléments non établis / à valider

1. Déclaration source de `DemandeRenseignementFormulaire` et types VB.NET, nullabilités, annotations, règles serveur et noms exacts des champs HTML rendus.
2. Enveloppe `<form>`, méthode/action HTML effective et payload complet, notamment la transmission captcha.
3. Textes réels des labels issus des métadonnées/ressources et textes des messages; clés explicites seulement répertoriées ci-dessus.
4. Formats serveur de téléphone/courriel/code postal, comparaison des courriels, longueur de `Question` et règles d’obligation.
5. Schéma de succès/erreur du service `IReceptionDemandeAnonyme` et résultat fonctionnel lorsque le numéro de demande est absent.
6. Technologie cible frontend/backend. **À valider**, sans conception proposée.

## Vérification documentaire

Les deux chemins source cités pointent vers la vue et le contrôleur sous le dépôt applicatif autorisé; aucune configuration, chaîne de connexion, valeur captcha ou donnée personnelle réelle n’est reproduite. Aucun build ni test n’a été exécuté; aucune règle métier n’est déclarée acceptée.

## Contrat JSON documentaire

Le JSON ci-dessous décrit les champs et résultats MVC observés; il ne prétend pas que le navigateur échange un document JSON. Le transport exact du formulaire, l’enveloppe HTML et les types CLR non visibles restent à valider.

```json
{
  "contractId": "Information.Identification",
  "contractKind": "documentary-mapping-not-wire-schema",
  "status": "partially-confirmed",
  "operations": [
    {
      "action": "Identification",
      "method": "POST",
      "request": {
        "transport": "soumission MVC avec model binding; enveloppe et media type exacts non établis",
        "model": "DemandeRenseignementFormulaire",
        "fields": [
          { "name": "Prenom", "control": "text", "maxLength": 50, "type": "CLR non établi", "required": "à valider" },
          { "name": "Nom", "control": "text", "maxLength": 50, "type": "CLR non établi", "required": "à valider" },
          { "name": "NomEntreprise", "control": "text", "maxLength": "non précisée", "type": "CLR non établi", "required": "à valider" },
          { "name": "TelephonePersonnel", "control": "text", "maxLength": 12, "type": "CLR non établi", "required": "à valider", "transformation": "FormatPhoneNumber(valeur, true) observé" },
          { "name": "TelephoneProfessionnel", "control": "text", "maxLength": 22, "type": "CLR non établi", "required": "à valider", "transformation": "FormatPhoneNumber(valeur, true) observé" },
          { "name": "CodePostal", "control": "text", "maxLength": 10, "type": "CLR non établi", "required": "à valider", "transformation": "aucune dans cette vue" },
          { "name": "AdresseCourriel", "control": "text", "maxLength": 100, "type": "CLR non établi", "required": "à valider" },
          { "name": "AdresseCourrielConfirmation", "control": "text", "maxLength": 100, "type": "CLR non établi", "required": "à valider", "comparisonRule": "non établie" },
          { "name": "Sexe", "control": "select", "type": "CLR non établi", "required": "à valider", "options": "noms de Crm.Entites.Lead.SexeValues" },
          { "name": "SujetValue", "control": "select", "type": "CLR non établi", "required": "à valider", "options": "identifiants des motifs filtrés par le contrôleur" },
          { "name": "Question", "control": "textarea", "maxLength": "non précisée", "rows": 8, "cols": 80, "type": "CLR non établi", "required": "à valider" },
          { "name": "ExistePieceJustificative", "control": "radio", "values": [1, 0], "type": "CLR non établi", "required": "à valider" }
        ],
        "captcha": {
          "validation": "filtre CaptchaValidator observé",
          "clientPayloadShape": "non établi; aucune valeur ni clé incluse"
        }
      },
      "responses": [
        {
          "when": "validation invalide",
          "representation": "vue MVC HTML",
          "behavior": "retourne View(formulaire) et repeuple les listes"
        },
        {
          "when": "valide avec pièce justificative",
          "representation": "redirection MVC observée",
          "destination": "PieceJustificative",
          "behavior": "conserve le formulaire en session"
        },
        {
          "when": "valide sans pièce justificative",
          "representation": "redirection MVC observée",
          "destination": "Confirmation",
          "behavior": "transmet la demande au service avant la redirection"
        }
      ]
    },
    {
      "action": "IReceptionDemandeAnonyme.Executer",
      "request": { "wrapperObserved": "ExecuterRequest(FormulaireRenseignement)", "schema": "non établi" },
      "response": {
        "successIndicatorObserved": "NoDemande",
        "missingIndicatorBehavior": "ajoute ErrCreationDemande au ModelState; la redirection Confirmation est néanmoins observée",
        "serviceResponseSchema": "non établi"
      }
    }
  ],
  "validation": {
    "serverChecksObserved": [
      "ModelState.IsValid",
      "EstTelephoneValide()",
      "captchaValid",
      "ExistePieceJustificativeValide()"
    ],
    "requiredRules": "non établies",
    "wireFormat": "aucun échange JSON navigateur/serveur confirmé pour cette action"
  },
  "openQuestions": [
    "Types CLR, nullabilités, annotations et règles Required du modèle",
    "Enveloppe form, méthode/action effective et payload exact, notamment pour le captcha",
    "Formats serveur, règles de comparaison des courriels et longueurs maximales serveur",
    "Schéma de réponse du service et traitement fonctionnel lorsque NoDemande est absent"
  ]
}
```

## Reftext — messages et champs obligatoires

Descriptions reprises du texte fourni, avec les artefacts de mise en forme Word retirés. La colonne des obligations relève uniquement ce que le libellé permet d’identifier; elle ne confirme pas à elle seule la validation effective dans le code.

| ID de message / clé ressource | Description ou usage observé | Champs / obligation identifiés dans le libellé |
| --- | --- | --- |
| M000064 | Ce formulaire vous permet de transmettre une demande d’information à l’Autorité des marchés financiers. Remplissez les informations de la section « Question », puis passez à la deuxième étape de la demande d’information. Consultez l’aide en ligne pour plus de détails. | Section « Question » à remplir selon la consigne; caractère obligatoire à confirmer dans les validations. |
| M000065 | ATTENTION, tous les renseignements saisis ne seront pas conservés, désirez-vous continuer? | Non indiqué. |
| M002936 | Nous confirmons avoir reçu votre demande d’information générale. Nous vous répondrons dans les 2 jours ouvrables. Veuillez utiliser le numéro ci-dessous pour toute communication avec nous relativement à cette demande. La confirmation présente le numéro de demande et un résumé : prénom, nom, nom de l’entreprise, numéros de téléphone, adresse courriel, description de la demande et nom de la pièce jointe. | Non indiqué. |
| M000066 | Attention aux individus et entreprises inscrits aux services en ligne de l’AMF : ceux qui détiennent déjà un [compte dans les services en ligne](http://www.lautorite.qc.ca/fr/services-en-ligne-pro.html) doivent faire leur demande par l’option fournie dans leur dossier client. La demande d’information générale est réservée au grand public. Elle permet d’envoyer une question à un agent du Centre d’information. Remplissez les rubriques et inscrivez le cryptogramme dans la case appropriée. | Saisie du cryptogramme demandée; caractère obligatoire formel à confirmer. Les rubriques visées ne sont pas détaillées. |
| M000068 | Le cryptogramme saisi n’est pas valide. | Cryptogramme : une valeur valide est requise pour éviter cette erreur; règle de présence distincte non précisée. |
| M000026 | Champs obligatoires. | Des champs obligatoires existent, mais ils ne sont pas identifiés par ce message. |
| M000245 | Le courriel électronique n’est pas valide. Veuillez le corriger. | Non indiqué; règle de format seulement. |
| M000209 | Les adresses de courriel que vous avez entrées sont différentes. Veuillez les saisir de nouveau. | Non indiqué; règle de concordance seulement. |
| M000181 | Le numéro saisi doit respecter le format 999 999-9999. | Non indiqué; règle de format seulement. |
| M002069 | Le numéro saisi doit respecter le format 999 999-9999 (Canada ou USA) ou +99999999999 (international). Pour un numéro de poste, ajouter x 999999. | Non indiqué; règle de format seulement. |
| M002452 | Vous devez nous fournir au moins un des deux numéros de téléphone. | `TelephonePersonnel` ou `TelephoneProfessionnel` : au moins un des deux est requis. |
| M002792 | Vous devez répondre à la question « Souhaitez-vous inclure des pièces justificatives? ». | `ExistePieceJustificative` : une réponse (Oui/Non) est requise. |
| L004059 | Cette section vous permet de sélectionner les pièces justificatives que vous souhaitez joindre à votre demande. | Non indiqué. |
| L000375 | L’extension du nom de fichier pour la pièce justificative « {0} » ne peut être traitée par le système informatique de l’Autorité. | Non indiqué; contrainte de fichier. |
| M000257 | Le fichier « {0} » est introuvable. Veuillez parcourir à nouveau cette pièce justificative. | Non indiqué; erreur de fichier. |
| L000374 | Une erreur technique est survenue durant le téléchargement. S’il vous plaît, veuillez recommencer. | Non indiqué; erreur de téléchargement. |
| M002779 | Vous ne pouvez pas utiliser le caractère point consécutivement (..) au milieu d’un nom de fichier. | Non indiqué; contrainte de nom de fichier. |
| M002781 | Vous ne pouvez pas utiliser le caractère point à la fin d’un nom de fichier. | Non indiqué; contrainte de nom de fichier. |
| M002780 | Vous ne pouvez pas utiliser le caractère point au début d’un nom de fichier. | Non indiqué; contrainte de nom de fichier. |
| M002782 | Vous ne pouvez pas utiliser un caractère de soulignement (_) au début d’un nom de fichier. | Non indiqué; contrainte de nom de fichier. |
| M002783 | Vous ne pouvez pas utiliser un nom de fichier ou de dossier se terminant avec l’une des chaînes suivantes : .files; \_files; \_files; -Dateien; \_fichier; \_bestanden; \_file; \_archivos; -filer; \_tiedostot; \_pliki; \_soubory; \_elemei; \_ficheiros; \_arquivos; \_dosyalar; \_datoteke; \_fitxers; \_failid; \_fails; \_bylos; \_fajlovi; \_fitxategiak. | Non indiqué; contrainte de nom de fichier/dossier. |
| L000399 | Le fichier « {0} » est refusé, car il est considéré comme suspect par l’antivirus. Veuillez joindre un fichier conforme. | Non indiqué; contrainte de sécurité du fichier. |
| L000371 | La taille maximale d’une pièce justificative est de {1} Mo. | Non indiqué; contrainte de taille du fichier. |
| M000304 | ATTENTION, tous les renseignements saisis lors de cette étape ne seront pas conservés, désirez-vous continuer? | Non indiqué. |
| M002710 | Le fichier « {0} » est refusé car son nom contient un ou plusieurs caractères non autorisés : « {1} ». Veuillez renommer votre fichier. | Non indiqué; contrainte de nom de fichier. |
| M002793 | Le délai accordé pour saisir votre demande s’est écoulé. Veuillez réessayer. | Non indiqué; expiration du délai. |
| M002806 | Pour des raisons de sécurité, n’indiquez pas de numéro de carte de crédit dans la boîte Description. | Non indiqué; consigne de sécurité. |
| L003407 | Ressource affichée à côté d’un astérisque dans la section des téléphones; texte exact non résolu. | Indicateur générique de champ requis; les champs concernés ne sont pas identifiés par cette ressource seule. |
| Messages.TITRE_SECTION_IDENTIFICATION (clé, pas un ID) | Titre de la première section « Identification »; texte exact de la ressource non résolu. | Non indiqué. |
| L000667 | Titre de la deuxième section du formulaire; texte exact de la ressource non résolu. | Non indiqué. |
| L004060 | Question affichée : « Souhaitez-vous inclure des pièces justificatives? ». | Une réponse est requise; voir aussi M002792. |
| L002010 | Libellé du choix « Oui ». | Choix d’une réponse à la question sur les pièces justificatives. |
| L002011 | Libellé du choix « Non ». | Choix d’une réponse à la question sur les pièces justificatives. |
| L004071 | Libellé de l’action « Poursuivre ». | Non indiqué. |
| M001_TELEPHONE_NON_VALIDE (clé ressource, ID non résolu) | Erreur ajoutée lorsque la validation des téléphones échoue; commentaire du contrôleur : au moins un des deux numéros doit être présent. Texte exact non résolu. | `TelephonePersonnel` ou `TelephoneProfessionnel` : au moins un requis; voir aussi M002452. |
| M002_CAPTCHA_NON_VALIDE (clé ressource, ID non résolu) | Erreur ajoutée lorsque la validation captcha échoue. Texte exact non résolu. | Un captcha valide est requis pour poursuivre; voir aussi M000068. |
| M003_PIECE_NON_VALIDE (clé ressource, ID non résolu) | Erreur ajoutée lorsqu’aucune réponse valide à la question sur les pièces justificatives n’est fournie. Texte exact non résolu. | `ExistePieceJustificative` : une réponse est requise; voir aussi M002792. |
| M008_ERREUR_CREATION_DEMANDE (clé ressource, ID non résolu) | Erreur ajoutée si le service ne retourne pas de numéro de demande. Texte exact et correspondance avec le texte « Désolé, une erreur est survenue » non confirmés. | Non indiqué. |

Les ressources symboliques du contrôleur ne sont pas des IDs confirmés; leur correspondance avec les messages numérotés reste à vérifier dans la bibliothèque de ressources partagée. Les libellés et messages de validation générés par `LabelFor` et `ValidationMessageFor` dépendent aussi des métadonnées du modèle, dont les textes exacts ne sont pas résolus ici. Le texte « Désolé, une erreur est survenue » reste sans ID confirmé. Les règles de champs ci-dessus proviennent des libellés ou commentaires observés; leur implémentation côté serveur reste à vérifier.
