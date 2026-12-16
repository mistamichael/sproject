# GitHub-Metadaten (zum Einfügen)

Settings → General bzw. Zahnrad neben „About“ auf der Repo-Startseite.

## sproject

**Description** (max. 350 Zeichen):

```text
Desktop editor for project schedules: critical path (CPM), resource leveling, what-if scenarios and Monte Carlo simulation (P50/P80/P90). Build plans with Claude via MCP, e.g. from an Excel task list.
```

**Website:** `https://pypi.org/project/moncapro/`

**Topics:**

```text
project-management critical-path-method cpm gantt monte-carlo-simulation scheduling
resource-leveling risk-analysis mcp model-context-protocol claude dearpygui python
```

## moncapro

**Description:**

```text
Python library, CLI and MCP server for critical path (CPM) scheduling with resource leveling, scenarios and Monte Carlo simulation. Projects are plain JSON files.
```

**Website:** `https://github.com/mistamichael/sproject`

**Topics:**

```text
project-management critical-path-method cpm gantt monte-carlo-simulation scheduling
resource-leveling mcp mcp-server model-context-protocol claude python cli
```

## Social Preview (Settings → Social preview, 1280×640 px)

Inhalt: Gantt-Ausschnitt links, Verteilung mit P50/P80/P90 rechts, darüber der Satz
„Done by 16 April – with 80 % probability.“ Quellen: `doc/de/img/gui_editor_en.png`, `doc/img/simulation_en.svg`.
Erstellen z. B. mit Canva oder einem Screenshot-Zuschnitt.

## Release v0.2.0 (sproject)

Titel: `v0.2.0 – Milestones, Monte Carlo, MCP link`

```markdown
## Highlights
- Milestones as their own section; vertical lines in the Gantt chart.
- Monte Carlo simulation with P50/P80/P90 and the chance to meet a deadline.
- What-if scenarios compared with the base plan.
- GUI can follow a shared moncapro MCP server live (Claude builds, you watch).

## Install
Windows: download `sproject-windows.zip`, unpack, run `sproject.exe`.
From source: see the README quickstart (Python 3.12+).

Calculation core, CLI and MCP server: `pip install "moncapro[all]"`.
```

Release anlegen: `git tag v0.2.0 && git push origin v0.2.0` – der Workflow `release.yml` baut die
Windows-Version und legt ein **Entwurf-Release** mit der zip an. Unter Releases prüfen, Titel und Text
aus diesem Abschnitt einfügen und von Hand auf **Publish release** klicken.

Mit der Einstellung „Enable release immutability“ (Settings → General → Releases) ist ein veröffentlichtes
Release nicht mehr änderbar. Erst nach dem ersten erfolgreichen Release einschalten.

## Verzeichnisse für MCP-Server (moncapro eintragen)

- https://github.com/modelcontextprotocol/servers (Abschnitt Community, per Pull Request)
- https://github.com/punkpeye/awesome-mcp-servers (Pull Request)
- https://glama.ai/mcp/servers (Server hinzufügen)
- https://smithery.ai und https://mcp.so (Formular)

Eintrag (eine Zeile):
`moncapro – Project scheduling with critical path, resource leveling, scenarios and Monte Carlo risk simulation. Build and calculate plans from Claude.`

## Weitere Schritte

- Discussions und „good first issue“-Labels aktivieren (Settings → Features).
- Im moncapro-README einen Screenshot der GUI und einen Link auf sproject einfügen.
- In `pyproject.toml` von moncapro `[project.urls]` um `Documentation` und `Changelog` ergänzen
  (erscheint in der PyPI-Seitenleiste).
