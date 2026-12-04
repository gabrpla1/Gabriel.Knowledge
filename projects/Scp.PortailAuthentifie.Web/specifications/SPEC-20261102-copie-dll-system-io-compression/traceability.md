# Traceability - SPEC-20261102-copie-dll-system-io-compression

Status: Valide partiel
Updated at: 2026-11-02

## Mapping exigences -> code -> preuve

| ID | Type | Exigence | Fichier/Symbole | Validation | Preuve | Statut |
|---|---|---|---|---|---|---|
| BR-001 | Business rule | DLL `System.IO.Compression.dll` present dans la sortie du build | `Scp.PortailAuthentifie.Web.vbproj` / cible `ForceCustomCompressionDll` | Build + retour utilisateur | P-USER-20261102-01 | Reussi (declare) |
| INV-001 | Invariant | `Web.config` et redirections inchanges | `Web.config` (non modifie) | Declaration utilisateur | P-USER-20261102-01 | Reussi (declare) |
| INV-002 | Invariant | Reference 4.1.2.0 et `packages.config` inchanges | `Scp.PortailAuthentifie.Web.vbproj` (Reference), `packages.config` | Lecture du `.vbproj` | P-CODE-20261102-01 | Reussi |
| AC-001 | Acceptance | DLL present dans `bin` apres build | `ForceCustomCompressionDll` | Retour utilisateur; liste `bin` a fournir | P-USER-20261102-01 | A valider (preuve fichier) |
| AC-002 | Acceptance | Fonctionnement a l'execution | Application web | Retour utilisateur: "la correction fonctionne bien" | P-USER-20261102-01 | Reussi (declare) |
| AC-003 | Acceptance | `Web.config` inchange | `Web.config` | Declaration utilisateur | P-USER-20261102-01 | Reussi (declare) |
| AC-004 | Acceptance | Aucun autre fichier de config ni secret modifie | Perimetre `.vbproj` | Aucun fichier ecrit par l'agent | P-CODE-20261102-01 | Reussi |
| SC-002 | Scenario | Paquet non restaure | `ForceCustomCompressionDll` | Non reproduit | aucune | A valider |
| RSK-001 | Risque | Chemin code en dur sur 4.3.0, sans garde `Exists` | `TargetNuGetDll` | Analyse statique | P-CODE-20261102-01 | A valider |

## Preuves

### P-CODE-20261102-01
- Constat de code (2026-11-02): `Scp.PortailAuthentifie.Web.vbproj`, section `Target Name="ForceCustomCompressionDll" AfterTargets="ResolveAssemblyReferences"`.
- Propriete `TargetNuGetDll` vers `..\..\..\..\..\packages\System.IO.Compression.4.3.0\lib\net46\System.IO.Compression.dll`.
- Item `ReferenceCopyLocalPaths Include="$(TargetNuGetDll)"`.
- Reference `System.IO.Compression` 4.1.2.0 et `packages.config` 4.3.0 inchanges.
- Aucune garde `Condition="Exists(...)"`.

### P-USER-20261102-01
- Retour utilisateur du 2026-11-02: la cible ajoutee force la presence physique du DLL sans modifier les regles de chargement ni les redirections, et la correction fonctionne bien.
- Limite: declaration humaine, sans liste du repertoire `bin` ni journal de build joints. La preuve fichier reste a fournir (TASK-003).
