# SPEC-20261020 — Journaliser les détections JavaScript des vues partielles

**État :** Validée pour implémentation  
**Mode :** complet  
**Projet :** `scp-portail-authentifie` — `Scp.PortailAuthentifie.Web`  
**Date :** 2026-10-20

## Contexte

L’application détecte déjà certains marqueurs JavaScript dans le HTML rendu des vues partielles (`script-tag`, `javascript-url`, `inline-event-handler`) et journalise le chemin de la vue. La sanitisation SafeHtml avec DOMPurify a été temporairement retirée à la suite de régressions. L’objectif est de faciliter l’inventaire et la correction des cas avant sa réactivation.

**Faits confirmés :** le moteur personnalisé retourne `LoggingWebFormView` pour les vues partielles; le rendu journalise actuellement le chemin de la vue et les marqueurs détectés.  
**Besoin confirmé :** ajouter le contrôleur et l’action au contexte du journal.  
**Confirmé :** la journalisation ne prouve pas une injection et les marqueurs peuvent correspondre à du JavaScript légitime.

## Vocabulaire

| Terme | Définition | Statut |
|---|---|---|
| Marqueur JavaScript | Type reconnu par le scanner (`script-tag`, `javascript-url`, `inline-event-handler`). | Confirmé |
| Cas à analyser | Vue partielle et contexte MVC associés à un marqueur détecté. | Confirmé |
| Injection | Donnée non fiable interprétée dans un contexte exécutable; le scanner actuel ne l’établit pas à lui seul. | Confirmé |

## Use case

### UC-001 — Localiser une vue partielle signalée
- **Acteur :** équipe de maintenance/sécurité.
- **Déclencheur :** rendu d’une vue partielle contenant un marqueur reconnu dans l’environnement `Unitaire`.
- **Préconditions :** le rendu passe par le moteur `ViewEngineNouveauFormat`.
- **Flux nominal :** le scanner identifie les types de marqueurs; l’événement journalisé fournit contrôleur, action, chemin de vue et marqueurs.
- **Alternative :** si route data absente, le contexte correspondant est journalisé comme valeur inconnue/vide, sans échec du rendu.
- **Postcondition :** la réponse HTML est inchangée et le cas peut être localisé dans le code.

## Règles et invariants

- **BR-001 :** journaliser contrôleur, action, chemin de vue et marqueurs uniquement lorsqu’au moins un marqueur est détecté et que `ContexteExecution.Instance.Environnement` vaut `EnvironnementsExecution.Unitaire`. Statut : Confirmé (validation utilisateur, 2026-10-20).
- **BR-002 :** ne pas journaliser le contenu JavaScript/HTML, les valeurs issues des modèles, les paramètres de requête, l’URI ni les données personnelles. Le contexte est limité aux noms de route contrôleur/action normalisés, au chemin de vue normalisé et aux marqueurs fixes. Statut : Confirmé.
- **INV-001 :** l’ajout de journalisation ne modifie pas le HTML rendu ni le comportement de la vue. Statut : Confirmé.
- **INV-002 :** une détection est un signal de triage et ne doit pas être présentée comme preuve d’injection. Statut : Confirmé.

## Scénario

### SC-001 — Journalisation contextualisée d’un marqueur
Given une vue partielle rendue en environnement `Unitaire` avec un marqueur reconnu et des données de route MVC disponibles,  
When la vue est rendue,  
Then un avertissement indique les marqueurs, le contrôleur, l’action et le chemin de la vue,  
And le HTML retourné reste identique au HTML produit avant la journalisation.

### SC-002 — Aucun contenu potentiellement sensible dans le journal
Given le HTML rendu contient du JavaScript ou une valeur non fiable,  
When le marqueur est journalisé,  
Then seuls le contexte de routage et le chemin de vue normalisés ainsi que les types de marqueurs fixes sont consignés,  
And le contenu du script/HTML, les valeurs du modèle et les données de requête ne sont pas consignés.

