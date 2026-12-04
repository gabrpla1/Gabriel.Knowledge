# Brainstorm — Régressions liées à SafeHtml

**Statut :** Pistes mises à jour après audit statique ; causalité runtime non démontrée.

## Reformulation

Un changement de sécurité autour de `safeHtml` aurait pu empêcher des comportements d’interface existants. L’audit doit déterminer quels comportements, quels usages de rendu et quels mécanismes sont effectivement liés, sans réduire la protection contre les injections.

## Causes observées et hypothèses restantes

| Piste / statut | Symptôme possible | Indice / constat statique | Options sûres à évaluer |
| --- | --- | --- | --- |
| Alerte synchrone dans `safeHtml` — retirée par l’utilisateur | Dialogue bloquant sur la version précédente, lorsqu’une réponse contenait un bloc `<script>` | L’appel `alert()` est absent de la source actuelle ; vérification statique effectuée, test navigateur non exécuté | Aucun changement additionnel proposé pour l’alerte ; valider son absence en navigateur et conserver le sanitizer |
| Scripts/attributs actifs supprimés — comportement confirmé, effet métier à valider | Initialisations, widgets ou interactions manquants dans les fragments | Liste blanche exclut `script`, `on*`, `iframe`; partials Offre Internet reposent sur script/onclick/iframe | Déplacer l’initialisation dans JS de confiance, événements délégués ; ne pas élargir globalement la liste blanche |
| Attributs MVC de validation absents de la liste blanche — risque à vérifier | Messages de validation non associés ou validation client dégradée | Vues utilisent `Html.ValidationMessageFor`; HTML runtime non capturé | Vérifier le HTML rendu et n’autoriser que les attributs nécessaires après revue |
| HTML utilisé pour un message texte — hypothèse selon le contenu | Texte ou message de validation altéré par le traitement HTML | Plusieurs sinks reçoivent `validationMessage`, `data.Resultat`, `data.Erreur` ou des instructions | Utiliser `.text()` si le contrat est du texte ; isoler les fragments HTML assainis |
| Attribution de l’impact à toutes les fonctionnalités — non confirmée | Les usages sont exposés mais pas nécessairement défaillants | 59 appels statiques ; aucun Playwright ciblant directement `safeHtml` repéré et aucune exécution effectuée | Valider chaque famille via réponse réelle et test correspondant avant conclusion runtime |

## Décomposition de l’inventaire

- Les 68 résultats de recherche comprennent 59 appels exécutables et neuf références non appelantes.
- Les 59 appels se répartissent provisoirement en cinq contrats texte, deux HTML passifs, 38 partials interactifs, cinq widgets privilégiés et neuf contrats mutualisés inconnus ou mixtes.
- Treize appels disposent déjà d’un correctif ou d’une qualification précise, un sink Recherche personne morale reste conditionnel et 45 appels nécessitent une qualification par famille.
- La similarité syntaxique `.html(AMF.Security.safeHtml(...))` ne prouve pas l’identité des contrats ni des correctifs.

## Stratégie graduelle retenue pour le cadrage

1. Réconcilier les occurrences et exclure explicitement commentaires, définition et export du périmètre fonctionnel.
2. Confirmer le contrat serveur de chaque sink avant de choisir `.text()`, HTML assaini ou initialisation externe.
3. Prioriser les contrats textuels confirmés et les régressions statiquement étayées Offre Internet/Téléchargement.
4. Qualifier les familles restantes sans appliquer par analogie un correctif global.
5. N’ajouter à l’allow-list que les attributs passifs dont l’usage et l’innocuité sont prouvés, avec tests positifs et négatifs.
6. Clôturer seulement lorsque les 59 appels possèdent une décision et une preuve ou un statut ouvert explicite.

## Critères de choix

1. Préserver la prévention des injections dans tous les contextes.
2. Rétablir uniquement le comportement fonctionnel attendu, avec une politique minimale et explicite.
3. Prouver les cas légitimes et les cas malveillants par des tests ciblés.
4. Éviter une confiance générale dans les chaînes ou un rendu HTML non fiable.
5. Préférer un petit correctif réversible par contrat à une modification universelle des 59 appels.

## Décisions et limites

- Aucune correction n’est implémentée ou autorisée dans ce lot d’audit.
- La protection DOMPurify et l’exclusion des scripts/gestionnaires d’événements ne doivent pas être neutralisées globalement.
- L’utilisateur a retiré la boîte `alert()` ; son absence est confirmée par inspection statique. La validation navigateur reste à faire. Cette session n’a modifié que les documents.
- Les tests Playwright candidats n’ont pas été exécutés ; les symptômes runtime restent à valider.
- Une conversion globale des 59 appels vers `.text()` casserait les fragments HTML légitimes. À l’inverse, autoriser globalement `script`, `on*`, `iframe`, tous les attributs `data-*` ou exécuter les scripts retirés recréerait une surface d’injection.
- Les profils DOMPurify par type de contenu restent une option architecturale ultérieure. Ils ne remplacent pas la qualification préalable des contrats et ne font pas partie des correctifs immédiats.
- Une recherche antérieure trop large a retourné des extraits du dossier explicitement exclu. Aucun extrait n’est reproduit ou utilisé dans les constats ; l’incident est signalé et empêche de déclarer le respect strict du périmètre.
