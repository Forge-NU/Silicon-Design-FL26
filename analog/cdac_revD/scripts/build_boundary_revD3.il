fgDWork=getShellEnvVar("FORGE_WORK")
load(strcat(fgDWork "/scripts/add_placement_boundary_revD3.il"))
fgDCv=nil
procedure(fgDBuild()
 let((src out lib name memo tf tg counts)
  lib="Forge_CDAC_RevC_Filled" name="fg_cdac_12bit_diff_revD"
  unless(ddGetObj(lib name)
  src=dbOpenCellViewByType(lib "fg_cdac_12bit_diff_revC" "layout" "maskLayout" "r")
  unless(src error("Verified source layout missing"))
  dbCopyCellView(src lib name "layout" nil nil t)
  dbClose(src))
  fgDCv=dbOpenCellViewByType(lib name "layout" "maskLayout" "a")
  unless(fgDCv error("Revision D layout copy failed"))
  unless(and(length(fgDCv~>terminals)==53 length(fgDCv~>instances)==3) error("Unexpected existing D cell; refusing to edit"))
  out=outfile(strcat(fgDWork "/reports/boundary_revD.txt"))
  fprintf(out "DESIGN|%s|%s|terminals=%d|instances=%d|shapes=%d\n" lib name length(fgDCv~>terminals) length(fgDCv~>instances) length(fgDCv~>shapes))
  fgDAddPlacementBoundary(fgDCv 2.0 out)
  dbSave(fgDCv) dbClose(fgDCv) fgDCv=nil
  ; Read the saved OA object again, not merely the in-memory creation result.
  fgDCv=dbOpenCellViewByType(lib name "layout" "maskLayout" "r")
  unless(fgDCv~>prBoundary error("Boundary did not persist in OA"))
  fprintf(out "SAVED_BOUNDARY|%s|%L\n" fgDCv~>prBoundary~>objType fgDCv~>prBoundary~>points)
  foreach(term fgDCv~>terminals foreach(pin term~>pins foreach(fig pin~>figs
   fprintf(out "PIN|%s|%s|%L\n" term~>name fig~>layerName fig~>bBox))))
  dbClose(fgDCv) fgDCv=nil
  ; Imported primitive geometry is self-contained. Audit the actual TG master.
  tg=dbOpenCellViewByType(lib "fg_tg_revC" "layout" "maskLayout" "r")
  when(tg
   counts=makeTable('fgDTapCounts 0)
   foreach(fig tg~>shapes
    when(member(fig~>layerName '("tap" "nsdm" "psdm" "nwell" "diff" "licon1" "li1" "met1"))
     counts[fig~>layerName]=counts[fig~>layerName]+1
     fprintf(out "TG_GEOMETRY|%s|%s|%L\n" fig~>layerName fig~>purpose fig~>bBox)))
   foreach(inst tg~>instances fprintf(out "TG_CHILD|%s|%s|%L\n" inst~>name inst~>cellName inst~>transform))
   dbClose(tg))
  src=dbOpenCellViewByType(lib "fg_cdac_12bit_diff_revC" "schematic" "" "r")
  unless(src error("Verified source schematic missing"))
  dbCopyCellView(src lib name "schematic" nil nil t)
  dbClose(src)
  unless(ddGetObj(lib name "schematic") error("Revision D schematic copy failed"))
  fprintf(out "BOUNDARY_BUILD_COMPLETE\n") close(out)
 )
)
fgDResult=errset(fgDBuild() t)
unless(fgDResult when(fgDCv dbClose(fgDCv)) printf("BOUNDARY_BUILD_FAILED\n"))
when(fgDResult printf("BOUNDARY_BUILD_COMPLETE\n"))
exit(0)
