---
title: "Projektplan mit Wahrscheinlichkeit: Fertig bis 16. April – zu 80 %"
description: "Ein einzelner Endtermin ist meist zu optimistisch. So rechnet die Monte-Carlo-Simulation mit kritischem Pfad, Ressourcen und Szenarien."
---

# Projektplan mit Wahrscheinlichkeit: Fertig bis 16. April – zu 80 %

Ein einzelner Endtermin trifft selten zu. Besser ist eine Aussage wie: „Fertig bis 16. April, mit 80 % Wahrscheinlichkeit.“
Dafür kombiniert das Open-Source-Tool **sproject** den kritischen Pfad (CPM) mit einer Monte-Carlo-Simulation.

## Warum Einzeltermine scheitern

Jede Schätzung hat eine Streuung. Ein Task dauert „5 Tage“, kann aber 4 bis 9 brauchen.
Der CPM addiert die wahrscheinlichen Werte. Verzögert sich ein Task auf dem kritischen Pfad, verschiebt sich der Endtermin.
Auf mehrere Pfade wirkt das stärker, als der Plan zeigt. Das Ergebnis ist ein Termin, der eher P50 als P90 entspricht.
Für das Management heißt das: Der Termin hält nur in jedem zweiten Fall.

## Was sproject rechnet

1. **Kritischer Pfad.** Die Dauern laufen in Arbeitstagen. Abhängigkeiten, Vorlaufzeiten und feste Termine (`not_before`, `deadline`) sind möglich.
2. **Ressourcen.** Eine Person oder ein Fahrzeug macht eine Aufgabe zugleich. Urlaub, Teilzeit und Ruhezeiten strecken den Plan.
3. **Szenarien.** „Backend dauert 50 % länger“ oder „Alice fällt eine Woche aus“ werden gegen den Basisplan verglichen: Dauer, Kosten, verfehlte Termine.
4. **Monte-Carlo.** Jeder Task bekommt eine Dauerspanne und ein Risiko. Die Simulation spielt den Plan mehrere hundert Mal durch.
   Ergebnis: P50, P80, P90, die Chance auf den Wunschtermin und die Tasks, die am häufigsten kritisch sind.

## Der Nutzen für Entscheider

- Termine mit Sicherheitsangabe statt einer Zahl.
- Sichtbare Treiber: Welche drei Tasks verzögern am häufigsten?
- Szenarien zeigen den Preis eines Ausfalls, bevor er eintritt.

## Mit KI zum Plan

Das Paket **moncapro** liefert einen MCP-Server. Claude Code oder Claude Desktop liest eine Excel-Aufgabenliste,
legt das Projekt an, prüft es und rechnet es durch. Die Desktop-Oberfläche zeigt den Plan live.
Jede Änderung wird vor dem Speichern validiert. Ungültige Eingaben ändern nichts.

## Ausprobieren

- Beispielberichte ohne Installation: `doc/result_examples` im Repository.
- Bibliothek, CLI und MCP-Server: `pip install "moncapro[all]"`
- Desktop-Editor: https://github.com/mistamichael/sproject (Windows-Download unter Releases)

Beide Projekte sind MIT-lizenziert und im Alpha-Stadium. Rückmeldungen sind willkommen:
Was fehlt für den Projektalltag? [ISSUE-LINK]
