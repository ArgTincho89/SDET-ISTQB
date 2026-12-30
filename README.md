**Español** | [English](README.en.md)

# SDET-ISTQB

Skill de ingeniería de calidad y testing alineada a **ISTQB** (Foundation v4.0 + Advanced Core),
empaquetada en el formato portable de *Agent Skills*: `SKILL.md` como punto de entrada y
`references/` con el conocimiento profundo, cargado bajo demanda.

Pensada para ser portable entre agentes: mismo contenido, sin capas organizacionales propietarias
(modelo SQEM/Seidor, metodología de cliente) que no aplican fuera de un contexto específico.

---

## Estructura

```
sdet-istqb/
├── SKILL.md                     # Punto de entrada: identidad, protocolo, workflow, ruteo
├── LICENSE                      # Apache-2.0
├── install.ps1                  # Instalador multi-agente (usuario o -ProjectPath)
├── validate.ps1                 # Valida consistencia del paquete (frontmatter, ruteo, huérfanos)
├── references/                  # 26 módulos de conocimiento, uno por dominio
│   ├── istqb.md
│   ├── test-strategy.md
│   ├── test-cases.md
│   ├── test-classification.md
│   ├── risk-analysis.md
│   ├── mr-analysis.md
│   ├── industry-practices.md
│   ├── exploratory-testing.md
│   ├── api-testing.md
│   ├── accessibility.md
│   ├── performance.md
│   ├── security-testing.md
│   ├── test-repo.md
│   ├── cicd.md
│   ├── automation.md
│   ├── automation-cypress.md
│   ├── automation-selenium.md
│   ├── automation-appium.md
│   ├── automation-robot.md
│   ├── lang-python.md
│   ├── lang-java.md
│   ├── lang-javascript.md
│   ├── methodology-gherkin.md
│   ├── methodology-cucumber.md
│   ├── build-maven.md
│   └── project-learning.md
└── assets/
    └── context-template.yaml    # Plantilla del contexto de proyecto
```

**Presupuesto de contexto:** `SKILL.md` es lo único que se carga al activarse la skill (~15 KB, ≈4k
tokens). Cada `references/*.md` se lee solo cuando la tarea lo pide (~6–12 KB cada uno). El paquete
completo ronda los 230 KB, pero nunca se carga entero.

---

## Instalación

La skill es un directorio autocontenido, en el formato abierto **Agent Skills**. Se instala
copiando la carpeta completa dentro del directorio de skills de cada cliente, con el nombre
`sdet-istqb` (debe coincidir con el `name` del frontmatter).

Varios clientes ya leen las mismas rutas por compatibilidad, así que una sola copia cubre más de
un agente:

| Cliente | Dónde busca skills | Nota |
|---|---|---|
| **Claude Code** | `~/.claude/skills/` (usuario) o `.claude/skills/` (proyecto) | Única ruta que lee |
| **Cursor** (≥2.4) | `~/.cursor/skills/` / `.cursor/skills/`, **y también** `~/.claude/skills/` / `.claude/skills/` | No necesita copia propia: la de Claude Code ya le sirve |
| **GitHub Copilot** | `~/.copilot/skills/` o `~/.agents/skills/` (usuario); `.github/skills/`, `.claude/skills/` o `.agents/skills/` (proyecto) | |
| **OpenCode** | `~/.config/opencode/skills/`, y también `~/.claude/skills/` / `~/.agents/skills/` como fallback | Ver advertencia abajo |
| **Codex, Gemini CLI, Rovo Dev y otros** | `~/.agents/skills/` / `.agents/skills/` (convención universal) | |

Por eso el instalador apunta por defecto a `~/.claude/skills/`, `~/.copilot/skills/` y
`~/.agents/skills/`: con esas tres rutas quedan cubiertos Claude Code, Cursor, Copilot, OpenCode
(como fallback) y cualquier agente que siga la convención `.agents/skills`.

### Con el script

