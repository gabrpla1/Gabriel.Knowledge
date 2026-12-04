# Mapping technique — DemandeAssistance / Identification

- **Statut documentaire :** observations de code, sans acceptation de règle métier.
- **Date de vérification :** 2026-10-09.
- **But :** inventorier les contrôles et échanges observables pour construire ultérieurement le contrat frontend-backend.
- **Technologie future :** **À valider**; aucune cible ni architecture n’est proposée.
- **Statuts :** `Confirmé` = directement observable; `Inféré` = déduit de conventions/helpers identifiables; `À valider` = source absente ou comportement non démontré.

## Sources examinées et limites

| Rôle | Source |
| --- | --- |
| Écran et rendu du partial | [Views/DemandeAssistance/Identification.aspx](../../../../../Misa/Misa/App/Scp/Scp.PortailAnonyme/Scp.PortailAnonyme.Web/Views/DemandeAssistance/Identification.aspx) |
| Onglets de demandeurs | [Views/DemandeAssistance/_PartialIdentification.ascx](../../../../../Misa/Misa/App/Scp/Scp.PortailAnonyme/Scp.PortailAnonyme.Web/Views/DemandeAssistance/_PartialIdentification.ascx) |
| Contrôles et hidden inputs | [Views/DemandeAssistance/_PartialDemandeur.ascx](../../../../../Misa/Misa/App/Scp/Scp.PortailAnonyme/Scp.PortailAnonyme.Web/Views/DemandeAssistance/_PartialDemandeur.ascx) |
| Initialisation et actions ciblées | [Controllers/DemandeAssistanceController.vb](../../../../../Misa/Misa/App/Scp/Scp.PortailAnonyme/Scp.PortailAnonyme.Web/Controllers/DemandeAssistanceController.vb) |
| Synchronisation et envoi AJAX | [Scripts/DemandeAssistance/amf.dynamic-tabs.js](../../../../../Misa/Misa/App/Scp/Scp.PortailAnonyme/Scp.PortailAnonyme.Web/Scripts/DemandeAssistance/amf.dynamic-tabs.js), [Scripts/AMF.Commun.js](../../../../../Misa/Misa/App/Scp/Scp.PortailAnonyme/Scp.PortailAnonyme.Web/Scripts/AMF.Commun.js) |

Les déclarations de `Demandeur`, `DemandeAssistanceFormulaire` et de leurs propriétés n’ont pas été trouvées parmi les fichiers VB du dépôt applicatif ciblé; les types sont consommés depuis `Crm.Demandes.Anonyme.Entites.DemandeAssistance`. Sauf les propriétés explicitement nullable démontrées par usage (`HasValue`/`GetValueOrDefault`), les types VB.NET réels, nullabilités, annotations et validations du modèle sont **non établis**. Aucun `Required` n’est supposé. Les clés de ressources explicites ont été recherchées dans les `.resx` du dépôt sans définition correspondante trouvée; les textes réels restent à valider.

## Échange navigateur / contrôleur

| Échange | Requête et réponse observées | Statut |
| --- | --- | --- |
| Initialisation | GET `Identification()` : efface `ModelState`, vide la session du parcours, initialise le formulaire, efface la liste de pièces de session, puis place les listes Salutation, Langue, Entités ciblées et Province dans la session. Place la limite de co-demandeurs dans `ViewData("SCPNbrOngletMaxCoDemandeur")`. | Confirmé |
| Suivant / changement d’onglet | JS appelle `AMFSubmit` sur le formulaire actif vers `urlControleur + "_ValiderDemandeur"`. `AMFSubmit` utilise `form.serialize()`; `$.amf.ajax` force POST. L’appel passe `validerForm=false`, donc cette invocation n’exécute pas `form.validate()` dans `AMFSubmit`. URL de base non résolue. | Confirmé |
| Succès `_ValiderDemandeur` | Paramètre `demandeur As Demandeur`; si `ModelState.IsValid`, ajout/mise à jour dans `ListeDemandeur`, sauvegarde du formulaire de session, puis JSON `{ EstOK: true, Erreur: "" }`. | Confirmé |
| Échec `_ValiderDemandeur` | Si `ModelState.IsValid` est faux, retourne la partial `_PartialDemandeur` avec le demandeur; le client remplace le contenu du formulaire actif par le HTML retourné. | Confirmé |
| Ajout co-demandeur | Clic `btnAjoutDemandeur`: si le nombre d’onglets est inférieur à la limite hidden, POST du formulaire actif à `_PartialDemandeur`. En succès, le contrôleur crée l’entrée suivante et retourne `_PartialIdentification` (HTML); en échec, retourne `_PartialDemandeur` (HTML). Le client remplace le conteneur d’identification. | Confirmé |
| Retrait co-demandeur | Clic fermeture : POST AJAX vers `_SupprimerDemandeur` avec `{ numeroDemandeur: numéro }`. Pour numéro > 1, sauvegarde la session et renvoie JSON `{ EstOK: true, Erreur: "" }`; sinon `{ EstOK: false, Erreur: "Numero demandeur invalide!" }`. | Confirmé |

