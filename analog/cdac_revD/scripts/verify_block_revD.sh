#!/usr/bin/env bash
# Re-export the saved native D layout, then check it against the supplied D source.
set -eu
root="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
project="${FORGE_PROJECT:-$HOME/forge-projects/sky130-9t}"
run="${FORGE_VERIFY_RUN:-$HOME/forge_cdac_revD_verification}"
source "$HOME/Silicon-Design-FL26/lib/common.sh"
export CDS_LIC_FILE="$FORGE_CADENCE_LICENSE" LM_LICENSE_FILE="$FORGE_CADENCE_LICENSE"
source "$project/.forge-sky130/env.sh"
mkdir -p "$run/drc" "$run/lvs"
cd "$project"
/ECEnet/Apps1/linux/Cadence/IC251/tools/dfII/bin/strmout -library Forge_CDAC_RevC_Filled -topCell fg_cdac_12bit_diff_revD -view layout -strmFile "$run/Forge_CDAC_RevD.gds" -layerMap "$PDK_HOME/libs/sky130_fd_pr_main/sky130_fd_pr_main.layermap" -logFile "$run/streamout.log"
python3 - "$FORGE_SKY130_DRC" "$run/drc/run.pvl" "$run/Forge_CDAC_RevD.gds" <<'PY'
from pathlib import Path
import re,sys
src,out,gds=sys.argv[1:]
s=Path(src).read_text()
s=re.sub(r'(?m)^layout_path\s+.*$', 'layout_path "'+gds+'"',s)
s=re.sub(r'(?m)^layout_primary\s+.*$', 'layout_primary fg_cdac_12bit_diff_revD',s)
s=re.sub(r'(?m)^report_summary\s+-drc\s+.*$', 'report_summary -drc "drc.sum" -replace',s)
s=re.sub(r'(?m)^results_db\s+-drc\s+.*$', 'results_db -drc "drc_errors.ascii" -ascii',s)
Path(out).write_text(s)
PY
bash "$project/launch.sh" pegasus -drc -mp 1 -license_timeout 30 -run_dir "$run/drc" -log "$run/drc/pegasus.log" "$run/drc/run.pvl"
grep -Eq 'Total DRC Results[[:space:]]*:[[:space:]]*0[[:space:]]*\(0\)' "$run/drc/drc.sum"
python3 "$root/scripts/patch_mim_lvs.py" "$FORGE_SKY130_LVS" "$run/lvs/run.pvl" "$run/Forge_CDAC_RevD.gds" fg_cdac_12bit_diff_revD
bash "$project/launch.sh" pegasus -lvs -license_timeout 30 -run_dir "$run/lvs" -log "$run/lvs/pegasus.log" -source_cdl "$root/exports/fg_cdac_12bit_diff_revD.cdl" -source_top_cell fg_cdac_12bit_diff_revD -spice "$run/lvs/extracted.spice" "$run/lvs/run.pvl"
grep -Eq 'Run Result[[:space:]]*:[[:space:]]*MATCH' "$run/lvs/fg_cdac_12bit_diff_revD.lvsrpt.cls"
printf 'Revision D: DRC zero results, LVS MATCH. Reports: %s\n' "$run"
