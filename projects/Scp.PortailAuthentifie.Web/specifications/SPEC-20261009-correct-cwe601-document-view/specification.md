# SPEC-20261009-correct-cwe601-document-view

- **État :** Brouillon — implémentation source partielle; TASK-001 bloquée sur la validation de livraison
- **Date :** 2026-10-09
- **Mode :** complet
- **Projet :** Scp.PortailAuthentifie.Web
- **Périmètre mémoire :** `projects/Scp.PortailAuthentifie.Web/specifications/SPEC-20261009-correct-cwe601-document-view/`

## 1. Contexte

Fortify rapporte une nouvelle vulnérabilité CWE-601 sur le parcours d'ouverture d'une pièce justificative : valeur `.val()` de `.amf-piece-cle-session-document` → `afficherFormulaire` → `afficherFormulaireSelonNom` → construction de l'URL → `window.open` dans `ouvrirFenetre`.

- **Acteur :** utilisateur du portail ouvrant le document associé à une pièce justificative.
- **Bounded context :** consultation des documents de pièces justificatives dans le portail authentifié.
- **Confirmé par le rapport fourni :** la source est la valeur lue dans `AMF.PieceJustificative.js` et le sink est `window.open` dans `AMF.Commun.js`.
- **Confirmé par revue statique le 2026-10-09 :** `afficherFormulaireSelonNom` construit la cible depuis `window.urlBase` et la route constante `Document/ValiderEtAfficher`; la valeur d'entrée est ajoutée comme `query` sans encodage dans la source actuelle. `ouvrirFenetre` remet l'URL à `window.open`.
- **Confirmé par revue statique le 2026-10-09 :** `DocumentControllerBase` valide que la clé existe dans la session avant la consultation; les méthodes de création examinées produisent une clé hexadécimale de 32 caractères à partir d'un GUID aléatoire.
- **Confirmé par revue statique le 2026-10-09 :** `afficherFormulaire` est partagé par les parcours facture, pièce justificative et contexte de téléchargement; le sink générique `ouvrirFenetre` sert aussi à d'autres navigations. Tout changement doit donc être limité à la construction de l'URL du document, pas à une politique globale d'ouverture de fenêtre.
- **Confirmé par revue statique le 2026-10-09 :** la suite Playwright comporte des parcours d'upload et un contrôle d'ouverture de popup/document, mais aucun test ciblé trouvé pour la manipulation de la clé du lien d'une pièce justificative.
- **Confirmé par revue statique le 2026-10-09 :** en mode scripts minifiés, le layout charge `AMF.Scripts.min.js` au lieu de `AMF.Commun.js`; la version minifiée consultée contient une implémentation antérieure de l'ouverture du document. La génération du bundle doit être confirmée avant son éventuelle mise à jour.
- **Inféré :** dans le code consulté, le paramètre contrôlé n'est pas directement l'URL cible; l'origine et le chemin sont fixes. Le signalement peut donc être une alerte de taint de paramètre plutôt qu'une redirection externe réalisable, mais l'absence d'injection via `query` et l'acceptation par Fortify restent à démontrer.
- **Confirmé par le projet de build :** `AMF.Commun.js` entre dans l'ensemble `@(JS)`; la tâche `MinifyTask` régénère `Scripts/AMF.Scripts.min.js`. Le bundle est généré et ne doit pas être corrigé indépendamment de la source.
- **Objectif :** corriger le flux ciblé et répondre à Fortify sans introduire de nouvelle redirection arbitraire ni casser les autres consommateurs des fonctions partagées.
- **Non-objectifs :** modifier le flux Telerik d'obtention d'adresse, changer la politique générale de `ouvrirFenetre`, toucher la configuration ou le projet legacy exclu.

## 2. Vocabulaire

| ID | Terme | Définition | Statut |
| --- | --- | --- | --- |
| VOC-001 | Clé de session document | Valeur opaque permettant au contrôleur de retrouver le document dans la session courante | Confirmé par revue statique, format à revalider |
| VOC-002 | Cible de navigation | URL remise à `window.open` | Confirmé |
| VOC-003 | Redirection ouverte | Navigation vers une destination externe influençable par une donnée non fiable | À valider pour le flux signalé |

## 3. Cas d'utilisation

### UC-001 — Ouvrir une pièce justificative

- **Acteur :** utilisateur authentifié.
- **Déclencheur :** clic sur le lien d'un document présent dans une pièce justificative.
- **Préconditions :** clé de session document présente et document accessible dans la session courante.
- **Flux nominal :** le client valide/encode la clé, construit une URL de destination fixe de l'application, puis ouvre le document.
- **Alternative :** clé absente ou invalide : aucune navigation n'est ouverte.
- **Postconditions :** le document demeure consultable; la valeur de clé ne peut pas changer l'origine ou la route de destination.

