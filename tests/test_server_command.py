"""Serverstart aus der GUI: welcher Befehl startet den moncapro-Server (Quellcode vs. Windows-Version)."""

from gui import server_link
from gui.server_link import server_command


def test_source_install_uses_bin_script():
    cmd = server_command(8770, frozen=False)
    assert cmd is not None
    assert any("mcp_server" in part for part in cmd)
    assert cmd[-2:] == ["--port", "8770"]


def test_frozen_prefers_installed_moncapro_mcp(monkeypatch):
    monkeypatch.setattr(server_link.shutil, "which",
                        lambda name: r"C:\Py\Scripts\moncapro-mcp.exe" if name == "moncapro-mcp" else None)
    assert server_command(8770, frozen=True) == [r"C:\Py\Scripts\moncapro-mcp.exe", "--http", "--port", "8770"]


def test_frozen_falls_back_to_python_with_moncapro(monkeypatch):
    monkeypatch.setattr(server_link.shutil, "which", lambda name: r"C:\Windows\py.exe" if name == "py" else None)
    monkeypatch.setattr(server_link, "_has_moncapro", lambda python: True)
    assert server_command(8765, frozen=True) == [r"C:\Windows\py.exe", "-3", "-m", "moncapro.mcp",
                                                 "--http", "--port", "8765"]


def test_frozen_without_moncapro_returns_none(monkeypatch):
    monkeypatch.setattr(server_link.shutil, "which", lambda name: r"C:\Windows\py.exe" if name == "py" else None)
    monkeypatch.setattr(server_link, "_has_moncapro", lambda python: False)
    assert server_command(8765, frozen=True) is None


def test_window_title_texts_are_ascii():
    """Windows zeigt Nicht-ASCII im Fenstertitel falsch an ("–" wird zu "â€“")."""
    from gui.i18n import _TRANSLATIONS
    for lang, texts in _TRANSLATIONS.items():
        for key, text in texts.items():
            if key.startswith("viewport."):
                assert text.isascii(), f"{lang}/{key}: {text!r}"
