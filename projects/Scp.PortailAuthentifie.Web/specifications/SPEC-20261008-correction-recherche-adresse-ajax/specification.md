# SPEC-20261008-correction-recherche-adresse-ajax

- **État :** En cours — correction front-end implémentée; validation Playwright à exécuter.
- **Date :** 2026-10-08
- **Mode :** complet
- **Projet :** Scp.PortailAuthentifie.Web
- **Référence de conception :** SPEC-20261007-correction-upload-piece-ajax

## 1. Contexte

Dans la fenêtre « Obtenir une adresse », après saisie de `CodePostalRecherche` et clic sur `BoutonRecherche`, le champ `Municipalite` ne se renseigne plus depuis une correction de vulnérabilité JavaScript.

- **Acteur :** utilisateur qui valide une adresse canadienne.
- **Bounded context :** saisie et validation d'adresse canadienne dans le portail authentifié.
- **Confirmé par inspection statique :** le clic lance `_ActionRecherche` et remplace le fragment de résultats par `AMFSubmit`; l'insertion passe par `AMF.Security.safeHtml`.
- **Confirmé par inspection statique :** les fragments de résultats contiennent des références à `AMF.ValidationAdresse.js` et `AMF.ValidationAdresse.Trouver.js`; la liste permise par `safeHtml` n'inclut pas `script`.
- **Confirmé par inspection statique :** `AMF.ValidationAdresse.Trouver.js` initialise `chargerMunicipalite()` et attache des événements `change` à `RueAdresseInfo`; cette logique remplit `MunicipaliteAdresseInfo` à partir de `ListeMunicipalite` selon la rue sélectionnée.
- **Inféré :** après remplacement AJAX, les références script du fragment sont retirées par la sanitisation et l'initialisation/les événements de l'ancien DOM ne sont pas rétablis. Cela explique le symptôme, mais une reproduction runtime est encore requise.
- **Inféré par inspection statique :** après remplacement AJAX, les références script du fragment sont retirées par la sanitisation et les gestionnaires de l'ancien DOM ne sont pas rétablis. Cela explique le symptôme; l'utilisateur a ensuite confirmé le bon fonctionnement de la recherche après correction dans Chrome et Edge, sans tracer les détails techniques.
- **Confirmé par l'utilisateur le 2026-10-08 :** après correction, la recherche fonctionne dans Chrome et Edge. Cette confirmation valide le flux de recherche rapporté, sans traces détaillées; elle ne vaut pas preuve des scénarios séparés de changement de rue, d'ambiguïté « autre » ou du test hostile.
- **Règle métier existante à préserver :** pour la rue « autre », la municipalité n'est renseignée automatiquement que si elle est déterminable sans ambiguïté; sinon elle reste vide et éditable. Une rue spécifique fournit la municipalité associée à la sélection.
- **Non-objectifs :** affaiblir ou contourner la sanitisation XSS; modifier globalement `AMF.Security.safeHtml` ou tous ses consommateurs; changer le service de recherche; toucher au projet legacy exclu.

## 2. Vocabulaire

| ID | Terme | Définition | Synonyme/ambiguïté | Statut |
|---|---|---|---|---|
| VOC-001 | Recherche d'adresse | Recherche lancée à partir du code postal dans la fenêtre de validation canadienne | « Obtenir une adresse » | Confirmé |
| VOC-002 | Fragment AJAX | HTML de résultat remplacé dans la fenêtre après recherche ou sélection de rue | Partial Canada | Confirmé |
| VOC-003 | Initialisation cliente | Liaison des événements et calcul de municipalité par JavaScript de confiance après insertion | N'implique pas l'exécution des scripts reçus | Confirmé |
| VOC-004 | Municipalité déterminable | Valeur obtenue de la rue choisie ou unique selon la règle existante pour « autre » | Vide permis si ambiguë | Confirmé par code; runtime à valider |

## 3. Cas d'utilisation

### UC-001 — Rechercher puis renseigner la municipalité
- **Acteur :** utilisateur authentifié qui choisit « Obtenir une adresse ».
- **Déclencheur :** saisie d'un code postal canadien et activation de `BoutonRecherche`.
- **Préconditions :** fenêtre de validation ouverte; code postal admissible; réponse de recherche valide.
- **Flux nominal :** le serveur renvoie les options de rue et municipalités; le fragment est assaini puis inséré; le code de confiance réinitialise les interactions; la municipalité est renseignée selon la rue et la règle existante.
- **Alternatives :** si la municipalité est ambiguë pour « autre », le champ reste vide et éditable; si la réponse est invalide, l'erreur existante est affichée sans injecter de code exécutable.
- **Postconditions :** le champ reflète la sélection sans rechargement de page.

