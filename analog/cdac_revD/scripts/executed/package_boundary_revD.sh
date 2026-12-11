#!/usr/bin/env bash
set -eu
work="$HOME/forge_cdac_work_20261123"
shared="$HOME/tsclient/mateo/OneDrive/Documents/ChatGPT/Forge Silicon Design/cdac_work"
run="$work/reports/boundary_verify_revD"
grep -Eq 'Total DRC Results[[:space:]]*:[[:space:]]*0[[:space:]]*\(0\)' "$run/drc/drc.sum"
grep -Eq 'Run Result[[:space:]]*:[[:space:]]*MATCH' "$run/lvs/fg_cdac_12bit_diff_revD.lvsrpt.cls"
grep -q 'ISOLATION_GEOMETRY_AUDIT_COMPLETE' "$work/reports/isolation_geometry_revD.txt"
mkdir -p "$shared/exports/revD"
tar --exclude='*.cdslck*' --exclude='*.lck' --exclude='*.oa%' --exclude='*.oa~' -czf "$shared/exports/revD/Forge_CDAC_RevD_native.tar.gz" -C "$work/filled_import_revC" Forge_CDAC_RevC_Filled
cp "$run/Forge_CDAC_RevD.gds.gz" "$run/fg_cdac_12bit_diff_revD.cdl" "$shared/exports/revD/"
{
 echo 'NATIVE REVISION D PACKAGE CREATED'
 sha256sum "$shared/exports/revD/Forge_CDAC_RevD_native.tar.gz" "$run/Forge_CDAC_RevD.gds.gz" "$run/fg_cdac_12bit_diff_revD.cdl"
} >"$shared/reports/boundary_revD/native_package_revD.txt"