Le formulaire transmis à `_ValiderDemandeur` est celui de l’onglet actif. Les champs visibles suffixés par `-idt{n}` n’ont pas le nom métier; le JavaScript synchronise les valeurs dans les hidden `HiddenFor` nommés comme les propriétés avant sérialisation. `ModelState.IsValid` est la seule validation serveur explicitement observée dans `_ValiderDemandeur`; les règles sous-jacentes sont non établies.

## Mapping des champs du demandeur

`n` représente `Model.NumeroDemandeur`. Les noms d’ID non écrits explicitement sont dérivés des noms donnés aux helpers. Les propriétés appartiennent au modèle `Demandeur`; type VB.NET exact = **non établi**, sauf les indications prudentes ci-dessous.

| Propriété / contrôle | `name` / binding et données envoyées | Libellé / source | Type, UI, contraintes et valeurs | Validation / transformation | Statut | Entity | Logical name | Size | Nullable |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `IdSalutation` | Radio visible `IdSalutation-idt{n}`; hidden `HiddenFor(IdSalutation)` avec `name=IdSalutation` | `LabelForDefault(IdSalutation)`; options depuis session `ListeSalutation` | Radio; options fournies par `ObtenirListeDeroulante(Salutations)`. `HasValue` est utilisé; type nullable de base non établi. | JS place la radio cochée dans le hidden; binding serveur sur le hidden. `ModelState.IsValid`; obligation non établie. | Source/synchronisation confirmées; type à valider | | | | |
| `Prenom` | Texte visible `Prenom-idt{n}`; hidden `name=Prenom` | `LabelForDefault(Prenom)`; texte non résolu | Texte, `maxlength=50`; valeur initiale `Model.Prenom`; type non établi | JS synchronise au blur/initialisation; `ModelState.IsValid`. Required et validation client non établis. | Confirmé / À valider | | | | |
| `Nom` | Texte visible `Nom-idt{n}`; hidden `name=Nom` | `LabelForDefault(Nom)` | Texte, `maxlength=50`; type non établi | JS synchronise vers le hidden; `ModelState.IsValid`; Required non établi. | Confirmé / À valider | | | | |
| `MemeAdresse` | Checkbox visible `MemeAdresse-idt{n}`; hidden `name=MemeAdresse` | `LabelForDefault(MemeAdresse)` | Checkbox, défaut false si nullable sans valeur. Rendue si `DemandeurPrincipal` nul/faux. `HasValue`/`Value` indiquent un nullable Boolean (`Boolean?`), déclaration absente. | JS copie l’adresse du principal, désactive les contrôles adresse lorsque coché; au décochage, vide adresse/ville/code postal et assigne une valeur constante à Province. Hidden synchronisé. | Rendu/JS confirmés; sémantique à valider | | | | |
| `AdresseLigne1` | Texte `Adresse1-idt{n}`; hidden `name=AdresseLigne1` | `LabelForDefault(AdresseLigne1)` | Texte, `maxlength=70`; classes selon principal/co-demandeur; type non établi | JS synchronise et copie depuis principal si même adresse. Contrôle visible désactivé dans ce cas, mais hidden sérialisable. `ModelState.IsValid`. | Confirmé / validation à valider | | | | |
| `AdresseLigne2` | Texte `Adresse2-idt{n}`; hidden `name=AdresseLigne2` | `LabelForDefault(AdresseLigne2)` | Texte, `maxlength=70`; type non établi | Synchronisation/copie même-adresse; `ModelState.IsValid`. | Confirmé / À valider | | | | |
| `Ville` | Texte `Ville-idt{n}`; hidden `name=Ville` | `LabelForDefault(Ville)` | Texte, `maxlength=30`; type non établi | Synchronisation/copie même-adresse; `ModelState.IsValid`. | Confirmé / À valider | | | | |
| `CodePostal` | Texte `CodePostal-idt{n}`; hidden `name=CodePostal` | `LabelForDefault(CodePostal)` | Texte, `maxlength=10`, classe `CodePostal`; type non établi | JS `change`: `AMF.Types.Formatter.FormatPostalCode`; sync au blur; `ModelState.IsValid`. Format serveur non établi. | Transformation confirmée / règle à valider | | | | |
| `Province` | Select visible `Province-idt{n}`; hidden `name=Province` | `LabelForDefault(Province)`; options de session `ListeProvince` | Options issues de `ObtenirListeDeroulante(Province)`; sélection initiale depuis `Model.Province`. `HasValue` utilisé; type nullable de base non établi. | JS synchronise le choix et propage Province du principal; `ModelState.IsValid`. | Confirmé / type et required à valider | | | | |
| `TelephonePersonnel` | Texte `TelephonePersonnel-idt{n}`; hidden `name=TelephonePersonnel` | `LabelForDefault(TelephonePersonnel)` | Texte, `maxlength=12`, classe `Telephone`; type non établi | JS `change`: `AMF.Types.Formatter.FormatPhoneNumber(valeur, true)`; sync au blur. Pas de validation téléphonique spécifique visible dans l’action. | Confirmé / format serveur à valider | | | | |
| `TelephoneProfessionnel` | Texte `TelephoneProfessionnel-idt{n}`; hidden `name=TelephoneProfessionnel` | `LabelForDefault(TelephoneProfessionnel)` | Texte, `maxlength=22`, classe `Telephone`; type non établi | Même formatage/synchronisation; validation serveur spécifique non visible. | Confirmé / À valider | | | | |
| `AdresseCourriel` | Texte `AdresseCourriel-idt{n}`; hidden `name=AdresseCourriel` | `LabelForDefault(AdresseCourriel)` | Texte, `maxlength=100`; aucun `type=email` explicite; type non établi | Sync au blur; `ModelState.IsValid`; syntaxe/required non établis. | Confirmé / À valider | | | | |
| `LangueCommunication` | Hidden `HiddenFor(LangueCommunication)`, `name=LangueCommunication` | Aucune commande visible dans la partial | Valeur initiale du nouveau demandeur: ID Anglais si UI culture `en`, sinon Français. `HasValue` suggère un type nullable; type de base non établi. | Inclus via hidden; aucune validation spécifique visible. | Source par défaut confirmée; règle à valider | | | | |
| `NumeroDemandeur` | Hidden suffixé `NumeroDemandeur-idt{n}` (`amf-js-dm-hidden`) et `HiddenFor` `name=NumeroDemandeur` | Aucun libellé | Valeur du modèle; le paramètre de suppression est `Integer`, type de propriété non établi. | Le hidden `HiddenFor` sert au binding; JS recopie aussi les hidden de pilotage. Intégrité client non vérifiée par `_ValiderDemandeur`. | Confirmé / intégrité à valider | | | | |
| `DemandeurPrincipal` | Hidden suffixé et `HiddenFor` `name=DemandeurPrincipal` | Aucun libellé | Les usages `Is Nothing`/`GetValueOrDefault()` indiquent `Nullable(Of Boolean)` (`Boolean?`); déclaration absente. | Sérialisé en hidden; contrôle d’intégrité spécifique non visible dans l’action. | Nullable confirmé par usage; autorité à valider | | | | |
| `Active` | Hidden suffixé et `HiddenFor` `name=Active` | Aucun libellé | Valeur modèle utilisée pour activer l’onglet; type déclaré non établi. | Sérialisé en hidden; lors de validation réussie, les autres entrées sont marquées inactives côté serveur. | Comportement confirmé; type à valider | | | | |

