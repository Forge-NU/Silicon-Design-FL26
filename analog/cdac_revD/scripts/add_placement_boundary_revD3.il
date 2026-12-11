; Reproducible OpenAccess placement boundary. No conductive rectangle is added.
; Called after all geometry, routing, fill and interface pins are present.
procedure(fgDUnion(a b)
 if(null(a) then b else if(null(b) then a else
  list(list(min(caar(a) caar(b)) min(cadar(a) cadar(b)))
       list(max(caadr(a) caadr(b)) max(cadadr(a) cadadr(b))))))
)
procedure(fgDPhysicalBounds(cv memo)
 let((bb child)
  bb=memo[cv]
  unless(bb
   foreach(fig cv~>shapes
    unless(or(equal(fig~>objType "label") member(fig~>layerName '("prBoundary" "snapBoundary")))
     bb=fgDUnion(bb fig~>bBox)))
   foreach(via cv~>vias bb=fgDUnion(bb via~>bBox))
   foreach(inst cv~>instances
    child=fgDPhysicalBounds(inst~>master memo)
    when(child bb=fgDUnion(bb if(inst~>transform then dbTransformBBox(child inst~>transform) else inst~>bBox))))
   ; GDS fill may be represented as mosaics. Their full array bbox is conservative.
   foreach(mosaic cv~>mosaics bb=fgDUnion(bb mosaic~>bBox))
   memo[cv]=bb)
  bb
 )
)
procedure(fgDAddPlacementBoundary(cv halo report)
 let((memo bb grid llx lly urx ury pts boundary outside pinCount)
  memo=makeTable('fgDGeometryMemo nil)
  bb=fgDPhysicalBounds(cv memo)
  unless(bb error("No physical geometry found"))
  grid=techGetMfgGridResolution(techGetTechFile(cv))
  unless(and(grid>0 halo>=0) error("Invalid grid or halo"))
  llx=grid*floor((caar(bb)-halo)/grid+1e-8)
  lly=grid*floor((cadar(bb)-halo)/grid+1e-8)
  urx=grid*ceiling((caadr(bb)+halo)/grid-1e-8)
  ury=grid*ceiling((cadadr(bb)+halo)/grid-1e-8)
  pts=list(list(llx lly) list(llx ury) list(urx ury) list(urx lly))
  if(cv~>prBoundary then dbSetBoundaryEdge(cv~>prBoundary pts)
   else dbCreatePRBoundary(cv pts))
  boundary=cv~>prBoundary
  unless(and(boundary member(boundary~>objType '("prBoundary" "PRBoundary"))) error("Native OA prBoundary creation failed"))
  unless(and(llx<=caar(bb)-halo+1e-7 lly<=cadar(bb)-halo+1e-7
             urx>=caadr(bb)+halo-1e-7 ury>=cadadr(bb)+halo-1e-7)
   error("Physical geometry does not have the requested clearance"))
  outside=0 pinCount=0
  foreach(term cv~>terminals foreach(pin term~>pins foreach(fig pin~>figs
   pinCount=pinCount+1
   unless(and(caar(fig~>bBox)>=llx cadar(fig~>bBox)>=lly caadr(fig~>bBox)<=urx cadadr(fig~>bBox)<=ury)
    outside=outside+1))))
  unless(outside==0 error("Interface pin outside boundary"))
  fprintf(report "PHYSICAL_BBOX|%.6f|%.6f|%.6f|%.6f\n" caar(bb) cadar(bb) caadr(bb) cadadr(bb))
  fprintf(report "BOUNDARY_BBOX|%.6f|%.6f|%.6f|%.6f\n" llx lly urx ury)
  fprintf(report "FOOTPRINT|width_um=%.6f|height_um=%.6f|area_um2=%.6f|halo_um=%.6f|grid_um=%.6f\n" urx-llx ury-lly (urx-llx)*(ury-lly) halo grid)
  fprintf(report "CONTAINMENT|PASS|pin_figures=%d|outside=%d|object_type=%s|points=%L\n" pinCount outside boundary~>objType boundary~>points)
  boundary
 )
)
