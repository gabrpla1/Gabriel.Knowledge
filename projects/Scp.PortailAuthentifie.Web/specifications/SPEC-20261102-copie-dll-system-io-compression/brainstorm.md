# BRAINSTORM - SPEC-20261102-copie-dll-system-io-compression

Status: Decision prise (option A, appliquee)
Updated at: 2026-11-02

## Reformulation

Le DLL `System.IO.Compression.dll` du paquet NuGet 4.3.0 n'etait pas copie dans `bin` au build. Il faut garantir sa presence sans toucher aux redirections ni au chargement.

## Hypotheses

| ID | Hypothese | Statut |
|---|---|---|
| H1 | Le paquet n'est pas restaure, donc le HintPath est invalide | Infere (non retenu: la cible utilise le meme chemin et le correctif fonctionne) |
| H2 | Conflit entre le facade `net46` du paquet et l'assembly du framework 4.8: MSBuild resout vers le framework et ne copie pas le DLL du paquet | Infere, coherent avec le correctif |
| H3 | Aligner la reference sur celle des autres projets (framework, sans paquet) | A valider |

## Options

| Option | Description | Avantages | Inconvenients |
|---|---|---|---|
| A (retenue) | Cible `ForceCustomCompressionDll` ajoutant le DLL a `ReferenceCopyLocalPaths` | Minimale, localisee, sans changement de `Web.config` | Chemin code en dur; pas de garde `Exists` |
| B | A + `Condition="Exists('$(TargetNuGetDll)')"` | Evite l'echec si paquet non restaure | Peut masquer un paquet manquant |
| C | Retirer le paquet et referencer l'assembly du framework | Aligne sur les autres projets, supprime le facade | Plus invasif; touche `.vbproj`, `packages.config`, potentiellement redirections |
| D | `Private=True` / `SpecificVersion` sur la reference | Standard MSBuild | Non suffisant si le framework prend le dessus |

## Criteres de choix

- Pas de modification des regles de chargement ni des redirections.
- Changement minimal et reversible.
- Fonctionnement confirme.

## Decision

Option A appliquee par l'utilisateur et confirmee fonctionnelle. Les options B et C restent des recommandations a decider separement.

## Questions ouvertes

1. Ajouter la garde `Exists` (option B)? A valider.
2. Retirer le paquet redondant (option C)? A valider.
3. Message d'erreur exact initial et contexte de build (VS, MSBuild CI): non fourni.
