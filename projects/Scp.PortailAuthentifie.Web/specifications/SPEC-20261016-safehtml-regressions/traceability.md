# Traçabilité — SPEC-20261016-safehtml-regressions

**Statut :** 68 occurrences réconciliées statiquement ; décisions par sink, validation runtime et incident de périmètre à traiter.

| ID | Élément à démontrer | Code / symbole / fonctionnalité | Test ou contrôle | Preuve | Statut |
| --- | --- | --- | --- | --- | --- |
| AC-001 | Inventaire des fonctionnalités exposées relié à des sources, niveau de certitude explicite | 68 occurrences = 59 appels dans 21 fichiers + 9 non-appels ; matrice dans `impact-analysis.md` | Contrôle des appels, références et classification ; exécution des scénarios demeure à faire | PR-001 | Inventaire statique complet ; runtime À valider |
| AC-002 | Causes communes séparées des hypothèses, impacts et pistes sûres | F-001 historique (alerte retirée), F-002 à F-006 et familles d’usage dans `impact-analysis.md` | Revue des causes et reproduction des symptômes | PR-001 | Statique documenté ; runtime À valider |
| AC-003 / INV-001 | Recommandations préservant la protection anti-injection | Liste blanche maintenue ; pistes scripts externes, événements délégués, `.text()` selon contexte | Revue de sécurité et tests positifs/négatifs après toute correction | PR-001 | Documenté ; revue/test À valider |
| AC-004 / INV-002 | Respect du périmètre et absence de modification applicative par cette intervention documentaire | Retrait utilisateur de l’alerte dans le code ; cette intervention n’a édité que la mémoire ; recherche antérieure trop large ayant retourné des extraits exclus | Vérifier le périmètre des changements et ne pas réutiliser/reproduire les extraits exclus | Inspection actuelle de `AMF.Security.js`, déclaration d’incident dans `impact-analysis.md` | Non satisfait strictement en raison de l’incident antérieur ; contenu exclu non réutilisé |
| AC-005 | Chacun des 59 appels possède un contrat, une décision et une preuve ou un statut ouvert explicite | Matrice des 21 fichiers ; TASK-002 à TASK-018 | Réconcilier 68 = 59 + 9 et contrôler chaque décision | PR-001 puis PR-018 | Classification initiale faite ; décisions exhaustives À valider |
| AC-006 / TASK-019 | Distinguer ASCX actif rendu normalement, injecté via `safeHtml` ou non corrélé | 324 ASCX ; familles Communication, Formation, Experts, ÉtatComptePaiement et Période probatoire ; `Consulter.Paiement` comme cas non corrélé au sanitizer | Recherche lexicale bornée puis chaîne endpoint → partial → sink | PR-019 | Cinq familles confirmées statiquement ; TASK-010 et contrats isolés À valider |
| TASK-001 | Rapport d’impact complet et vérifiable | `impact-analysis.md` | Revue des références, matrice des fichiers, exécution des scénarios Playwright/navigateur | PR-001 | Statique enrichi ; runtime et décisions individuelles À valider |
| TASK-002 | Cinq messages textuels | `Scripts/AMF.DivulgationTier.js` | Texte normal et métacaractères HTML | PR-002 | À faire |
| TASK-003 à TASK-005 | Six fragments Offre Internet, scripts, événements et fenêtre Telerik | `AMF.SaisieOffreInternet.js`, deux partials et dépendance Recherche PM | Scénarios espace, produit, prêteur, rechargements successifs | PR-003 à PR-005 | À faire |
| TASK-006 | Trois attributs MVC passifs strictement nommés | `AMF.Security.safeHtml` et formulaires dynamiques | Sanitisation positive/négative et validation unobtrusive | PR-006 | À faire ; besoin runtime à confirmer |
| TASK-007 | Deux sinks téléchargement et comportements inline associés | `AMF.PieceJustificative.js`, `AMF.SectionTelechargement.js`, partial partagé | Ajout, remplacement et suppression répétés | PR-007 | À faire |
| TASK-010 | Neuf sinks mutualisés | `AMF.Commun.js` et appelants | Matrice des contrats et décisions | PR-010 | À faire |
| TASK-011 | Huit sinks communication | `AMF.TransmissionCommunication.js` et six ASCX associés | Structure, scripts, événements, widgets et callbacks | PR-011, PR-019 | Perte de contenu actif confirmée statiquement ; runtime À valider |
| TASK-012 | Huit sinks Qualification | Deux scripts Formation et trois partials de détail | Ajout/modification/suppression, datepickers, états et Annuler | PR-012, PR-019 | Perte de contenu actif confirmée statiquement ; runtime À valider |
| TASK-013 | Dix sinks Assurance, Experts et Certificat | Quatre familles de scripts Octroi | Contrats par variante et initialisations existantes | PR-013, PR-019 | Experts confirmés ; Assurance et Certificat partiellement ouverts |
| TASK-014 | Quatre sinks Comptes, Adhésion et Incident | Quatre scripts isolés | Contrat et scénario par fragment | PR-014, PR-019 | ÉtatComptePaiement confirmé ; trois contrats à revérifier |
| TASK-015 | Trois sinks Administrateur DSR | `AMF.SaisieDossierDsr.js` et partial | HTML avant/après et validation MVC | PR-015, PR-019 | Fragment passif confirmé statiquement ; runtime À valider |
| TASK-016 | Trois sinks passifs/autres sections | Formulaire générique, ESM, période probatoire | Structure, valeurs et décision texte/HTML | PR-016, PR-019 | Période probatoire confirmée ; deux contrats ouverts |
| TASK-017 | Un sink Recherche personne morale | `AMF.RecherchePersonneMorale.js` | Recherche, sélection et réouverture | PR-017 | À faire |
| TASK-018 / AC-005 | Clôture occurrence par occurrence | 59 appels + 9 non-appels | Réconciliation et présence d’une décision/preuve par appel | PR-018 | À faire |
| TASK-020 / INV-001 | Diagnostic temporaire des suppressions DOMPurify | `Scripts/AMF.Security.js`, `safeHtmlDiagnostic()` | Inspection statique et diagnostics éditeur ; contrôle hostile/autorisé non exécuté | PR-020 | Implémenté statiquement ; validation navigateur À valider |
| TASK-021 / INV-001 exception DEV | Séparer fonction diagnostic sûre et bypass temporaire partagé | `safeHtmlDiagnostic()`, `safeHtmlBypass()`, route temporaire de `safeHtml()` | Diagnostics éditeur réussis ; scénario navigateur et vérification de livraison hors production non effectués | PR-021 | Implémenté statiquement ; À valider ; risque XSS actif dans le DEV partagé |
| TASK-008 à TASK-009 | Validation runtime, revue et clôture | Tous les changements effectivement retenus | Tests, erreurs, revue qualité et sécurité | PR-008 à PR-009 | À faire après implémentations autorisées |

## Contrôles runtime restant à effectuer

- Vérifier en navigateur l’absence de dialogue dans le flux Offre Internet et l’état des initialisations après sanitisation.
- Vérifier la validation client des partials MVC après insertion et inspecter les attributs réellement rendus.
- Exécuter les scénarios Playwright Offre Internet et signalement d’incident ; vérifier les dialogues inattendus et consigner uniquement les résultats obtenus.
- Cartographier les endpoints et partials correspondant aux usages upload et aux autres familles avant de qualifier un symptôme comme reproduit.
- Exécuter TASK-010 à TASK-017 pour remplacer la classification probable par des contrats vérifiés, puis produire PR-018.
