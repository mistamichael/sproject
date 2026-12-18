"""Die Doku zur Windows-Version zeigt den Quelltext der Installationsskripte – er muss den Dateien entsprechen."""

import re
from pathlib import Path

import pytest

ROOT = Path(__file__).resolve().parent.parent
DOCS = [ROOT / "doc" / "de" / "ki-mit-windows-version.md", ROOT / "doc" / "en" / "ai-with-windows-version.md"]
SCRIPTS = {"bat": ROOT / "packaging" / "install_moncapro.bat",
           "powershell": ROOT / "packaging" / "install_moncapro.ps1"}


def _source(path: Path) -> str:
    return path.read_text(encoding="utf-8-sig").replace("\r\n", "\n").rstrip("\n")


@pytest.mark.parametrize("doc", DOCS, ids=lambda p: p.parent.name)
@pytest.mark.parametrize("lang", sorted(SCRIPTS))
def test_doc_embeds_current_script(doc: Path, lang: str):
    text = doc.read_text(encoding="utf-8").replace("\r\n", "\n")
    name = SCRIPTS[lang].name
    match = re.search(rf"<summary>.*?{re.escape(name)}.*?</summary>\s*```{lang}\n(.*?)\n```", text, re.S)
    assert match, f"{doc.name}: kein Quelltext-Block für {name}"
    assert match.group(1) == _source(SCRIPTS[lang]), f"{doc.name}: Quelltext von {name} veraltet"
