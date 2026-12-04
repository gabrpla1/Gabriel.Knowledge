# Traçabilité — SPEC-20261020-journaliser-detections-javascript

**État :** À valider

| Besoin | Code / symbole prévu | Validation prévue | Preuve | Statut |
|---|---|---|---|---|
| AC-001 : contexte contrôleur/action/vue/indicateurs en environnement unitaire | `LoggingWebFormView.Render()` dans `Scp.PortailAuthentifie.Web/Global.asax.vb` | Revue statique confirmée; test runtime du message restant | PREUVE-002; PREUVE-001 à faire | À valider |
| AC-002 : aucun avertissement sans détection | `LoggingWebFormView.Render()` | Revue statique confirmée; test runtime avec HTML sans marqueur restant | PREUVE-002; PREUVE-001 à faire | À valider |
| AC-003 : HTML inchangé | `LoggingWebFormView.Render()` | Écriture de la même chaîne confirmée statiquement; comparaison runtime restant | PREUVE-002; PREUVE-001 à faire | À valider |
| AC-004 : aucun HTML/JS/modèle/paramètre/URI/donnée personnelle dans le journal | Construction du message; normalisation des valeurs route et du chemin de vue | Revue statique confirmée; tests runtime des sorties restant | PREUVE-002; PREUVE-001 à faire | À valider |
| AC-005 : route data manquante tolérée | `ObtenirValeurRouteSecurisee` | Inspection statique confirmée; test runtime restant | PREUVE-002; PREUVE-001 à faire | À valider |
| AC-006 : aucun warning hors environnement unitaire | Condition de journalisation dans `LoggingWebFormView.Render()` | Revue statique du guard; test runtime en environnement non unitaire restant | PREUVE-002; PREUVE-001 à faire | À valider |
| TASK-001 : implémentation contextualisée | `LoggingWebFormView` et tests applicables | Diagnostics statiques sans erreur; revue statique confirmée; tests runtime encore à faire | PREUVE-001 à faire, PREUVE-002 obtenue | À valider |
