# Brainstorm — SPEC-20261210-antivirus-test-organization

**État :** Décision exécutée et vérifiée

## Besoin reformulé

Séparer les tests liés à l’antivirus des tests web, en distinguant les tests d’intégration applicative des autres tests antivirus, et préserver l’exécution ainsi que les comportements existants.

## Options

1. **Réutiliser les projets de destination s’ils existent ; créer uniquement ceux qui manquent.** Conforme à la demande et évite les doublons. Les projets existaient sur disque ; il restait à les enregistrer dans la solution.
2. **Déplacer chaque test d’après ses dépendances et son niveau d’intégration.** Respecte les frontières de tests, mais nécessite de confirmer le recours à des services externes, fixtures et composants de production.
3. **Créer systématiquement les deux projets.** Non retenu avant inventaire, car cela pourrait dupliquer des projets ou conventions déjà présents.

## Proposition provisoire

Enregistrer les deux projets existants dans la solution. La suite ICAP opt-in reste dans Application.TestsIntegration ; la suite protocole simulée, la suite DI/options et les helpers sont dans Infrastructure.Tests. Les tests du handler Application restent dans Application.Tests. Le nom Application.TestsIntegration ne transforme pas le test ICAP opt-in existant en test du pipeline Application→Infrastructure : une telle couverture nécessiterait un lot distinct.

## Risques et questions ouvertes

- Les références de packages ou fixtures peuvent imposer un framework ou une configuration d’exécution particulière.
- Des tests nommés autour de l’antivirus peuvent vérifier le téléversement plutôt que le service de scan ; leur déplacement nécessite de préserver leur intention.
- Modifier un `.csproj` ou la solution est une modification de build et nécessite une revue d’architecture avant implémentation.
- Les tests peuvent dépendre d’un service externe ; ne pas lancer de tests qui effectuent des appels externes non maîtrisés.

## Décision

Retenue conformément à la demande utilisateur et à la revue d’architecture lecture seule P-01. Ne pas étendre le comportement des tests intégrés ni ajouter de test de pipeline Application dans cette réorganisation.