### SC-003 — Aucun warning hors environnement unitaire
Given le HTML rendu contient un marqueur reconnu et l’environnement d’exécution n’est pas `Unitaire`,  
When la vue est rendue,  
Then aucun warning de détection JavaScript n’est journalisé,  
And le HTML est rendu normalement.

## Critères d’acceptation

| ID | Critère observable | Priorité | Scénarios | Statut |
|---|---|---|---|---|
| AC-001 | En environnement `Unitaire`, lorsqu’un marqueur est détecté, l’événement contient contrôleur, action, vue partielle et indicateurs. | Must | SC-001 | À vérifier |
| AC-002 | En l’absence de marqueur, aucun avertissement de détection n’est émis. | Must | SC-001 | À vérifier |
| AC-003 | Le corps HTML rendu est inchangé par la journalisation. | Must | SC-001 | À vérifier |
| AC-004 | Le JavaScript/HTML brut, les valeurs de modèle, les paramètres de requête, l’URI et les données personnelles ne sont pas ajoutés au journal; seuls les noms contrôleur/action et le chemin de vue normalisés, ainsi que les marqueurs fixes, sont consignés. | Must | SC-002 | À vérifier |
| AC-005 | Le journal indique un contexte de routage vide/inconnu sans faire échouer le rendu si une valeur manque. | Should | SC-001 | À vérifier |
| AC-006 | Hors environnement `Unitaire`, aucun warning de détection JavaScript n’est émis, même si un marqueur est détecté. | Must | SC-003 | À vérifier |

## Périmètre prévu

- Application : `Scp.PortailAuthentifie.Web/Global.asax.vb`.
- Tests existants pertinents sous `Scp.PortailAuthentifie.Web.Tests/`, si le comportement peut être couvert sans élargir le périmètre.
- Aucun changement de configuration, de sanitisation, de DOMPurify ou d’autres vues/composants.

## Preuves
- `PREUVE-001` : tests runtime/non-régression des environnements `Unitaire` et hors `Unitaire`, de l’absence de warning sans marqueur et de l’identité du HTML rendu. **À valider : non exécutés dans cette session.**
- `PREUVE-002` : diagnostics statiques sans erreur et revue lecture seule de la normalisation, des champs consignés et des arguments du logger. **Obtenue le 2026-10-20; aucun défaut bloquant statique relevé.**

## Questions ouvertes / risques

- Les marqueurs actuels peuvent signaler du JavaScript légitime; le journal est un inventaire de triage, pas un verdict de vulnérabilité.
- Les valeurs route contrôleur/action sont limitées à 100 caractères ASCII parmi lettres, chiffres, `_`, `-` et `.`; tout autre caractère est remplacé par `_`. Les valeurs absentes/vides ou non convertibles sont représentées par `inconnu`.
- Le chemin de vue est limité à 260 caractères ASCII parmi lettres, chiffres, `_`, `-`, `.`, `/`, `\` et `~`; tout autre caractère est remplacé par `_`. Un chemin absent ou vide devient `inconnu`.
- La revue statique confirme l’absence de payload/HTML/modèle/paramètres/URI dans les arguments du logger. Les tests runtime de la sortie réelle restent à effectuer.
- La stratégie de corrélation supplémentaire (identifiant de requête) n’est pas demandée et reste hors périmètre.

## Checkpoint

Bootstrap créé et cadrage TASK-001 confirmé par l’utilisateur (`ok`, 2026-10-20), puis restriction au seul environnement `Unitaire` confirmée. Implémentation de `Global.asax.vb` faite; AC-001 à AC-006 et sécurité vérifiés statiquement; diagnostics sans erreur. La validation runtime/les tests et l’identité du HTML en exécution ne sont pas prouvés. Statut TASK-001 : `À valider`; ne pas clôturer comme succès avant PREUVE-001. Aucun changement de configuration ni de code de sanitisation/DOMPurify.