## 4. Règles et invariants

- **BR-001 — Confirmé :** utiliser la correspondance actuelle entre la rue sélectionnée et `ListeMunicipalite`; ne pas inventer une municipalité lorsqu'elle est ambiguë.
- **BR-002 — Confirmé :** les résultats et la municipalité reflètent la recherche et la sélection de rue courantes.
- **INV-001 — Obligatoire :** tout fragment HTML AJAX reste assaini avec `AMF.Security.safeHtml` avant insertion.
- **INV-002 — Obligatoire :** aucun script, handler inline ou code exécutable fourni par la réponse HTML n'est autorisé ou évalué.
- **INV-003 — Obligatoire :** l'initialisation reste locale au flux d'adresse; pas de changement global à `safeHtml` ou `AMFSubmit` sans nouvelle autorisation.

## 5. Scénarios

### SC-001 — Résultat inséré et municipalité déterminable
**Étant donné** une recherche canadienne réussie avec une municipalité déterminable, **quand** l'utilisateur saisit le code postal et active `BoutonRecherche`, **alors** le fragment assaini s'affiche et `Municipalite` reçoit la valeur déterminée sans rafraîchissement.

### SC-002 — Nouvelle sélection de rue après retour AJAX
**Étant donné** les résultats affichés, **quand** l'utilisateur change `RueAdresseInfo`, **alors** la sélection est traitée et `Municipalite` suit la règle métier existante.

### SC-003 — Municipalité ambiguë
**Étant donné** une sélection « autre » associée à plusieurs municipalités possibles, **quand** les résultats sont initialisés, **alors** la municipalité demeure vide et éditable tant qu'elle n'est pas déterminable sans ambiguïté.

### SC-004 — Protection XSS conservée
**Étant donné** une réponse fragment contenant du contenu script hostile, **quand** elle est insérée, **alors** le contenu exécutable est neutralisé, aucun script de réponse n'est lancé et l'initialisation vient uniquement de code de confiance.

## 6. Critères d'acceptation

| ID | Critère observable | Priorité | Scénario | Statut |
|---|---|---|---|---|
| AC-001 | Après une recherche valide, la municipalité déterminable est renseignée sans rafraîchissement. | Must | SC-001 | Confirmé par l'utilisateur — Chrome et Edge, 2026-10-08 |
| AC-002 | Après un changement de rue, l'interaction reste liée et la municipalité suit la règle métier. | Must | SC-002 | À vérifier |
| AC-003 | Le cas ambigu conserve le comportement existant (vide/éditable), sans valeur arbitraire. | Should | SC-003 | À vérifier |
| AC-004 | `safeHtml` est conservé; aucun script du fragment n'est exécuté; l'initialisation de confiance fonctionne après insertion. | Must | SC-004 | À vérifier |

## 7. Portée

- **Code candidat :** `Scripts/AMF.ValidationAdresse.js`, `Scripts/AMF.ValidationAdresse.Trouver.js`, vues de l'Area Client « ValidationAdresse » et, si indispensable, le point local d'insertion AJAX.
- **Tests candidats :** suite Playwright Intranet existante ou test ciblé sur réponse synthétique isolée si le parcours complet requiert une dépendance de données externe.
- **Référence de conception :** initialisation explicite après insertion du fragment assaini, selon le pattern du flux d'upload AJAX dans SPEC-20261007; aucun élargissement des balises permises par `safeHtml`.
- **Exclusions :** configuration et secrets; `NE_PAS_ARCHIVER.Scp.Extranet`; changements globaux aux helpers; données d'adresse réelles dans tests/logs.

## 8. TASK de cadrage

TASK-001 (cadrage du flux et définition des critères) est documentée dans `tasks.md`; validation de cadrage : **Validée**. TASK-002 est implémentée et reste **À valider**; la recherche nominale est rapportée fonctionnelle, mais les autres scénarios et le test Playwright restent ouverts.

## 9. Preuves et checkpoint

- **Preuves attendues :** test Playwright ciblé pour AC-001/AC-002; test de protection ou contrôle statique pour AC-004; non-régression des scénarios disponibles.
- **État des preuves :** AC-001/SC-001 est confirmé par l'utilisateur dans Chrome et Edge; aucune trace détaillée n'est fournie. Diagnostics statiques éditeur sans erreur sur les deux scripts JavaScript; le test Playwright ciblé existe et a été étendu, mais n'a pas été exécuté dans cette session. AC-002 à AC-004 restent à vérifier.
- **Checkpoint :** cadrage validé; correction locale de l'initialisation après insertion AJAX effectuée; prochaine étape : exécuter le test ciblé, corriger tout échec, puis vérifier la non-régression et confirmer le maintien du sink `safeHtml`.
