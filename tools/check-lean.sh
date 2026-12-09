#!/bin/sh
# Compile the same modules individually using an existing Lean installation.
# Run from any directory. No Lake installation or downloads are needed.
set -eu
ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
cd "$ROOT"
LEAN=${LEAN:-lean}
OUT=$(mktemp -d "${TMPDIR:-/tmp}/montreal-law.XXXXXXXX")
trap 'rm -rf "$OUT"' EXIT
export LEAN_PATH="$OUT"
compile() {
    name=${1%.lean}
    mkdir -p "$OUT/$(dirname "$name")"
    "$LEAN" -DwarningAsError=true -i "$OUT/$name.ilean" -o "$OUT/$name.olean" "$name.lean"
    printf 'PASS %s\n' "$name"
}
compile MontrealLaw/Catalogue/Basic
for s in MontrealLaw/Catalogue/Shard*.lean; do compile "$s"; done
for s in MontrealLaw/*.lean; do compile "$s"; done
compile MontrealLaw
"$LEAN" -DwarningAsError=true tools/CheckAxioms.lean
python3 tools/check_public_axioms.py "$OUT" --lean "$LEAN"