## Hidden de pilotage, boutons et erreurs

| Élément | Identifiant / payload | Origine et comportement | Statut |
| --- | --- | --- | --- |
| Limite de co-demandeurs | `SCPNbrOngletMaxCoDemandeur`, créé par `Html.Hidden` | `ViewData` depuis `ObtenirValeurPilotageEntier(CodeParametre.SCPNbrOngletMaxCoDemandeur)`. Le JS limite l’ajout; aucune vérification de cette limite n’est visible dans `_PartialDemandeur`. | Source/client confirmés; protection serveur à valider |
| `btnAjoutDemandeur` | Bouton `type=button`, pas de champ de données propre | Libellé `L010763`; POST `_PartialDemandeur` du formulaire actif. | Confirmé |
| Suivant | `data-amf-form="tabPrincipal1"`, `data-amf-action="_ValiderDemandeur"`, summary `validationSummaryDemandeur`, conteneur `identification` | Libellé `L010703`; POST AJAX du formulaire actif. | Confirmé |
| Fermeture onglet | Bouton close, `SupprimerDemandeur(n, texte)` | Titre HTML « Fermer »; texte passé via ressource `L010789`; POST `_SupprimerDemandeur` avec `numeroDemandeur`. | Confirmé |
| Retour | Lien vers URL fournie par `ObtenirUrl("urlAssistancePlainte", False)` | Libellé `L011027`; destination finale non résolue. | Référence confirmée; URL à valider |
| Résumé erreur | `validationSummaryDemandeur`; introduction `L010999` | La partial d’échec est HTML; erreurs issues du `ModelState` et métadonnées non disponibles. | Confirmé / détails à valider |
| Libellés de l’étape | `L010707`, `L010713`, `L010772`, `L010774`, `L010776`; titre/texte/note `L011082`, `L011003`, `L010997`, ajout `L011001` | Ressources d’écran; non incluses dans le POST demandeur. Définitions absentes des `.resx` recherchés. | Clés confirmées; textes à valider |

