# Tâches — SPEC-20261008-affichage-section-recherche-pays

État du document : **Validé par l'utilisateur — TASK-002 réussie selon les scénarios manuellement vérifiés**.

## TASK-001 — Cadrer le comportement d'affichage
- **Objectif :** définir les résultats attendus de `SectionRecherche` pour chaque pays sélectionné.
- **Périmètre :** comportement de `RadioButtonPays` et affichage de `SectionRecherche`; fichier candidat `Scp.PortailAuthentifie.Web/Scripts/AMF.ValidationAdresse.js`.
- **Entrées :** demande utilisateur et inspection statique ciblée des vues, partials et script existants.
- **Résultat attendu :** AC-001 à AC-004 couvrent Canada, USA, Autre et le retour vers Canada.
- **Validation :** validation explicite du cadrage par l'utilisateur avant implémentation.
- **Propriétaire :** utilisateur / orchestrateur.
- **État :** Réussi.
- **Validation de cadrage :** Validée.
- **Preuve de validation de cadrage :** demande initiale de l'utilisateur confirmant explicitement que USA et Autre pays ne doivent pas afficher `SectionRecherche` et que Canada doit l'afficher; l'utilisateur a ensuite autorisé le suivi du processus et la création des artefacts.

## TASK-002 — Ajuster l'affichage selon le radio sélectionné
- **Objectif :** faire correspondre l'affichage de `SectionRecherche` au pays sélectionné.
- **Périmètre :** `Scp.PortailAuthentifie.Web/Scripts/AMF.ValidationAdresse.js` et `Scp.PortailAuthentifie.Web/Areas/Client/Views/ValidationAdresse/ValidationAdresse.aspx`; charger le script de gestion du changement de pays quel que soit le pays initial, et garder le script spécifique à la recherche Canada conditionnel.
- **Entrées :** TASK-001 cadrée et validée; AC-001 à AC-004.
- **Résultat attendu :** la section est visible pour Canada et absente pour USA et Autre; les remplacements AJAX du partial demeurent fonctionnels.
- **Validation :** inspection du diff et contrôles statiques; scénario navigateur ciblé si l'environnement de test est disponible.
- **Propriétaire :** dev-frontend.
- **État :** Réussi — confirmé par l'utilisateur le 2026-10-08 dans Chrome et Edge : Canada affiche `SectionRecherche`, USA et Autre la masquent, et les transitions successives avec retour vers Canada réaffichent la section.
- **Validation de cadrage :** Validée.
- **Preuve de validation de cadrage :** l'utilisateur a confirmé que USA initial se charge mais que le choix de Canada ne change pas la page, puis a explicitement autorisé l'ajustement ciblé de la vue en plus du script.
- **Preuve statique :** la vue charge `AMF.ValidationAdresse.js` sans condition et conserve le chargement de `AMF.ValidationAdresse.Trouver.js` conditionnel à Canada; le gestionnaire délégué transmet la valeur du radio à l'action AJAX. Diagnostics éditeur : aucune erreur sur les deux fichiers.
- **Receipt utilisateur (2026-10-08) :** validation manuelle rapportée dans Chrome et Edge couvrant les scénarios Canada affiché, USA masqué, Autre masqué et transitions successives avec retour vers Canada. Aucune trace détaillée fournie; il s'agit d'une confirmation utilisateur, pas d'un résultat de test automatisé.
- **Checkpoint (2026-10-08) :** AC-001 à AC-004 et scénarios liés SC-001 à SC-005 — Réussi / confirmé par l'utilisateur. Aucune preuve ou exécution automatisée n'est rapportée.

## Gate

TASK-001 est cadrée et validée. TASK-002 est rapportée réussie par l'utilisateur dans Chrome et Edge pour tous les scénarios décrits; cette validation est manuelle et aucune exécution automatisée n'est revendiquée.
