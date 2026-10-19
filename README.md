# SDET-ISTQB

Skill de ingeniería de calidad y testing alineada a **ISTQB** (Foundation v4.0 + Advanced Core),
empaquetada en el formato portable de *Agent Skills*: `SKILL.md` como punto de entrada y
`references/` con el conocimiento profundo, cargado bajo demanda.

Derivada del agente **Patesi**, conservando su núcleo SDET y su metodología ISTQB, y dejando fuera
las capas organizacionales (modelo SQEM/Seidor y metodología de cliente).

---

## Estructura

```
sdet-istqb/
├── SKILL.md                     # Punto de entrada: identidad, protocolo, workflow, ruteo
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

La skill es un directorio autocontenido. Se instala copiando la carpeta completa dentro del
directorio de skills de cada cliente, con el nombre `sdet-istqb` (debe coincidir con el `name` del
frontmatter).

| Cliente | Directorio de skills |
|---|---|
| **Claude Code** | `~/.claude/skills/sdet-istqb/` (usuario) o `.claude/skills/sdet-istqb/` (proyecto) |
| **OpenCode** | `~/.config/opencode/skills/sdet-istqb/` |
| **GitHub Copilot** | `~/.copilot/skills/sdet-istqb/` |

### Con el script

```powershell
# Instala en Claude Code y Copilot (no toca OpenCode)
.\install.ps1

# Ver qué haría, sin escribir nada
.\install.ps1 -WhatIf

# Sumar OpenCode (ver advertencia abajo)
.\install.ps1 -IncludeOpenCode

# Sobrescribir una instalación existente
.\install.ps1 -Force
```

El script nunca sobrescribe una carpeta existente sin `-Force`.

> **Advertencia sobre OpenCode:** en este equipo hay una skill `sdet-istqb` ya instalada en
> `~/.config/opencode/skills/`, que es el módulo de referencia ISTQB que usa el agente Patesi.
> Instalar este paquete la reemplaza y cambia el comportamiento de Patesi. Por eso OpenCode queda
> fuera del destino por defecto: se incluye solo con `-IncludeOpenCode`.

### Manual

Copiá `SKILL.md`, `references/` y `assets/` a `<directorio-de-skills>/sdet-istqb/`.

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
- **Auto-auditoría del agente** — revisión de coherencia interna de la propia definición de Patesi.
- **Los tres modos de Patesi** — la skill opera en un único modo: ISTQB + buenas prácticas de
  industria. Toda la bifurcación por modo fue eliminada del contenido.

---

## Licencia

Apache-2.0, heredada del proyecto Patesi.
