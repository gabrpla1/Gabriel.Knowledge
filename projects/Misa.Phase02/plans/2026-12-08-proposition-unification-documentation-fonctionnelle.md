# Proposition — Unifier la documentation fonctionnelle

**Date :** 2026-12-08  
**Statut :** Proposition enrichie — stratégie de coexistence des URL à confirmer  
**Périmètre :** documentation MkDocs des onze domaines de Misa.Phase02  
**Décision demandée :** confirmer la période de coexistence des anciennes URL avant la bascule.

## Résumé exécutif

Les domaines disposent aujourd’hui de sites MkDocs séparés, chacun avec son propre index de recherche. Le portail de Référentiel fournit des liens entre les domaines, mais la recherche ne traverse pas les sites. Je recommande un **site MkDocs unique et une recherche globale**, avec une page d’accueil orientée vers les besoins des lecteurs et un accès par domaine.

La proposition conserve les sources organisées par domaine et vise à générer un seul corpus de publication et un seul index de recherche. Elle ne recommande ni la fusion manuelle des fichiers Markdown ni la suppression des sites existants avant validation des droits, des URL et du processus de publication.

## Constats de l’inventaire

État relevé le 2026-12-08 dans le workspace :

- 11 sites MkDocs, avec configurations, thème Material et plugin de recherche semblables, mais maintenus séparément.
- Environ 630 fichiers Markdown et 199 rubriques numérotées recensés dans les onze domaines.
- 44 rubriques contiennent d’autres pages Markdown que leur index principal; les 155 autres ne contiennent que cet index. Il s’agit d’un constat sur les fichiers Markdown, pas d’une preuve d’absence d’images ou d’autres ressources.
- 83 index de rubrique contiennent la mention « À venir ».
- Les menus sont en majorité construits par des fichiers `.pages`; Référentiel possède une rubrique Migration supplémentaire. Les configurations MkDocs n’activent pas toutes les mêmes options.
- La page d’accueil de Référentiel agit déjà comme répertoire des domaines, mais elle ne fournit pas une recherche inter-sites.

Ces chiffres servent à orienter la proposition. Ils ne constituent pas une revue éditoriale des quelque 630 pages et n’établissent pas que les rubriques sans contenu sont inutiles.

## Objectifs et hors périmètre

### Objectifs

1. Offrir un seul champ de recherche qui interroge le contenu publié des onze domaines.
2. Donner deux chemins de navigation simples : par domaine et par sujet transversal.
3. Conserver l’origine de chaque résultat visible pour aider à comprendre son contexte.
4. Réduire la duplication de configuration MkDocs et rendre le menu cohérent.
5. Préserver les sources, les liens utiles et les règles d’accès existantes pendant la transition.

### Hors périmètre de cette proposition

- Réécrire, fusionner ou supprimer les pages existantes.
- Décider quelles rubriques métier doivent être retirées.
- Modifier les permissions d’accès ou rendre public un contenu actuellement restreint.
- Choisir une URL de publication avant validation par les responsables concernés.
- Implémenter la chaîne de génération, la migration ou le déploiement.

## Options considérées

| Option | Avantage | Limite | Avis |
| --- | --- | --- | --- |
| Portail avec liens vers les onze sites actuels | Faible coût initial; conserve les pipelines | Les recherches restent séparées : le problème principal persiste | Ne répond que partiellement au besoin |
| Site MkDocs unique et index de recherche commun | Une recherche globale; navigation et thème cohérents | Demande un assemblage de sources et une migration contrôlée des URL | **Option recommandée** |
| Recherche fédérée entre sites | Laisse les sites et déploiements indépendants | Demande davantage d’infrastructure et produit des expériences de recherche multiples | À considérer seulement si l’indépendance des sites est obligatoire |

## Proposition d’expérience

Les maquettes associées sont intégrées ci-dessous. Les liens de recherche, les nombres et les contenus visibles sont des éléments de conception, pas des données dynamiques déjà disponibles.

