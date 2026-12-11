#!/usr/bin/env bash
set -eu
work="$HOME/forge_cdac_work_20261123"
shared="$HOME/tsclient/mateo/OneDrive/Documents/ChatGPT/Forge Silicon Design/cdac_work"
project="$HOME/forge-projects/sky130-9t"
test -s "$work/backups/filled_before_boundary_revD.tar.gz"
for n in add_placement_boundary_revD3.il build_boundary_revD3.il verify_boundary_revD.sh; do cp "$shared/scripts/$n" "$work/scripts/$n"; test -s "$work/scripts/$n"; done
export FORGE_WORK="$work"
cd "$project"
bash launch.sh virtuoso -nocdsinit -nograph -restore "$work/scripts/build_boundary_revD3.il" -log "$work/reports/boundary_revD3_cadence.log" </dev/null >"$work/reports/boundary_revD3_stdout.log" 2>&1
cp "$work/reports/boundary_revD.txt" "$work/reports/boundary_revD3"* "$shared/reports/boundary_revD/"
grep -q '^BOUNDARY_BUILD_COMPLETE' "$work/reports/boundary_revD.txt"
source "$project/.forge-sky130/env.sh"
{
 echo 'PDK BOUNDARY STREAM MAPPING'
 grep -n -i -E 'prBoundary|snapBoundary|boundary' "$PDK_HOME/libs/sky130_fd_pr_main/sky130_fd_pr_main.layermap" || true
 echo 'LOCAL DRC TAP/WELL/LATCHUP RULE REFERENCES'
 grep -n -i -E 'latch|tap|well|guard|LU\.' "$FORGE_SKY130_DRC" | head -110 || true
 echo 'PDK TECHNOLOGY SOURCES'
 find "$PDK_HOME/libs/sky130_fd_pr_main" -maxdepth 2 -name '*.tf' -o -name '*tech*'
} >"$work/reports/boundary_pdk_review.txt"
cp "$work/reports/boundary_pdk_review.txt" "$shared/reports/boundary_revD/"
bash "$work/scripts/verify_boundary_revD.sh"
