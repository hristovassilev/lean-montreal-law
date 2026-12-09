"""Check transitive axiom dependencies for every public declaration in the Lean compiler's indexes."""
import argparse
import json
from pathlib import Path
import re
import subprocess

ROOT = Path(__file__).resolve().parents[1]
STANDARD_AXIOMS = {"propext", "Classical.choice", "Quot.sound"}
DIAGNOSTIC = re.compile(r"'([^']+)' (?:does not depend on any axioms|depends on axioms: \[([^\]]*)\])")


def public_declarations(index_dir):
    names = set()
    sources = [ROOT / "MontrealLaw.lean", *sorted((ROOT / "MontrealLaw").rglob("*.lean"))]
    for src in sources:
        rel = src.relative_to(ROOT)
        index = json.loads((index_dir / rel.with_suffix(".ilean")).read_text())
        module = ".".join(rel.with_suffix("").parts)
        if index["module"] != module:
            raise ValueError(f"Unexpected module in index for {module}")
        for name in index["decls"]:
            if name.startswith("_private."):
                continue  # A private helper used publicly is checked transitively.
            if not all(part.isidentifier() for part in name.split(".")):
                raise ValueError(f"Unsupported Lean identifier in {module}: {name!r}")
            names.add(name)
    if not names:
        raise ValueError("Compiler indexes contain no public declarations")
    return sorted(names)


def verify_output(output, names):
    seen = set()
    for line in output.splitlines():
        message = DIAGNOSTIC.fullmatch(line)
        if not message:
            raise ValueError(f"Unexpected Lean diagnostic: {line}")
        name, axioms = message.groups()
        dependencies = set(axioms.split(", ")) if axioms else set()
        unexpected = dependencies - STANDARD_AXIOMS
        if unexpected:
            raise ValueError(f"{name} depends on unapproved axioms: {sorted(unexpected)}")
        seen.add(name)
    if seen != set(names):
        raise ValueError(f"Missing or unexpected axiom reports: {sorted(seen ^ set(names))}")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("indexes", type=Path, help="root of the build's .ilean files")
    parser.add_argument("--lean", default="lean", help="Lean binary in the build environment")
    args = parser.parse_args()
    names = public_declarations(args.indexes)
    commands = ["import MontrealLaw", "set_option pp.width 100000", *("#print axioms " + n for n in names)]
    result = subprocess.run([args.lean, "-DwarningAsError=true", "--stdin"], cwd=ROOT,
                            input="\n".join(commands) + "\n", text=True,
                            stdout=subprocess.PIPE, stderr=subprocess.STDOUT)
    if result.returncode:
        raise SystemExit(result.stdout)
    verify_output(result.stdout, names)
    print(f"Verified transitive axiom dependencies for {len(names)} public declarations.")


if __name__ == "__main__":
    main()
