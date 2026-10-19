<#
  Instala la skill SDET-ISTQB en los directorios de skills de cada cliente.

  Por defecto instala en el directorio del usuario, en las rutas que entre todas cubren
  Claude Code, Cursor, GitHub Copilot y la convención universal .agents/skills (Codex, Gemini
  CLI, Rovo Dev, OpenCode como fallback, etc.):

    ~/.claude/skills   -> Claude Code (y Cursor/OpenCode la leen también por compatibilidad)
    ~/.copilot/skills  -> GitHub Copilot (personal)
    ~/.agents/skills   -> convención universal que siguen varios agentes

  La ruta especifica de OpenCode (~/.config/opencode/skills) NO se toca por defecto: se incluye
  solo con -IncludeOpenCode. Si en este equipo ya hay otra skill "sdet-istqb" instalada ahi con
  contenido distinto, sobrescribirla le cambiaria el comportamiento a quien la usa. Ojo: OpenCode
  tambien lee ~/.claude/skills y ~/.agents/skills como fallback, que si son destino por defecto;
  si ya usabas esas rutas para otra skill con el mismo nombre, revisa cual de las dos gana antes
  de asumir cual se ejecuta.

  Ejemplos:
    .\install.ps1                              # Claude Code + Copilot + .agents/skills (usuario)
    .\install.ps1 -WhatIf                       # muestra que haria, sin escribir
    .\install.ps1 -IncludeOpenCode              # suma tambien ~/.config/opencode/skills
    .\install.ps1 -Force                        # sobrescribe instalaciones existentes
    .\install.ps1 -Roots 'D:\skills'            # rutas de usuario a medida
    .\install.ps1 -ProjectPath 'C:\repo-cliente' # instala dentro de un proyecto puntual
#>
[CmdletBinding(SupportsShouldProcess = $true)]
param(
  [string[]]$Roots,
  [string]$ProjectPath,
  [switch]$IncludeOpenCode,
  [switch]$Force
)

$ErrorActionPreference = 'Stop'

$source = $PSScriptRoot
$name   = 'sdet-istqb'
$items  = @('SKILL.md', 'references', 'assets')

if ($ProjectPath) {
  # Instalacion a nivel proyecto: cubre Claude Code, Copilot, Cursor y la convencion universal
  # .agents/skills sin tocar ninguna configuracion global del equipo (ni la de OpenCode).
  if (-not (Test-Path -LiteralPath $ProjectPath)) { throw "No existe el proyecto: $ProjectPath" }
  $Roots = @(
    (Join-Path $ProjectPath '.claude\skills'),
    (Join-Path $ProjectPath '.github\skills'),
    (Join-Path $ProjectPath '.cursor\skills'),
    (Join-Path $ProjectPath '.agents\skills')
  )
} elseif (-not $Roots -or $Roots.Count -eq 0) {
  $Roots = @(
    (Join-Path $HOME '.claude\skills'),
    (Join-Path $HOME '.copilot\skills'),
    (Join-Path $HOME '.agents\skills')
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
