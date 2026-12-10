# Brainstorm — SPEC-20261210-antirobot-shared-component-cleanup

**État :** Cadrage validé  
**Date :** 2026-12-10

## Options

1. **Laisser AntiRobot sous `Application/AntiRobot` :** aucun changement, mais la frontière des contrats partagés reste incohérente avec les décisions récentes.
2. **Déplacer toute la fonctionnalité AntiRobot :** trop large; l’implémentation, options et filtres ont des responsabilités Infrastructure/Web propres.
3. **Déplacer uniquement le port et son résultat vers SharedComponents :** cohérent avec les autres services partagés; les adaptateurs et composants restent dans leur couche.

## Décision

Retenir l’option 3. Nettoyer uniquement les anciens dossiers identifiés et confirmer qu’ils sont vides avant suppression. Aucun changement de comportement ou de configuration.
