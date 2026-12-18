# Build projects with Claude – Windows version (sproject.exe)

Claude builds your project through the **moncapro server**. sproject.exe shows Claude's changes live.
The server is not part of the .exe. You install it once with Python and start it before you work.

> Deutsche Fassung: [doc/de/ki-mit-windows-version.md](../de/ki-mit-windows-version.md)

```text
Claude Code ──┐
              ├──►  moncapro server  http://127.0.0.1:8765/mcp  (holds the project)
sproject.exe ─┘
```

The server holds exactly one project. Claude and sproject.exe are clients and see the same state.
The server listens on `127.0.0.1` only – no other computer can reach it.

## 1. Once: install the server

You need Python, the moncapro package and Claude Code. Setup takes about five minutes.

### 1a. Install Python

The server needs Python 3.12 or higher. First check whether Python is already installed.
Open a command prompt (Windows key, type `cmd`, Enter):

```bat
py --version
```

If Windows shows `Python 3.12` or higher, continue with 1b. Otherwise install Python:

- **With winget** (built into Windows 10/11):

  ```bat
  winget install Python.Python.3.12
  ```

- **Or manually:** download and run the installer from [python.org/downloads](https://www.python.org/downloads/).
  In the first window, tick **"Add python.exe to PATH"**.

Then close the command prompt, open a new one and check again with `py --version`.

### 1b. Install moncapro

```bat
py -m pip install "moncapro[all]>=0.2,<0.3"
```

This installs the server with all extras (MCP, Excel, charts).
The version range matches the current sproject.exe.

Check the installation:

```bat
py -m moncapro.mcp --help
```

If you see the help text with `--http`, `--port` and `--project`, the server is installed.

If pip reports *"The script moncapro-mcp.exe is installed in '…\Scripts' which is not on PATH"*, Windows will
not find the `moncapro-mcp` command. That is fine: use `py -m moncapro.mcp` instead of `moncapro-mcp`
everywhere.

**Update** to a newer version: run the same command with `--upgrade`,
`py -m pip install --upgrade "moncapro[all]>=0.2,<0.3"`.

### 1c. Install Claude Code

Claude builds the project through Claude Code. You need a Claude subscription or API access.
Install Claude Code, for example with winget:

```bat
winget install Anthropic.ClaudeCode
```

Other options and system requirements: [Claude Code – setup](https://code.claude.com/docs/en/setup).
Then check it in a new command prompt with `claude --version`.

## 2. Start the server

Go to the folder where Claude should save project files and start the server:

```bat
cd %USERPROFILE%\Documents\projects
moncapro-mcp --http
```

The window shows the address `http://127.0.0.1:8765/mcp`. Keep it open while you work.
Ctrl+C stops the server.

If Windows cannot find `moncapro-mcp`, use `py -m moncapro.mcp --http`.
Port in use? A server is already running – or pick another port: `moncapro-mcp --http --port 8766`.

## 3. Connect Claude Code

Register the server once:

```bat
claude mcp add --transport http moncapro http://127.0.0.1:8765/mcp
```

Then start Claude Code and check with `/mcp` that `moncapro` is connected.
If the server was not running when Claude Code started, reconnect in `/mcp`.

## 4. Connect sproject.exe

1. Start `sproject.exe`.
2. Menu **Server → Connect to moncapro server …**
3. Confirm host `127.0.0.1` and port `8765`.

The status bar reports "Connected to moncapro server". From now on, every change Claude makes shows up in
the GUI after about one second. Your own edits in the GUI go back to the server.

**Important:** always start the server yourself (step 2). If the GUI asks whether to start one, no server is
running – the Windows version cannot start it. Answer *No* and do step 2 first.

## 5. Let Claude build the project

Ask Claude, for example:

> Read `tasks.xlsx` and build a new moncapro project starting on 1 February 2027. Assign each task to the
> person in the "Owner" column. Validate and calculate the project, tell me the end date and the critical
> path, and save it as `project.json`.

Claude reads the Excel file itself. No fixed format is needed – describe sheets and columns in your request.
Relative paths for saving end up in the folder where the server runs.

## Common messages

| Message | Cause and fix |
| --- | --- |
| `py` is not recognized | Python missing or not on PATH → step 1a, then open a new command prompt |
| `No module named moncapro` | moncapro not installed → step 1b |
| "No moncapro server at …" (GUI) | Server not running or on another port → step 2, check the port |
| "Port 8765 ist belegt" (server, port in use) | A server is already running → use it or choose `--port` |
| `moncapro` failed in `/mcp` | Server started after Claude Code → reconnect in `/mcp` |
| "Project replaced by another client" | Claude created or loaded a new project. The server saves the old state in the `backup` subfolder |

More on the AI interface: [moncapro – AI interface](https://github.com/mistamichael/moncapro/blob/main/doc/en/ai-interface.md)