## 4. Règles et invariants

- **BR-001 — À valider :** seules les clés de document produites par le mécanisme de session sont acceptées.
- **INV-001 — Obligatoire :** la donnée de la pièce ne peut déterminer ni le schéma, ni l'hôte, ni le chemin de la destination de navigation.
- **INV-002 — Obligatoire :** le paramètre de clé est encodé comme valeur de requête et ne peut injecter d'autres paramètres ou fragments.
- **INV-003 — Obligatoire :** les consommateurs existants de `afficherFormulaire` et `ouvrirFenetre` conservent leurs comportements fonctionnels.
- **INV-004 — Obligatoire :** le bundle livré est cohérent avec les sources JavaScript modifiées.

## 5. Scénarios

### SC-001 — Clé valide

**Étant donné** une clé de document produite par l'application, **quand** l'utilisateur active le lien de la pièce, **alors** le navigateur ouvre la route interne prévue avec la clé transmise comme un seul paramètre de requête.

### SC-002 — Valeur forgée

**Étant donné** une valeur manipulée contenant des séparateurs de requête, fragment ou une URL externe, **quand** le lien est activé, **alors** la valeur est rejetée ou traitée uniquement comme valeur encodée et ne modifie jamais la destination.

### SC-003 — Autres consommateurs

**Étant donné** les autres appels existants aux fonctions partagées, **quand** le correctif du flux de pièce est appliqué, **alors** leurs destinations et paramètres légitimes restent inchangés.

### SC-004 — Bundle

**Étant donné** une compilation avec l'option de scripts minifiés, **quand** le bundle est servi, **alors** il contient le même comportement sécurisé que les sources.

## 6. Critères d'acceptation

| ID | Critère observable | Priorité | Scénario lié | Statut initial |
| --- | --- | --- | --- | --- |
| AC-001 | Une clé valide ouvre uniquement la route interne de consultation du document. | Must | SC-001 | À vérifier |
| AC-002 | Une valeur forgée ne peut produire une navigation externe ni injecter un paramètre/fragment supplémentaire. | Must | SC-002 | À vérifier |
| AC-003 | Les autres consommateurs des helpers partagés ne régressent pas. | Must | SC-003 | À vérifier |
| AC-004 | Les sources et le bundle minifié livré restent synchronisés. | Must | SC-004 | À vérifier |

## 7. Périmètre initial

- **Sources annoncées :** lecture de `Scripts/AMF.PieceJustificative.js`; correctif local réalisé dans `Scripts/AMF.Commun.js` au constructeur de l'URL de document, sans changement de `ouvrirFenetre` global.
- **Bundle conditionnel :** `Scripts/AMF.Scripts.min.js`, généré par `MinifyTask` à partir des sources si le mode minifié est utilisé.
- **Tests :** tests non modifiés. Le rapport Fortify est la preuve rouge disponible; aucune réanalyse Fortify ni exécution runtime n'a été réalisée. Toute création/modification de fichiers de test requiert une validation de périmètre distincte.
- **Exclusions :** `NE_PAS_ARCHIVER.Scp.Extranet`, configuration sensible, données et valeurs réelles, flux d'obtention d'adresse/Telerik, autres helpers sans lien.

## 8. TASK

Voir `tasks.md`. TASK-001 a reçu une validation de cadrage humaine explicite le 2026-10-09; l'implémentation peut commencer dans le périmètre approuvé.

## 9. Traçabilité et preuves

Voir `traceability.md`. Preuves : `PR-001 — inspection statique source`, `PR-002 — diagnostics et contrôles syntaxiques rapportés`, `PR-003 — bundle/Fortify/runtime en attente`.

## 10. Checkpoint inline

- **Phase :** Spec Bootstrap, Discover, Brainstorm et Specify terminés.
- **État :** tâche bloquée; critères AC-001 à AC-004 non clôturés.
- **Décision :** privilégier un correctif local au flux de document; ne pas durcir globalement `ouvrirFenetre`.
- **Preuves :** source modifiée; revues statiques; diagnostics et contrôles syntaxiques rapportés passés. Bundle, Fortify et tests runtime non validés.
- **Blocage :** `MinifyTask` régénère aussi un artefact CSS hors du périmètre d'écriture autorisé.
- **Prochain pas :** obtenir une autorisation couvrant la génération couplée du bundle et du CSS généré (ou un mécanisme de génération JavaScript seul); régénérer le bundle, tester l'application et relancer Fortify.
