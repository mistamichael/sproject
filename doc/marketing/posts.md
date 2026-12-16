# Beitragsentwürfe

Vor dem Posten: Screenshot oder GIF anhängen. Zahlen aus eigenen Beispielen einsetzen, wo `[…]` steht.

## Show HN (EN)

**Titel:** `Show HN: Project scheduling with Monte Carlo and an MCP server (Python)`

```text
I built sproject / moncapro because a single end date for a project is almost always too optimistic.

It plans a project with the critical path method, levels resources (one person = one task at a time,
vacations, part-time), and then runs a Monte Carlo simulation over duration ranges, risks and scenarios.
The answer is "done by 16 April with 80 % probability" instead of one date.

- moncapro: Python library, CLI and MCP server (pip install "moncapro[all]")
- sproject: desktop editor (Dear PyGui) that can watch the same MCP server live
- With Claude Code or Claude Desktop you can build a plan from an Excel task list
- Projects are plain JSON files; exports to Markdown, HTML, Excel, SVG

Example results without installing: <LINK doc/result_examples>
Code: https://github.com/mistamichael/sproject and https://github.com/mistamichael/moncapro

Alpha quality, MIT license. Feedback on the model (what is missing for real projects?) is very welcome.
```

## Reddit r/Python

**Titel:** `moncapro: critical path scheduling + Monte Carlo risk simulation, with CLI and MCP server`

```text
Open-source Python package for project scheduling. Pydantic models, JSON project files,
CPM in working days, resource leveling, vacations/part-time, scenarios, Monte Carlo (P50/P80/P90).
CLI: moncapro --project my_project.json --export md,html --simulate 300
There is also a Dear PyGui desktop editor (sproject) and an MCP server so an AI assistant can build plans.
PyPI: https://pypi.org/project/moncapro/ · GitHub: https://github.com/mistamichael/sproject
Looking for feedback on the API and the model.
```

## Reddit r/ClaudeAI und r/mcp

**Titel:** `MCP server for project planning: Claude builds a schedule from an Excel list, Monte Carlo says when it is really done`

```text
moncapro runs as an MCP server (HTTP). Claude Code or Claude Desktop reads a task list, creates the
project, validates it, calculates critical path and resources, and simulates the risk.
A desktop editor (sproject) shows the same project live while Claude edits it.
Changes are validated on every write, so invalid input changes nothing.
GitHub: https://github.com/mistamichael/sproject · PyPI: moncapro
```

## Reddit r/projectmanagement (Fokus Nutzen, keine Technik)

```text
Single-date estimates fail. I wrote a free tool that plans with the critical path method and then
simulates the project 300+ times with your duration ranges and risks. Result: P50/P80/P90 and
the chance to hit a deadline. What-if scenarios (sick colleague, late delivery) compare directly
with the base plan. Free, open source, Windows/Linux. Looking for feedback from PMs.
Example reports (no install): <LINK>
```

## LinkedIn (DE)

```text
Wann ist das Projekt wirklich fertig?

Ein einzelner Endtermin ist fast immer zu optimistisch.
Deshalb plane ich mit dem kritischen Pfad und simuliere danach den Ablauf per Monte-Carlo.
Das Ergebnis lautet zum Beispiel: „Fertig bis 16. April – mit 80 % Wahrscheinlichkeit.“

Das Tool ist Open Source (MIT):
– Ressourcen, Urlaub und Teilzeit strecken den Plan realistisch
– Szenarien zeigen: Was kostet ein Ausfall von einer Woche?
– Claude baut den Plan auf Wunsch aus einer Excel-Liste (MCP-Schnittstelle)

Beispielberichte ohne Installation: <LINK>
Code: https://github.com/mistamichael/sproject

Ich suche Rückmeldungen von Projektleitern: Was fehlt für den Alltag?

#Projektmanagement #MonteCarlo #OpenSource #Python
```

## Zeitplan

1. Release v0.2.0 und Metadaten fertig → 2. MCP-Verzeichnisse → 3. Blogartikel (dev.to) →
4. am folgenden Dienstag bis Donnerstag vormittags (US-Ostküste) Show HN und Reddit, nicht alles am selben Tag →
5. LinkedIn deutsch.
Kommentare in den ersten Stunden selbst beantworten.
