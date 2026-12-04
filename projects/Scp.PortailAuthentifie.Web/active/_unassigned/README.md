# Travaux sans équipe assignée

Zone temporaire pour un travail dont `owner_team` est réellement inconnu.

- Créer les travaux sous `active/_unassigned/<work-item>/`.
- Renseigner `owner_team: null`, un `status` autorisé et les métadonnées minimales.
- Reclasser dès que l'équipe responsable est confirmée dans le manifeste ou par validation explicite.
- Ne pas utiliser cette zone pour contourner l'absence d'équipe déclarée.
- Ne jamais inclure de secret ou de donnée sensible.

Les contenus sont append-only jusqu'à leur reclassement.
