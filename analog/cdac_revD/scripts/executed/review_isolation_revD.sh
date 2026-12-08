#!/usr/bin/env bash
set -eu
work="$HOME/forge_cdac_work_20261123"
shared="$HOME/tsclient/mateo/OneDrive/Documents/ChatGPT/Forge Silicon Design/cdac_work"
project="$HOME/forge-projects/sky130-9t"
cp "$shared/scripts/audit_isolation_revD.il" "$work/scripts/"
export FORGE_WORK="$work"
cd "$project"
bash launch.sh virtuoso -nocdsinit -nograph -restore "$work/scripts/audit_isolation_revD.il" -log "$work/reports/isolation_revD_cadence.log" </dev/null >"$work/reports/isolation_revD_stdout.log" 2>&1
cp "$work/reports/isolation_geometry_revD.txt" "$work/reports/isolation_revD"* "$shared/reports/boundary_revD/"
source "$project/.forge-sky130/env.sh"
{
 echo 'TECHFILE prBoundary DEFINITIONS'
 grep -n -i -E 'prBoundary|snapBoundary' "$PDK_HOME/libs/sky130_fd_pr_main/techfile.tf"
 echo 'NWELL CONTACT RULES'
 grep -n -A14 -B5 -i -E 'nwell\.4|nwell\.tap|latch|guard' "$PDK_HOME/Sky130_DRC/Include/nwell.drc.pvl" || true
 echo 'TAP RULES AND DISTANCE GUIDANCE'
 grep -n -A8 -B4 -i -E 'latch|guard|LU\.|15\.0' "$PDK_HOME/Sky130_DRC/Include/difftap.drc.pvl" || true
} >"$shared/reports/boundary_revD/isolation_pdk_rules.txt"
