# SPEC-20261015-correction-historique-incident-securite

**Statut :** À valider  
**Mode :** complet  
**Projet :** scp-portail-authentifie  
**Date de création :** 2026-10-15  
**Owner team :** equipe-a  

## 1. Contexte

Après la migration vers .NET Framework 4.8.1 / MVC 5 et les corrections de vulnérabilités DOM XSS, le clic sur le bouton d’historique d’un incident fermé déclenche une requête vers l’action `Index` du contrôleur `GestionIncidentSecuriteController`.

Le comportement attendu est le suivant : la requête POST vers `_RemplirGrilleHistoriqueTransmission` doit être exécutée, la grille `DivGrilleHistoriqueTransmission` doit devenir visible et l’utilisateur doit pouvoir télécharger un document historique.

La cause analysée est l’injection de la vue partielle avec `AMF.Security.safeHtml()`. Le script inline de la vue partielle est supprimé par DOMPurify. Le bouton n’est alors plus intercepté par JavaScript et effectue une soumission HTML native vers `Index`, qui est une action `GET` uniquement.

## 2. Périmètre

### Inclus

- `GestionIncidentSecuriteController` comme contrat existant, sans modification fonctionnelle.
- `Index.aspx` pour héberger la grille Telerik dans un contenu non injecté par AJAX.
- `SelectionIncidentSecurite.ascx` pour conserver uniquement le détail et le bouton d’action.
- `AMF.GestionIncidentSecurite.js` pour le gestionnaire délégué et le rechargement de la grille.
- Le scénario Playwright `EXTRANET-SIGNAL-INCIDENT-003-PM - consulte l'historique après fermeture`.

### Exclus

- Modification de `AMF.Security.js` ou de la liste de balises autorisées.
- Ajout d’une action POST `Index`.
- Modification de la configuration, des secrets, des chaînes de connexion ou des fichiers exclus par le manifeste.
- Remplacement global de Telerik MVC.

## 3. Faits et hypothèses

| Élément | Statut | Preuve ou justification |
|---|---|---|
| `Index` existe dans le contrôleur et est limité à HTTP GET | Confirmé | Contrôleur analysé le 2026-10-15 |
| `_RemplirGrilleHistoriqueTransmission` est une action HTTP POST | Confirmé | Contrôleur analysé le 2026-10-15 |
| La vue partielle contenait un script inline pour intercepter le bouton | Confirmé | Vue partielle analysée le 2026-10-15 |
| `safeHtml()` supprime les scripts inline | Confirmé | Allowlist DOMPurify sans balise `script` |
| La soumission vers `Index` est la cause de l’exception MVC | Inféré fortement | Cohérence entre la méthode HTTP attendue et la stack trace |
| Le scénario Playwright passe après correction | À valider | Exécution runtime non réalisée dans cette session |

## 4. Vocabulaire

| ID | Terme | Définition | Statut |
|---|---|---|---|
| VOC-001 | Incident fermé | Incident dont l’état affiché est `Fermé` | Confirmé |
| VOC-002 | Historique des soumissions | Grille listant les transmissions de l’incident sélectionné | Confirmé |
| VOC-003 | Vue partielle | Réponse AJAX `_SelectionnerIncidentSecurite` injectée dans la page | Confirmé |
| VOC-004 | Grille historique | Grille Telerik `grilleHistoriqueTransmission` | Confirmé |

## 5. Cas d’utilisation

### UC-001 — Consulter l’historique d’un incident fermé

- **Acteur :** personne morale authentifiée.
- **Déclencheur :** clic sur le bouton `Historique des soumissions`.
- **Préconditions :** un incident fermé est sélectionné ; la page de gestion est chargée.
- **Flux nominal :**
  1. La vue partielle de sélection est injectée dans `incident-selection-content`.
  2. Le bouton est intercepté par le gestionnaire délégué externe.
  3. La soumission native est annulée.
  4. La grille Telerik est rechargée par `rebind()`.
  5. `_RemplirGrilleHistoriqueTransmission` retourne HTTP 200.
  6. `DivGrilleHistoriqueTransmission` devient visible.
  7. L’utilisateur peut télécharger une transmission.
- **Postcondition :** l’historique de l’incident sélectionné est affiché sans navigation vers `Index`.

## 6. Règles et invariants

- **BR-001 :** la consultation de l’historique utilise `_RemplirGrilleHistoriqueTransmission`, et non `Index`.
- **BR-002 :** `Index` reste une action GET et ne reçoit pas la soumission du bouton historique.
- **INV-001 :** aucune balise `script` ne doit être ajoutée à l’allowlist de `safeHtml()` pour corriger cette fonctionnalité.
- **INV-002 :** la grille Telerik doit être initialisée dans un rendu de page principal, non dans le HTML partiel sanitizé.
- **INV-003 :** le détail AJAX reste injecté avec `AMF.Security.safeHtml()`.