### Bureau

![Maquette de la page d’accueil unifiée sur ordinateur](./2026-12-08-maquette-documentation-bureau.svg)

### Mobile

![Maquette de la page d’accueil unifiée sur mobile](./2026-12-08-maquette-documentation-mobile.svg)

### Navigation proposée

- **Accueil** : recherche globale, accès rapides, cartes des domaines et accès aux sujets transversaux.
- **Domaines fonctionnels** : Client, Communication, Demande, Droit d’exercice, Finances, Gestion documentaire, Qualification et Valeur mobilière; chaque domaine est sous responsabilité éditoriale des équipes TI.
- **Documentation transversale** : Référentiel, Fondation et Sécurité, sous responsabilité des équipes TI et accessibles comme parcours transversaux sans retirer leurs contenus existants.
- **Sujets** : Vision, Processus, Données, Architecture, Sécurité, Essais, Environnements, Déploiement et Lexique. Conserver les rubriques du menu; lorsqu’une rubrique n’a pas encore de contenu, l’indiquer « À venir ».

La navigation principale devrait éviter d’afficher une longue liste d’index vides. Les sections sans contenu peuvent rester dans les sources, mais ne devraient pas être présentées comme des destinations complètes. Si le propriétaire métier souhaite annoncer une rubrique planifiée, l’indiquer clairement comme « À venir » plutôt que de laisser croire qu’elle est documentée.

### Recherche

- Un seul champ visible dès l’accueil, indexant les onze domaines publiés.
- Chaque résultat indique au minimum son domaine, son titre et son chemin de rubrique.
- Prévoir une recherche par mots-clés et une page de résultats cohérente sur bureau et mobile.
- Les filtres par domaine ou type de contenu sont une amélioration possible; ils ne sont pas présumés disponibles nativement et devront être prototypés avant d’être promis.
- Une audience commune aux onze domaines est confirmée. Le prototype vérifiera quand même que la configuration d’accès et le contenu réellement indexé correspondent à cette décision.

## Architecture documentaire proposée

1. **Conserver les répertoires sources par domaine** comme sources de vérité éditoriales.
2. **Assembler les onze racines `docs` au build** sous une arborescence commune, par exemple `domaines/<Domaine>/...`, sans modifier les sources dans la première tranche.
3. **Construire un unique site MkDocs Material** à partir de cette arborescence et vérifier qu’un unique index de recherche couvre tout le corpus.
4. **Définir une navigation principale explicite** pour l’accueil, les domaines et les sujets; conserver une navigation locale raisonnable à l’intérieur de chaque domaine.
5. **Générer des liens de transition ou redirections** depuis les URL existantes lorsque l’hébergement le permet.

Le mécanisme d’assemblage doit être choisi après un prototype Windows/CI. Il devra préserver les chemins relatifs aux images et pages Markdown, éviter les copies éditoriales manuelles et ne pas inclure les sorties `site`, environnements Python ou dossiers `.cicd` dans le corpus publié.

## Audit des menus : règle proposée

Conserver pour le moment les 199 rubriques, y compris celles qui n’ont qu’un index ou affichent « À venir ». Ne pas les supprimer ni les masquer sur la seule base du comptage. Les présenter avec un état lisible afin que le lecteur distingue une rubrique en préparation d’une rubrique documentée; une révision pourra être proposée ultérieurement aux équipes TI, sans retrait automatique.

Les entrées dont la cible est réellement absente restent à signaler pour correction; cette règle ne s’applique pas aux index existants qui annoncent « À venir ».

## Plan de réalisation suggéré

