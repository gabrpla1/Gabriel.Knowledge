<#
.SYNOPSIS
  Audit Telerik MVC 2013 (Html.Telerik().Grid/Menu) dans des vues Razor et produit un rapport.

.DESCRIPTION
  - Scanne *.cshtml / *.vbhtml (par défaut)
  - Détecte Html.Telerik().Grid, Html.Telerik().Menu
  - Détecte la présence de Columns().Template(), DetailView/DetailTemplate (hiérarchie)
  - Produit:
      reports/telerik-mvc-audit.json
      reports/telerik-mvc-audit.summary.md

.PARAMETER Root
  Racine à scanner (par défaut: dossier courant)

.PARAMETER OutputDir
  Dossier de sortie des rapports (par défaut: ./reports)

.PARAMETER Include
  Extensions à inclure (par défaut: *.cshtml, *.vbhtml)

.PARAMETER ExcludeDirs
  Dossiers à exclure (par défaut: bin,obj,.git,node_modules,packages,dist)

.EXAMPLE
  ./scan-mvc-telerik.ps1 -Root . -OutputDir ./reports
#>

[CmdletBinding()]
param(
  [string]$Root = (Get-Location).Path,
  [string]$OutputDir = (Join-Path (Get-Location).Path "reports"),
  [string[]]$Include = @("*.cshtml","*.vbhtml"),
  [string[]]$ExcludeDirs = @("bin","obj",".git","node_modules","packages","dist","out",".vs")
)

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

# --- Patterns (ajuste au besoin) ---
$patterns = [ordered]@{
  Grid            = 'Html\s*\.\s*Telerik\s*\(\)\s*\.\s*Grid\s*\('
  Menu            = 'Html\s*\.\s*Telerik\s*\(\)\s*\.\s*Menu\s*\('
  Columns         = '\.\s*Columns\s*\('
  ColumnTemplate  = '\.\s*Template\s*\('
  ClientTemplate  = '\.\s*ClientTemplate\s*\('
  DetailView      = '\.\s*DetailView\s*\('
  DetailTemplate  = '\.\s*DetailTemplate\s*\('
  ClientDetail    = 'ClientDetailTemplate(Id|Handler)\s*\('
  AjaxBinding     = '\.\s*DataBinding\s*\(\s*dataBinding\s*=>\s*dataBinding\s*\.\s*Ajax\s*\('
  ServerBinding   = '\.\s*DataBinding\s*\(\s*dataBinding\s*=>\s*dataBinding\s*\.\s*Server\s*\('
}

function Should-ExcludePath([string]$path) {
  foreach ($dir in $ExcludeDirs) {
    $needle = [IO.Path]::DirectorySeparatorChar + $dir + [IO.Path]::DirectorySeparatorChar
    if ($path -like "*$needle*") { return $true }
  }
  return $false
}

function Get-Matches([string]$content, [string]$regex) {
  return [regex]::Matches($content, $regex, [System.Text.RegularExpressions.RegexOptions]::IgnoreCase)
}

function Get-LineNumberFromIndex([string]$content, [int]$index) {
  if ($index -le 0) { return 1 }
  $before = $content.Substring(0, [Math]::Min($index, $content.Length))
  return ($before -split "`n").Count
}

# Ensure output directory
New-Item -ItemType Directory -Force -Path $OutputDir | Out-Null

# Collect files
$files = Get-ChildItem -Path $Root -Recurse -File -Include $Include |
  Where-Object { -not (Should-ExcludePath $_.FullName) }

$results = @()

