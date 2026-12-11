#!/usr/bin/env bash
set -eu
work="$HOME/forge_cdac_work_20261123"
shared="$HOME/tsclient/mateo/OneDrive/Documents/ChatGPT/Forge Silicon Design/cdac_work"
project="$HOME/forge-projects/sky130-9t"
grep -q '^BOUNDARY_BUILD_COMPLETE' "$work/reports/boundary_revD.txt"
source "$HOME/Silicon-Design-FL26/lib/common.sh"
export CDS_LIC_FILE="$FORGE_CADENCE_LICENSE" LM_LICENSE_FILE="$FORGE_CADENCE_LICENSE"
source "$project/.forge-sky130/env.sh"
run="$work/reports/boundary_verify_revD"
mkdir -p "$run/drc" "$run/lvs" "$shared/reports/boundary_verify_revD" "$shared/exports/revD"
cp "$shared/scripts/patch_mim_lvs.py" "$work/scripts/patch_mim_lvs.py"
cd "$project"
/ECEnet/Apps1/linux/Cadence/IC251/tools/dfII/bin/strmout -library Forge_CDAC_RevC_Filled -topCell fg_cdac_12bit_diff_revD -view layout -strmFile "$run/Forge_CDAC_RevD.gds" -layerMap "$PDK_HOME/libs/sky130_fd_pr_main/sky130_fd_pr_main.layermap" -logFile "$run/streamout.log" >"$run/streamout_stdout.log" 2>&1
gzip -c "$run/Forge_CDAC_RevD.gds" >"$run/Forge_CDAC_RevD.gds.gz"
python3 - "$FORGE_SKY130_DRC" "$run/drc/run.pvl" "$run/Forge_CDAC_RevD.gds.gz" "$work/exports/fg_cdac_12bit_diff_revC.cdl" "$run/fg_cdac_12bit_diff_revD.cdl" <<'PY'
from pathlib import Path
import re,sys
src,out,gds,oldcdl,newcdl=sys.argv[1:]
s=Path(src).read_text()
s=re.sub(r'(?m)^layout_path\s+.*$', 'layout_path "'+gds+'"',s)
s=re.sub(r'(?m)^layout_primary\s+.*$', 'layout_primary fg_cdac_12bit_diff_revD',s)
s=re.sub(r'(?m)^report_summary\s+-drc\s+.*$', 'report_summary -drc "drc.sum" -replace',s)
s=re.sub(r'(?m)^results_db\s+-drc\s+.*$', 'results_db -drc "drc_errors.ascii" -ascii',s)
Path(out).write_text(s)
Path(newcdl).write_text(Path(oldcdl).read_text().replace('fg_cdac_12bit_diff_revC','fg_cdac_12bit_diff_revD'))
PY
bash "$project/launch.sh" pegasus -drc -mp 1 -license_timeout 30 -run_dir "$run/drc" -log "$run/drc/pegasus.log" "$run/drc/run.pvl" >"$run/drc/stdout.log" 2>&1
grep -Eq 'Total DRC Results[[:space:]]*:[[:space:]]*0[[:space:]]*\(0\)' "$run/drc/drc.sum"
python3 "$work/scripts/patch_mim_lvs.py" "$FORGE_SKY130_LVS" "$run/lvs/run.pvl" "$run/Forge_CDAC_RevD.gds.gz" fg_cdac_12bit_diff_revD
bash "$project/launch.sh" pegasus -lvs -rc_data -license_timeout 30 -run_dir "$run/lvs" -log "$run/lvs/pegasus.log" -source_cdl "$run/fg_cdac_12bit_diff_revD.cdl" -source_top_cell fg_cdac_12bit_diff_revD -spice "$run/lvs/extracted.spice" "$run/lvs/run.pvl" >"$run/lvs/stdout.log" 2>&1
grep -Eq 'Run Result[[:space:]]*:[[:space:]]*MATCH' "$run/lvs/fg_cdac_12bit_diff_revD.lvsrpt.cls"
cp -a "$run/." "$shared/reports/boundary_verify_revD/"
cp "$run/Forge_CDAC_RevD.gds.gz" "$run/fg_cdac_12bit_diff_revD.cdl" "$shared/exports/revD/"
printf 'BOUNDARY REVISION D: DRC PASS / LVS MATCH\n' | tee "$shared/reports/boundary_verify_revD/verified_status.txt"