| Phase | Résultat attendu | Validation bloquante |
| --- | --- | --- |
| 1. Découverte | Propriétaires, lecteurs, droits, URL, CI/CD et variantes de configuration recensés | Responsables documentaires et sécurité identifiés |
| 2. Prototype | Build unique sur un échantillon de deux ou trois domaines, avec recherche globale et ressources liées | Liens Markdown/images et recherche démontrés en local et dans CI |
| 3. Migration d’essai | Ajout progressif des autres domaines sans déplacer les sources | Aucun domaine absent de l’index; droits de visibilité confirmés |
| 4. Bascule | Le site unifié devient canonique; garder les anciens sites accessibles temporairement en lecture seule, avec un avis et un lien vers le nouveau site | Tests de navigation, recherche, accès et liens existants réussis |
| 5. Nettoyage | Après la période transitoire, rediriger les anciennes URL vers les pages correspondantes du site unifié; ne retirer les anciens sites qu’après validation | Accord des équipes TI et procédure de retour arrière disponible |

**Recommandation de durée :** six semaines après la bascule en production, ou un cycle de publication complet si celui-ci est plus long. Cette durée est proposée, mais reste à confirmer. Éviter la double publication indépendante : le site unifié est la source canonique dès la bascule; les anciens sites sont gelés en lecture seule pendant la transition.

## Critères d’acceptation proposés

- **AC-1 — Recherche globale :** une recherche sur un terme présent dans deux domaines distincts retourne des résultats des deux domaines dans le même site.
- **AC-2 — Provenance :** chaque résultat identifie clairement son domaine et sa rubrique.
- **AC-3 — Ressources :** les liens internes, pièces jointes et images d’un échantillon représentatif demeurent accessibles.
- **AC-4 — Menu :** les onze domaines et toutes les rubriques concernées restent accessibles; les rubriques provisoires sont clairement marquées « À venir ».
- **AC-5 — Permissions :** aucun contenu n’est indexé ou exposé à un lecteur qui ne devrait pas le consulter.
- **AC-6 — Compatibilité :** les URL existantes importantes sont redirigées ou une stratégie de remplacement est approuvée.
- **AC-7 — Maintenance :** une modification de configuration commune ne nécessite plus de reporter manuellement la même modification dans onze configurations.

## Risques et mesures

| Risque | Mesure proposée |
| --- | --- |
| Exposition involontaire lors du regroupement | Une audience commune est confirmée; vérifier néanmoins les droits techniques et le contenu indexé avant publication |
| Liens relatifs cassés pendant l’assemblage | Prototype sur les cas complexes; contrôle automatique des liens et médias |
| Résultats trop nombreux ou mal contextualisés | Préfixer les parcours par domaine; tester la pertinence avec des lecteurs des domaines |
| Anciennes URL utilisées dans des procédures | Prévoir redirections, période de coexistence et annonce |
| Rubriques vides ou obsolètes | Revue par propriétaire; ne pas supprimer automatiquement |
| Build plus complexe | Garder les sources séparées et tester une génération reproductible en CI |

## Décisions confirmées — 2026-12-08

1. Les onze domaines partagent la même audience.
2. La responsabilité éditoriale relève des équipes de TI.
3. Fondation et Sécurité sont des parcours transversaux; les contenus existants restent accessibles.
4. Toutes les rubriques du menu sont conservées pour le moment, y compris les index seuls et les rubriques « À venir ».
5. Le prototype technique d’assemblage et de recherche globale est approuvé. Il n’a pas encore été exécuté.

## À confirmer avant la bascule

1. La durée de coexistence des anciennes URL : recommandation de six semaines après la bascule, ou un cycle de publication complet si plus long.
2. L’URL canonique du site unifié et la correspondance entre anciennes URL et nouvelles pages.
3. La date de fin de la période de lecture seule et les conditions de retrait ou de redirection des anciens sites.

## État

**Proposition mise à jour après les décisions du 2026-12-08.** Le prototype est approuvé, mais son exécution n’a pas commencé. Aucun changement applicatif, build ou test de recherche n’a été réalisé pendant cette mise à jour. La durée de coexistence et les URL précises restent à confirmer par les équipes TI avant la bascule.
