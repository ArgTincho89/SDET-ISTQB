[Español](README.md) | **English**

# SDET-ISTQB

A quality engineering and testing skill aligned with **ISTQB** (Foundation v4.0 + Advanced Core),
packaged in the portable *Agent Skills* format: `SKILL.md` as the entry point and
`references/` holding the in-depth knowledge, loaded on demand.

Designed to be portable across agents: the same content, without proprietary organizational layers
(the SQEM/Seidor model, client methodology) that do not apply outside a specific context.

---

## Structure

```
sdet-istqb/
├── SKILL.md                     # Entry point: identity, protocol, workflow, routing
├── LICENSE                      # Apache-2.0
├── install.ps1                  # Multi-agent installer (user or -ProjectPath)
├── validate.ps1                 # Validates package consistency (frontmatter, routing, orphans)
├── references/                  # 26 knowledge modules, one per domain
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
    └── context-template.yaml    # Project context template
```

**Context budget:** `SKILL.md` is the only thing loaded when the skill activates (~15 KB, ≈4k
tokens). Each `references/*.md` is read only when the task calls for it (~6–12 KB each). The full
package is around 230 KB, but it is never loaded in full.

---

## Installation

The skill is a self-contained directory in the open **Agent Skills** format. Install it by copying
the whole folder into each client's skills directory, named `sdet-istqb` (it must match the
`name` in the frontmatter).

Several clients already read the same paths for compatibility, so a single copy covers more than
one agent:

| Client | Where it looks for skills | Note |
|---|---|---|
| **Claude Code** | `~/.claude/skills/` (user) or `.claude/skills/` (project) | The only path it reads |
| **Cursor** (≥2.4) | `~/.cursor/skills/` / `.cursor/skills/`, **and also** `~/.claude/skills/` / `.claude/skills/` | Needs no copy of its own: the Claude Code one works for it |
| **GitHub Copilot** | `~/.copilot/skills/` or `~/.agents/skills/` (user); `.github/skills/`, `.claude/skills/` or `.agents/skills/` (project) | |
| **OpenCode** | `~/.config/opencode/skills/`, and also `~/.claude/skills/` / `~/.agents/skills/` as a fallback | See the warning below |
| **Codex, Gemini CLI, Rovo Dev and others** | `~/.agents/skills/` / `.agents/skills/` (universal convention) | |

That is why the installer targets `~/.claude/skills/`, `~/.copilot/skills/` and
`~/.agents/skills/` by default: those three paths cover Claude Code, Cursor, Copilot, OpenCode
(as a fallback) and any agent that follows the `.agents/skills` convention.

### With the script

```powershell
# Install into the user directory: Claude Code, Cursor, Copilot and the .agents/skills convention
.\install.ps1

# Install inside a specific project instead of the user directory
.\install.ps1 -ProjectPath 'C:\path\to\client-project'

# See what it would do, without writing anything
.\install.ps1 -WhatIf

# Also add the OpenCode-specific path (see the warning below)
.\install.ps1 -IncludeOpenCode

# Overwrite an existing installation
.\install.ps1 -Force
```

The script never overwrites an existing folder without `-Force`.

> **OpenCode warning:** if **another** skill named `sdet-istqb` already exists on this machine in
> `~/.config/opencode/skills/` (with content different from this package), that path is left out
> of the default targets. It is added only with `-IncludeOpenCode`, so it is not replaced by accident.
> Note that OpenCode also reads `~/.claude/skills/` and `~/.agents/skills/` as a fallback, and those
> are default targets of this script. If you have a skill with that name in those paths, check which
> one wins before assuming which one runs.

### Manual

Copy `SKILL.md`, `references/` and `assets/` to `<skills-directory>/sdet-istqb/`.

### Package validation

Before distributing, or after editing any reference, run:

```powershell
.\validate.ps1
```

With no external dependencies, it checks that `SKILL.md` has valid frontmatter, that the declared
`LICENSE` exists and matches, that every file in `references/` is in the routing table (and the
other way round, with no orphans), and that no reference has frontmatter of its own. It exits with
code `1` if it finds failures, so it can be used in CI.

---

## Usage

The skill activates through its `description`: any software quality task (strategy, risk, test
cases, automation, API, accessibility, performance, security, CI/CD) or a question about ISTQB
terminology or techniques.

When it activates, the agent reads `SKILL.md` and **routes from there** to the specific reference
the task needs. The routing table is at the end of `SKILL.md`.

**Without skills support.** If the target is a course, a chat or a client that does not understand
the *Agent Skills* format, paste `SKILL.md` as system instructions and attach the references the
task requires. The package does not depend on any tool or external memory; project persistence is
optional and degrades cleanly when unavailable.

---

## What it includes

- **Working protocol**: write boundary (read-only on the product), a 6-step protocol when a defect
  is found, mandatory happy/unhappy/corner + NFR awareness, self-review before delivery.
- **ISTQB**: process, levels, types, black-box/white-box/experience-based techniques, estimation,
  defect management and taxonomy.
- **Design and prioritization**: strategy, `TC-XXX` test cases, S/M/L/XL classification, risk
  matrix, MR/PR impact analysis, exploratory testing.
- **Non-functional areas**: API, accessibility, performance, security.
- **Automation**: Playwright + TS + POM, Cypress, Selenium (Java/Python), Appium, Robot
  Framework; Java, Python and JavaScript/TypeScript patterns; Gherkin/Cucumber; Maven/Gradle;
  CI/CD.
- **Operations**: an independent test repository and handoff of proposals to the developer,
  industry best practices, per-project pattern memory.

## What it does NOT include

Everything that is neither ISTQB nor generic SDET was deliberately left out:

- **SQEM / Seidor**: NAQ classification, typologies, the QG0–QG7 quality gate matrix and
  definitions, controls, the AI annex and governance. It is one organization's proprietary methodology.
- **Client methodology**: client profile and onboarding.
- **Per-organization modes or profiles**: the skill runs in a single mode, ISTQB + industry best
  practices, with no per-client branching and no self-audit of a proprietary agent.

---

## License

Apache-2.0.