```powershell
# Instala en el directorio del usuario: Claude Code, Cursor, Copilot y la convención .agents/skills
.\install.ps1

# Instala dentro de un proyecto puntual en vez del directorio del usuario
.\install.ps1 -ProjectPath 'C:\ruta\al\proyecto-cliente'

# Ver qué haría, sin escribir nada
.\install.ps1 -WhatIf

# Sumar también la ruta específica de OpenCode (ver advertencia abajo)
.\install.ps1 -IncludeOpenCode

# Sobrescribir una instalación existente
.\install.ps1 -Force
```

El script nunca sobrescribe una carpeta existente sin `-Force`.

> **Advertencia sobre OpenCode:** si en este equipo ya existe **otra** skill llamada `sdet-istqb`
> en `~/.config/opencode/skills/` (con contenido distinto a este paquete), esa ruta queda fuera del
> destino por defecto — se suma solo con `-IncludeOpenCode`, para no reemplazarla sin querer.
> Ojo: OpenCode también lee `~/.claude/skills/` y `~/.agents/skills/` como fallback, que sí son
> destino por defecto de este script. Si tenés una skill con ese nombre en esas rutas, revisá cuál
> de las dos gana antes de asumir cuál se ejecuta.

### Manual

Copiá `SKILL.md`, `references/` y `assets/` a `<directorio-de-skills>/sdet-istqb/`.

### Validación del paquete

Antes de distribuir o después de editar cualquier referencia, corré:

```powershell
.\validate.ps1
```

Chequea, sin dependencias externas: que `SKILL.md` tenga frontmatter válido, que el `LICENSE`
declarado exista y coincida, que cada archivo de `references/` esté en la tabla de ruteo (y
viceversa, sin huérfanos), y que ninguna referencia tenga frontmatter propio. Termina con código
de salida `1` si encuentra fallas, para poder usarlo en CI.

---

## Uso

La skill se activa por su `description`: cualquier tarea de calidad de software (estrategia, riesgo,
casos, automatización, API, accesibilidad, performance, seguridad, CI/CD) o consulta de
terminología/técnicas ISTQB.

Al activarse, el agente lee `SKILL.md` y **desde ahí rutea** a la referencia concreta que la tarea
necesita. La tabla de ruteo está al final de `SKILL.md`.

**Sin soporte de skills.** Si el destino es un curso, un chat o un cliente que no entiende el
formato de *Agent Skills*: pegá `SKILL.md` como instrucciones de sistema y adjuntá las referencias
que la tarea requiera. El paquete no depende de ninguna herramienta ni de memoria externa; la
persistencia de proyecto es opcional y degrada limpio si no está disponible.

---

## Qué incluye

- **Protocolo de trabajo**: límite de escritura (solo lectura sobre el producto), protocolo de 6
  pasos ante un defecto, awareness obligatorio de happy/unhappy/corner + NFR, auto-revisión previa a
  la entrega.
- **ISTQB**: proceso, niveles, tipos, técnicas de caja negra/blanca/experiencia, estimación,
  gestión y taxonomía de defectos.
- **Diseño y priorización**: estrategia, casos `TC-XXX`, clasificación S/M/L/XL, matriz de riesgo,
  análisis de impacto de MR/PR, testing exploratorio.
- **Áreas no funcionales**: API, accesibilidad, performance, seguridad.
- **Automatización**: Playwright + TS + POM, Cypress, Selenium (Java/Python), Appium, Robot
  Framework; patrones de Java, Python y JavaScript/TypeScript; Gherkin/Cucumber; Maven/Gradle;
  CI/CD.
- **Operación**: repositorio de pruebas independiente y handoff de propuestas al desarrollador,
  buenas prácticas de industria, memoria de patrones por proyecto.

## Qué NO incluye

Quedó fuera deliberadamente todo lo que no es ISTQB ni SDET genérico:

- **SQEM / Seidor** — clasificación por NAQ, tipologías, matriz y definición de quality gates
  QG0–QG7, controles, anexo IA y gobernanza. Es metodología propietaria de una organización.
- **Metodología de cliente** — perfil de cliente y onboarding.
- **Modos o perfiles por organización** — la skill opera en un único modo: ISTQB + buenas prácticas
  de industria, sin bifurcación por cliente ni auto-auditoría de un agente propio.

---

## Licencia

Apache-2.0.
