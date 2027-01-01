// Bake the stationary outer-distance representation for houses, spectators,
// trees and grazing animals. The original, articulated V4 models remain untouched.
// Node 22+, meshoptimizer 1.3.0 and gltf-validator 2.0.0-dev.3.10.
"use strict";
const fs = require("node:fs");
const path = require("node:path");
const {pathToFileURL} = require("node:url");
const assert = require("node:assert/strict");
const validator = require("gltf-validator");
const ROOT = path.resolve(__dirname,"..");
const project = path.join(ROOT,"game");
const catalog = path.join(project,"catalog");
const out = path.resolve(process.argv[2] || path.join(project,"scenery"));
const widths = {SCALAR:1,VEC3:3,VEC4:4};
const types = {5123:Uint16Array,5125:Uint32Array,5126:Float32Array};
const xyz = [0,1,2];

// Row-major 3x3 local rotations for the glide position from animals.gd.
const identity=[1,0,0,0,1,0,0,0,1];
function rotate(m,x,y,z) {
    return [m[0]*x+m[1]*y+m[2]*z,m[3]*x+m[4]*y+m[5]*z,m[6]*x+m[7]*y+m[8]*z];
}

function pose(model,key,parent) {
    if (!model.flight || !model.motion[key]) return parent;
    const s=key.endsWith("_L") ? -1 : 1;
    const tuck=model.flight.tuck*.92;
    const u=(.92-.045)/(1-.045);
    const reach=u*u*(3-2*u);
    const turns={Wing:8*s*reach,Sweep:-s*model.flight.sweep*reach,Roll:s*90,Wrist:18.7*reach,
        Leg:tuck,Hock:-.273*tuck,Ankle:-.517*tuck};
    const radians=turns[key.split("_")[0]]*Math.PI/180;
    if (!radians) return parent;
    const a=Math.cos(radians), b=Math.sin(radians);
    const m={x:[1,0,0,0,a,-b,0,b,a],y:[a,0,b,0,1,0,-b,0,a],z:[a,-b,0,b,a,0,0,0,1]}[model.motion[key].axis];
    return m.map((_,i)=>{
        const j=3*Math.floor(i/3), k=i%3;
        return parent[j]*m[k]+parent[j+1]*m[k+3]+parent[j+2]*m[k+6];
    });
}

function read(model) {
    const data = fs.readFileSync(path.join(ROOT,model.file));
    assert.equal(data.toString("ascii",0,4),"glTF");
    const size = data.readUInt32LE(12);
    const g = JSON.parse(data.toString("utf8",20,20+size));
    const get = id => {
        const a = g.accessors[id], v = g.bufferViews[a.bufferView];
        assert(!v.byteStride && !a.sparse);
        const start = 28+size+(v.byteOffset||0)+(a.byteOffset||0);
        return new types[a.componentType](data.buffer,data.byteOffset+start,a.count*widths[a.type]);
    };
    const coords=[], normals=[], colors=[], indices=[];
    function visit(node,offset,parent) {
        const n = g.nodes[node];
        assert(!n.rotation && !n.scale && !n.matrix && !n.skin);
        const rotation=pose(model,n.name,parent);
        const translation = rotate(parent,...(n.translation || [0,0,0]));
        const origin = xyz.map(k=>offset[k]+translation[k]);
        if (n.mesh!==undefined) {
            for (const p of g.meshes[n.mesh].primitives) {
                const paint = g.materials[p.material];
                // Small panes are clear. Leave their frames and the darker
                // painted rooms behind them visible from across the street.
                if (paint.alphaMode==="BLEND") continue;
                const a=p.attributes;
                const pos=get(a.POSITION), normal=get(a.NORMAL), rgb=get(a.COLOR_0);
                const tint=paint.pbrMetallicRoughness.baseColorFactor || [1,1,1,1];
                const shade=paint.pbrMetallicRoughness.baseColorTexture ? .93 : 1;
                assert(rgb instanceof Uint16Array && rgb.length*3===pos.length*4);
                const first=coords.length/3;
                for(const i of get(p.indices)) indices.push(i+first);
                for(let j=0;j<pos.length;j+=3) {
                    const v=rotate(rotation,pos[j],pos[j+1],pos[j+2]);
                    normals.push(...rotate(rotation,normal[j],normal[j+1],normal[j+2]));
                    for(const ch of xyz) {
                        coords.push(v[ch]+origin[ch]);
                        colors.push(Math.min(1,shade*tint[ch]*rgb[j/3*4+ch]/65535));
                    }
                }
            }
        }
        for(const i of n.children || []) visit(i,origin,rotation);
    }
    for(const id of g.scenes[g.scene||0].nodes) visit(id,[0,0,0],identity);
    return {pos:new Float32Array(coords),normal:new Float32Array(normals),colors,indices:new Uint32Array(indices)};
}

