# SPEC-20261201-durcissement-antirobot

Statut : Brouillon

## Contexte

L'anti-robot vérifie les soumissions auprès de Cloudflare. La revue a identifié des contrôles à renforcer sur les noms d'hôte, les adresses transmises et les journaux. L'utilisateur a autorisé les corrections et le cadrage le 1 décembre 2026.

## Vocabulaire

- Nom d'hôte autorisé : élément de la liste d'options utilisé pour comparer la réponse du service.
- Adresse publique : adresse globalement routable dont la transmission est autorisée par la règle de confidentialité.
- Jeton : preuve éphémère fournie par le widget ; il ne doit pas être journalisé.

## Cas d'utilisation

- UC-01 : vérifier une soumission valide et refuser une réponse ne respectant pas les contrôles.
- UC-02 : signaler une indisponibilité sans divulguer d'informations sensibles dans les journaux.

## Règles et invariants

- BR-01 : refuser toute entrée de nom d'hôte nulle, vide ou constituée d'espaces ; en mode réel la liste reste obligatoire.
- BR-02 : refuser une réponse de mode réel dont le nom d'hôte est absent ou blanc.
- BR-03 : conserver l'envoi facultatif de l'adresse cliente seulement si elle est globalement routable ; les adresses non publiques et réservées ne sont pas transmises.
- BR-04 : ne pas journaliser l'objet complet des exceptions du fournisseur de secret, tout en conservant un diagnostic utile sans valeur sensible.
- INV-01 : préserver les contrôles existants de clé de test, environnement, action, résultat et refus par défaut.
- INV-02 : ne modifier aucune configuration sensible et ne pas inscrire de données sensibles dans les artefacts.

## Scénarios et critères d'acceptation

- SC-01 / AC-01 : des options comportant un nom d'hôte nul ou blanc sont refusées ; une réponse sans nom d'hôte est refusée même si les options sont invalides.
- SC-02 / AC-02 : une adresse publique admissible est transmise ; une adresse non publique, réservée, invalide ou absente ne l'est pas, y compris les adresses IPv4 projetées en IPv6.
- SC-03 / AC-03 : une erreur du fournisseur produit une indisponibilité et un journal sans message ni données de l'exception.
- SC-04 / AC-04 : les tests existants de validation, de mode test et de filtre ne régressent pas.

## Hors périmètre et hypothèses

- Pas de suppression du paramètre d'adresse cliente ; pas de modification des paramètres de déploiement.
- La classification des plages doit être conservatrice et testée ; les règles de routage particulières restent à confirmer par les tests et la revue.
- La configuration déployée et la réponse réelle du service ne sont pas vérifiées dans ce lot.

## Validation

Les critères restent à valider par des tests rouges puis verts, les tests de non-régression et une revue sécurité. Aucune réussite n'est présumée sans preuve.