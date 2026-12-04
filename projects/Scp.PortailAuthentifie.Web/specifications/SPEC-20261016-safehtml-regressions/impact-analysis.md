# Analyse d’impact — régressions liées à `safeHtml`

**Statut :** Analyse statique effectuée ; validation à l’exécution requise  
**Date :** 2026-10-16  
**Preuve attendue :** PR-001 — Inventaire des usages et matrice d’impact SafeHtml

## Résumé exécutif

L’alerte synchrone précédemment présente dans `safeHtml` a été retirée par l’utilisateur. L’inspection de la source actuelle confirme que la fonction appelle maintenant DOMPurify sans cette boîte de dialogue. Le risque lié à la liste blanche demeure : des vues partielles livrées par AJAX contiennent des scripts, des gestionnaires en ligne et un `iframe`, tandis que `safeHtml` ne les autorise pas. L’impact fonctionnel de cette suppression de contenu reste à confirmer dans un navigateur.

La recherche textuelle a trouvé **68 occurrences** de `safeHtml`. Elles se décomposent en **59 appels exécutables** répartis dans **21 fichiers JavaScript appelants** et **9 occurrences non appelantes** : huit références de documentation, définition ou export dans `AMF.Security.js`, et un commentaire Fortify dans `AMF.PieceJustificative.js`. Il s’agit d’un point de contrôle partagé, pas d’une correction limitée à une seule page.

Les 21 fichiers appelants sont tous représentés dans les familles fonctionnelles ci-dessous. La couverture n’est toutefois précise et directement actionnable que pour **13 appels dans quatre fichiers** ; un appel supplémentaire est couvert conditionnellement et **45 appels dans seize fichiers** restent documentés au niveau générique. Cette distinction interdit de conclure que les 59 appels nécessitent la même correction.

## Périmètre et méthode

- Projet : Scp.PortailAuthentifie.Web.
- Lecture seule des fichiers applicatifs et tests pertinents autorisés.
- Exclusion déclarée : `NE_PAS_ARCHIVER.Scp.Extranet`. Une recherche antérieure trop large a toutefois retourné des extraits de ce chemin ; l’incident et ses limites sont consignés dans « Preuves et limites ».
- Aucun contenu de configuration sensible, secret ou donnée personnelle réelle ne doit être consulté ou reproduit.
- Tracer l’implémentation de `safeHtml`, ses appels et les flux vers le rendu ; associer les usages aux fonctionnalités ; examiner les tests/contrôles existants ; séparer observations, hypothèses et éléments non reproductibles.
- Une piste de correction ne peut pas consister à neutraliser globalement l’assainissement ou à réintroduire du HTML non fiable.

## Constats confirmés par inspection statique

