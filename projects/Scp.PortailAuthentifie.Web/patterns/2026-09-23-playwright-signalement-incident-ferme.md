# PAT-PLAYWRIGHT-003 — Sélection et téléchargement de l’historique d’un incident fermé

**Date :** 2026-09-23  
**Statut :** Confirmé — pattern consigné pour le scénario Playwright de signalement d’incident  
**Projet :** `scp-portail-authentifie`  
**Dossier mémoire :** `projects/Scp.PortailAuthentifie.Web`  
**Branche :** Non précisée  
**Périmètre :** Tests Playwright du signalement d’incident uniquement

## Règle validée

Pour retrouver l’incident fermé créé par le test et télécharger son historique de
transmission :

1. sélectionner la ligne de l’incident à partir de son titre exact ;
2. confirmer la ligne avec une cellule de statut dont le contenu est exactement
   celui attendu pour l’état fermé ;
3. attendre la réponse AJAX `_RemplirGrilleHistoriqueTransmission` avant de
   poursuivre ;
4. vérifier que `#DivGrilleHistoriqueTransmission` est visible ;
5. cibler le bouton accessible nommé **« Télécharger »** dans la grille affichée.

## Sélecteurs et attentes

Le titre de l’incident et la cellule de statut doivent être utilisés comme
critères exacts, afin d’éviter de sélectionner un autre incident ou une ligne
partiellement correspondante. La synchronisation doit porter sur la réponse
AJAX `_RemplirGrilleHistoriqueTransmission`, puis sur la visibilité de
`#DivGrilleHistoriqueTransmission`.

Pour le téléchargement, utiliser le bouton exposant le nom accessible
**« Télécharger »**. Ne pas rechercher un `input` via un sélecteur global basé
sur `onclick`, car plusieurs contrôles legacy peuvent partager ce mécanisme et
conduire à un ciblage non déterministe.

## Pattern de test

```text
afficher / retrouver la grille des incidents
ligneIncident = ligne dont le titre correspond exactement au titre créé par le test
                et dont la cellule de statut correspond exactement à l’état fermé
sélectionner ligneIncident
attendre la réponse AJAX _RemplirGrilleHistoriqueTransmission
vérifier que #DivGrilleHistoriqueTransmission est visible
boutonTelecharger = bouton accessible nommé « Télécharger »
interagir avec boutonTelecharger
```

## Prévention des régressions

- Ne pas sélectionner le premier incident visible ou une ligne seulement
  approximativement correspondante.
- Ne pas remplacer les critères exacts du titre et du statut par une recherche
  partielle.
- Ne pas considérer le clic de sélection comme une synchronisation suffisante :
  attendre explicitement `_RemplirGrilleHistoriqueTransmission`.
- Vérifier la visibilité de `#DivGrilleHistoriqueTransmission` avant de cibler
  le téléchargement.
- Ne pas utiliser un sélecteur global d’`input` fondé sur `onclick` ; privilégier
  le rôle et le nom accessible **« Télécharger »**.

## Vérification

Pattern confirmé le 2026-09-23 à partir du scénario Playwright de signalement
d’incident. Aucun code applicatif, fichier de configuration ou secret n’est
concerné par cette note.