## JavaScript, payload et session

- Au chargement, le script repère les contrôles visibles, vide les hidden de synchronisation puis reconstruit leurs valeurs. Radio/checkbox renseignent le hidden correspondant; texte/select/textarea sont copiés vers la cible hidden associée.
- `form.serialize()` ne sérialise que le formulaire actif. `$.amf.ajax` force `POST`. `AMFSubmit` reçoit `validerForm=false` pour ajout et validation observés; il n’appelle donc pas `form.validate()` dans ces cas. Les noms `-idt{n}` des champs visibles ne sont pas les noms backend; les hidden `HiddenFor` portent ces bindings.
- « Même adresse » désactive les champs d’adresse visibles et copie ceux du principal; les hidden correspondants restent les valeurs envoyées. La constante Province utilisée au décochage est constatée dans le script, mais sa signification métier est **À valider**.
- GET initialise/réinitialise le formulaire et les listes de session. Après `ModelState.IsValid`, le serveur met à jour `ListeDemandeur` et enregistre le formulaire en session. Aucun contrat de rétention après expiration de session n’est établi ici.

## À valider avant le futur contrat

1. Déclarations sources de `Demandeur`/`DemandeAssistanceFormulaire`, types VB.NET exacts, annotations, required, validations client/serveur et limites serveur.
2. Valeurs et textes des listes Salutation, Langue, Province; définition des ressources et métadonnées de labels.
3. Sémantique de `MemeAdresse`, intégrité des hidden, création du principal et limite de co-demandeurs côté serveur.
4. Valeur de `urlControleur`, encodage/contenu AJAX et conséquences d’une session expirée pour ces actions.
5. Technologie cible frontend/backend : **À valider**, sans proposition de cible.

## Vérification documentaire

Les sources citées sont sous le dépôt Scp.PortailAnonyme autorisé. Les chemins de configuration exclus n’ont pas été consultés; aucun secret ni donnée personnelle réelle n’est reproduit. Aucun build ou test n’était requis ou exécuté. Aucune règle métier n’est déclarée acceptée.

## Contrat JSON documentaire

Le JSON ci-dessous formalise les échanges observés; il ne constitue pas un schéma JSON de transport pour les champs de formulaire. Les types CLR, nullabilités et obligations non démontrés restent explicitement à valider.