// wool.py gives each pompom a dark inner ball and hundreds of little
// disconnected ends. Keep the actual lobes, branches and fruit. Inflate
// the cores to the cut ends and undo the dark dye before simplifying.
const pompoms=new Map([
    [734,228],[737,124],[738,124],[741,150],[742,112],[743,112],
    [745,182],[747,125],[751,125],[752,124],[753,150],[756,142],[757,150]
]);
function comb(model,source) {
    const {pos,normal,colors,indices}=source;
    const parent=Uint32Array.from({length:pos.length/3},(_,i)=>i);
    function root(i) {
        while(parent[i]!==i) i=parent[i];
        return i;
    }
    for(let i=0;i<indices.length;i+=3) {
        const a=root(indices[i]), b=root(indices[i+1]), c=root(indices[i+2]);
        parent[a]=parent[b]=parent[c]=Math.min(a,b,c);
    }
    const groups=new Map();
    for(const i of indices) {
        const part=root(i);
        if(!groups.has(part)) groups.set(part,[]);
        groups.get(part).push(i);
    }
    const keep=[];
    for(const group of groups.values()) {
        if(group.length<(model.id===745?40:80)*3) continue;
        keep.push(...group);
        // The twelve-meridian, eight-row ellipsoid in wool.pompom.
        if(group.length!==168*3) continue;
        const ids=new Set(group);
        if(ids.size!==86) continue;
        for(const axis of xyz) {
            const coords=Array.from(ids,i=>pos[3*i+axis]);
            const center=(Math.min(...coords)+Math.max(...coords))*.5;
            for(const i of ids) {
                const j=i*3+axis;
                pos[j]=center+(pos[j]-center)*1.30;
                colors[j]=Math.min(1,colors[j]*(2.47+.34*normal[3*i+1]));
            }
        }
    }
    source.indices=new Uint32Array(keep);
}

// Thin individual fibres disappear when a simplifier prunes islands. For
// these trees, take cross sections of the original crown. The rows follow
// the real branch collars, the skirt, the shoulders and the tip.
const crowns=new Map([
    [732,[0,.10,.13,.30,.64,.90,1]],
    [750,[0,.15,.38,.57,.74,.88,1]],
    [843,[0,.12,.30,.45,.57,.78,1]]
]);
const trees=new Set([730,731,733,735,746,840,...pompoms.keys(),...crowns.keys()]);

function profile(model,source) {
    const {pos,colors,indices}=source;
    const rows=crowns.get(model.id), sides=6;
    const low=model.minimum[1], height=model.maximum[1]-low;
    const ring=(i,k)=>i*sides+(k+sides)%sides;
    const min=[Infinity,Infinity,Infinity],max=[-Infinity,-Infinity,-Infinity];
    const points=[],rgb=[],faces=[];
    for(let i=0;i<rows.length;i++) {
        const step=rows[i], y=low+height*step;
        const bottom=i>0?low+height*(rows[i-1]+step)*.5:-Infinity;
        const top=i+1<rows.length?low+height*(rows[i+1]+step)*.5:Infinity;
        for(let k=0;k<sides;k++) {
            const angle=k*2*Math.PI/sides+.17*(i%2);
            const x=Math.cos(angle), z=Math.sin(angle);
            let best=-Infinity, r=0, tilt=0, dy=0;
            const tint=[0,0,0];
            let count=0;
            for(let j=0;j<pos.length;j+=3) {
                if(pos[j+1]<=bottom || pos[j+1]>top) continue;
                const radial=x*pos[j]+z*pos[j+2], side=x*pos[j+2]-z*pos[j];
                const score=radial-.5*Math.abs(side)-.37*Math.abs(pos[j+1]-y);
                if(score>best) {
                    best=score;
                    r=Math.max(.033,radial);
                    tilt=.13*side;
                    if(step>0 && step<1) dy=.45*(pos[j+1]-y);
                }
                if(radial<Math.abs(side)) continue;
                for(const c of xyz) tint[c]+=colors[j+c];
                count++;
            }
            assert(count && best>-Infinity, model.file+" ring "+i);
            const p=[x*r-z*tilt,y+dy,z*r+x*tilt];
            for(const c of xyz) {
                min[c]=Math.min(min[c],p[c]);
                max[c]=Math.max(max[c],p[c]);
            }
            points.push(p);
            rgb.push(...tint.map(v=>Math.round(v*65535/count)),65535);
            if(i) faces.push(ring(i-1,k),ring(i,k),ring(i-1,k+1),
                ring(i-1,k+1),ring(i,k),ring(i,k+1));
        }
    }
    const last=rows.length-1;
    for(let k=1;k<sides-1;k++) faces.push(0,k,k+1,ring(last,0),ring(last,k+1),ring(last,k));
    const directions=[];
    const span=(from,to)=>xyz.map(c=>points[to][c]-points[from][c]);
    for(let i=0;i<rows.length;i++) for(let k=0;k<sides;k++) {
        const a=span(ring(Math.max(0,i-1),k),ring(Math.min(i+1,last),k));
        const b=span(ring(i,k-1),ring(i,k+1));
        const n=xyz.map(c=>a[(c+1)%3]*b[(c+2)%3]-a[(c+2)%3]*b[(c+1)%3]);
        const norm=Math.hypot(...n);
        directions.push(...n.map(v=>v/norm));
    }
    return {id:model.id,min,max,vertices:new Float32Array(points.flat()),directions:new Float32Array(directions),
        ink:new Uint16Array(rgb),ix:new Uint16Array(faces),before:indices.length/3,error:0};
}

