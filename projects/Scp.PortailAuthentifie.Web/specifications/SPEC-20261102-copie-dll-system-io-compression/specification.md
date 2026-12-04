# SPEC-20261102-copie-dll-system-io-compression

Status: Valide (correctif confirme fonctionnel par l'utilisateur)
Updated at: 2026-11-02
Mode: complet
Domaine: application (`scp-portail-authentifie`)
Rattachement: `Scp.PortailAuthentifie.Web` (`Scp.PortailAuthentifie.Web.vbproj`)

## 1. Contexte

- Le projet web cible .NET Framework 4.8 et reference `System.IO.Compression` (version 4.1.2.0) via le paquet NuGet `System.IO.Compression` 4.3.0 (`lib\net46`).
- Symptome: au build, le DLL `System.IO.Compression.dll` n'etait pas copie dans le repertoire de sortie (`bin`).
- Bounded context: build et deploiement du portail authentifie (aucune regle metier impactee).

### Faits

| ID | Fait | Statut |
|---|---|---|
| F-001 | `Reference Include="System.IO.Compression, Version=4.1.2.0 ..."` avec HintPath vers `packages\System.IO.Compression.4.3.0\lib\net46\System.IO.Compression.dll` | Confirme (2026-11-02) |
| F-002 | `packages.config` declare `System.IO.Compression` 4.3.0, `targetFramework="net48"` | Confirme (2026-11-02) |
| F-003 | `Scp.Demandes.Mvc` et `Scp.PortailAuthentifie.Web.Tests` referencent `System.IO.Compression` comme assembly du framework, sans paquet NuGet | Confirme (2026-11-02) |
| F-004 | Une redirection de liaison `System.IO.Compression` existe dans `Web.config` (fichier non lisible par l'agent) | Confirme (2026-11-02, via recherche) |
| F-005 | Cause racine exacte de la non-copie (CopyLocal resolu vers le framework au lieu du paquet) | A valider |

## 2. Vocabulaire

| Terme | Definition | Statut |
|---|---|---|
| DLL physique | Fichier `System.IO.Compression.dll` du paquet 4.3.0 present dans `bin` | Confirme |
| `ReferenceCopyLocalPaths` | Item MSBuild listant les fichiers copies vers le `OutputPath` | Confirme |
| Redirection de liaison | Entree `bindingRedirect` / `assemblyIdentity` dans `Web.config` | Confirme |

## 3. Use case

### UC-001 - Build du projet web avec presence du DLL
- Acteur: developpeur / pipeline de build.
- Declencheur: build du projet `Scp.PortailAuthentifie.Web`.
- Preconditions: le paquet NuGet `System.IO.Compression` 4.3.0 est restaure sous `packages\`.
- Flux nominal: le build copie `System.IO.Compression.dll` dans `bin`.
- Postconditions: le DLL est present dans `bin`; l'application charge l'assembly sans erreur.

## 4. Regles et invariants

| ID | Type | Enonce | Statut |
|---|---|---|---|
| BR-001 | Regle | Le DLL `System.IO.Compression.dll` du paquet 4.3.0 doit etre present dans le repertoire de sortie apres le build | Confirme |
| INV-001 | Invariant | Les regles de chargement et les redirections de versions (`Web.config`) ne sont pas modifiees | Confirme |
| INV-002 | Invariant | La reference `System.IO.Compression` 4.1.2.0 et `packages.config` restent inchanges | Confirme |

## 5. Scenarios

### SC-001 - Build nominal
- Given le paquet 4.3.0 est restaure
- When le projet est genere
- Then `System.IO.Compression.dll` est copie dans `bin`

### SC-002 - Paquet non restaure (risque)
- Given le paquet 4.3.0 n'est pas restaure
- When le projet est genere
- Then la copie echoue ou ajoute un chemin invalide (comportement actuel, sans garde `Exists`)
- Statut: A valider (non reproduit)

## 6. Correctif retenu

Fichier: `Scp.PortailAuthentifie.Web/Scp.PortailAuthentifie.Web.vbproj` (fin de fichier, apres l'import `Microsoft.WebApplication.targets`).

- Ajout de la cible `ForceCustomCompressionDll` avec `AfterTargets="ResolveAssemblyReferences"`.
- Elle definit la propriete `TargetNuGetDll` (`..\..\..\..\..\packages\System.IO.Compression.4.3.0\lib\net46\System.IO.Compression.dll`).
- Elle ajoute ce chemin a l'item `ReferenceCopyLocalPaths` pour forcer la copie vers le `OutputPath`.
- Aucun changement de `Web.config`, de redirection, de reference ou de `packages.config`.

## 7. Criteres d'acceptation

| ID | Critere | Priorite |
|---|---|---|
| AC-001 | Apres build, `System.IO.Compression.dll` est present dans `bin` | Haute |
| AC-002 | L'application fonctionne a l'execution (chargement de l'assembly) | Haute |
| AC-003 | `Web.config` et les redirections de versions sont inchanges | Haute |
| AC-004 | Aucun autre fichier de configuration ni secret n'est modifie | Haute |

## 8. Hors perimetre

- Suppression du paquet NuGet redondant avec le framework 4.8 (decision a prendre separement).
- Modification de `Web.config` ou des redirections.
- Projets `Scp.Demandes.Mvc` et `Scp.PortailAuthentifie.Web.Tests`.
- Durcissement `Condition="Exists(...)"` (recommandation, voir `brainstorm.md`).

## 9. Risques residuels (A valider)

- Chemin relatif code en dur sur la version 4.3.0: une mise a jour du paquet casse le correctif sans erreur claire.
- Absence de garde `Exists`: echec si le paquet n'est pas restaure (poste neuf, CI).
- Coexistence du DLL du paquet (`net46`) et de l'assembly du framework 4.8: effet a long terme non analyse.
- Migration .NET 10 future: la cible devra etre retiree.

## 10. Checkpoint

- Phase: Verify (valide par retour utilisateur).
- Preuve: P-USER-20261102-01 (voir `traceability.md`).
- Prochain pas: decision utilisateur sur le durcissement `Exists` et l'eventuel retrait du paquet.
