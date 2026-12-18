# Projekte mit Claude aufbauen – Windows-Version (sproject.exe)

Claude baut Ihr Projekt über den **moncapro-Server** auf. sproject.exe zeigt live, was Claude ändert.
Der Server ist nicht in der .exe enthalten. Sie installieren ihn einmal mit Python und starten ihn vor der Arbeit.

> English version: [doc/en/ai-with-windows-version.md](../en/ai-with-windows-version.md)

```text
Claude Code ──┐
              ├──►  moncapro-Server  http://127.0.0.1:8765/mcp  (hält das Projekt)
sproject.exe ─┘
```

Der Server hält genau ein Projekt. Claude und sproject.exe sind Clients und sehen denselben Stand.
Der Server lauscht nur auf `127.0.0.1` – nur Ihr eigener Rechner erreicht ihn.

## 1. Einmalig: Server installieren

Sie brauchen Python, das Paket moncapro und Claude Code. Die Installation dauert etwa fünf Minuten.

### 1a. Python installieren

Der Server braucht Python 3.12 oder höher. Prüfen Sie zuerst, ob Python schon da ist.
Öffnen Sie dazu eine Eingabeaufforderung (Windows-Taste, `cmd` eingeben, Enter):

```bat
py --version
```

Zeigt Windows `Python 3.12` oder höher, geht es bei 1b weiter. Sonst installieren Sie Python:

- **Mit winget** (in Windows 10/11 enthalten):

  ```bat
  winget install Python.Python.3.12
  ```

- **Oder von Hand:** Installer von [python.org/downloads](https://www.python.org/downloads/) laden und starten.
  Setzen Sie im ersten Fenster den Haken bei **„Add python.exe to PATH“**.

Schließen Sie danach die Eingabeaufforderung, öffnen Sie eine neue und prüfen Sie erneut mit `py --version`.

### 1b. moncapro installieren

```bat
py -m pip install "moncapro[all]>=0.2,<0.3"
```

Der Befehl installiert den Server und alle Zusatzfunktionen (MCP, Excel, Diagramme).
Die Versionsangabe passt zur aktuellen sproject.exe.

Prüfen Sie die Installation:

```bat
py -m moncapro.mcp --help
```

Zeigt das Fenster die Hilfe mit `--http`, `--port` und `--project`, ist der Server installiert.

Meldet pip *„The script moncapro-mcp.exe is installed in '…\Scripts' which is not on PATH“*, findet Windows den
Befehl `moncapro-mcp` nicht. Das ist kein Fehler: Nutzen Sie dann überall `py -m moncapro.mcp` statt
`moncapro-mcp`.

**Aktualisieren** auf eine neuere Version: denselben Befehl mit `--upgrade` ausführen,
`py -m pip install --upgrade "moncapro[all]>=0.2,<0.3"`.

### 1c. Claude Code installieren

Claude baut das Projekt über Claude Code auf. Sie brauchen dafür ein Claude-Abo oder einen API-Zugang.
Installieren Sie Claude Code, zum Beispiel mit winget:

```bat
winget install Anthropic.ClaudeCode
```

Weitere Wege und Systemvoraussetzungen: [Claude Code – Einrichtung](https://code.claude.com/docs/de/setup).
Prüfen Sie danach in einer neuen Eingabeaufforderung mit `claude --version`.

## 2. Server starten

Wechseln Sie in den Ordner, in dem Claude Projektdateien speichern soll, und starten Sie den Server:

```bat
cd %USERPROFILE%\Documents\projekte
moncapro-mcp --http
```

Das Fenster zeigt die Adresse `http://127.0.0.1:8765/mcp`. Lassen Sie es offen, solange Sie arbeiten.
Strg+C beendet den Server.

Findet Windows `moncapro-mcp` nicht, nutzen Sie `py -m moncapro.mcp --http`.
Port belegt? Dann läuft schon ein Server – oder Sie wählen einen anderen: `moncapro-mcp --http --port 8766`.

## 3. Claude Code verbinden

Einmalig registrieren:

```bat
claude mcp add --transport http moncapro http://127.0.0.1:8765/mcp
```

Starten Sie dann Claude Code und prüfen Sie mit `/mcp`, dass `moncapro` verbunden ist.
Lief der Server beim Start von Claude Code noch nicht, verbinden Sie in `/mcp` neu.

## 4. sproject.exe verbinden

1. `sproject.exe` starten.
2. Menü **Server → Mit moncapro-Server verbinden …**
3. Host `127.0.0.1` und Port `8765` bestätigen.

Die Statuszeile meldet „Verbunden mit moncapro-Server“. Ab jetzt erscheint jede Änderung von Claude nach
etwa einer Sekunde in der GUI. Eigene Eingaben in der GUI gehen an den Server zurück.

**Wichtig:** Starten Sie den Server immer selbst (Schritt 2). Fragt die GUI „Jetzt starten?“, läuft noch kein
Server – die Windows-Version kann ihn nicht selbst starten. Antworten Sie mit *Nein* und holen Sie Schritt 2 nach.

## 5. Projekt aufbauen lassen

Bitten Sie Claude zum Beispiel:

> Lies `aufgaben.xlsx` und baue daraus ein neues moncapro-Projekt mit Start am 1.2.2027. Weise die Aufgaben
> den Personen aus der Spalte „Verantwortlich“ zu. Prüfe und berechne das Projekt, nenne Endtermin und
> kritischen Pfad und speichere es als `projekt.json`.

Claude liest die Excel-Datei selbst. Ein festes Format brauchen Sie nicht – beschreiben Sie Blätter und Spalten
in der Anfrage. Relative Pfade beim Speichern landen im Ordner, in dem der Server läuft.

## Häufige Meldungen

| Meldung | Ursache und Lösung |
| --- | --- |
| `py` wird nicht erkannt | Python fehlt oder nicht im PATH → Schritt 1a, danach neue Eingabeaufforderung öffnen |
| `No module named moncapro` | moncapro nicht installiert → Schritt 1b |
| „Kein moncapro-Server unter …“ (GUI) | Server läuft nicht oder auf anderem Port → Schritt 2, Port prüfen |
| „Port 8765 ist belegt“ (Server) | Es läuft schon ein Server → diesen nutzen oder `--port` wählen |
| `moncapro` in `/mcp` fehlgeschlagen | Server nach Claude Code gestartet → in `/mcp` neu verbinden |
| „Projekt von einem anderen Client ersetzt“ | Claude hat ein neues Projekt angelegt oder geladen. Der Server sichert den alten Stand im Unterordner `backup` |

Mehr zur KI-Schnittstelle: [moncapro – KI-Schnittstelle](https://github.com/mistamichael/moncapro/blob/main/doc/de/ki-schnittstelle.md)