function build(model,opt) {
    const source=read(model);
    if(crowns.has(model.id)) return profile(model,source);
    const initial=source.indices.length/3;
    const wool=pompoms.has(model.id);
    if(wool) comb(model,source);
    const {pos,normal,colors,indices}=source;
    const tree=trees.has(model.id);
    const person=model.id>=1020 && model.id<=1111;
    const small=model.id>=860 && model.id<=1019;
    const target=Math.min(indices.length/3,tree ? (pompoms.get(model.id)||84) : person ? 470 : small ? 580 : 1220);
    const attrib=new Float32Array(pos.length*2);
    for(let j=0;j<pos.length;j++) {
        const i=6*Math.floor(j/3)+j%3;
        attrib[i]=normal[j];
        attrib[i+3]=Math.sqrt(colors[j]);
    }
    // Spires, finials and sign brackets can be isolated mesh islands.
    // Protect the visible outline by tightening tolerance on those assets.
    const low=model.minimum.slice(), high=model.maximum.slice();
    if(model.flight) {
        for (const axis of xyz) {
            low[axis]=Infinity;
            high[axis]=-Infinity;
            for(let i=axis;i<pos.length;i+=3) {
                low[axis]=Math.min(low[axis],pos[i]);
                high[axis]=Math.max(high[axis],pos[i]);
            }
        }
    }
    const diagonal=Math.hypot(...xyz.map(k=>high[k]-low[k]));
    let tolerance=tree ? .3 : person ? .028 : model.id<600 ? .026 : .019;
    let ix, err;
    for (let pass=0;pass<6;pass++) {
        [ix,err]=opt.simplifyWithAttributes(indices,pos,3,attrib,6,
            tree ? [.012,.012,.012,.06,.06,.06] : [.12,.12,.12,.62,.62,.62],null,target*3,tolerance,
            wool ? ["Permissive","RegularizeLight"] : ["Permissive","Prune","RegularizeLight"]);
        const a=[Infinity,Infinity,Infinity], b=[-Infinity,-Infinity,-Infinity];
        for(const i of ix) for (const k of xyz) {
            const v=pos[i*3+k];
            a[k]=Math.min(a[k],v);
            b[k]=Math.max(b[k],v);
        }
        if (Math.max(Math.hypot(...xyz.map(k=>a[k]-low[k])), Math.hypot(...xyz.map(k=>b[k]-high[k])))<diagonal*.079) break;
        tolerance*=.72;
    }
    assert(ix.length && Number.isFinite(err), model.file);
    const [map,count]=opt.compactMesh(ix);
    assert(count<65535);
    const vertices=new Float32Array(count*3);
    const directions=new Float32Array(count*3);
    const ink=new Uint16Array(count*4).fill(65535);
    const min=[Infinity,Infinity,Infinity],max=[-Infinity,-Infinity,-Infinity];
    for(let i=0;i<map.length;i++) {
        if (map[i]>=count) continue;
        for(const axis of xyz) {
            const old=i*3+axis, dest=map[i]*3+axis;
            vertices[dest]=pos[old];
            directions[dest]=normal[old];
            ink[map[i]*4+axis]=Math.round(colors[old]*65535);
            min[axis]=Math.min(min[axis],pos[old]);
            max[axis]=Math.max(max[axis],pos[old]);
        }
    }
    return {id:model.id,min,max,vertices,directions,ink,ix:new Uint16Array(ix),before:initial,error:err};
}

