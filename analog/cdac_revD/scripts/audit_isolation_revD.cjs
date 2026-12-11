const fs=require('node:fs'),path=require('node:path');
const root=path.resolve(__dirname,'..'),p=path.join(root,'reports/boundary_revD');
const s=fs.readFileSync(path.join(p,'isolation_geometry_revD.txt'),'utf8');
const shapes=s.split(/\r?\n/).filter(l=>l.startsWith('SHAPE|')).map(l=>{const [_,cell,layer,bb]=l.split('|');return{cell,layer,bb:[...bb.matchAll(/-?\d+(?:\.\d+)?/g)].map(m=>+m[0])}});
const encl=(a,b)=>a[0]<=b[0]&&a[1]<=b[1]&&a[2]>=b[2]&&a[3]>=b[3];
const taps=shapes.filter(x=>x.layer==='tap').map(x=>({...x,type:shapes.some(i=>i.layer==='nsdm'&&encl(i.bb,x.bb))?'N+':'P+'}));
const wells=shapes.filter(x=>x.layer==='nwell');
const nm=shapes.filter(x=>x.layer==='diff'&&x.cell.startsWith('nfet_')),pm=shapes.filter(x=>x.layer==='diff'&&x.cell.startsWith('pfet_'));
const union=a=>[Math.min(...a.map(x=>x.bb[0])),Math.min(...a.map(x=>x.bb[1])),Math.max(...a.map(x=>x.bb[2])),Math.max(...a.map(x=>x.bb[3]))];
function bound(diff,type){const b=union(diff);return Math.min(...taps.filter(t=>t.type===type).map(t=>Math.max(...[[b[0],b[1]],[b[0],b[3]],[b[2],b[1]],[b[2],b[3]]].map(([x,y])=>Math.hypot(Math.max(t.bb[0]-x,0,x-t.bb[2]),Math.max(t.bb[1]-y,0,y-t.bb[3]))))));}
if(taps.length!==4||taps.filter(t=>t.type==='N+').length!==2||!wells.some(w=>pm.every(d=>encl(w.bb,d.bb))&&taps.filter(t=>t.type==='N+').every(t=>encl(w.bb,t.bb))))throw Error('Tap/well geometry audit failed');
const r={status:'Existing body-contact geometry retained',taps_per_transmission_gate:taps,tap_area_count_full_block:4*48,NMOS_diffusion_to_existing_P_tap_conservative_upper_bound_um:bound(nm,'P+'),PMOS_diffusion_to_existing_N_tap_conservative_upper_bound_um:bound(pm,'N+'),PMOS_diffusion_and_N_taps_enclosed_by_nwell:true,added_guard_rings:0,added_deep_nwells:0,decision:'No additional guard-ring requirement was identified in the reviewed standalone PDK rules. Existing local contacts and LVS body connectivity are retained. This is not a substrate-noise or full-chip latch-up signoff; assess neighboring circuits, voltage domains and foundry requirements during top-level integration.'};
fs.writeFileSync(path.join(p,'isolation_review.json'),JSON.stringify(r,null,2)+'\n');console.log(JSON.stringify(r,null,2));
