# Matrice de traçabilité — SPEC-XXX

> Une ligne sans preuve, ou avec un statut ouvert, bloque la clôture en succès.

| Spécification / TASK | Code (fichier/symbole) | Test ou contrôle / étape TDD | Preuve/résultat non sensible | Statut |
| --- | --- | --- | --- | --- |
| AC-001 / SC-001 / TASK-001 | [chemin:symbole] | [rouge → vert → refactor] | [référence au résultat] | À valider |
| BR-001 / INV-001 / TASK-001 | [chemin:symbole] | [test invariant / régression] | [référence au résultat] | À valider |

## Gate de sortie

- [ ] Chaque `AC`, `SC`, `BR` et `INV` déclaré possède une ligne.
- [ ] Chaque ligne possède une preuve explicite.
- [ ] Aucun statut n'est `À valider`, `Bloqué` ou `Échoué`.
- [ ] Les preuves de test rouge, test vert et régression sont consignées lorsque TDD s'applique.
