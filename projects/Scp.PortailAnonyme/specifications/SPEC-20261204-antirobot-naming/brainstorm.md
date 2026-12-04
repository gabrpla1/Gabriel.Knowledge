# Brainstorm — SPEC-20261204-antirobot-naming

- **État :** Validée
- **Question :** comment appliquer la séparation anglais technique / français métier à l’ensemble anti-robot sans créer de rupture?

## Options examinées

1. **Tout conserver :** aucun risque de renommage, mais la convention reste incohérente dans les couches techniques.
2. **Renommer tous les symboles, y compris les contrats métier et noms externes :** couverture apparente complète, mais risque de rupture de binding, de compatibilité navigateur/Cloudflare et de changement de vocabulaire métier; option rejetée.
3. **Renommer seulement les symboles techniques internes accessibles, conserver les contrats métier et externes, exclure tout fichier ignoré :** alignement ciblé avec risque contrôlé; option proposée.

## Décision proposée

Retenir l’option 3. Mettre à jour atomiquement les symboles techniques et toutes les références autorisées, en distinguant les interfaces métier de l’Application des adaptateurs et helpers d’infrastructure/Web. Préserver les propriétés d’options, les noms de protocole et les valeurs métier. Les fichiers ignorés par Copilot ne sont pas inspectés/modifiés; tout identifiant partagé avec eux est laissé intact si ses références ne peuvent pas être vérifiées.

## Risques et questions ouvertes

- Certains identifiants français peuvent être liés à des API de framework, des options ou des conventions existantes : les garder inchangés si un renommage n’est pas strictement interne.
- Le renommage public de types techniques exige de mettre à jour les enregistrements DI et toutes les références de tests/pages.
- Renommer les classes CSS exige la mise à jour coordonnée du Tag Helper, du TypeScript, du SCSS et des tests.
- Les tests E2E impliquent des POST; ils sont exclus des validations exécutées.
- **À valider par l’utilisateur :** la carte TASK-01 et les renommages proposés avant implémentation.