```json
{
  "contractId": "DemandeAssistance.Identification",
  "contractKind": "documentary-mapping-not-wire-schema",
  "status": "partially-confirmed",
  "operations": [
    {
      "action": "_ValiderDemandeur",
      "method": "POST",
      "request": {
        "transport": "form.serialize() du formulaire actif; media type exact non établi",
        "model": "Demandeur",
        "scope": "onglet actif uniquement",
        "fields": [
          { "name": "IdSalutation", "type": "non établi", "required": "à valider", "status": "binding confirmé" },
          { "name": "Prenom", "type": "non établi", "maxLength": 50, "required": "à valider", "status": "binding et limite UI confirmés" },
          { "name": "Nom", "type": "non établi", "maxLength": 50, "required": "à valider", "status": "binding et limite UI confirmés" },
          { "name": "MemeAdresse", "type": "Boolean? inféré", "required": "à valider", "status": "binding confirmé; déclaration source absente" },
          { "name": "AdresseLigne1", "type": "non établi", "maxLength": 70, "required": "à valider", "status": "binding et limite UI confirmés" },
          { "name": "AdresseLigne2", "type": "non établi", "maxLength": 70, "required": "à valider", "status": "binding et limite UI confirmés" },
          { "name": "Ville", "type": "non établi", "maxLength": 30, "required": "à valider", "status": "binding et limite UI confirmés" },
          { "name": "CodePostal", "type": "non établi", "maxLength": 10, "required": "à valider", "status": "binding, limite UI et formatage JavaScript confirmés; règle serveur à valider" },
          { "name": "Province", "type": "non établi", "required": "à valider", "status": "binding confirmé" },
          { "name": "TelephonePersonnel", "type": "non établi", "maxLength": 12, "required": "à valider", "status": "binding et formatage JavaScript confirmés; format serveur à valider" },
          { "name": "TelephoneProfessionnel", "type": "non établi", "maxLength": 22, "required": "à valider", "status": "binding et formatage JavaScript confirmés; format serveur à valider" },
          { "name": "AdresseCourriel", "type": "non établi", "maxLength": 100, "required": "à valider", "status": "binding et limite UI confirmés; syntaxe à valider" },
          { "name": "LangueCommunication", "type": "non établi", "required": "à valider", "status": "binding confirmé; valeur initiale observée" },
          { "name": "NumeroDemandeur", "type": "non établi", "required": "à valider", "status": "binding confirmé; intégrité à valider" },
          { "name": "DemandeurPrincipal", "type": "Boolean? inféré", "required": "à valider", "status": "binding confirmé; déclaration source absente" },
          { "name": "Active", "type": "non établi", "required": "à valider", "status": "binding confirmé; type source à valider" }
        ]
      },
      "responses": [
        {
          "when": "ModelState.IsValid",
          "representation": "JSON observé",
          "body": { "EstOK": true, "Erreur": "" }
        },
        {
          "when": "ModelState invalide",
          "representation": "HTML de _PartialDemandeur",
          "clientEffect": "remplacement du contenu du formulaire actif"
        }
      ]
    },
    {
      "action": "_PartialDemandeur",
      "method": "POST",
      "request": { "transport": "formulaire actif; champs exacts non établis", "purpose": "ajout d'un co-demandeur" },
      "responses": [
        { "when": "succès observé", "representation": "HTML de _PartialIdentification" },
        { "when": "échec observé", "representation": "HTML de _PartialDemandeur" }
      ]
    },
    {
      "action": "_SupprimerDemandeur",
      "method": "POST",
      "request": { "field": "numeroDemandeur", "type": "entier observé", "transportExact": "à valider" },
      "responses": [
        { "when": "numeroDemandeur > 1", "representation": "JSON observé", "body": { "EstOK": true, "Erreur": "" } },
        { "when": "numéro invalide observé", "representation": "JSON observé", "body": { "EstOK": false, "Erreur": "Numero demandeur invalide!" } }
      ]
    }
  ],
  "validation": {
    "serverObservation": "ModelState.IsValid est vérifié dans _ValiderDemandeur",
    "requiredRules": "non établies",
    "clientValidation": "AMFSubmit est appelé avec validerForm=false pour les actions observées"
  },
  "openQuestions": [
    "Types CLR exacts, nullabilités et annotations du modèle Demandeur",
    "Règles Required et validations serveur détaillées",
    "Media types exacts et structure complète des requêtes AJAX",
    "Intégrité serveur des champs hidden et limite serveur de co-demandeurs"
  ]
}
```
