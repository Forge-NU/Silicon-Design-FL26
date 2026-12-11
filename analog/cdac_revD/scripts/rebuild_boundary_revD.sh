#!/usr/bin/env bash
set -eu
root="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
project="${FORGE_PROJECT:-$HOME/forge-projects/sky130-9t}"
export FORGE_WORK="${FORGE_WORK:-$HOME/forge_cdac_boundary_reproduction}"
mkdir -p "$FORGE_WORK/scripts" "$FORGE_WORK/reports"
cp "$root/scripts/add_placement_boundary_revD3.il" "$root/scripts/build_boundary_revD3.il" "$FORGE_WORK/scripts/"
cd "$project"
bash launch.sh virtuoso -nocdsinit -nograph -restore "$FORGE_WORK/scripts/build_boundary_revD3.il" -log "$FORGE_WORK/reports/rebuild_boundary.log" </dev/null >"$FORGE_WORK/reports/rebuild_stdout.log" 2>&1
grep -q '^BOUNDARY_BUILD_COMPLETE' "$FORGE_WORK/reports/boundary_revD.txt"
printf 'Native boundary saved. Audit: %s/reports/boundary_revD.txt\n' "$FORGE_WORK"