## 7. Scénarios Given/When/Then

### SC-001 — Clic sans soumission vers Index

**Given** un incident fermé sélectionné  
**When** l’utilisateur clique sur le bouton d’historique  
**Then** la soumission native est annulée  
**And** aucune requête POST vers `Index` n’est générée  
**And** une requête POST vers `_RemplirGrilleHistoriqueTransmission` est générée.

### SC-002 — Affichage de l’historique

**Given** `_RemplirGrilleHistoriqueTransmission` retourne HTTP 200  
**When** la grille termine son `rebind()`  
**Then** `DivGrilleHistoriqueTransmission` est visible  
**And** le bouton accessible `Télécharger` est présent.

### SC-003 — Préservation de la protection XSS

**Given** une réponse HTML de sélection d’incident  
**When** elle est injectée dans la page  
**Then** elle passe toujours par `AMF.Security.safeHtml()`  
**And** aucun script inline provenant de la vue partielle n’est exécuté.

## 8. Critères d’acceptation

- **AC-001 — Priorité haute :** le clic historique ne déclenche plus l’exception MVC `HandleUnknownAction` sur `Index`.
- **AC-002 — Priorité haute :** le test observe une requête POST vers `_RemplirGrilleHistoriqueTransmission` avec un statut HTTP 200.
- **AC-003 — Priorité haute :** `DivGrilleHistoriqueTransmission` devient visible et contient un bouton `Télécharger`.
- **AC-004 — Priorité haute :** le téléchargement ouvre une nouvelle page et reçoit une réponse PDF HTTP 200.
- **AC-005 — Priorité haute :** `safeHtml()` reste utilisé et la liste des balises autorisées n’est pas affaiblie.
- **AC-006 — Priorité moyenne :** aucun contrôleur, fichier de configuration sensible ou composant legacy exclu n’est modifié.

## 9. Implémentation réalisée

- La grille Telerik a été déplacée dans `Index.aspx`.
- La vue partielle ne rend plus la grille ni de script inline.
- Le détail partiel est injecté dans `incident-selection-content`.
- Le gestionnaire du bouton est délégué depuis `AMF.GestionIncidentSecurite.js`.
- Le clic appelle `rebind()` sur `grilleHistoriqueTransmission`.
- Le panneau `detail-selection-incident-securite` contient les flottants du détail et la grille est forcée sous le panneau de sélection avec une largeur centrée.
- Un fallback AJAX conserve le comportement attendu si l’instance Telerik n’est pas disponible.

## 9.1 Correction de mise en page

La structure legacy utilise des éléments flottants (`fieldsetBoxTitre`, `fieldsetBoxMid` et `fieldsetBoxBot`). Le conteneur du détail ne calculait donc pas correctement la hauteur du contenu avant l’affichage de la grille. La grille pouvait remonter visuellement et recouvrir les champs ou les boutons.

La correction ajoute un conteneur avec `clear: both` et `overflow: hidden` autour du détail et de la grille. La grille conserve une largeur relative et une marge automatique afin de rester centrée sous le bouton historique.

## 10. Preuves

- **P-001 — Diagnostic statique :** aucun diagnostic signalé sur les trois fichiers applicatifs modifiés et le test Playwright, vérifié le 2026-10-15.
- **P-002 — Test Playwright :** à exécuter ; scénario cible `EXTRANET-SIGNAL-INCIDENT-003-PM - consulte l'historique après fermeture`.
- **P-003 — Revue manuelle :** la grille est rendue dans la page principale et le contenu partiel reste sanitizé, vérifié le 2026-10-15.
- **P-004 — Contrôle de mise en page statique :** `detail-selection-incident-securite` et `incident-selection-content` contiennent les flottants ; `DivGrilleHistoriqueTransmission` est placé après le contenu de sélection avec `clear: both` et centrage relatif, vérifié le 2026-10-15.

## 11. Checkpoint

- **Phase courante :** Verify — preuve runtime à obtenir.
- **TASK suivante :** exécuter le scénario Playwright ciblé.
- **Décision :** ne pas réintroduire de script inline et ne pas ajouter `script` dans DOMPurify.
- **Blocage :** l’exécution du test runtime n’a pas été disponible dans cette session.
- **Statut de clôture :** interdit tant que P-002 n’est pas obtenu.