| ID | Constat | Niveau de preuve | Impact commun |
| --- | --- | --- | --- |
| F-001 | L’ancienne version de `safeHtml` affichait un `alert()` à la détection d’un bloc `<script>`. Cette instruction a été retirée ; elle est absente de la fonction actuelle. | État actuel confirmé par inspection statique de [AMF.Security.js](../../../../../Misa/Misa/App/Scp/Scp.PortailAuthentifie.Web/Scp.PortailAuthentifie.Web/Scripts/AMF.Security.js#L95-L110) ; aucune validation navigateur exécutée. | Le blocage causé par cette boîte est supprimé du code actuel ; les autres symptômes ne sont pas résolus par ce seul retrait. |
| F-002 | La liste blanche ne contient pas `script`, les attributs `on*` (dont `onclick`) ni `iframe`. DOMPurify supprime donc ces constructions du résultat. | Confirmé par les listes `ALLOWED_TAGS` / `ALLOWED_ATTR` et les options de `sanitize`. | Les scripts d’initialisation, événements en ligne et fenêtres de sélection intégrées aux fragments AJAX ne survivent pas à l’insertion. Cette mesure de sécurité doit rester en place ; le HTML des fragments doit être adapté au modèle d’événements sûr. |
| F-003 | La vue partielle « espace numérique » contient un bloc `<script>` qui initialise des datepickers et des événements de changement/soumission ; les fonctions AJAX l’insèrent via `safeHtml`. | Confirmé par la chaîne contrôleur → partial view → appel JavaScript. | Sélection/ajout/modification d’espace numérique exposés : DOMPurify peut supprimer l’initialisation et les gestionnaires embarqués ; impact à vérifier en navigateur. |
| F-004 | La vue partielle « produit/service numérique » contient un script d’initialisation et une fenêtre Telerik avec `iframe`; la vue contient aussi des événements `onclick`. Elle est renvoyée par le contrôleur et injectée après `safeHtml`. | Confirmé par les sources statiques ; l’état rendu réel n’a pas été observé dans un navigateur. | Formulaire dynamique, datepickers, popup/sélection de prêteur et actions de grille exposés à la perte d’initialisation ou d’événements. |
| F-005 | Les fragments de formulaire utilisent `Html.ValidationMessageFor`; la liste blanche ne déclare pas les attributs MVC `data-valmsg-for`, `data-valmsg-replace` et `data-valmsg-summary`. Elle ne couvre qu’un sous-ensemble d’attributs `data-val-*`. | Dépend de la sortie HTML MVC effective, non capturée au runtime ; incompatibilité statique à vérifier. | Les règles de validation et/ou l’association des messages aux champs peuvent être incomplètes après insertion dynamique. |
| F-006 | Les chemins d’upload ajoutent des pièces et reconstruisent des sections via `safeHtml`; une vue partielle d’upload contient un bloc `<script>` qui appelle l’initialisation du lien/fichier. | Usage confirmé ; corrélation de chaque réponse serveur avec cette partial view à vérifier au runtime. | Ajout répétable de pièce, lien vers le document, suppression ou réinitialisation d’upload potentiellement dégradés par la suppression du script embarqué. |
| F-007 | Huit insertions de Transmission de communications retournent des ASCX contenant des scripts ou attributs `on*` : paramètres standard/SedarPlus, communications générées et documents. | Chaînes action → ASCX → sink `safeHtml` confirmées statiquement le 2026-10-19. | Variables, fonctions, événements de sélection et actions documentaires supprimés ; comportement runtime à reproduire. |
| F-008 | Les huit sinks Formation retournent `DetailFormationMinimale`, `DetailParticipant` ou `DetailFormateur`, qui dépendent respectivement de scripts d’initialisation ou d’un gestionnaire Annuler inline. | Endpoints, sinks et ASCX directs confirmés statiquement le 2026-10-19. | Datepickers, états de champs, date de suivi ou annulation susceptibles de ne plus fonctionner après insertion. |
| F-009 | Les cinq sinks Experts en règlement de sinistre retournent des détails incluant une `SelectionAdresse` active ; la variante Déclaration contient aussi son propre script de datepickers. | Composition des partials et politique DOMPurify confirmées statiquement le 2026-10-19. | Fenêtre/adresse, iframe, scripts et Annuler retirés ou non initialisés après insertion assainie. |
| F-010 | `updateMultiplePartialView()` d’État de compte/paiement assainit les partials `DescriptionEncaissement`, `ChoixModePaiement` et `Grille`, qui rendent des `onchange`, `onclick` et `onblur`. | Composition dans `DefinirVuesPartielles()` et HTML source confirmés statiquement le 2026-10-19. | Sélection du mode, cochage d’une facture et changement du montant peuvent perdre leurs gestionnaires après rafraîchissement AJAX. |
| F-011 | Le sink Période probatoire injecte `LectureFormulaire.ascx`, dont le clic Ouvrir est attaché dans un `<script>` inline. | Chaîne script client → partial → `safeHtml` confirmée statiquement le 2026-10-19. | Bouton visible mais gestionnaire d’ouverture absent après sanitisation. |

Références principales : [AMF.Security.js](../../../../../Misa/Misa/App/Scp/Scp.PortailAuthentifie.Web/Scp.PortailAuthentifie.Web/Scripts/AMF.Security.js#L21-L115), [AMF.SaisieOffreInternet.js](../../../../../Misa/Misa/App/Scp/Scp.PortailAuthentifie.Web/Scp.PortailAuthentifie.Web/Scripts/Octroi/AMF.SaisieOffreInternet.js#L80-L190), [DetailEspaceNumerique.ascx](../../../../../Misa/Misa/App/Scp/Scp.PortailAuthentifie.Web/Scp.PortailAuthentifie.Web/Areas/Octroi/Views/SaisieOffreInternet/DetailEspaceNumerique.ascx#L118-L190), [DetailProduitServiceNumerique.ascx](../../../../../Misa/Misa/App/Scp/Scp.PortailAuthentifie.Web/Scp.PortailAuthentifie.Web/Areas/Octroi/Views/SaisieOffreInternet/DetailProduitServiceNumerique.ascx#L190-L295), [SaisieOffreInternetController.vb](../../../../../Misa/Misa/App/Scp/Scp.PortailAuthentifie.Web/Scp.PortailAuthentifie.Web/Areas/Octroi/Controllers/SaisieOffreInternetController.vb), [SectionTelechargement.ascx](../../../../../Misa/Misa/App/Scp/Scp.PortailAuthentifie.Web/Scp.PortailAuthentifie.Web/Views/Shared/SectionTelechargement.ascx#L18-L40).

## Fonctionnalités et usages

Les lignes marquées « exposé » proviennent des usages statiques de `safeHtml`; elles ne signifient pas que chaque scénario a été reproduit comme défaillant.

| Groupe | Fonctionnalité / usage | Symptôme observé ou rapporté | Fichiers / symboles | Cause et confiance | Impact utilisateur / métier | Piste sûre | Preuve / statut |
| --- | --- | --- | --- | --- | --- | --- | --- |
| Rendu AJAX mutualisé | Remplacement de résultats, résumés d’erreurs et vues via `AMFSubmit`, `AMFCustomSubmit` et `AMFSyncGet` | Fragments serveur insérés après assainissement | `Scripts/AMF.Commun.js` | F-002 ; usages précis à cartographier | Nombreux formulaires et parcours utilisant ces helpers | Séparer texte/HTML ; initialiser les fragments via JS externe sûr | Exposé ; reproduction à valider ; l’alerte historique a été retirée |
| Offre Internet | Espaces numériques et produits/services numériques | Scripts de datepicker, événements de formulaire, popup et grille prêteurs présents dans les fragments source | `Scripts/Octroi/AMF.SaisieOffreInternet.js`, `Areas/Octroi/Views/SaisieOffreInternet/Detail*.ascx`, contrôleur associé | F-002 à F-005 ; F-001 historique retiré | Ajout, sélection, modification, dates, assurance/prêteur et enregistrement | Conserver DOMPurify ; retirer les scripts des réponses, rebrancher les événements en JS délégué, conserver uniquement les attributs fonctionnels non exécutables nécessaires | Exposition fortement étayée ; runtime à valider |
| Dossier DSR — administrateurs | Ajout/sélection/affichage d’un administrateur | Formulaire AJAX avec validation MVC et sélection d’adresse | `Scripts/Octroi/AMF.SaisieDossierDsr.js`, `Areas/Octroi/Views/SaisieDossierDsr/DetailDossierDsrAdministrateur.ascx` | F-002/F-005 potentiels | Saisie, validation et parcours d’adresse | Vérifier l’HTML produit, garder les attributs de validation requis après revue ; aucun événement en ligne | Exposé par appels ; impact précis à valider |
| Qualification | Formation minimale, formation continue, participants/formateurs | Plusieurs remplacements de panneaux par des partials | `Scripts/Qualification/AMF.DeclarationFormationMinimale.js`, `AMF.DeclarationFormationContinue.js` | F-002/F-005 potentiels | Sélection, ajout, modification, suppression et validation de participants/formateurs | Initialisation externe après injection, tests de validation des fragments | Exposé par appels ; runtime à valider |
| Pièces justificatives / liens d’affaires | Upload, pièce répétable, réaffichage de section | Fragments HTML réinjectés et initialisés après ajout | `Scripts/AMF.PieceJustificative.js`, `AMF.SectionTelechargement.js`, `Scripts/Esm/AMF.GestionLiens.Detail.js` | F-002/F-006 | Ajout/suppression, présentation du document et transmission de fichiers | DOM construit avec API sûre ; événements délégués ; remplacer les scripts inline par une initialisation externe | Exposé ; associer les réponses serveur exactes à valider |
| Assurance / experts / certificats | Assureurs auto/habitation, experts en règlement de sinistre, certificat représentant | Formulaires et panneaux chargés par AJAX | `Scripts/Octroi/AMF.ConditionEtProduitOffert.js`, `AMF.ExpertReglementSinistre*.js`, `AMF.CertificatRepresentant.js` | F-002/F-005 potentiels | Saisie, modification et actions de sélection | Revoir chaque partial ; réenregistrer les événements au niveau du conteneur sans autoriser `onclick` | Exposé par appels ; runtime à valider |
| Sécurité / demandes / recherche | Adhésion entreprise, divulgation de tiers, incident, formulaire générique, recherche de personne morale | Détails, résultats, instructions ou messages de validation insérés | `Scripts/Securite/AMF.GestionAdhesionEntreprise.js`, `AMF.DivulgationTier.js`, `Scripts/Demande/AMF.GestionIncidentSecurite.js`, `AMF.FormulaireGenerique.js`, `AMF.RecherchePersonneMorale.js` | F-002/F-005 potentiels | Affichage du détail, résultats de recherche, erreurs de validation et interaction du formulaire | Rendre les messages texte via `.text()` ; préserver un contrat distinct et contrôlé pour HTML riche | Exposé par appels ; runtime à valider |
| Comptes et communications | État de compte/paiement, réactivation de compte, communications générées/transmission | Vues/sections AJAX réinjectées | `Scripts/AMF.EtatComptePaiement.js`, `Scripts/Argent/AMF.GestionCompteDpaModel.js`, `Scripts/AMF.TransmissionCommunication.js` | F-002 potentiel | Consultation, sélection et transmission | Vérifier le contenu réellement retourné et externaliser l’initialisation | Exposé par appels ; runtime à valider |
| Période probatoire / autres sections | Lecture de formulaire et remplacement de sections liées | Fragments assainis, parfois consommés ensuite par des sélecteurs DOM | `Scripts/PeriodeProbatoire/DeclarationPostulant/AMF.ChoixPeriodeProbatoire.js`, `Scripts/Esm/AMF.GestionLiens.Detail.js` | F-002/F-005 potentiels | Choix de période, détails et valeurs reportées dans les contrôles existants | Vérifier que structure, champs et métadonnées attendus restent présents ; tests sur résultats DOM | Exposé par appels ; runtime à valider |

## Matrice exhaustive des fichiers appelants

La catégorie décrit le contrat le plus probable à partir du code client inspecté. Elle ne remplace pas la vérification de la réponse serveur réelle. `Confirmé` qualifie ce qui est visible dans les sources ; `Inféré` reste une hypothèse statique ; `À valider` exige l’HTML rendu ou un test runtime.

| Fichier | Appels | Contrat probable | Impact identifié | Couverture documentaire / action |
| --- | ---: | --- | --- | --- |
| `Scripts/AMF.Commun.js` | 9 | Inconnu ou mixte — résultat, erreur ou partial (`Confirmé`) | Scripts, événements, validation ou structure potentiellement retirés selon l’appel (`Inféré`) | Famille présente ; contrats des appelants à cartographier par TASK-010 |
| `Scripts/AMF.DivulgationTier.js` | 5 | Texte de validation (`Confirmé`) | Sink HTML inutile pour un message textuel | Couverture précise ; TASK-002 |
| `Scripts/AMF.EtatComptePaiement.js` | 1 | Partial interactif (`Confirmé`) | Validation et initialisation Telerik potentiellement retirées (`Inféré`) | Famille présente ; qualification par TASK-014 |
| `Scripts/AMF.FormulaireGenerique.js` | 1 | Instruction HTML passive probable (`Inféré`) | Balisage légitime potentiellement retiré ; contrat texte/HTML inconnu | Famille présente ; décision par TASK-016 |
| `Scripts/AMF.PieceJustificative.js` | 1 | Partial interactif répétable (`Confirmé`) | Initialisation embarquée potentiellement retirée, mais initialiseurs externes déjà appelés | Couverture précise ; TASK-007 |
| `Scripts/AMF.RecherchePersonneMorale.js` | 1 | Widget Telerik (`Confirmé`) | Initialisation externe déjà visible ; impact propre au sink à confirmer | Couverture conditionnelle ; TASK-017 et, si nécessaire, TASK-004 |
| `Scripts/AMF.SectionTelechargement.js` | 1 | Partial interactif d’upload (`Confirmé`) | `script` et `onclick` retirés (`Confirmé`) | Couverture précise ; TASK-007 |
| `Scripts/AMF.TransmissionCommunication.js` | 8 | Partials interactifs (`Confirmé`) | Validation, événements et widgets potentiellement retirés (`Inféré`) | Famille présente ; qualification par TASK-011 |
| `Scripts/Argent/AMF.GestionCompteDpaModel.js` | 1 | Grille ou partial Telerik probable (`Inféré`) | Initialisation et validation potentiellement retirées | Famille présente ; qualification par TASK-014 |
| `Scripts/Demande/AMF.GestionIncidentSecurite.js` | 1 | Partial interactif avec grille réattachée (`Confirmé`) | Gestion principale externe, mais contenu et validation restent à vérifier | Famille présente ; qualification par TASK-014 |
| `Scripts/Securite/AMF.GestionAdhesionEntreprise.js` | 1 | Partial interactif (`Confirmé`) | Validation, événements ou métadonnées potentiellement retirés (`Inféré`) | Famille présente ; qualification par TASK-014 |
| `Scripts/Qualification/AMF.DeclarationFormationMinimale.js` | 3 | Partials de formulaire (`Confirmé`) | Validation potentiellement retirée ; reparsing explicite présent | Famille présente ; qualification par TASK-012 |
| `Scripts/Qualification/AMF.DeclarationFormationContinue.js` | 5 | Partials participant/formateur (`Confirmé`) | Validation et initialisation potentiellement retirées (`Inféré`) | Famille présente ; qualification par TASK-012 |
| `Scripts/Esm/AMF.GestionLiens.Detail.js` | 1 | HTML passif servant de structure de transport (`Confirmé`) | Structure ou valeurs potentiellement perdues (`Inféré`) | Famille présente ; comparaison par TASK-016 |
| `Scripts/PeriodeProbatoire/DeclarationPostulant/AMF.ChoixPeriodeProbatoire.js` | 1 | Partial de lecture/formulaire (`Confirmé`) | Validation potentiellement retirée ; reparsing présent | Famille présente ; qualification par TASK-016 |
| `Scripts/Octroi/AMF.CertificatRepresentant.js` | 1 | Partial interactif (`Confirmé`) | Validation potentiellement retirée ; événements externes présents | Famille présente ; qualification par TASK-013 |
| `Scripts/Octroi/AMF.ConditionEtProduitOffert.js` | 4 | Partials assureurs (`Confirmé`) | Validation et initialisation potentiellement retirées (`Inféré`) | Famille présente ; qualification par TASK-013 |
| `Scripts/Octroi/AMF.ExpertReglementSinistreModification.js` | 2 | Partials expert (`Confirmé`) | Validation et initialisation potentiellement retirées (`Inféré`) | Famille présente ; qualification par TASK-013 |
| `Scripts/Octroi/AMF.ExpertReglementSinistreDeclaration.js` | 3 | Partials expert (`Confirmé`) | Validation et initialisation potentiellement retirées (`Inféré`) | Famille présente ; qualification par TASK-013 |
| `Scripts/Octroi/AMF.SaisieDossierDsr.js` | 3 | Partial administrateur (`Confirmé`) | Attributs MVC potentiellement retirés ; aucun script ou `onclick` confirmé dans le partial inspecté | Analyse spécifique ; qualification par TASK-015 |
| `Scripts/Octroi/AMF.SaisieOffreInternet.js` | 6 | Trois partials Espace et trois widgets Produit (`Confirmé`) | `script`, `onclick`, `iframe` et validation exposés | Couverture précise ; TASK-003 à TASK-005 |

### Synthèse de classification

| Catégorie | Appels | Statut |
| --- | ---: | --- |
| Texte | 5 | Confirmé pour `validationMessage` |
| HTML passif | 2 | Confirmé ou fortement inféré ; contrat exact à valider |
| Partial interactif | 38 | Fragment confirmé ; constructions et impact runtime variables |
| Widget privilégié / Telerik | 5 | Confirmé ou fortement inféré |
| Contrat inconnu ou mixte | 9 | Appels mutualisés à cartographier |
| **Total** | **59** | 13 précisément couverts, 1 conditionnel, 45 génériques |

Les neuf occurrences non appelantes ne représentent aucun rendu supplémentaire : elles sont inventoriées par TASK-018 afin d’éviter de confondre le résultat d’une recherche textuelle avec le nombre de sinks exécutables.

## Audit complémentaire des vues ASCX — PR-019

### Méthode et limites

- Périmètre borné au projet applicatif `Scp.PortailAuthentifie.Web`, sans lecture du dossier exclu.
- 324 fichiers `*.ascx` recensés.
- Recherche lexicale de balises `<script>` sans `src`, d’attributs événementiels inline et de protocoles `javascript:`.
- Résultats bruts : 66 balises `<script>` sans `src`, dont deux blocs serveur ; 76 lignes de gestionnaires inline ; 101 lignes actives distinctes dans la recherche combinée.
- Une occurrence n’est qualifiée de régression `safeHtml` que si la chaîne endpoint/réponse → ASCX → sink assaini est établie. Les vues rendues uniquement lors d’un chargement complet restent une dette JavaScript distincte.

### Corrélations confirmées

| Famille | Sinks concernés | ASCX actifs confirmés | Décision statique | Statut |
| --- | ---: | --- | --- | --- |
| Transmission de communications | 8 | `ParametresTransmission`, `ParametresTransmissionSedarPlus`, `CommunicationsGenerees`, `DocumentsCommunication`, plus les liens des documents disponibles/originaux | Fragment interactif : externaliser fonctions et événements, puis initialiser explicitement après insertion | Confirmé statiquement ; runtime à valider |
| Formation | 8 | `DetailFormationMinimale`, `DetailParticipant`, `DetailFormateur` | Fragment interactif : déplacer datepickers/états/Annuler dans un initialiseur externe idempotent | Confirmé statiquement ; runtime à valider |
| Experts en règlement de sinistre | 5 | Deux variantes `DetailEmployeExpertReglementSinistre` et `SelectionAdresse` active imbriquée | Fragment passif + gestion adresse/fenêtre depuis le parent ou un module externe de confiance | Confirmé statiquement ; runtime à valider |
| État de compte/paiement | 1 sink mutualisé, plusieurs partials par réponse | `DescriptionEncaissement`, `ChoixModePaiement`, `Grille` | Remplacer les attributs `on*` par gestionnaires délégués et réinitialisation explicite | Confirmé statiquement ; runtime à valider |
| Période probatoire | 1 | `LectureFormulaire` | Externaliser le clic Ouvrir et le rendre réappelable après remplacement | Confirmé statiquement ; runtime à valider |
| Administrateur DSR | 3 | `DetailDossierDsrAdministrateur` utilise désormais `SelectionAdresse` avec `ModePassif=True` | Pattern passif déjà visible dans la source actuelle ; vérifier la non-régression | État actuel confirmé statiquement |

### Cas écarté de la causalité `safeHtml`

`Areas/Argent/Views/ConsulterFacture/Consulter.Paiement.ascx` contient un script inline, un lien `javascript:` et un `onclick` de template Telerik. Le contrôleur `ConsulterFactureController` retourne cependant la vue complète `Consulter` après GET ou POST/redirect. Aucun sink `safeHtml` n’a été trouvé sur ce flux : la dette inline existe, mais la causalité `safeHtml` n’est pas démontrée.

### Corrélations encore ouvertes

- Les neuf sinks mutualisés de `AMF.Commun.js` peuvent transporter des contrats hétérogènes ; TASK-010 doit relier leurs appelants et réponses aux ASCX avant toute conclusion.
- Dans TASK-013, les cinq sinks Experts sont confirmés, tandis que les quatre partials Assurance ne contiennent pas de JavaScript actif direct dans `DetailAssureurAutoHabitation`; validation MVC et dépendances englobantes restent à vérifier. Le sink Certificat reste à qualifier.
- Dans TASK-014, État de compte/paiement est confirmé ; Adhésion et le contrat actuel des autres fragments isolés restent à vérifier. L’Incident dispose d’une spécification corrective distincte et doit être contrôlé sur son état courant.
- Dans TASK-016, Période probatoire est confirmée ; Formulaire générique et ESM restent à qualifier.

## Regroupement des problèmes communs

Les groupes ci-dessous distinguent les mécanismes démontrés statiquement des effets qui restent à confirmer en navigateur.

| Cause commune démontrée ou hypothèse | Usages concernés | Symptômes | Portée | Solution ciblée préservant la sécurité | Tests / validations | Statut |
| --- | --- | --- | --- | --- | --- | --- |
| Alerte synchrone avant assainissement (F-001, historique) | Ancienne version du helper, déclenchée sur fragment contenant `<script>` | Dialogue navigateur bloquant | Le code actuel ne contient plus cette alerte ; effet de son retrait à vérifier par test | Alerte retirée par l’utilisateur ; conserver DOMPurify | Vérifier absence de dialogue et poursuivre un flux qui renvoie la partial Offre Internet | Retrait confirmé statiquement ; validation navigateur à faire |
| Initialisation embarquée supprimée par la liste blanche (F-002 à F-004) | Partial views dynamiques Offre Internet ; potentiellement les autres fragments avec scripts, attributs `on*` ou `iframe` | Widgets/handlers/popup non initialisés, fonctions d’ajout ou sélection non disponibles | Confirmé dans les fragments Offre Internet ; autres familles exposées par appel uniquement | HTML structurel + initialisation JS externe de confiance + événements délégués | Comparer DOM avant/après et exécuter tests fonctionnels sur chaque partial | Mécanisme confirmé ; symptôme runtime à valider |
| Contrat de validation MVC potentiellement incomplet (F-005) | Formulaires dynamiques avec `ValidationMessageFor` et réponse insérée après sanitisation | Association des messages ou validation client possiblement absente | Potentiellement transversal ; attributs réels jamais capturés à l’exécution | Autoriser au cas par cas les attributs passifs strictement nécessaires après revue | Inspecter HTML généré et vérifier règles client/serveur sur formulaire injecté | Hypothèse statique, À valider |
| Contenu texte passé par un sink HTML | Messages de validation, résultat/erreur, instructions ; contrats à distinguer | Marquage/formatage inattendu ; le risque d’alerte décrit précédemment n’est plus présent dans la source actuelle | Plusieurs usages directs visibles ; contrat serveur à confirmer | `.text()` pour texte simple ; `safeHtml` seulement pour fragment HTML identifié | Vérifier contrats et tester texte contenant des caractères spéciaux | À valider par usage |
| Réinsertion de fragments upload/sections (F-006) | Pièces justificatives, upload et reconstruction de sections | Initialisation de liens/fichiers ou interactions possiblement perdue | Appels au sanitizer confirmés ; réponse précise à relier | Réponse structurelle et branchement JS explicite après injection | Suivre endpoint → partial → réponse puis rejouer ajout/suppression | À valider |

## Impacts transverses à évaluer

- **Blocage UI par dialogue :** l’alerte responsable a été retirée de la source actuelle ; l’absence de boîte dans le navigateur reste à confirmer.
- **Perte d’initialisation/handlers :** les fragments Offre Internet contiennent le code ensuite supprimé par la liste blanche ; l’effet effectif sur les actions reste à valider dans le navigateur.
- **Contenu affiché et validation MVC :** risques identifiés par inspection des usages/attributs ; non reproduits et à valider.
- Impacts de sécurité d’une modification éventuelle : toute option doit préserver l’encodage contextuel, la validation des URL et/ou l’assainissement d’une liste blanche selon le contexte réel.
- Couverture de tests : vérifier les comportements légitimes et les charges malveillantes, sans inclure de données sensibles dans le rapport.

## Synthèse des solutions candidates

### Pistes classées par cause commune

1. **Alerte de diagnostic dans le helper (F-001)** : action effectuée par l’utilisateur ; l’instruction `alert()` n’est plus présente dans la source inspectée. La validation en navigateur reste à faire. Ne pas retirer le filtre d’assainissement.
2. **Scripts/événements intégrés aux partials (F-002 à F-004)** : livrer des fragments de structure seulement ; déplacer l’initialisation des datepickers, widgets et interactions dans des fichiers JavaScript de confiance ; attacher les gestionnaires par délégation après insertion. Ne pas autoriser globalement `script`, `onclick` ou `iframe` dans la liste blanche.
3. **Contrat de formulaire et validation (F-005)** : comparer l’HTML MVC avant/après `safeHtml`; ajouter uniquement les attributs MVC effectivement nécessaires et sûrs à la liste blanche, après revue, puis tester à nouveau la validation client et serveur. Ne pas activer tous les attributs `data-*` sans analyse.
4. **Valeurs textuelles transmises à `safeHtml`** : afficher les messages simples avec `.text()` et réserver l’assainissement HTML aux fragments qui ont réellement besoin de balisage.
5. **Contrôles intégrés / Telerik** : initialiser explicitement les composants après création DOM et vérifier les dépendances aux templates, scripts d’initialisation, événements et iframes. Une autorisation plus large d’HTML n’est pas une solution acceptable.

Toute piste doit préserver la neutralisation XSS des balises/attributs actifs et valider les protocoles des URL. Toute option doit être accompagnée de tests fonctionnels et négatifs anti-injection.

## Preuves et limites

- **PR-001 :** inventaire statique réalisé dans ce rapport ; les reproductions en navigateur et la validation des réponses HTML réelles restent ouvertes.
- **Décomposition vérifiée :** 68 occurrences textuelles = 59 appels exécutables dans 21 fichiers + 9 références non appelantes. Les 21 fichiers sont classifiés dans la matrice ; les contrats inconnus restent explicitement ouverts.
- **Changement utilisateur vérifié statiquement :** l’appel `alert()` est absent de la fonction `safeHtml` actuelle ; DOMPurify et sa liste blanche restent en place. Il s’agit d’une inspection du code, pas d’une exécution ni d’un test navigateur.
- Le scénario Playwright [offre-internet.spec.ts](../../../../../Misa/Misa/App/Scp/Scp.PortailAuthentifie.Web/Scp.PortailAuthentifie.Playwright/specs/intranet/OffreInternet/offre-internet.spec.ts) couvre l’ajout d’un espace numérique et d’un produit. C’est un candidat de non-régression pertinent, pas une preuve d’échec : le test n’a pas été exécuté dans cette session.
- Le scénario [signalement-incident-securite.spec.ts](../../../../../Misa/Misa/App/Scp/Scp.PortailAuthentifie.Web/Scp.PortailAuthentifie.Playwright/specs/intranet/SignalerIncidentsSecurite/signalement-incident-securite.spec.ts) exerce la sélection d’un incident et son panneau de détail. Il constitue un autre candidat de contrôle, non exécuté.
- Aucune suite unitaire ou Playwright ciblant directement `safeHtml`/DOMPurify n’a été trouvée par la recherche ciblée.
- Les résultats d’exécution navigateur ou de tests seront indiqués seulement s’ils sont effectivement accessibles et exécutés. Une inspection statique ne sera pas présentée comme preuve de comportement à l’exécution.
- Les fonctionnalités non reproductibles, dépendances externes ou causes ambiguës resteront `À valider`.
- **Incident de périmètre :** une recherche précédente trop large a retourné des extraits du dossier explicitement exclu. Le contenu concerné n’est pas reproduit, exploité ni transmis dans ce rapport. L’incident est déclaré ; le respect strict de l’exclusion ne peut pas être attesté pour l’ensemble de la session.

## Conclusion

**Conclusion mise à jour :** le mécanisme de dialogue bloquant a été retiré par l’utilisateur et son absence est confirmée dans la source actuelle. Les 68 résultats de recherche sont expliqués : 59 appels et 9 références non appelantes. L’audit ASCX PR-019 confirme désormais statiquement la suppression de comportements nécessaires dans cinq familles supplémentaires : Transmission de communications, Formation, Experts en règlement de sinistre, État de compte/paiement et Période probatoire. Offre Internet et téléchargement restent également étayés. Les sinks mutualisés et certains contrats isolés demeurent à corréler avant toute clôture ou correction.

**Statut de l’audit : À valider** pour la décision individuelle sur les 59 appels, la validation navigateur, TASK-010 et les corrélations encore ouvertes de PR-019. Aucun test ni scénario n’a été exécuté. L’utilisateur a retiré l’alerte dans le code ; cette actualisation a modifié uniquement les documents.
