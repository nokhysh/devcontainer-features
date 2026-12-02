"""Validate generated JSON, runtime-variable preservation, and safe template scope."""
import json
from pathlib import Path

root = Path(__file__).parent
feature = "ghcr.io/nokhysh/devcontainer-features/dev-tools:1"
for template in sorted((root / "templates").iterdir()):
    metadata = json.loads((template / "devcontainer-template.json").read_text())
    source = template / ".devcontainer/devcontainer.json"
    text = source.read_text()
    for name, option in metadata["options"].items():
        text = text.replace("${templateOption:" + name + "}", option["default"])
    config = json.loads(text)
    assert "${templateOption:" not in text
    assert config["name"] == "${localWorkspaceFolderBasename}"
    assert feature in config["features"]
    assert sorted(p.relative_to(template).as_posix() for p in template.rglob("*") if p.is_file()) == [".devcontainer/devcontainer.json", "devcontainer-template.json"]
    if metadata["id"] == "shared-compose":
        assert config["dockerComposeFile"] == "../compose.yaml"
        assert config["service"] == "api"
        assert config["workspaceFolder"] == "/work"
    print(metadata["id"] + ": OK")
