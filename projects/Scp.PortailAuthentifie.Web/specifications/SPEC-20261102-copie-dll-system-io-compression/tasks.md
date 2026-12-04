# TASKS - SPEC-20261102-copie-dll-system-io-compression

Status: En cours
Updated at: 2026-11-02

## TASK-001 - Cadrage et analyse du correctif
- Objectif: Documenter le symptome, les faits et le correctif applique.
- Perimetre: `Scp.PortailAuthentifie.Web.vbproj`, `packages.config` (lecture seule).
- Entrees: demande utilisateur, lecture du `.vbproj`.
- Resultat attendu: faits confirmes, hypotheses et correctif documentes.
- Validation: references dans `traceability.md`.
- Proprietaire: Copilot
- Etat execution: Reussi
- Validation de cadrage: Validee
- Preuve: P-CODE-20261102-01

## TASK-002 - Correctif: cible `ForceCustomCompressionDll`
- Objectif: Forcer la presence physique du DLL dans `bin`.
- Perimetre: `Scp.PortailAuthentifie.Web.vbproj` uniquement.
- Entrees: chemin du paquet 4.3.0.
- Resultat attendu: DLL copie; `Web.config` et redirections inchanges.
- Validation: AC-001, AC-002, AC-003.
- Proprietaire: Utilisateur (correctif applique manuellement)
- Etat execution: Reussi
- Validation de cadrage: Validee
- Preuve: P-USER-20261102-01

## TASK-003 - Verification explicite du DLL dans `bin`
- Objectif: Confirmer par une preuve nommee la presence du DLL apres un build propre.
- Perimetre: lecture/execution, sans ecriture.
- Entrees: build Debug et Release.
- Resultat attendu: fichier present dans `bin` (Debug et Release).
- Validation: liste du repertoire `bin` apres build propre.
- Proprietaire: qa-validator / utilisateur
- Etat execution: A valider
- Validation de cadrage: Validee
- Preuve: a fournir

## TASK-004 - Decision sur le durcissement (optionnel)
- Objectif: Decider d'ajouter `Condition="Exists(...)"` et/ou de retirer le paquet redondant.
- Perimetre: `Scp.PortailAuthentifie.Web.vbproj`, `packages.config` (si option C).
- Entrees: `brainstorm.md` options B et C.
- Resultat attendu: decision documentee; toute modification soumise a une nouvelle autorisation.
- Validation: decision humaine explicite.
- Proprietaire: Utilisateur
- Etat execution: A faire
- Validation de cadrage: A valider
- Preuve: aucune
