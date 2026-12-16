---
title: "Done by 16 April – with 80 % probability: project plans with Monte Carlo"
description: "A single end date is usually too optimistic. How critical path, resource leveling and Monte Carlo simulation give you a date with a confidence level."
---

# Done by 16 April – with 80 % probability

A single end date rarely holds. A better statement is: "Done by 16 April, with 80 % probability."
The open-source tool **sproject** gets there by combining the critical path method (CPM) with a Monte Carlo simulation.

## Why single dates fail

Every estimate has a spread. A task takes "5 days" but may need 4 to 9.
CPM adds up the likely values. When a task on the critical path slips, the end date moves.
With several parallel paths the effect is larger than the plan shows. The date you get is closer to P50 than to P90,
so it holds in about half of all cases.

## What sproject calculates

1. **Critical path.** Durations run in working days. Dependencies, lead times and fixed dates (`not_before`, `deadline`) are supported.
2. **Resources.** A person or vehicle does one task at a time. Vacation, part-time work and rest periods stretch the plan.
3. **Scenarios.** "Backend takes 50 % longer" or "Alice is out for a week" are compared with the base plan: duration, cost, missed deadlines.
4. **Monte Carlo.** Each task gets a duration range and a risk. The simulation replays the plan hundreds of times.
   You get P50, P80, P90, the chance to meet a deadline and the tasks that are critical most often.

## What decision makers get

- Dates with a confidence level instead of one number.
- Visible drivers: which three tasks cause most of the delay?
- Scenarios show the price of an absence before it happens.

## Build the plan with AI

The **moncapro** package ships an MCP server. Claude Code or Claude Desktop reads an Excel task list,
creates the project, validates it and calculates it. The desktop editor shows the plan live.
Every change is validated before it is stored, so invalid input changes nothing.

## Try it

- Example reports without installing: `doc/result_examples` in the repository.
- Library, CLI and MCP server: `pip install "moncapro[all]"`
- Desktop editor: https://github.com/mistamichael/sproject (Windows download under Releases)

Both projects are MIT licensed and in alpha. Feedback is welcome:
what is missing for real projects? [ISSUE-LINK]
