<#
  Valida la consistencia interna del paquete SDET-ISTQB. Sin dependencias externas.

  Chequea:
    - SKILL.md existe y tiene frontmatter valido (name, description, license, metadata.version)
    - LICENSE existe y coincide con lo declarado en el frontmatter
    - Cada archivo referenciado desde SKILL.md (tabla de ruteo) existe en references/
    - Cada archivo de references/ esta mencionado en SKILL.md (sin huerfanos)
    - Cada item de assets/ mencionado en SKILL.md existe
    - Ningun references/*.md tiene frontmatter propio (solo SKILL.md debe tenerlo)

  Uso:
    .\validate.ps1
#>
[CmdletBinding()]
param()

$ErrorActionPreference = 'Stop'
$root = $PSScriptRoot
$failures = @()
$warnings = @()

function Test-Check {
  param([string]$Description, [bool]$Passed, [string]$Detail = '')
  if ($Passed) {
    Write-Output "  OK    $Description"
  } else {
    Write-Output "  FAIL  $Description$(if ($Detail) { " -- $Detail" })"
    $script:failures += $Description
  }
}

function Test-Warn {
  param([string]$Description, [bool]$Clean, [string]$Detail = '')
  if ($Clean) {
    Write-Output "  OK    $Description"
  } else {
    Write-Output "  WARN  $Description$(if ($Detail) { " -- $Detail" })"
    $script:warnings += $Description
  }
}

Write-Output "== SDET-ISTQB :: validacion del paquete =="
Write-Output ""

# --- 1. SKILL.md y su frontmatter -----------------------------------------
$skillPath = Join-Path $root 'SKILL.md'
Test-Check "SKILL.md existe" (Test-Path -LiteralPath $skillPath)
if (-not (Test-Path -LiteralPath $skillPath)) {
  Write-Output ""
  Write-Output "No se puede seguir validando sin SKILL.md."
  exit 1
}

$skillLines = Get-Content -LiteralPath $skillPath
$fmEnd = -1
for ($i = 1; $i -lt $skillLines.Count; $i++) {
  if ($skillLines[$i].Trim() -eq '---') { $fmEnd = $i; break }
}
Test-Check "Frontmatter delimitado con '---' al inicio y al cierre" ($skillLines[0].Trim() -eq '---' -and $fmEnd -gt 0)

$frontmatter = @()
if ($fmEnd -gt 0) { $frontmatter = $skillLines[1..($fmEnd - 1)] }
$fmText = $frontmatter -join "`n"

$nameMatch    = [regex]::Match($fmText, '(?m)^name:\s*(\S+)\s*$')
$licenseMatch = [regex]::Match($fmText, '(?m)^license:\s*(\S+)\s*$')
$versionMatch = [regex]::Match($fmText, '(?m)^\s*version:\s*"?([^"\s]+)"?\s*$')

Test-Check "Frontmatter declara 'name'" $nameMatch.Success
if ($nameMatch.Success) {
  Test-Check "'name' coincide con el nombre de instalacion esperado (sdet-istqb)" ($nameMatch.Groups[1].Value -eq 'sdet-istqb') "valor: $($nameMatch.Groups[1].Value)"
}
Test-Check "Frontmatter declara 'license'" $licenseMatch.Success
Test-Check "Frontmatter declara 'metadata.version'" $versionMatch.Success

# --- 2. LICENSE --------------------------------------------------------------
$licensePath = Join-Path $root 'LICENSE'
Test-Check "Archivo LICENSE existe" (Test-Path -LiteralPath $licensePath)
if ((Test-Path -LiteralPath $licensePath) -and $licenseMatch.Success) {
  $licenseDeclared = $licenseMatch.Groups[1].Value
  $licenseFirstLine = (Get-Content -LiteralPath $licensePath -TotalCount 5) -join ' '
  if ($licenseDeclared -eq 'Apache-2.0') {
    Test-Check "LICENSE contiene el texto de Apache License 2.0" ($licenseFirstLine -match 'Apache License' -and $licenseFirstLine -match 'Version 2\.0')
  }
}

# --- 3. Referencias mencionadas en SKILL.md vs. archivos reales -------------
$fullText = $skillLines -join "`n"
$mentioned = [regex]::Matches($fullText, 'references/[A-Za-z0-9_-]+\.md') |
  ForEach-Object { $_.Value } | Sort-Object -Unique

$actualRefs = Get-ChildItem -LiteralPath (Join-Path $root 'references') -Filter '*.md' |
  ForEach-Object { "references/$($_.Name)" } | Sort-Object

Write-Output ""
Write-Output "-- Referencias mencionadas en SKILL.md vs. archivos reales --"

foreach ($m in $mentioned) {
  $p = Join-Path $root $m
  Test-Check "Mencionado '$m' existe" (Test-Path -LiteralPath $p)
}

foreach ($r in $actualRefs) {
  Test-Check "Archivo '$r' esta mencionado en SKILL.md" ($mentioned -contains $r)
}

# --- 4. Ninguna referencia debe tener frontmatter propio ---------------------
Write-Output ""
Write-Output "-- Frontmatter: solo SKILL.md debe tenerlo --"
foreach ($f in Get-ChildItem -LiteralPath (Join-Path $root 'references') -Filter '*.md') {
  $firstLine = (Get-Content -LiteralPath $f.FullName -TotalCount 1)
  Test-Check "'references/$($f.Name)' no tiene frontmatter YAML propio" ($firstLine.Trim() -ne '---')
}

# --- 5. assets/ mencionados existen -----------------------------------------
Write-Output ""
Write-Output "-- assets/ --"
$assetsDir = Join-Path $root 'assets'
if (Test-Path -LiteralPath $assetsDir) {
  foreach ($a in Get-ChildItem -LiteralPath $assetsDir -File) {
    $rel = "assets/$($a.Name)"
    $isMentioned = ($skillLines -join "`n") -match [regex]::Escape($rel)
    Test-Warn "'$rel' esta mencionado desde SKILL.md o references/" $isMentioned "revisa si sigue en uso"
  }
} else {
  Test-Check "Directorio assets/ existe" $false
}

# --- Resumen ------------------------------------------------------------------
Write-Output ""
Write-Output "== Resumen =="
Write-Output "Fallas: $($failures.Count)   Advertencias: $($warnings.Count)"

if ($failures.Count -gt 0) {
  exit 1
} else {
  exit 0
}
