<#
  Instala la skill SDET-ISTQB en los directorios de skills de cada cliente.

  Por defecto instala en Claude Code y Copilot. OpenCode se incluye solo con -IncludeOpenCode,
  porque ya tiene una skill sdet-istqb instalada que usa el agente Patesi y sobrescribirla
  le cambia el comportamiento.

  Ejemplos:
    .\install.ps1                 # Claude Code + Copilot
    .\install.ps1 -WhatIf         # muestra que haria, sin escribir
    .\install.ps1 -IncludeOpenCode
    .\install.ps1 -Force          # sobrescribe instalaciones existentes
    .\install.ps1 -Roots 'D:\skills'
#>
[CmdletBinding(SupportsShouldProcess = $true)]
param(
  [string[]]$Roots,
  [switch]$IncludeOpenCode,
  [switch]$Force
)

$ErrorActionPreference = 'Stop'

$source = $PSScriptRoot
$name   = 'sdet-istqb'
$items  = @('SKILL.md', 'references', 'assets')

if (-not $Roots -or $Roots.Count -eq 0) {
  $Roots = @(
    (Join-Path $HOME '.claude\skills'),
    (Join-Path $HOME '.copilot\skills')
  )
  if ($IncludeOpenCode) {
    $Roots += (Join-Path $HOME '.config\opencode\skills')
  }
}

# El paquete tiene que estar completo antes de tocar nada.
foreach ($i in $items) {
  $p = Join-Path $source $i
  if (-not (Test-Path -LiteralPath $p)) { throw "Paquete incompleto, falta: $p" }
}

$installed = 0
foreach ($root in $Roots) {
  $dest = Join-Path $root $name

  if ((Test-Path -LiteralPath $dest) -and -not $Force) {
    Write-Warning "Ya existe, se omite (usa -Force para sobrescribir): $dest"
    continue
  }

  if (-not $PSCmdlet.ShouldProcess($dest, "Instalar skill $name")) { continue }

  if (-not (Test-Path -LiteralPath $root)) {
    New-Item -ItemType Directory -Path $root -Force | Out-Null
  }
  New-Item -ItemType Directory -Path $dest -Force | Out-Null

  foreach ($i in $items) {
    $src    = Join-Path $source $i
    $dstSub = Join-Path $dest   $i
    if (Test-Path -LiteralPath $dstSub) { Remove-Item -LiteralPath $dstSub -Recurse -Force }
    Copy-Item -LiteralPath $src -Destination $dstSub -Recurse -Force
  }

  $files = (Get-ChildItem -LiteralPath $dest -Recurse -File).Count
  Write-Output "OK  -> $dest  ($files archivos)"
  $installed++
}

if ($installed -eq 0) {
  Write-Output "No se instalo nada."
} else {
  Write-Output "Listo. Reinicia la sesion del cliente para que registre la skill."
}
