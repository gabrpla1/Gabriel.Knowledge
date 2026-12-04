# Brainstorm — SPEC-20261009-correct-cwe601-document-view

État : **Brouillon**

## Reformulation

Le rapport Fortify signale un flux de donnée non fiable depuis le champ de clé de session document jusqu'à `window.open`. Le correctif doit neutraliser le contrôle possible de la destination et satisfaire l'analyse statique sans casser l'ouverture des documents ou les autres usages des helpers communs.

## Options à évaluer

1. **Encoder seulement le paramètre de requête.** Réduit l'injection de séparateurs, mais peut être insuffisant si la destination demeure assemblée par concaténation et si Fortify ne reconnaît pas l'encodage.
2. **Valider la clé au point d'entrée et construire la destination via un mécanisme de paramètres URL sur une route fixe.** Candidat local et explicite; confirmer d'abord le format réel des clés et la compatibilité des autres consommateurs.
3. **Durcir globalement `ouvrirFenetre`.** Peut couvrir plusieurs sinks, mais risque de casser des navigations légitimes hors de la pièce; hors choix par défaut sans justification et validation de périmètre.

## Proposition provisoire

**Proposition :** appliquer une validation de la clé hexadécimale de 32 caractères et encoder le paramètre dans `afficherFormulaireSelonNom`, en conservant la route fixe et sans modifier `ouvrirFenetre` global. Les consommateurs observés passent par la consultation de documents; leurs tests de non-régression existants doivent être vérifiés. Le bundle est régénéré par `MinifyTask` et ne doit pas être patché manuellement.

**Raison :** le format 32 hex est confirmé par les méthodes de création de clés session consultées; la validation limite le domaine de l'entrée et l'encodage empêche l'interprétation de caractères comme séparateurs d'URL. La construction actuelle garde le chemin de destination fixe; une protection globale du sink exposerait des navigations sans rapport.

## Risques / inconnues

- Le format hexadécimal de 32 caractères est confirmé dans les créations examinées; tout créateur non recensé reste à vérifier.
- `afficherFormulaire` et `ouvrirFenetre` ont d'autres consommateurs; ne pas changer leur contrat global.
- Le bundle minifié est généré par `MinifyTask`; vérifier sa génération effective et sa mise à jour après changement source.
- Fortify peut ou non reconnaître les validateurs personnalisés; preuve à obtenir par réanalyse.
- Aucun test automatique dédié à la valeur hostile du lien de pièce n'a été identifié; les tests existants couvrent des parcours de document mais ne prouvent pas l'absence d'injection par ce champ.

## Décision

À valider par l'utilisateur avec TASK-001 avant toute implémentation. La preuve de sécurité principale prévue est la réanalyse Fortify; l'ajout d'un test ciblé nécessiterait une autorisation distincte de modification du fichier de test.