foreach ($file in $files) {
  $content = Get-Content -LiteralPath $file.FullName -Raw

  $gridMatches = Get-Matches $content $patterns.Grid
  $menuMatches = Get-Matches $content $patterns.Menu

  if ($gridMatches.Count -eq 0 -and $menuMatches.Count -eq 0) { continue }

  $hasColumns        = (Get-Matches $content $patterns.Columns).Count -gt 0
  $hasTemplate        = (Get-Matches $content $patterns.ColumnTemplate).Count -gt 0
  $hasClientTemplate  = (Get-Matches $content $patterns.ClientTemplate).Count -gt 0
  $hasDetailView      = (Get-Matches $content $patterns.DetailView).Count -gt 0
  $hasDetailTemplate  = (Get-Matches $content $patterns.DetailTemplate).Count -gt 0
  $hasClientDetail    = (Get-Matches $content $patterns.ClientDetail).Count -gt 0
  $hasAjaxBinding     = (Get-Matches $content $patterns.AjaxBinding).Count -gt 0
  $hasServerBinding   = (Get-Matches $content $patterns.ServerBinding).Count -gt 0

  # Complexity scoring (simple heuristique)
  $complexity = 0
  if ($gridMatches.Count -gt 0) { $complexity += 1 }
  if ($menuMatches.Count -gt 0) { $complexity += 1 }
  if ($hasColumns) { $complexity += 1 }
  if ($hasTemplate -or $hasClientTemplate) { $complexity += 2 }      # templates = risque migration
  if ($hasDetailView -or $hasDetailTemplate -or $hasClientDetail) { $complexity += 4 } # hiérarchie = plus dur
  if ($hasServerBinding) { $complexity += 1 }
  if ($hasAjaxBinding) { $complexity += 1 }

  $category =
    if ($complexity -le 3 -and -not ($hasDetailView -or $hasDetailTemplate -or $hasClientDetail)) { "Simple" }
    elseif ($complexity -le 6) { "Moyen" }
    else { "Complexe" }

  # Collect occurrences with line numbers
  $occurrences = @()

  foreach ($m in $gridMatches) {
    $occurrences += [pscustomobject]@{
      kind = "Grid"
      line = (Get-LineNumberFromIndex $content $m.Index)
      snippet = ($content -split "`n")[(Get-LineNumberFromIndex $content $m.Index) - 1].Trim()
    }
  }

  foreach ($m in $menuMatches) {
    $occurrences += [pscustomobject]@{
      kind = "Menu"
      line = (Get-LineNumberFromIndex $content $m.Index)
      snippet = ($content -split "`n")[(Get-LineNumberFromIndex $content $m.Index) - 1].Trim()
    }
  }

  if ($hasDetailView -or $hasDetailTemplate -or $hasClientDetail) {
    $occurrences += [pscustomobject]@{ kind="HierarchyHint"; line=1; snippet="DetailView/DetailTemplate/ClientDetailTemplate détecté" }
  }

  if ($hasTemplate -or $hasClientTemplate) {
    $occurrences += [pscustomobject]@{ kind="TemplateHint"; line=1; snippet="Template()/ClientTemplate() détecté dans les colonnes" }
  }

  $results += [pscustomobject]@{
    file = $file.FullName.Substring($Root.Length).TrimStart('\','/')
    grids = $gridMatches.Count
    menus = $menuMatches.Count
    flags = [pscustomobject]@{
      columns = $hasColumns
      template = $hasTemplate
      clientTemplate = $hasClientTemplate
      detailView = $hasDetailView
      detailTemplate = $hasDetailTemplate
      clientDetail = $hasClientDetail
      ajaxBinding = $hasAjaxBinding
      serverBinding = $hasServerBinding
    }
    complexity = $complexity
    category = $category
    occurrences = $occurrences
  }
}

# Sort results by complexity desc then file
$results = $results | Sort-Object -Property @{Expression="complexity";Descending=$true}, file

# Write JSON report
$jsonPath = Join-Path $OutputDir "telerik-mvc-audit.json"
$results | ConvertTo-Json -Depth 6 | Out-File -LiteralPath $jsonPath -Encoding UTF8

# Write Markdown summary
$mdPath = Join-Path $OutputDir "telerik-mvc-audit.summary.md"
$summaryLines = New-Object System.Collections.Generic.List[string]
$summaryLines.Add("# Telerik MVC 2013 Audit Summary")
$summaryLines.Add("")
$summaryLines.Add("Généré: $(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')")
$summaryLines.Add("")
$summaryLines.Add("## Totaux")
$summaryLines.Add("")
$summaryLines.Add("- Fichiers scannés: $($files.Count)")
$summaryLines.Add("- Fichiers avec Telerik Grid/Menu: $($results.Count)")
$summaryLines.Add("")

$byCat = $results | Group-Object category | Sort-Object Name
$summaryLines.Add("## Répartition par catégorie")
foreach ($g in $byCat) {
  $summaryLines.Add("- $($g.Name): $($g.Count)")
}
$summaryLines.Add("")

$summaryLines.Add("## Top 15 (les plus complexes)")
$summaryLines.Add("")
$top = $results | Select-Object -First 15
foreach ($r in $top) {
  $flags = @()
  if ($r.flags.detailView -or $r.flags.detailTemplate -or $r.flags.clientDetail) { $flags += "detail" }
  if ($r.flags.template -or $r.flags.clientTemplate) { $flags += "template" }
  if ($r.flags.ajaxBinding) { $flags += "ajax" }
  if ($r.flags.serverBinding) { $flags += "server" }
  $flagStr = if ($flags.Count -gt 0) { " (" + ($flags -join ", ") + ")" } else { "" }

  $summaryLines.Add("- **$($r.file)** — score $($r.complexity), $($r.category)$flagStr")
}

$summaryLines | Out-File -LiteralPath $mdPath -Encoding UTF8

Write-Host "OK ✅ Rapport JSON: $jsonPath"
Write-Host "OK ✅ Résumé MD:     $mdPath"
Write-Host "Éléments trouvés:    $($results.Count)"
``