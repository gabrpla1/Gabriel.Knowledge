# Options — durcissement anti-robot

Statut : Brouillon.

- Noms d'hôte : renforcer le validateur et la vérification de réponse plutôt que compter sur la seule configuration.
- Adresse cliente : conserver sa transmission facultative lorsque l'adresse est admissible, conformément au périmètre autorisé ; supprimer le paramètre changerait le comportement.
- Journaux : conserver un diagnostic catégorisé mais éviter le contenu complet des exceptions liées au fournisseur de secret.
- Risques : évolution de la classification des adresses, moindre détail des journaux, et fausses certitudes sans exécution des tests.
- Questions à valider : limites précises des plages non globalement routables et preuve de non-régression.