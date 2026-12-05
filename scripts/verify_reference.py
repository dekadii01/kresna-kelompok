"""Verify the imported reference without executing its app or tests."""

from pathlib import Path
import hashlib
import json

root = Path(__file__).resolve().parents[1]
reference = root / "referensi" / "koswata"
manifest = json.loads((reference / "SNAPSHOT.json").read_text(encoding="utf-8"))
errors = []
for name, expected in manifest["files"].items():
    path = reference / name
    if not path.is_file():
        errors.append(f"Missing: {name}")
    elif hashlib.sha256(path.read_bytes()).hexdigest() != expected:
        errors.append(f"Changed: {name}")
if errors:
    print("\n".join(errors))
    raise SystemExit(1)
print(f"Reference verified: {len(manifest['files'])} files match their SHA-256 hashes.")
