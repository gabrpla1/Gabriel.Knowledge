# Tâches — SPEC-20261020-journaliser-detections-javascript

**État global :** À valider

## TASK-001 — Ajouter le contexte MVC aux journaux de détection

- **Objectif :** localiser en environnement unitaire les vues partielles signalées en ajoutant contrôleur et action au journal existant; ne pas émettre ce warning dans les autres environnements.
- **Périmètre :** `Scp.PortailAuthentifie.Web/Global.asax.vb`; tests pertinents sous `Scp.PortailAuthentifie.Web.Tests/` si applicables.
- **Entrées :** contrôleur/action issus des données de route MVC, `ViewPath`, indicateurs de `ObtenirIndicateursJavaScript`.
- **Résultat attendu :** avertissement contextualisé seulement en présence d’indicateurs; HTML inchangé; aucun payload, contenu HTML/JS ni donnée de requête/modèle journalisés; contexte de route/vue uniquement après normalisation.
- **Validation :** vérifier environnements `Unitaire` et hors `Unitaire`, route data disponible/manquante, présence/absence de marqueur, égalité du HTML rendu, valeurs de route et chemin de vue bornés/nettoyés, absence de contenu HTML/JS/modèle/requête/URI dans les journaux.
- **Validation :** vérifier environnements `Unitaire` et hors `Unitaire`, route data disponible/manquante, présence/absence de marqueur, égalité du HTML rendu, valeurs de route et chemin de vue bornés/nettoyés, absence de contenu HTML/JS/modèle/requête/URI dans les journaux.
- **Propriétaire :** dev-backend après validation du cadrage.
- **État d’exécution :** À valider (implémentation faite; tests runtime non exécutés).
- **Validation de cadrage :** Validée.
- **Preuve de validation du cadrage :** confirmation explicite de l’utilisateur (`ok`) le 2026-10-20; confirmation de la restriction à l’environnement unitaire dans le tour suivant.
- **Preuves obtenues :** PREUVE-002 — diagnostics statiques sans erreur et revue statique finale du code et de la sécurité (2026-10-20).
- **Preuve restante :** PREUVE-001 — tests runtime/non-régression et vérification de l’identité du HTML rendu; non exécutés dans cette session.