function group(items) {
    const chunks=[];
    const data={
        asset:{version:"2.0",generator:"Don't Drop It! / roadside.cjs"},
        scenes:[{nodes:[]}],scene:0,nodes:[],meshes:[],accessors:[],bufferViews:[],
        materials:[{name:"Distant",pbrMetallicRoughness:{metallicFactor:0,roughnessFactor:.82}}],
    };
    let length=0;
    function put(a,type,extra={}) {
        const view={buffer:0,byteOffset:length,byteLength:a.byteLength,target:type==="SCALAR"?34963:34962};
        const size=widths[type];
        const isShort=a instanceof Uint16Array;
        const id=data.bufferViews.length;
        const desc={bufferView:id,componentType:isShort?5123:5126,count:a.length/size,type,...extra};
        data.bufferViews.push(view);
        data.accessors.push(desc);
        chunks.push(Buffer.from(a.buffer,a.byteOffset,a.byteLength));
        length+=a.byteLength;
        if(length%4) {
            chunks.push(Buffer.alloc(4-length%4));
            length+=4-length%4;
        }
        return id;
    }
    items.forEach(({id,min,max,vertices,directions,ink,ix},i)=>{
        const name="Distant"+id;
        data.scenes[0].nodes.push(i);
        data.nodes.push({mesh:i,name});
        const attributes={
            POSITION:put(vertices,"VEC3",{min,max}),
            NORMAL:put(directions,"VEC3"),
            COLOR_0:put(ink,"VEC4",{normalized:true})
        };
        data.meshes.push({name,primitives:[{attributes,indices:put(ix,"SCALAR"),material:0}]});
    });
    data.buffers=[{byteLength:length}];
    const raw=Buffer.from(JSON.stringify(data));
    const json=Buffer.alloc(4*Math.ceil(raw.length/4),32);
    raw.copy(json);
    const header=Buffer.alloc(20);
    header.write("glTF");
    header.writeUInt32LE(2,4);
    header.writeUInt32LE(28+json.length+length,8);
    header.writeUInt32LE(json.length,12);
    header.write("JSON",16);
    const bin=Buffer.alloc(8);
    bin.writeUInt32LE(length);
    bin.write("BIN",4);
    return Buffer.concat([header,json,bin,...chunks]);
}

async function main() {
    const {MeshoptSimplifier:opt}=await import(pathToFileURL(require.resolve("meshoptimizer")).href);
    await opt.ready;
    fs.mkdirSync(out,{recursive:true});
    const sets=new Map();
    const models=fs.readdirSync(catalog).sort().filter(n=>n.endsWith(".json")).flatMap(n=>JSON.parse(fs.readFileSync(path.join(catalog,n))));
    let before=0,after=0,count=0,bytes=0;
    for(const model of models) {
        const i=model.id;
        if(!(trees.has(i)||(i>=485 && i<=594)||(i>=932 && i<=937)||(i>=1020 && i<=1111)||(i>=1270 && i<=1324))) continue;
        const pack=Math.floor(i/10);
        if(!sets.has(pack)) sets.set(pack,[]);
        const mesh=build(model,opt);
        sets.get(pack).push(mesh);
        before+=mesh.before;
        after+=mesh.ix.length/3;
        count++;
    }
    for(const [pack,items] of sets) {
        const file=path.join(out,"group"+pack+".glb");
        const data=group(items);
        const result=await validator.validateBytes(data);
        const report=result.issues;
        assert(report.numErrors===0 && report.numWarnings===0,JSON.stringify(report.messages.filter(m=>m.severity<2).slice(0,2)));
        fs.writeFileSync(file,data);
        bytes+=data.byteLength;
        console.log(path.basename(file),items.length,data.byteLength);
    }
    console.log({count,before,after,bytes});
}
main().catch(e=>{console.error(e);process.exitCode=1;});
