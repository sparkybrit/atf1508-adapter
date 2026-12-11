#!/usr/bin/env bash
#
# Export fabrication outputs stamped with the git commit they were built from.
#
# The board file in git never contains its own commit hash -- that would be
# self-referential: writing the hash in changes the file, which changes the
# hash. Instead the hash is passed to kicad-cli as the GIT_REV text variable at
# export time, so the gerbers identify exactly the commit they came from while
# the repo stays clean.
#
# NOTE: kicad-cli reads the *cached* zone fill. Fill zones (B) and save in
# pcbnew before releasing, or the copper layers will be stale.

set -euo pipefail

PROJECT="atf1508-adapter"
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"

# On PATH on Linux; inside the app bundle on the Mac.
KICAD_CLI="$(command -v kicad-cli || true)"
[ -n "$KICAD_CLI" ] || KICAD_CLI="/Applications/KiCad/KiCad.app/Contents/MacOS/kicad-cli"
[ -x "$KICAD_CLI" ] || { echo "kicad-cli not found" >&2; exit 1; }

if ! git diff --quiet || ! git diff --cached --quiet; then
    echo "Working tree is dirty -- commit or stash before releasing." >&2
    exit 1
fi

REV="$(git rev-parse --short HEAD)"
TAG="$(git describe --tags --exact-match 2>/dev/null || true)"
NAME="${TAG:-$REV}"
OUT="$ROOT/fab/$PROJECT-$NAME"

# Only the layers a fab needs. Exporting everything also ships Courtyard,
# Fab, Adhesive, Margin and User_* -- at best ignored, at worst read as board
# features by the fab's parser. Paste is included so a stencil can be ordered.
LAYERS="F.Cu,In1.Cu,In2.Cu,B.Cu,F.Mask,B.Mask,F.Silkscreen,B.Silkscreen,F.Paste,B.Paste,Edge.Cuts"

mkdir -p "$OUT"
# Protel extensions (.gtl/.gbl/.g1/.g2/.gts/...) are KiCad's default and are
# the most widely recognised by fab parsers, JLCPCB included.
"$KICAD_CLI" pcb export gerbers --layers "$LAYERS" --define-var "GIT_REV=$REV" \
    --output "$OUT/" "$PROJECT.kicad_pcb"
"$KICAD_CLI" pcb export drill --format excellon --drill-origin absolute \
    --excellon-units mm --output "$OUT/" "$PROJECT.kicad_pcb"
( cd "$ROOT/fab" && zip -qr "$PROJECT-$NAME.zip" "$PROJECT-$NAME" )

echo "Stamped $NAME (commit $REV) -> fab/$PROJECT-$NAME.zip"
