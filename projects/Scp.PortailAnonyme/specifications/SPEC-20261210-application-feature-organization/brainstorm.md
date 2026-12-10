# Brainstorm — SPEC-20261210-application-feature-organization

**État :** Décision de cadrage validée

## Besoin reformulé

Rapprocher l’organisation des cas d’usage de l’Application anonyme du pattern feature-first existant dans les projets Application du workspace et harmoniser le nom de la commande d’envoi.

## Options

1. **Ne déplacer que la commande d’envoi.** Risque de conserver une organisation hétérogène avec `Attachments/ValidateAttachment`.
2. **Organiser les deux slices de commandes sous Features.** `Features/Demandes/Commands/Send` et `Features/Attachments/Commands/ValidateAttachment`; maintenir AntiRobot et Traductions à la racine en tant que ports/services transverses. C’est le changement minimal cohérent avec le pattern `Features/<domaine>/Commands/<opération>` observé dans Misa.Demande.Application.
3. **Déplacer tous les dossiers Application sous Features.** Risque plus élevé, notamment pour interfaces de support et consommateurs, sans bénéfice démontré.

## Décision retenue après cadrage

Retenir l’option 2. Renommer commande, handler et résultat avec le préfixe `Send`; déplacer les cas d’usage et tests correspondants; mettre à jour uniquement leurs références directes. Garder `IAntivirusScanner`, `AntivirusScanResult` et `AntivirusScanVerdict` dans leur namespace public actuel, car l’implémentation Infrastructure est hors périmètre. Ne pas modifier le comportement et ne pas déplacer les abstractions transverses AntiRobot/Traductions.

## Risques et questions

- Le nom de type public change; tous les consommateurs internes doivent être trouvés et mis à jour.
- Les namespaces d’Attachments sont utilisés par Infrastructure et Web; vérifier leur compilation.
- Un déplacement de code peut modifier implicitement les conventions de namespaces/assembly. Garder le même assembly et le même enregistrement MediatR.
- Le verbe `Send` est confirmé par le nom demandé par l’utilisateur.
