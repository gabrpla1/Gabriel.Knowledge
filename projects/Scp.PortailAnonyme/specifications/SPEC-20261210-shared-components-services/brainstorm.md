# Brainstorm — SPEC-20261210-shared-components-services

**État :** Brouillon  
**Date :** 2026-12-10

## Besoin reformulé

Les contrats partagés antivirus et traduction sont actuellement dispersés sous `Attachments` et `Traductions`, tandis que la convention de référence place les capacités transversales sous `SharedComponents`. La réorganisation doit clarifier la frontière entre contrats réutilisables et cas d’usage CQRS sans modifier le comportement.

## Options

### Option A — Tout laisser aux emplacements actuels
- **Avantage :** aucun changement de namespace.
- **Risque :** conserve une organisation non alignée avec la règle donnée et la structure de référence.
- **Évaluation :** non retenue.

### Option B — Déplacer tous les types liés aux pièces jointes et traductions sous SharedComponents
- **Avantage :** structure visuellement centralisée.
- **Risque :** déplace aussi commandes, handlers, résultats et politiques propres au cas d’usage; brouille la frontière feature/shared.
- **Évaluation :** non retenue.

### Option C — Déplacer les surfaces partagées et garder la slice CQRS dans sa feature
- **Avantage :** aligne les surfaces de service partagées sur `SharedComponents`, préserve la propriété de la commande de validation par la feature Attachments et laisse les adaptateurs concrets en Infrastructure.
- **Risque :** références de namespace à mettre à jour dans plusieurs couches, y compris imports uniquement dans les fichiers adaptateurs ICAP; risque de compilation si un consommateur manque.
- **Évaluation :** décision proposée.

## Décision proposée

Retenir l’option C : `SharedComponents/Antivirus` et `SharedComponents/Traductions` pour les contrats et types neutres (toute la surface `Application/Traductions`); `Features/Attachments/Commands/ValidateAttachment` pour le flux CQRS et ses types spécifiques; implémentations en Infrastructure inchangées. Dans Infrastructure/ICAP et les tests, seuls les imports/namespaces peuvent être adaptés, sans modifier la logique ou le protocole.

## Extension AntiRobot et nettoyage

- **Décision validée par l’utilisateur :** déplacer `IVerificationAntiRobot` et `ResultatVerificationAntiRobot` vers `SharedComponents/AntiRobot`.
- Garder l’adaptateur concret en Infrastructure et les filtres/attributs en Web.
- Supprimer uniquement les cinq anciens dossiers ciblés après confirmation qu’ils sont vides; préserver tout dossier non vide.

## Questions de choix

- La commande/handler de validation est un cas d’usage de feature et ne doit pas être déplacée comme s’il s’agissait d’un service partagé.
- L’utilisateur a confirmé l’intention de réutilisation des capacités antivirus, traduction et validation de pièce jointe.
