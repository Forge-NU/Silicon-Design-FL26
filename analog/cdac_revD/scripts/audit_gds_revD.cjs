const fs=require('node:fs'),path=require('node:path'),zlib=require('node:zlib'),crypto=require('node:crypto');
const root=path.resolve(__dirname,'..');
const hash=b=>crypto.createHash('sha256').update(b).digest('hex');
const norm=s=>s.replace('fg_cdac_12bit_diff_revD','fg_cdac_12bit_diff_revC').replace(/^(M3M4_C|M2M3_C|M1M2_C|M4M5_C|L1M1_C|LICONTAP_C)_CDNS_\d+$/,'$1_CDNS_GENERATED');
function parse(file){const b=zlib.gunzipSync(fs.readFileSync(file)),cells=new Map(),bounds=[];let cell,el=null;
for(let o=0;o<b.length;){const len=b.readUInt16BE(o),type=b[o+2],buf=b.subarray(o,o+len);if(len<4||o+len>b.length)throw Error('Malformed GDS');if(type===4)break;
if(type===6){cell=norm(b.subarray(o+4,o+len).toString('ascii').replace(/\0+$/,''));if(cells.has(cell))throw Error('Generated-name normalization collision');cells.set(cell,[]);}
if([8,9,10,11,12,20,21,45].includes(type))el={records:[],layer:null,xy:null};
if(el){el.records.push(type===18?Buffer.from(norm(buf.subarray(4).toString('ascii').replace(/\0+$/,''))):buf);if(type===13)el.layer=b.readInt16BE(o+4);if(type===16){el.xy=[];for(let p=o+4;p<o+len;p+=8)el.xy.push([b.readInt32BE(p),b.readInt32BE(p+4)]);}
if(type===17){if(el.layer===235)bounds.push({cell,points_dbu:el.xy});else cells.get(cell).push(hash(Buffer.concat(el.records)));el=null;}}
o+=len;}
for(const [name,els] of cells)cells.set(name,els.sort());return {cells,bounds};}
const old=parse(path.join(root,'exports/Forge_CDAC_RevC_OA.gds.gz')),cur=parse(path.join(root,'exports/revD/Forge_CDAC_RevD.gds.gz'));
const changes=[];for(const name of new Set([...old.cells.keys(),...cur.cells.keys()]))if(JSON.stringify(old.cells.get(name))!==JSON.stringify(cur.cells.get(name)))changes.push(name);
const r={status:changes.length?'DIFFERENCES REQUIRE REVIEW':'PASS: all non-boundary GDS elements unchanged',changed_cells:changes,old_cells:old.cells.size,new_cells:cur.cells.size,boundary_elements:cur.bounds};
fs.writeFileSync(path.join(root,'reports/boundary_revD/gds_geometry_comparison.json'),JSON.stringify(r,null,2)+'\n');console.log(JSON.stringify(r,null,2));if(changes.length)process.exitCode=1;
