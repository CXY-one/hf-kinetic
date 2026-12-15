"""Match saved Lean evidence to a particular source tree. No compiler is invoked."""
from hashlib import sha256
from pathlib import Path
import json

ROOT = Path(__file__).resolve().parents[1]
PACKAGES = (("lean", "HFKinetic"), ("three", "Triad"), ("vendor/fei", "Research"))


def inputs(root=ROOT):
    for name, modules in PACKAGES:
        p = root / name
        yield p / "lean-toolchain"
        yield p / "lake-manifest.json"
        yield p / ("lakefile.lean" if name == "lean" else "lakefile.toml")
        yield from (f for f in p.glob("*.lean") if f.name != "lakefile.lean")
        yield from (p / modules).rglob("*.lean")
    yield root / "external/CLB.lean"
    for n in ("lean-build.txt", "lean-audit.txt", "three-build.txt", "three-audit.txt",
              "external-fei-axioms.txt", "external-fei-build.txt", "external-fei-check.json",
              "external-fei-statement.txt", "external-corollary.txt"):
        yield root / "results" / n


def snapshot(root=ROOT):
    return {f.relative_to(root).as_posix(): sha256(f.read_bytes()).hexdigest()
            for f in sorted(inputs(root))}


def verify(root=ROOT):
    recorded = json.loads((root / "results/lean-evidence.json").read_bytes())
    if recorded.get("format") != "sha256-raw-v1":
        raise ValueError("Unsupported Lean evidence format")
    actual = snapshot(root)
    expected = recorded["files"]
    mismatch = sorted(k for k in actual.keys() | expected.keys()
                      if actual.get(k) != expected.get(k))
    if mismatch:
        raise ValueError("Lean evidence mismatch: " + ", ".join(mismatch))
    return len(actual)


if __name__ == "__main__":
    print(f"Verified {verify()} Lean evidence files (SHA-256).")
