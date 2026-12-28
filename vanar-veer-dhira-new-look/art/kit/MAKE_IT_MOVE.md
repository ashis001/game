# Make it move: from sculpt to moving game model

Split off from `3D_MODEL_GUIDE.md` on 23 December 2026, because that guide is only about sculpting. This file starts when the look is approved. Unpack the `rig/` folder beside the sculpting toolkit:

```bash
node -e 'const fs=require("fs"),[,g,o]=process.argv;for(const m of fs.readFileSync(g,"utf8").matchAll(/^```\w* file=(\S+)\n([\s\S]*?)^```$/gm)){fs.mkdirSync(require("path").dirname(o+"/"+m[1]),{recursive:true});fs.writeFileSync(o+"/"+m[1],m[2],{mode:m[1].endsWith(".sh")?0o755:0o644});console.log(m[1])}' MAKE_IT_MOVE.md art/mymodel/src
```

A game version aims for under 60,000 triangles a figure; the millions of a sculpt stop a phone browser. Weights under .004 are dropped and the rest divided by their sum, so every point adds up to 1. Between key poses: cubic Hermite, `(2u³-3u²+1)b+(u³-2u²+u)m1+(3u²-2u³)c+(u³-u²)m2`, 30 frames a second.

## Make it move (after the look is approved)

The `rig/` folder from the toolkit does this in plain Blender (tested on 5.3) and Python: light parts, one painted sheet, skeleton, movements, checks, game file. Blender is found by itself; set `BLENDER=/path/to/blender` when it is not.

**Prove it first:** `rig/make.sh rig/example work_toy`, a few minutes. It must print `weights good` and three times `pass`, and write `Toy_game.glb`. The toy is a plain clay figure on purpose: copy the order of its calls, not its looks.

### The character folder

```
<name>/src/name.txt        name of all objects, e.g. Guard
<name>/src/clips.txt       movements, e.g. Idle,Walk,Talk
<name>/src/size.txt        sheet size when it is not 2048
<name>/src/build.py        stage 1, ends with save(W+'/1_parts.blend')
<name>/src/rig.py          stage 3, ends with r.finish(W+'/3_rigged.blend')
<name>/src/moves_extra.py  own movements (optional)
```

`rig/make.sh <name> <work folder> [all|paint|rig] [clip,clip]` runs everything and writes `<Name>_game.glb` and `<Name>_rigged.blend`. Naming clips makes only those and skips the game file.

### The stages

1. **Light parts** (`build.py`, `parts.py`). `H_x` is the detailed part, used only for its looks; `L_x` goes into the game. Bring the sculpt in with `load_sculpt(folder)`, where folder is the one inside `out_NAME` that holds `parts.json` (use the one from the `light` or `final` run). Then `quad` for skin and cloth that bends, `fewer` for rigid things, `locks` for hair and fur, `lathe` and `grid` for simple shapes, `hug` to lift cloth out of the skin. `tag(light, ['H_x'], ray, uv)` says where each light part takes its looks from. Budget: 45,000 triangles and a 2048 sheet for a named figure, 14,000 and 1024 for one that appears in crowds.
2. **The face** decides whether it lives. Lay it out by hand in rings round the eyes and the lips, about 1,500 to 3,000 triangles, because automatic reduction ruins it. Give it teeth, tongue and a dark inside. Make nine face shapes: BlinkLeft, BlinkRight, EyesWide, MouthOpen, MouthO, Smile, Sad, BrowUp, Angry. One function moves skin, lids, teeth and brows together, so nothing separates. Closed lids must lie on the eyeball without a gap.
3. **Paint** (`bake.py`): colour, bumps, roughness, metal and shadow on one sheet. No work needed. Cloth that comes out dull: `tag(.., gain=1.3)`. Something that will be lifted away: `H_part['no_shadow']=1`.
4. **Skeleton** (`rig.py`, `skeleton.py`): `Rig(name, J, hold=..)`, then `chain` for every hanging cloth, `create()`, one weight rule per part (`skin`, `hands`, `feet`, `legs`, `rigid`, `near`, `locks`, `hang`, `cape`), `merge([...],'Body')`, `merge([...],'Face')`, `prop(..)` for things held, `finish(path)`. The model must stand in a relaxed A shape: arms 30 to 45 degrees down, fingers nearly straight.
5. **Movements** (`moves.py`): Idle, Walk, Run, Talk, Namaste, Bless, Cheer, Guard, Strike, Hit, Yield fit every upright body by leg and arm length. `hold` is none, staff, spear, cane, onehand, shield or bow. Own movements go into `moves_extra.py`; copy the form of one in `moves.py`. In every pose set the hips first and the feet after, because the legs are solved from the hips. A four-legged or many-armed body needs its own movements on top of `pose.py`.
6. **Test:** `check.py` runs by itself. Then open the `.glb` in the real game engine and play every movement.

`J` holds the joints in metres, left side = +X: `spine` 7 points (hips start, spine, chest, upper chest, neck, head, crown), `CL SH EL WR` collar to wrist, `HP KN AN ball toeEnd` hip to toe end, `aF pN aS` directions of the fingers, out of the palm, and towards the thumb side, `fingers` 4 lists of 5 points (palm start, knuckle, two joints, tip), `thumb` 4 points, `EYE ER` eye centre and radius, optional `ear` and `hairTop` (2 points each) and `tail` (points). `rig/example/src/joints.json` shows only the format, with the numbers of one youth. Never scale it: take every joint from your own model, `body(..).J` has shoulder to wrist and hip to ankle.

### Look at it

```bash
export BLENDER=/Applications/Blender.app/Contents/MacOS/Blender   # or wherever Blender is
rig/gpu.sh "$BLENDER" -b work/3_rigged.blend -P rig/test_poses.py -- look.png look
rig/gpu.sh "$BLENDER" -b work/4_moves_Walk.blend -P rig/film.py -- walk.png Walk 0,8,15,22 30,90
```

Run the first one with `look`, `face`, `hands` and `bend`, and the second for every movement. Put the light version beside the sculpt at the same camera: the game version must still look like the approved one. Pictures and paint always go through `gpu.sh`, which lets two run at once.

Done when `make.sh` ends with `weights good` and every movement `pass`; you have looked at all four sides, the face close up, blink, smile, talk, sad and angry, the open hand, half closed and fist, one deep bend, and three moments of every movement; every fault you saw is fixed or written down; and the file plays in the game engine. Then stop for the approval of the movements.

| Fault | Cause and cure |
|---|---|
| Trousers or sleeves wring like a wet towel | The two bones of the limb roll different ways at rest. Give both the same bend side |
| Skin shows through cloth at the knee | Cloth and skin follow different weights. Use one rule for both and tuck the skin 6 mm inside |
| An elbow jumps in one frame | The hand passes too near the shoulder. Route it wider and keep at least 20 cm between them |
| The second hand leaves the staff | The arm is too short there. Let the hand slide along the staff until it reaches |
| Feet slide or sink | Roll the planted foot heel, flat, ball at one speed, and place it by the lowest point of its skin |
| Cloth stands out like a board or swings through the body | Limit each chain to its own side of the body |
| A closed eye leaves a gap | Read the real edge of the eyelids from the mesh and close both along one smooth curve |
| Black holes in the face in one expression | A division by zero in that shape. Stop the build on any number that is not finite |
| Cloth looks duller than the sculpt | The game material has no sheen. Measure both pictures and brighten that paint |
| Check numbers are perfect and all alike | The check is looking at a still pose. Make it fail when nothing moves |
| Renders fail with "Insufficient Memory" | More than two renders at once. Run two, and count the frames afterwards |
| Feet end up deep under the floor in one movement | The feet were placed before the hips moved. Pose the body first, then the feet |
| Black chin, or a face frozen between expressions, in the paint | New face shapes start switched fully on in Blender 5. Set every one to 0 before painting and saving |
| Some frames of a long film are black figures, with no error | Graphics memory ran out on the way. Render in batches of about 32 frames, give each batch its own file names, and measure every frame for darkness |
| The model shows an old paint sheet | Two pictures share one name. Rename the old one before painting |
| One part paints black | Its faces point inward. Recalculate them outward |
| A loop is reported as sliding for one frame | That is the moment of landing. Two frames or more are a real slide |

### Skeleton and movement toolkit

```bash file=rig/make.sh
#!/bin/bash
# make.sh <character folder> <work folder> [all|paint|rig] [clip,clip]: builds one character from its src/.
#   src/build.py  makes the H_ and L_ parts          -> <work>/1_parts.blend     (all)
#   bake.py       paints them onto one sheet         -> <work>/2_painted.blend   (all, paint)
#   src/rig.py    skeleton, weights, face shapes     -> <work>/3_rigged.blend    (all, paint, rig)
#   moves.py      movements + check.py, then export  -> <Name>_game.glb and <Name>_rigged.blend in the character folder
# src/clips.txt: the movements, separated by commas. src/size.txt (optional): sheet size, 2048 if missing.
CH="$(cd "$1" && pwd)"; mkdir -p "$2"; W="$(cd "$2" && pwd)"; STAGE="${3:-all}"; K="$(cd "$(dirname "$0")" && pwd)"; B="${BLENDER:-$(command -v blender || echo /Applications/Blender.app/Contents/MacOS/Blender)}"
CL="${4:-$(tr -d ' \n' < "$CH/src/clips.txt")}"; SIZE=2048; [ -f "$CH/src/size.txt" ] && SIZE=$(tr -d ' \n' < "$CH/src/size.txt"); NAME=$(tr -d ' \n' < "$CH/src/name.txt")
export PYTHONPATH="$K"; export PYTHONDONTWRITEBYTECODE=1
run() { local log="$W/log_$1.txt" want="$2"; shift 2; "$@" > "$log" 2>&1; if grep -q "Traceback\|^Error" "$log" || [ ! -f "$want" ]; then echo "FAILED, end of $log:"; grep -v "^\[INFO\|^$" "$log" | tail -12; exit 1; fi; }
if [ "$STAGE" = all ]; then rm -f "${W:?}/1_parts.blend"; run build "$W/1_parts.blend" "$B" -b --factory-startup --python-use-system-env -P "$CH/src/build.py" -- "$W"; grep "^P TOTAL\|^P light" "$W/log_build.txt"; fi
if [ "$STAGE" != rig ]; then rm -f "${W:?}/2_painted.blend"; run paint "$W/2_painted.blend" "$K/gpu.sh" "$B" -b "$W/1_parts.blend" -P "$K/bake.py" -- "$W" "$NAME" "$SIZE"; fi
rm -f "${W:?}/3_rigged.blend"; run rig "$W/3_rigged.blend" "$B" -b "$W/2_painted.blend" --python-use-system-env -P "$CH/src/rig.py" -- "$W"; grep "^P CHECK\|^P RESULT" "$W/log_rig.txt"
i=0; for c in ${CL//,/ }; do
  ( rm -f "${W:?}/4_moves_${c:?}.blend"; "$B" -b "$W/3_rigged.blend" -P "$K/moves.py" -- "$W" "$c" "$CH/src/moves_extra.py" > "$W/log_move_$c.txt" 2>&1; "$B" -b "$W/4_moves_$c.blend" -P "$K/check.py" -- "$c" > "$W/log_check_$c.txt" 2>&1; grep -h "^C " "$W/log_check_$c.txt" || { echo "FAILED $c"; grep -h "Error\|line " "$W/log_move_$c.txt" "$W/log_check_$c.txt" | tail -4; } ) &
  i=$((i+1)); [ $((i%4)) = 0 ] && wait
done; wait
[ -n "$4" ] || { run export "$CH/${NAME}_game.glb" "$B" -b "$W/3_rigged.blend" -P "$K/export.py" -- "$W" "$CH" "$CL"; grep "^X" "$W/log_export.txt"; }
```

```bash file=rig/gpu.sh
#!/bin/bash
# gpu.sh <command...>: waits for one of two picture slots, then runs the command. Every render and every bake goes through this:
# three at once run out of graphics memory and leave black or missing pictures without an error.
Q="${KIT_GPU_DIR:-${TMPDIR:-/tmp}/sculpt_gpu}"; mkdir -p "$Q"
while :; do
  for n in 1 2; do
    d="$Q/slot$n"
    if mkdir "$d" 2>/dev/null; then echo $$ > "$d/pid"; trap 'rm -f "$d/pid"; rmdir "$d"' EXIT; "$@"; exit $?; fi
    p=$(cat "$d/pid" 2>/dev/null); if [ -n "$p" ] && ! kill -0 "$p" 2>/dev/null; then rm -f "$d/pid"; rmdir "$d" 2>/dev/null; fi
  done
  sleep 1
done
```

```python file=rig/parts.py
# parts.py: bring sculpted parts into Blender and make their light game versions.
# H_<name> = high detail part, only used for its looks. L_<name> = light part that goes into the game.
import bpy,bmesh,json,os,numpy as np
from mathutils import Vector
from mathutils.bvhtree import BVHTree
C=bpy.context;D=bpy.data
def log(*a):print('P',*a,flush=True)
ss=lambda a,b,x:(lambda t:t*t*(3-2*t))(np.clip((np.asarray(x,float)-a)/(b-a),0,1))
def clean():
    """an empty file"""
    for o in list(D.objects):D.objects.remove(o,do_unlink=True)
    D.orphans_purge(do_recursive=True)
def act(o,others=()):
    for x in C.selected_objects:x.select_set(False)
    for q in(o,*others):q.hide_set(False);q.select_set(True)
    C.view_layer.objects.active=o
def co(o):a=np.empty(len(o.data.vertices)*3);o.data.vertices.foreach_get('co',a);return a.reshape(-1,3)
def put(o,a):o.data.vertices.foreach_set('co',np.asarray(a,float).ravel());o.data.update()
def normals(o):a=np.empty(len(o.data.vertices)*3);o.data.vertices.foreach_get('normal',a);return a.reshape(-1,3)
def tris(o):return sum(len(p.vertices)-2 for p in o.data.polygons)
def link(o):C.scene.collection.objects.link(o);return o
def smooth(o):o.data.polygons.foreach_set('use_smooth',[True]*len(o.data.polygons));o.data.update()
# ---------------------------------------------------------------- materials: the same looks as the sculpting kit's load.js
MAT=dict(Hide=dict(r=.5,sss=.07,coat=.06,mix=(.42,46),bump=(.42,1.1,150),pores=1),Hair=dict(r=.42,strands=1),Skin=dict(r=.5,sss=.25,mix=(.10,60),bump=(.10,.5,420)),Fur=dict(r=.66,sss=.08,sheen=.3,strands=1),Eye=dict(r=.08,coat=1),Cloth=dict(r=.85,sheen=.18,mix=(.24,24),weave=1),Silk=dict(r=.42,sheen=.3,mix=(.14,18),weave=1),Leather=dict(r=.5,coat=.12,mix=(.6,40),bump=(.4,1.2,170)),Shell=dict(r=.3,sss=.15,coat=.35,bump=(.12,.8,60)),Wood=dict(r=.55,coat=.15,mix=(.5,36),bump=(.2,.8,120)),
 Gold=dict(r=.27,metal=1,mix=(.25,30),bump=(.10,.5,90),vary=.16),Metal=dict(r=.34,metal=1,mix=(.4,30),bump=(.16,.8,90),vary=.3),Iron=dict(r=.46,metal=.85,mix=(.6,34),bump=(.3,1.1,70),vary=.3),Stone=dict(r=.88,mix=(.5,18),bump=(.6,3,70)),Clay=dict(r=.8,mix=(.3,26),bump=(.35,1.2,150)),Leaf=dict(r=.6,sss=.2,sheen=.1,mix=(.35,40),bump=(.25,.8,130)),Gem=dict(r=.08,coat=1),Glow=dict(r=.6,glow=1.6),Paint=dict(r=.45,coat=.2,mix=(.12,20)))
def material(kind,U=1.0):
    """material that takes its colour from the 'Color' attribute. U = size of the character compared with 1.45 m"""
    name='K_'+kind
    if name in D.materials:return D.materials[name]
    v=MAT[kind];m=D.materials.new(name);m.use_nodes=True;t=m.node_tree;b=next(n for n in t.nodes if n.bl_idname=='ShaderNodeBsdfPrincipled');N=t.nodes.new;L=t.links.new
    a=N('ShaderNodeVertexColor');a.layer_name='Color';L(a.outputs['Color'],b.inputs['Base Color'])
    for k,x in(('Roughness',v.get('r')),('Subsurface Weight',v.get('sss',0)),('Subsurface Scale',.014*U),('Coat Weight',v.get('coat',0)),('Coat Roughness',.08),('Sheen Weight',v.get('sheen',0)),('Sheen Roughness',.4),('Metallic',v.get('metal',0))):b.inputs[k].default_value=x
    if v.get('glow'):L(a.outputs['Color'],b.inputs['Emission Color']);b.inputs['Emission Strength'].default_value=v['glow']
    def mt(op,x,y=None):
        n=N('ShaderNodeMath');n.operation=op
        for i,q in enumerate((x,y)):
            if q is None:continue
            if isinstance(q,(int,float)):n.inputs[i].default_value=q
            else:L(q,n.inputs[i])
        return n.outputs[0]
    crd=N('ShaderNodeTexCoord').outputs['Object']
    def nz(s,d=3):n=N('ShaderNodeTexNoise');n.inputs['Scale'].default_value=s/U;n.inputs['Detail'].default_value=d;L(crd,n.inputs['Vector']);return n.outputs[0]
    h=mul=None;st,di=.3,.7
    if v.get('strands'):ph=mt('ADD',mt('MULTIPLY',a.outputs['Alpha'],95),mt('MULTIPLY',nz(60,2),3.5));h=mt('ADD',mt('MULTIPLY',mt('SINE',ph),.6),mt('MULTIPLY',mt('SINE',mt('MULTIPLY',ph,2.37)),.4));st=.55;mul=mt('ADD',mt('MULTIPLY',h,.16),mt('ADD',mt('MULTIPLY',nz(14,2),.35),.83))
    if v.get('weave'):x=N('ShaderNodeSeparateXYZ');L(crd,x.inputs[0]);f=2100/U**.5;h=mt('ADD',mt('MULTIPLY',mt('MULTIPLY',mt('SINE',mt('MULTIPLY',mt('ADD',x.outputs[0],x.outputs[1]),f)),mt('SINE',mt('MULTIPLY',x.outputs[2],f))),.3),mt('MULTIPLY',nz(45,4),1.1));di=1.1
    if v.get('bump'):
        st,di,g=v['bump'];h=nz(g,4)
        if v.get('pores'):w=N('ShaderNodeTexVoronoi');w.inputs['Scale'].default_value=230/U;L(crd,w.inputs['Vector']);h=mt('ADD',mt('MULTIPLY',h,1.1),mt('MULTIPLY',w.outputs[0],.7))
    if h is not None:n=N('ShaderNodeBump');L(h,n.inputs['Height']);n.inputs['Strength'].default_value=st;n.inputs['Distance'].default_value=di*.001*U;L(n.outputs[0],b.inputs['Normal'])
    if v.get('mix'):mul=mt('ADD',mt('MULTIPLY',nz(v['mix'][1],4),v['mix'][0]),1-v['mix'][0]/2)
    if v.get('vary'):L(mt('ADD',mt('MULTIPLY',nz(22,4),v['vary']),v['r']-v['vary']/2),b.inputs['Roughness'])
    if mul is not None:s=N('ShaderNodeVectorMath');s.operation='SCALE';L(a.outputs['Color'],s.inputs[0]);L(mul,s.inputs['Scale']);L(s.outputs[0],b.inputs['Base Color'])
    return m
def paint(o,col,kind=None,U=1.0):
    """col: one linear rgb, or a function of (points Nx3, normals Nx3) giving Nx3 or Nx4 linear colours (4th number = strand)"""
    n=len(o.data.vertices);c=np.asarray(col(co(o),normals(o)) if callable(col) else np.broadcast_to(col,(n,len(col))),float);c=np.c_[c,np.zeros(n)] if c.shape[1]==3 else c
    old=o.data.color_attributes.get('Color')
    if old:o.data.color_attributes.remove(old)
    a=o.data.color_attributes.new('Color','FLOAT_COLOR','POINT');a.data.foreach_set('color',np.clip(c,0,None).astype(np.float32).ravel())
    if kind:o.data.materials.clear();o.data.materials.append(material(kind,U))
    return o
hexc=lambda h:np.array([(lambda c:c/12.92 if c<=.04045 else((c+.055)/1.055)**2.4)(int(h[i:i+2],16)/255) for i in(1,3,5)])
def load_sculpt(folder,only=None):
    """parts written by a sculpt.mjs model (Model.done) -> H_<name> objects. Plain Blender, no Baku needed"""
    info=json.load(open(folder+'/parts.json'));U=max(info['hi'][2]-info['lo'][2],.3)/1.45;out={}
    for p in info['parts']:
        if only and p['name'] not in only:continue
        r=lambda k,t:np.fromfile('%s/%s.%s'%(folder,p['name'],k),t)
        P=r('p',np.float32);F=r('f',np.int32);S=r('s',np.int32);K=r('c',np.float32);m=D.meshes.new('H_'+p['name']);m.vertices.add(len(P)//3);m.vertices.foreach_set('co',P);m.loops.add(len(F));m.loops.foreach_set('vertex_index',F);m.polygons.add(len(S));m.polygons.foreach_set('loop_start',np.r_[0,np.cumsum(S)[:-1]]);m.polygons.foreach_set('loop_total',S)
        m.update(calc_edges=True);m.validate();o=link(D.objects.new('H_'+p['name'],m));smooth(o)
        if len(K)==len(m.vertices)*4:m.color_attributes.new('Color','FLOAT_COLOR','POINT').data.foreach_set('color',K)
        m.materials.append(material(p['mat'],U));out[p['name']]=o;log('sculpt part',o.name,p['mat'],len(S),'faces')
    return out
# ---------------------------------------------------------------- making things light
def dup(o,new,keep_big=0):
    """a copy without colours or materials; keep_big drops loose pieces with fewer points"""
    q=o.copy();q.data=o.data.copy();q.name=q.data.name=new;q.parent=None;q.animation_data_clear();link(q)
    for c in list(q.data.color_attributes):q.data.color_attributes.remove(c)
    q.data.materials.clear()
    if keep_big:lab,cnt=pieces(q);cut(q,cnt[lab]<keep_big)
    return q
def pieces(o):
    """number of the loose piece each point belongs to, and the size of each piece"""
    n=len(o.data.vertices);e=np.empty(len(o.data.edges)*2,int);o.data.edges.foreach_get('vertices',e);e=e.reshape(-1,2);l=np.arange(n)
    while True:
        q=l.copy();np.minimum.at(q,e[:,0],l[e[:,1]]);np.minimum.at(q,e[:,1],l[e[:,0]]);q=q[q]
        if(q==l).all():break
        l=q
    _,lab,cnt=np.unique(l,return_inverse=True,return_counts=True);return lab.ravel(),cnt
def cut(o,kill):
    """delete the points marked True"""
    b=bmesh.new();b.from_mesh(o.data);b.verts.ensure_lookup_table();bmesh.ops.delete(b,geom=[b.verts[i] for i in np.nonzero(kill)[0]],context='VERTS');b.to_mesh(o.data);b.free();return o
def drop(o,test):
    """delete the faces whose corners all pass test(points): skin hidden under cloth, for example"""
    t=test(co(o));b=bmesh.new();b.from_mesh(o.data);b.verts.ensure_lookup_table();bmesh.ops.delete(b,geom=[f for f in b.faces if all(t[v.index] for v in f.verts)],context='FACES');b.to_mesh(o.data);b.free();return o
def mod(o,kind,**k):
    act(o);m=o.modifiers.new('m',kind)
    for a,b in k.items():setattr(m,a,b)
    bpy.ops.object.modifier_apply(modifier=m.name);return o
def heal(o):
    """cut out bad spots and patch them, so the quad tool accepts the mesh"""
    b=bmesh.new();b.from_mesh(o.data)
    for _ in range(12):
        bad={f for e in b.edges if len(e.link_faces)>2 or(len(e.link_faces)==2 and not e.is_contiguous) for f in e.link_faces}|{f for v in b.verts if not v.is_manifold and not v.is_boundary for f in v.link_faces};hole=[e for e in b.edges if e.is_boundary]
        if not bad and not hole:break
        if bad:bmesh.ops.delete(b,geom=list(bad),context='FACES');bmesh.ops.delete(b,geom=[v for v in b.verts if not v.link_faces],context='VERTS')
        bmesh.ops.holes_fill(b,edges=[e for e in b.edges if e.is_boundary],sides=0);bmesh.ops.triangulate(b,faces=[f for f in b.faces if len(f.verts)>4])
    bmesh.ops.recalc_face_normals(b,faces=b.faces);b.to_mesh(o.data);b.free();return o
def voxel(o,size,soften=0,factor=.5):
    """one closed skin over everything in o"""
    heal(o);mod(o,'REMESH',mode='VOXEL',voxel_size=size)
    if soften:mod(o,'SMOOTH',factor=factor,iterations=soften)
    return o
def quad(o,faces):
    """even four-sided faces: the best start for skin and cloth that bends"""
    heal(o);act(o);n=len(o.data.polygons);r=bpy.ops.object.quadriflow_remesh(mode='FACES',target_faces=faces,use_mesh_symmetry=False,use_preserve_sharp=False,use_preserve_boundary=False,smooth_normals=False,seed=1);log(o.name,'quads',n,'->',len(o.data.polygons),r)
    if len(o.data.polygons)>faces*2.5:log(o.name,'QUAD TOOL FAILED, reduced instead');fewer(o,faces*2)
    return o
def fewer(o,count):
    """reduce to about count triangles: right for rigid things, bad for faces and joints"""
    b=bmesh.new();b.from_mesh(o.data);bmesh.ops.remove_doubles(b,verts=b.verts,dist=1e-6);bmesh.ops.triangulate(b,faces=b.faces);b.to_mesh(o.data);b.free();n=tris(o)
    if n>count:mod(o,'DECIMATE',ratio=count/n)
    return o
def inflate(o,d):a=co(o);put(o,a+normals(o)*(np.asarray(d(a))[:,None] if callable(d) else d));return o
def join(os_,name):
    act(os_[0],os_[1:])
    if len(os_)>1:bpy.ops.object.join()
    os_[0].name=os_[0].data.name=name;return os_[0]
def mirror(o):
    """add the copy on the other side of the body"""
    q=o.copy();q.data=o.data.copy();link(q);a=co(q);a[:,0]*=-1;put(q,a);q.data.flip_normals();return join([o,q],o.name)
def mesh(name,v,f):m=D.meshes.new(name);m.from_pydata([tuple(p) for p in v],[],f);o=link(D.objects.new(name,m));smooth(o);return o
def grid(name,nu,nv,fn,closed=False):
    """sheet from fn(u,v); closed joins the last column to the first (tubes)"""
    w=nu if closed else nu+1;v=[fn(i/nu,j/nv) for j in range(nv+1) for i in range(w)];return mesh(name,v,[(j*w+i,j*w+(i+1)%w,(j+1)*w+(i+1)%w,(j+1)*w+i) for j in range(nv) for i in range(nu)])
def lathe(name,rings,seg=12,cap=True):
    """rings: [(centre, radius)] from bottom to top"""
    v=[];f=[]
    for c,r in rings:
        for i in range(seg):a=2*np.pi*i/seg;v.append((c[0]+r*np.cos(a),c[1]+r*np.sin(a),c[2]))
    for k in range(len(rings)-1):
        for i in range(seg):f.append((k*seg+i,k*seg+(i+1)%seg,(k+1)*seg+(i+1)%seg,(k+1)*seg+i))
    if cap:f+=[tuple(reversed(range(seg))),tuple((len(rings)-1)*seg+i for i in range(seg))]
    return mesh(name,v,f)
def tree(o):return BVHTree.FromPolygons([v.co.copy() for v in o.data.vertices],[tuple(p.vertices) for p in o.data.polygons])
def hug(o,body,gap=.004,where=None):
    """push the points of a cloth that lie inside the body out to gap metres above its skin"""
    t=tree(body);a=co(o);n=0
    for i,p in enumerate(a):
        if where is not None and not where(p):continue
        h=t.find_nearest(Vector(p))
        if h[0] and (Vector(p)-h[0]).dot(h[1])<gap:a[i]=h[0]+h[1]*gap;n+=1
    put(o,a);log(o.name,'points lifted out of',body.name,n);return o
def tag(o,src,ray=None,uv=1.0,gain=1.0,shade=None,front=False):
    """tell bake.py where a light part takes its looks from.
    src: H_ names. ray=(how far outside to start, how far to look). uv: share of the sheet (faces 2.3, hands 1.35, hidden things less).
    gain: brighter paint, for cloth that looked softer in the sculpt. shade: H_ parts that may cast baked shadow (default all). front: unwrap as one flat piece seen from the front (faces)"""
    o['src']=json.dumps(src);o['uv']=float(uv);o['gain']=float(gain);o['front']=bool(front)
    if ray:o['ray']=list(ray)
    if shade is not None:o['shade']=json.dumps(shade)
    return o
# ---------------------------------------------------------------- fur and hair locks
def locks(src,name,rule,seed=5,data=None,sizes=None):
    """redraw the locks of a sculpted fur part (Bag.lock pieces in H_ object src) as light strips, 3 points across.
    rule(points on the lock, root xyz, chance 0..1) -> None to skip, or (width factor, rows like (0,.35,.7), tag).
    sizes: {points in a lock: (points round it, rings along it)}; worked out from the piece when left out (10 round by default)."""
    p=co(src);c=np.empty(len(p)*4);src.data.color_attributes['Color'].data.foreach_get('color',c);c=c.reshape(-1,4)[:,:3];lab,cnt=pieces(src);rnd=np.random.default_rng(seed);first=np.full(len(cnt),-1);order=np.arange(len(p))[::-1];first[lab[order]]=order
    V=[];F=[];col=[];kind=[];n0=0
    for q in np.argsort(first):
        a,k=int(first[q]),int(cnt[q]);n0+=1
        ns,seg=(sizes or{}).get(k,(None,None))
        if ns is None:
            ns=next((s for s in(10,12,8,6) if(k-2)%s==0 and (k-2)//s>=3),None)
            if ns is None:continue
            seg=(k-2)//ns-1
        root=p[a:a+ns].mean(0);r=rule(k,root,rnd.random())
        if not r:continue
        wide,rows,tg=r;g=p[a:a+ns*(seg+1)].reshape(seg+1,ns,3);cg=c[a:a+ns*(seg+1)].reshape(seg+1,ns,3);b=len(V)
        for t in rows:
            w=g[int(round(t*seg))];mid=w.mean(0)
            if ns==6:R=(w[1]+w[2])/2;L=(w[4]+w[5])/2
            else:R=(w[ns//4]+w[-(-ns//4)])/2;L=(w[-(ns//4)]+w[-(-(-ns//4))])/2
            V+=[mid+(L-mid)*wide,mid+(w[ns//2]-mid)*min(wide,1.5),mid+(R-mid)*wide]
        V.append(g[-1].mean(0));n=len(rows)
        for i in range(n-1):q0=b+i*3;F+=[(q0,q0+1,q0+4,q0+3),(q0+1,q0+2,q0+5,q0+4)]
        q0=b+(n-1)*3;F+=[(q0,q0+1,q0+3),(q0+1,q0+2,q0+3)];col.append([*cg[0].mean(0),*cg[-1].mean(0)]);kind.append((b,n,tg))
    return strips(name,V,F,col,kind,n0)
def strips(name,V,F,col,kind,n0=None):
    """an L_ part made of 3-wide strips. kind: [(first point, rows, tag)], col: [root rgb + tip rgb] per strip (linear)"""
    o=mesh(name,V,F);o['locks']=json.dumps(dict(col=np.asarray(col,float).round(5).tolist(),kind=[(int(a),int(b),t) for a,b,t in kind]));log(name,'locks',len(kind),'of',n0 or len(kind),'triangles',tris(o));return o
def save(path):
    lo=[o for o in D.objects if o.name.startswith('L_')]
    for o in lo:smooth(o);log('light',o.name,tris(o))
    log('TOTAL',sum(tris(o) for o in lo),'triangles');bpy.ops.wm.save_as_mainfile(filepath=path)
```

```python file=rig/bake.py
# bake.py: one sheet of paint for the whole character, taken from the H_ parts onto the L_ parts.
# gpu.sh Blender -b <work>/1_parts.blend -P bake.py -- <work folder> <Name> [size]   -> <work>/2_painted.blend + three pictures
import bpy,bmesh,json,sys,os,time,numpy as np
A=sys.argv[sys.argv.index('--')+1:];W,NAME=A[:2];SZ=int(A[2]) if len(A)>2 else 2048
C=bpy.context;D=bpy.data;t0=time.time()
def log(*a):print('T',*a,'%.0fs'%(time.time()-t0),flush=True)
def sel(os_,active=None):
    for x in C.selected_objects:x.select_set(False)
    for o in os_:o.hide_set(False);o.hide_render=False;o.select_set(True)
    C.view_layer.objects.active=active or os_[0]
low=[o for o in D.objects if o.name.startswith('L_')];hi=[o for o in D.objects if o.name.startswith('H_')];fur=[o for o in low if 'locks' in o];flat=[o for o in low if o.get('swatches') and 'src' not in o];rest=[o for o in low if o not in fur and o not in flat]
for o in low: # paint is taken in the resting face, whatever the sliders say (new shape keys start switched on)
    if o.data.shape_keys:
        o.active_shape_key_index=0
        for k in o.data.shape_keys.key_blocks:k.value=0
for o in rest:
    assert 'src' in o,o.name+' has no tag(): say which H_ parts it takes its looks from'
    for n in json.loads(o['src']):assert n in D.objects,(o.name,'wants',n,'which is not in the file')
STRIP=.115 if fur or flat or any(o.get('swatches') for o in rest) else 0. # bottom of the sheet: painted fur strips and plain colours
# ---------------- unwrap
def uvs(o):l=o.data.uv_layers.active.data;a=np.empty(len(l)*2);l.foreach_get('uv',a);return a.reshape(-1,2)
def setuv(o,a):o.data.uv_layers.active.data.foreach_set('uv',np.asarray(a).ravel())
for o in rest:
    if o.get('keep_uv') and o.data.uv_layers.active:continue
    sel([o]);bpy.ops.object.mode_set(mode='EDIT');bpy.ops.mesh.select_all(action='SELECT');bpy.ops.uv.smart_project(angle_limit=np.radians(o.get('angle',80)),island_margin=.002,area_weight=.3);bpy.ops.object.mode_set(mode='OBJECT')
    if o.get('front'):
        co=np.array([v.co for v in o.data.vertices]);lv=np.array([l.vertex_index for l in o.data.loops]);q=co[lv];y0,y1=np.percentile(co[:,1],(2,70));w=1+.55*np.clip((q[:,1]-y0)/max(y1-y0,1e-6),0,1);setuv(o,np.c_[q[:,0]*w,q[:,2]-co[:,2].mean()]*2+.5)
for o in rest:
    if len(o.data.uv_layers)>1:
        for l in[l for l in o.data.uv_layers if not l.active]:o.data.uv_layers.remove(l)
    o.data.uv_layers.active.name='UVMap'
sel(rest);bpy.ops.object.mode_set(mode='EDIT');bpy.ops.mesh.select_all(action='SELECT');bpy.ops.uv.select_all(action='SELECT');bpy.ops.uv.average_islands_scale();bpy.ops.object.mode_set(mode='OBJECT')
for o in rest:setuv(o,uvs(o)*o.get('uv',1.))
bpy.ops.object.mode_set(mode='EDIT');bpy.ops.mesh.select_all(action='SELECT');bpy.ops.uv.select_all(action='SELECT');bpy.ops.uv.pack_islands(rotate=True,scale=True,margin_method='FRACTION',margin=.0032 if SZ>1024 else .005,shape_method='CONCAVE');bpy.ops.object.mode_set(mode='OBJECT')
al=np.concatenate([uvs(o) for o in rest]);log('packed',al.min(0).round(3),al.max(0).round(3))
for o in rest:a=uvs(o);a[:,1]=STRIP+a[:,1]*(1-STRIP);setuv(o,a)
# ---------------- painted strip: 24 fur tones, root at the bottom, tip at the top; then up to 6 plain colours (mouth, teeth, tongue)
K=24;CW=1/(K+6);cen=np.full((K,6),.1);rs=np.random.default_rng(1);SW=[]
if fur:
    data={o.name:json.loads(o['locks']) for o in fur};cols=np.concatenate([np.array(d['col']).reshape(-1,6) for d in data.values()]);cen=cols[rs.choice(len(cols),K,len(cols)<K)]
    for _ in range(30):
        b=((cols[:,None]-cen[None])**2).sum(2).argmin(1);cen=np.array([cols[b==k].mean(0) if (b==k).any() else cols[rs.integers(len(cols))] for k in range(K)])
    cen=cen[np.argsort(cen.sum(1))]
    for o in fur:
        d=data[o.name];cc=np.array(d['col']).reshape(-1,6);b=((cc[:,None]-cen[None])**2).sum(2).argmin(1);uv=np.zeros((len(o.data.vertices),2));jit=rs.uniform(-.12,.12,len(cc))
        for k,(st,rows,tg) in enumerate(d['kind']):
            x0=(b[k]+.5+jit[k])*CW
            for r in range(rows):
                for c,dx in enumerate((-.3*CW,0,.3*CW)):uv[st+r*3+c]=(x0+dx,(.04+.88*r/rows)*STRIP)
            uv[st+rows*3]=(x0,.93*STRIP)
        for l in list(o.data.uv_layers):o.data.uv_layers.remove(l)
        l=o.data.uv_layers.new(name='UVMap').data;lv=np.array([q.vertex_index for q in o.data.loops]);l.foreach_set('uv',uv[lv].ravel())
def swatch(o): # faces with a number in the 'swatch' attribute take plain colour <number> of o['swatches'] = [[r,g,b,roughness],..]
    tb=json.loads(o['swatches']);ids=[]
    for s in tb:
        if s not in SW:SW.append(s)
        ids.append(SW.index(s))
    assert len(SW)<=6,'at most 6 plain colours'
    if not o.data.uv_layers.active:o.data.uv_layers.new(name='UVMap')
    l=o.data.uv_layers.active.data;att=o.data.attributes['swatch']
    for p in o.data.polygons:
        k=att.data[p.index].value
        if k:
            for i in p.loop_indices:l[i].uv=((K+ids[k-1]+.5)*CW,.5*STRIP)
for o in low:
    if o.get('swatches'):swatch(o)
# ---------------- take the looks onto the sheet
s=C.scene;s.render.engine='CYCLES';sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from studio import gpu
s.cycles.device=gpu();s.cycles.use_denoising=False;s.cycles.use_adaptive_sampling=False
if s.world is None:s.world=D.worlds.new('World')
for o in D.objects:
    if o.type=='LIGHT' or o.name in('Floor','Backdrop'):o.hide_render=True
SRC={o.name:json.loads(o['src']) for o in rest};[setattr(m,'name','old_'+m.name) for m in D.materials if m.name==NAME];mat=D.materials.new(NAME);mat.use_nodes=True;node=mat.node_tree.nodes.new('ShaderNodeTexImage');mat.node_tree.nodes.active=node
for o in low:o.data.materials.clear();o.data.materials.append(mat)
mats=list({m for v in SRC.values() for n in v for m in D.objects[n].data.materials});bsdf=lambda m:next(n for n in m.node_tree.nodes if n.bl_idname=='ShaderNodeBsdfPrincipled')
has=lambda k:any(bsdf(m).inputs[k].links or bsdf(m).inputs[k].default_value>0 for m in mats)
glow=any(bsdf(m).inputs['Emission Strength'].default_value>0 and (bsdf(m).inputs['Emission Color'].links) for m in mats)
KIND=['color','normal','ao','rough']+(['metal'] if has('Metallic') else [])+(['glow'] if glow else [])
img={k:D.images.new(NAME+'_'+k,SZ,SZ,alpha=False,float_buffer=True) for k in KIND}
for k in img:img[k].colorspace_settings.name='Non-Color'
img['normal'].generated_color=(.5,.5,1,1);img['ao'].generated_color=(1,1,1,1)
def emit(kind,gain=1): # show one plain value from every material, or put the real material back
    for m in mats:
        t=m.node_tree;b=bsdf(m);o=next(n for n in t.nodes if n.bl_idname=='ShaderNodeOutputMaterial')
        for l in list(o.inputs['Surface'].links):t.links.remove(l)
        if kind is None:t.links.new(b.outputs[0],o.inputs['Surface']);continue
        e=t.nodes.get('EMIT_') or t.nodes.new('ShaderNodeEmission');e.name='EMIT_';sk=b.inputs[kind]
        for l in list(e.inputs['Color'].links):t.links.remove(l)
        e.inputs['Strength'].default_value=(b.inputs['Emission Strength'].default_value>0)*1. if kind=='Emission Color' else gain
        if sk.links:t.links.new(sk.links[0].from_socket,e.inputs['Color'])
        else:v=sk.default_value;e.inputs['Color'].default_value=(v,v,v,1) if isinstance(v,float) else tuple(v)
        t.links.new(e.outputs[0],o.inputs['Surface'])
def bake(kind,typ,samples,names=None,shade=None):
    node.image=img[kind];s.cycles.samples=samples
    for n in names or SRC:
        o=D.objects[n];show=set(SRC[n])
        if typ=='AO':show=set(json.loads(o['shade'])) if 'shade' in o else {h.name for h in hi if not h.get('no_shadow')};show|=set(SRC[n])
        for x in D.objects:x.hide_render=not(x.name in show or x is o)
        sel([D.objects[q] for q in SRC[n]]+[o],o);cage,ray=o.get('ray',(.006,.018));bpy.ops.object.bake(type=typ,use_selected_to_active=True,cage_extrusion=cage,max_ray_distance=ray,margin=5,margin_type='EXTEND',use_clear=False,normal_space='TANGENT')
    log(kind,'done')
for g in sorted({o.get('gain',1.) for o in rest}):emit('Base Color',g);bake('color','EMIT',12,[o.name for o in rest if o.get('gain',1.)==g])
emit('Roughness');bake('rough','EMIT',1)
if 'metal' in img:emit('Metallic');bake('metal','EMIT',1)
if 'glow' in img:emit('Emission Color');bake('glow','EMIT',12)
emit(None);bake('normal','NORMAL',12);s.world.light_settings.distance=.12;bake('ao','AO',64)
# ---------------- finish the sheet
def px(k):a=np.empty(SZ*SZ*4,np.float32);img[k].pixels.foreach_get(a);return a.reshape(SZ,SZ,4)[:,:,:3].copy()
col,nor,ao,ro=px('color'),px('normal'),px('ao')[:,:,0],px('rough')[:,:,0];me=px('metal')[:,:,0] if 'metal' in img else np.zeros_like(ro);gl=px('glow') if 'glow' in img else None
for n,a in(('color',col),('normal',nor),('ao',ao),('rough',ro)):assert np.isfinite(a).all(),n+' has broken numbers'
col*=(.45+.55*np.clip(ao,0,1)**.8)[:,:,None]
if STRIP:
    H=int(STRIP*SZ);yy=np.linspace(0,1,H)[:,None];strip=np.zeros((H,SZ,3));sr=np.full((H,SZ),.8)
    for k in range(K):
        a,b=int(k*CW*SZ),int((k+1)*CW*SZ);w=np.arange(b-a)/(b-a);r,t=cen[k,:3],cen[k,3:];g=np.clip(yy*1.08,0,1)**.9;line=.86+.14*np.sin(w*2*np.pi*7+.6*np.sin(yy*5+k))+.05*np.sin(w*2*np.pi*17+2*yy*3);edge=1-.28*np.abs(w-.5)*2;strip[:,a:b]=((r*(1-g)+t*g)[:,None,:]*(line*edge*(.62+.42*g))[:,:,None])
    for k,(r,g,b_,rg) in enumerate(SW):a,b=int((K+k)*CW*SZ),int((K+k+1)*CW*SZ);strip[:,a:b]=(r,g,b_);sr[:,a:b]=rg
    col[:H]=strip;nor[:H]=(.5,.5,1);ao[:H]=1;ro[:H]=sr;me[:H]=0
    if gl is not None:gl[:H]=0
srgb=lambda c:np.where(c<=.0031308,c*12.92,1.055*np.clip(c,1e-9,None)**(1/2.4)-.055)
SHEET={}
def save(name,a,cs):
    if name in D.images:D.images[name].name='old_'+name # a base file may carry a sheet of the same name
    im=SHEET[name]=D.images.new(name,SZ,SZ,alpha=False);im.colorspace_settings.name=cs;o=np.ones((SZ,SZ,4),np.float32);o[:,:,:3]=np.clip(a,0,1);im.pixels.foreach_set(o.ravel());im.filepath_raw=W+'/'+name+'.png';im.file_format='PNG';im.save()
save(NAME+'_basecolor',srgb(col),'sRGB');save(NAME+'_nrm',nor,'Non-Color');save(NAME+'_orm',np.dstack([ao,ro,me]),'Non-Color')
if gl is not None:save(NAME+'_glow',srgb(gl),'sRGB')
for o in list(D.objects):
    if o not in low:D.objects.remove(o,do_unlink=True)
for k in list(img.values()):D.images.remove(k)
t=mat.node_tree;t.nodes.remove(node);b=bsdf(mat);L=t.links.new
def tex(n,cs):x=t.nodes.new('ShaderNodeTexImage');x.image=SHEET[NAME+n];x.image.colorspace_settings.name=cs;return x.outputs[0]
L(tex('_basecolor','sRGB'),b.inputs['Base Color']);sp=t.nodes.new('ShaderNodeSeparateColor');L(tex('_orm','Non-Color'),sp.inputs[0]);L(sp.outputs['Green'],b.inputs['Roughness']);L(sp.outputs['Blue'],b.inputs['Metallic']);nm=t.nodes.new('ShaderNodeNormalMap');L(tex('_nrm','Non-Color'),nm.inputs['Color']);L(nm.outputs[0],b.inputs['Normal']);mat.use_backface_culling=False
if gl is not None:L(tex('_glow','sRGB'),b.inputs['Emission Color']);b.inputs['Emission Strength'].default_value=2.
for o in low:o.hide_render=False;o.select_set(False)
D.orphans_purge(do_recursive=True);bpy.ops.wm.save_as_mainfile(filepath=W+'/2_painted.blend');log('saved')
```

```python file=rig/skeleton.py
# skeleton.py: the one skeleton every character shares, its skin weights, and the joining into game meshes.
# Same bone names for everybody, so every movement in moves.py works for everybody.
import bpy,bmesh,json,numpy as np
from mathutils import Vector,Matrix
from mathutils.kdtree import KDTree
from parts import *
FWD=(0,-1,0);BACK=(0,1,0);UP=(0,0,1);SIDES=(('Left',1),('Right',-1));FN=['Index','Middle','Ring','Little']
def seg(p,a,b):a=np.array(a,float);b=np.array(b,float);d=b-a;t=np.clip((p-a)@d/(d@d),0,1);return np.linalg.norm(p-a-t[:,None]*d,axis=1),t
def along(p,pts,names,soft=.22):
    """smooth weights down a chain of bones; also returns how far down (0..number of bones) each point is"""
    pts=[np.array(q,float) for q in pts];best=np.full(len(p),9e9);u=np.zeros(len(p))
    for i in range(len(pts)-1):d,t=seg(p,pts[i],pts[i+1]);k=d<best;best=np.where(k,d,best);u=np.where(k,i+t,u)
    w=[]
    for i in range(len(names)):lo=ss(i-soft,i+soft,u) if i else np.ones(len(p));h=1-ss(i+1-soft,i+1+soft,u) if i<len(names)-1 else np.ones(len(p));w.append(lo*h)
    return dict(zip(names,w)),u
def setw(o,w):
    """w: {bone: number per point}. Keeps the 4 strongest, sums to 1"""
    n=list(w);M=np.stack([np.broadcast_to(np.asarray(w[k],float),(len(o.data.vertices),)) for k in n],1);M=np.clip(M,0,None);assert np.isfinite(M).all(),o.name+' weights broken'
    if M.shape[1]>4:cut_=np.sort(M,1)[:,-4][:,None];M=np.where(M>=cut_,M,0);r=np.argsort(np.argsort(-M,1,kind='stable'),1,kind='stable');M=np.where(r<4,M,0)
    M[M<.004]=0;t=M.sum(1);assert (t>0).all(),(o.name,'points without weight',int((t<=0).sum()));M/=t[:,None];o.vertex_groups.clear()
    for j,k in enumerate(n):
        i=np.nonzero(M[:,j])[0]
        if len(i):
            g=o.vertex_groups.new(name=k)
            for q in i:g.add([int(q)],float(M[q,j]),'REPLACE')
def getw(o):
    n=[g.name for g in o.vertex_groups];M=np.zeros((len(o.data.vertices),len(n)))
    for v in o.data.vertices:
        for g in v.groups:M[v.index,g.group]=g.weight
    return n,M
class Rig:
    """J = joints (metres, facing -Y, left is +X), see README. Build bones, add your own with bone()/chain(), then create()"""
    def __init__(s,name,J,hold='none',**info):
        s.name=name;s.J=J;s.B={};s.CH={};s.info=dict(name=name,J={k:(np.asarray(v).tolist() if not isinstance(v,(dict,str)) else v) for k,v in J.items()},hold=hold,chains=[],props={},**info);b=s.bone
        sp=[tuple(p) for p in J['spine']];b('Root',None,(0,0,0),(0,-.15,0),UP,False);par='Root'
        for i,n in enumerate(('Hips','Spine','Chest','UpperChest','Neck','Head')):b(n,par,sp[i],sp[i+1]);par=n
        if J.get('hairTop'):b('HairTop','Head',*J['hairTop'],BACK)
        for side,x in SIDES:
            m=lambda p:(p[0]*x,p[1],p[2]);aF,aS,pN=(np.array(J[k],float) for k in('aF','aS','pN'));WR=np.array(J['WR'],float);E=np.array(J['EYE'],float);h=float(np.linalg.norm(np.subtract(J['fingers'][1][1],J['fingers'][1][0])))/.075 if J.get('fingers') else 1.
            b(side+'Eye','Head',m(E),m(E+[0,-.05,0]),UP)
            if J.get('ear'):b(side+'Ear','Head',m(J['ear'][0]),m(J['ear'][1]),FWD)
            b(side+'Shoulder','UpperChest',m(J['CL']),m(J['SH']));b(side+'UpperArm',side+'Shoulder',m(J['SH']),m(J['EL']));b(side+'LowerArm',side+'UpperArm',m(J['EL']),m(WR));b(side+'Hand',side+'LowerArm',m(WR),m(WR+aF*.05*h),m(pN))
            for f,q in zip(FN,J.get('fingers',[])):
                q=[m(p) for p in q];par=side+f+'Metacarpal';b(par,side+'Hand',q[0],q[1],m(pN))
                for k,(a,c) in enumerate(zip(q[1:-1],q[2:])):n=side+f+['Proximal','Intermediate','Distal'][k];b(n,par,a,c,m(pN));par=n
            if J.get('thumb'):
                T=[m(p) for p in J['thumb']];tz=np.array(m(pN))*.45+np.array(m(-aS))*.9;par=side+'Hand'
                for k,n in enumerate(('ThumbMetacarpal','ThumbProximal','ThumbDistal')):b(side+n,par,T[k],T[k+1],tz);par=side+n
            pc=np.array(J.get('palm',WR+aF*.066*h+pN*.024*h),float);b(side+'HandProp',side+'Hand',m(pc),m(pc+aS*.08),m(pN),False)
            b(side+'UpperLeg','Hips',m(J['HP']),m(J['KN']),BACK);b(side+'LowerLeg',side+'UpperLeg',m(J['KN']),m(J['AN']),BACK);b(side+'Foot',side+'LowerLeg',m(J['AN']),m(J['ball']),UP);b(side+'Toes',side+'Foot',m(J['ball']),m(J['toeEnd']),UP)
        if J.get('tail'):
            par='Hips';t=J['tail'];n=len(t)-1
            for i in range(n):b('Tail%d'%(i+1),par,t[i],t[i+1],UP if i<n/2 else FWD);par='Tail%d'%(i+1)
            s.follow(['Tail%d'%(i+1) for i in range(n)],150,2,5,.35)
        if J.get('hairTop'):s.follow(['HairTop'],420,0,9,.5)
        if J.get('ear') and J.get('soft_ears',True):s.follow(['LeftEar'],900,0,12,.3);s.follow(['RightEar'],900,0,12,.3)
    def bone(s,n,par,a,b,z=FWD,deform=True):s.B[n]=(par,Vector(a),Vector(b),Vector([float(q) for q in z]),deform)
    def follow(s,names,stiff,grav,drag,wind=1,rad=0,box=None):
        """these bones hang and swing. stiff: pull back to the rest place (cloth 16 to 55, hair 100 to 400). rad: thickness, 0 = may pass through legs.
        box: keeps it on its own side of the body, place in the rest pose, k = 0 at the root and 1 at the tip:
        dict(bone='Hips', x=[lo,lo_grow,hi,hi_grow], y=[lo,lo_grow,hi,hi_grow]) with None where free"""
        s.info['chains']=[c for c in s.info['chains'] if c['n']!=names]+[dict(n=names,k=stiff,g=grav,d=drag,w=wind,r=rad,box=box)]
    def chain(s,n,par,pts,z=BACK,**f):
        """hanging cloth, hair, beads: bones n1, n2.. through pts. Give stiff, grav, drag, wind, rad, box to make it swing"""
        s.CH[n]=[Vector(p) for p in pts];ns=[]
        for i in range(len(pts)-1):s.bone(n+str(i+1),par,pts[i],pts[i+1],z);par=n+str(i+1);ns.append(par)
        if f:s.follow(ns,f.get('stiff',30),f.get('grav',8),f.get('drag',4),f.get('wind',.6),f.get('rad',.01),f.get('box'))
        return ns
    def create(s):
        ar=D.armatures.new(s.name+'Skeleton');arm=link(D.objects.new(s.name,ar));act(arm);bpy.ops.object.mode_set(mode='EDIT')
        for n,(p,a,b,z,d) in s.B.items():
            assert (b-a).length>1e-4,n+' has no length';e=ar.edit_bones.new(n);e.head=a;e.tail=b;e.align_roll(z);e.use_deform=d
            if p:e.parent=ar.edit_bones[p];e.use_connect=(e.parent.tail-e.head).length<1e-5 and n!='Hips'
        bpy.ops.object.mode_set(mode='OBJECT');ar.display_type='STICK';s.arm=arm;s.ar=ar;log('bones',len(ar.bones));return arm
    # ------------------------------------------------ skin weights, one rule per kind of part
    def heat(s,o,bones):
        """Blender's own weights with only the named bones allowed. Needs one closed, clean skin"""
        for b in s.ar.bones:b.use_deform=b.name in bones
        o.vertex_groups.clear();act(o,[s.arm]);C.view_layer.objects.active=s.arm;bpy.ops.object.parent_set(type='ARMATURE_AUTO');n,M=getw(o)
        for m in list(o.modifiers):o.modifiers.remove(m)
        o.parent=None
        for b in s.ar.bones:b.use_deform=s.B[b.name][4]
        log('heat',o.name,'points without weight',int((M.sum(1)<.01).sum()));return {k:M[:,i] for i,k in enumerate(n)}
    CORE=['Hips','Spine','Chest','UpperChest','Neck']+[a+k for a in('Left','Right') for k in('Shoulder','UpperArm','LowerArm','UpperLeg','LowerLeg')]
    def skin(s,o,bones=None):
        w=s.heat(o,bones or s.CORE);t=np.sum(list(w.values()),0);w['Hips']=np.where(t<.02,1,w.get('Hips',0*t));setw(o,w)
    def hands(s,o):
        """the skin of both hands: palm and finger bones, each side on its own"""
        p=co(o);W2={}
        for a,x in SIDES:
            hb=[b for b in s.B if b.startswith(a) and any(k in b for k in('Metacarpal','Proximal','Intermediate','Distal'))]+[a+'LowerArm',a+'Hand'];w=s.heat(o,hb)
            for k,v in w.items():W2[k]=np.where(p[:,0]*x>0,v,0)
        setw(o,W2)
    def feet(s,o):
        p=co(o);J=s.J;w={};L=float(np.linalg.norm(np.subtract(J['ball'],J['AN'])[:2]))
        for a,x in SIDES:
            on=p[:,0]*x>0;d=np.subtract(J['ball'],J['AN'])*[1,1,0];d=d/np.linalg.norm(d);f=(p-np.array(J['AN'])*[x,1,1])@(d*[x,1,1]);toe=ss(L*.82,L*1.14,f);up=ss(J['AN'][2]*.79,J['AN'][2]*1.32,p[:,2]);w[a+'Toes']=on*toe;w[a+'Foot']=on*(1-toe)*(1-up);w[a+'LowerLeg']=on*(1-toe)*up
        setw(o,w)
    def legrule(s,p,cloth=1,knee=None,top=None,mid=.028):
        """trousers, dhoti, skirts: hips to thighs to shins, left and right blended down the middle"""
        J=s.J;hz,kz=J['HP'][2],J['KN'][2];k=(hz-J['AN'][2])/.56;a,b=knee or(kz+.08*k,kz-.04*k);t0,t1=top or(hz+.08*k,hz-.07*k);sd=ss(-mid,mid,p[:,0]);leg=ss(t0,t1,p[:,2]);low=cloth*ss(a,b,p[:,2])
        return {'Hips':1-leg,'LeftUpperLeg':leg*sd*(1-low),'RightUpperLeg':leg*(1-sd)*(1-low),'LeftLowerLeg':leg*sd*low,'RightLowerLeg':leg*(1-sd)*low}
    def legs(s,o,**k):setw(o,s.legrule(co(o),**k))
    def rigid(s,o,bone):
        """the whole part follows one bone. '*Hand' means the Left or Right bone, by side"""
        p=co(o)
        if bone[0]=='*':setw(o,{'Left'+bone[1:]:(p[:,0]>0)*1.,'Right'+bone[1:]:(p[:,0]<=0)*1.})
        else:setw(o,{bone:np.ones(len(p))})
    def near(s,o,body,bones=None,k=6,apply=True,pts=None):
        """borrow the weights of the skin underneath: armour, straps, tight cloth"""
        n,M=getw(body);q=co(body);kd=KDTree(len(q));[kd.insert(v,i) for i,v in enumerate(q)];kd.balance();p=co(o) if pts is None else pts;W_=np.zeros((len(p),len(n)))
        if bones:M=M*np.array([b in bones for b in n])[None]
        for i,v in enumerate(p):
            for c,j,d in kd.find_n(v,k):W_[i]+=M[j]/(d+.004)
        t=W_.sum(1)
        for i in np.nonzero(t<1e-6)[0]: # nothing allowed close by: take the nearest point that has a weight
            j=min(np.nonzero(M.sum(1)>1e-3)[0],key=lambda j:((q[j]-p[i])**2).sum());W_[i]=M[j]
        W_/=W_.sum(1)[:,None];w={b:W_[:,j] for j,b in enumerate(n) if W_[:,j].max()>0}
        if apply:setw(o,w)
        return w
    def locks(s,o,body,rule=None):
        """fur strips: each lock moves in one piece with its root. rule(root, tag) -> bone name, or None to follow the skin"""
        kd=[(a,r,t) for a,r,t in json.loads(o['locks'])['kind']];p=co(o);roots=np.array([p[a:a+3].mean(0) for a,r,t in kd]);r=s.near(o,body,apply=False,pts=roots);w={k:np.zeros(len(p)) for k in r}
        for j,(a,n,t) in enumerate(kd):
            i=slice(a,a+n*3+1);b=rule(roots[j],t) if rule else None
            if b:w.setdefault(b,np.zeros(len(p)))[i]=1
            else:
                for k in r:w[k][i]=r[k][j]
        setw(o,w)
    def hang(s,o,chains,base,reach=.045,longer=.1):
        """cloth with hanging ends: each loose piece longer than `longer` goes to the chain it lies closest to (within reach), the rest follows base ({bone: share} or a function of the points)"""
        lab,cnt=pieces(o);p=co(o);w=base(p) if callable(base) else {b:np.full(len(p),float(v)) for b,v in base.items()};w={a:np.array(b,float) for a,b in w.items()}
        for i in range(len(cnt)):
            on=lab==i;q=p[on];ds=[(np.min([seg(q,s.CH[n][j],s.CH[n][j+1])[0] for j in range(len(s.CH[n])-1)],0).mean(),n) for n in chains];d,n=min(ds)
            if d<reach and (q.max(0)-q.min(0))[2]>longer:
                nb=[n+str(j+1) for j in range(len(s.CH[n])-1)];cw,u=along(q,s.CH[n],nb,.35);root=ss(0,.35,u)
                for a in w:w[a][on]*=1-root
                for a,b in cw.items():w.setdefault(a,np.zeros(len(p)));w[a][on]+=b*root
                log(o.name,'piece',i,'hangs on',n,round(float(d),3))
        setw(o,w)
    def cape(s,o,cols,base,soft=.35):
        """one wide cloth (cape, sari end, coat tail) on several chains side by side: points blend between the nearest two"""
        p=co(o);W_={};D_=[]
        for n in cols:
            pts=s.CH[n];d=np.min([seg(p,pts[j],pts[j+1])[0] for j in range(len(pts)-1)],0);D_.append(1/(d+.01)**3);w,u=along(p,pts,[n+str(j+1) for j in range(len(pts)-1)],soft);W_[n]=(w,ss(0,.4,u))
        D_=np.array(D_);D_/=D_.sum(0);b=base(p) if callable(base) else {a:np.full(len(p),float(v)) for a,v in base.items()};root=sum(D_[i]*W_[n][1] for i,n in enumerate(cols));t={a:v*(1-root) for a,v in b.items()}
        for i,n in enumerate(cols):
            for a,v in W_[n][0].items():t[a]=t.get(a,0)+v*D_[i]*W_[n][1]
        setw(o,t)
    # ------------------------------------------------ joining
    def merge(s,objs,part):
        """join light parts into <Name>_<part>: Body (everything without face shapes) or Face (parts with face shapes)"""
        o=join([q if hasattr(q,'data') else D.objects[q] for q in objs],s.name+'_'+part)
        for a in list(o.data.attributes):
            if a.name in('swatch','lip','mouth'):o.data.attributes.remove(a)
        for k in list(o.keys()):
            if k in('src','uv','gain','front','ray','shade','locks','swatches'):del o[k]
        o.parent=s.arm;m=o.modifiers.new('Skeleton','ARMATURE');m.object=s.arm;return o
    def prop(s,o,part,bone,middle,up):
        """a thing held in the hand, its own mesh. middle: centre of the grip, up: direction of the handle on the thumb side, both where the part stands now"""
        o=o if hasattr(o,'data') else D.objects[o];o.name=o.data.name=s.name+'_'+part;R=Vector(up).normalized().rotation_difference(Vector((0,0,1))).to_matrix();a=(co(o)-np.array(middle))@np.array(R).T;put(o,a);o.vertex_groups.clear();o.parent=s.arm;o.parent_type='BONE';o.parent_bone=bone;L=s.ar.bones[bone].length;o.matrix_parent_inverse=Matrix.Translation((0,-L,0));o.matrix_basis=Matrix.Rotation(-np.pi/2,4,'X');s.info['props'][part]=bone
        for k in list(o.keys()):
            if k in('src','uv','gain','front','ray','shade','locks','swatches'):del o[k]
        return o
    def finish(s,path):
        """checks every mesh, stores what the movements need to know, saves"""
        ok=True
        for o in[q for q in D.objects if q.type=='MESH']:
            if o.data.shape_keys:
                o.active_shape_key_index=0
                for k in o.data.shape_keys.key_blocks:k.value=0
            assert o.name.startswith(s.name+'_'),o.name+' was not merged, made a prop or removed'
            bad=o.data.validate(verbose=False);o.data.update();smooth(o);t='tris %d points %d shapes %d'%(tris(o),len(o.data.vertices),len(o.data.shape_keys.key_blocks)-1 if o.data.shape_keys else 0)
            if o.vertex_groups:
                n,M=getw(o);un=int((M.sum(1)<.99).sum());mx=int((M>0).sum(1).max());no=[g for g in n if g not in s.ar.bones];ok&=un==0 and mx<=4 and not no;t+=' unweighted %d most bones %d no bone for %s'%(un,mx,no)
            log('CHECK',o.name,t,'repaired' if bad else 'sound')
        s.arm['info']=json.dumps(s.info);log('RESULT','weights good' if ok else 'WEIGHTS WRONG','total tris',sum(tris(q) for q in D.objects if q.type=='MESH'));C.view_layer.update();bpy.ops.wm.save_as_mainfile(filepath=path);return ok
```

```python file=rig/pose.py
# pose.py: posing any character with numbers. All places are written in Dhira's size and are fitted to the body at hand.
# Angles in degrees. Pitch + leans forward (legs: + swings back), yaw + turns to its left, roll + leans to its left.
import bpy,math,json,numpy as np
from mathutils import Vector,Matrix,Quaternion
R3=lambda ax,d:Matrix.Rotation(math.radians(d),3,ax)
DH=dict(SH=(.142,.008,.985),EL=(.292,.026,.79),WR=(.424,-.012,.602),HP=(.066,.004,.655),KN=(.092,-.02,.375),AN=(.106,.022,.095),head=1.115,top=1.46) # Dhira, the ruler for every movement
def find():
    """the character in this file: armature object, stored facts, meshes"""
    a=next(o for o in bpy.data.objects if o.type=='ARMATURE' and 'info' in o);return a,json.loads(a['info'])
class Pose:
    def __init__(s,arm=None):
        s.arm,s.info=find() if arm is None else (arm,json.loads(arm['info']));N=s.arm.name;s.b=s.arm.data.bones;s.rest={b.name:b.matrix_local.copy() for b in s.b};s.par={b.name:b.parent.name if b.parent else None for b in s.b}
        s.order=[b.name for b in s.b];s.len={b.name:b.length for b in s.b};s.sole={};s.last={};s.curl_={};s.reset();D=bpy.data.objects;s.body=D.get(N+'_Body');s.facemesh=D.get(N+'_Face')
        J=s.info['J'];d=lambda a,b,q:math.dist(q[a],q[b]);s.kl=(d('HP','KN',J)+d('KN','AN',J))/(d('HP','KN',DH)+d('KN','AN',DH));s.ka=(d('SH','EL',J)+d('EL','WR',J))/(d('SH','EL',DH)+d('EL','WR',DH))
        s.J=J;s.out=s.info.get('arm_out',0.);s.wide=s.info.get('stance',1.);s.ktorso=(J['SH'][2]-J['HP'][2])/(DH['SH'][2]-DH['HP'][2])
        for d in(('Left','Right') if s.body else ()): # the skin under each foot, to keep it exactly on the floor
            g={x.index:x.name for x in s.body.vertex_groups};lim=J['AN'][2]*1.05;q=[(v.co,max(v.groups,key=lambda k:k.weight)) for v in s.body.data.vertices if v.groups and v.co.z<lim]
            s.sole[d]=[np.array([list(c-s.rest[d+n].to_translation()) for c,w in q if g[w.group]==d+n and w.weight>.5]) for n in('Foot','Toes')]
            assert all(len(x) for x in s.sole[d]),d+' foot has no skin on its Foot or Toes bone'
    # ---- Dhira's places -> this body
    def fh(s,side,p):
        """hand place: same direction and stretch from the shoulder as Dhira's"""
        x=1 if side=='Left' else -1;S=Vector((s.J['SH'][0]*x,*s.J['SH'][1:]));d=(Vector(p)-Vector((DH['SH'][0]*x,*DH['SH'][1:])))*s.ka;q=S+d;low=max(0,min(1,(S.z-q.z)/(.35*s.ka)));q.x+=x*s.out*low;return q
    def ff(s,side,p):
        """ankle place"""
        x=1 if side=='Left' else -1;return Vector((x*s.J['AN'][0]*s.wide+(p[0]-x*DH['AN'][0])*s.kl,s.J['AN'][1]+(p[1]-DH['AN'][1])*s.kl,s.J['AN'][2]+(p[2]-DH['AN'][2])*s.kl))
    def hips(s,x,y,z):s.loc['Hips']=(x*s.kl,y*s.kl,z*s.kl);s.M={}
    def reset(s):s.rot={};s.loc={};s.fixed={};s.M={};s.keys={};s.curl_={}
    def has(s,n):return n in s.rest
    # rot[bone]=(pitch,yaw,roll) in body axes, carried by the parent
    def turn(s,n,pitch=0,yaw=0,roll=0):
        if n in s.rest:s.rot[n]=(pitch,yaw,roll);s.M={}
    def carry(s,n):p=s.par[n];return s.mat(p)@s.rest[p].inverted()@s.rest[n] if p else s.rest[n].copy()
    def mat(s,n):
        if n in s.M:return s.M[n]
        m=s.carry(n);pos=m.to_translation()+Vector(s.loc.get(n,(0,0,0)))
        if n in s.fixed:q=s.fixed[n]
        else:
            q=m.to_3x3()
            if n in s.rot:p,y,r=s.rot[n];par=s.par[n];F=(s.mat(par).to_3x3()@s.rest[par].to_3x3().inverted()) if par else Matrix.Identity(3);q=F@R3('Z',y)@R3('Y',r)@R3('X',p)@F.inverted()@q
            if n in s.curl_:q=q@R3('Y',s.curl_[n][2])@R3('Z',s.curl_[n][1])@R3('X',s.curl_[n][0])
        s.M[n]=Matrix.Translation(pos)@q.to_4x4();return s.M[n]
    def curl(s,n,x,z=0,y=0): # in the bone's own axes: x bends the joint
        if n in s.rest:s.curl_[n]=(x,z,y);s.M={}
    def head(s,n):return s.mat(n).to_translation()
    def frame(s,y,z):y=Vector(y).normalized();z=Vector(z);z=(z-y*z.dot(y)).normalized();x=y.cross(z);return Matrix((x,y,z)).transposed()
    def limb(s,up,lo,target,pole):
        """two-bone reach: the end of `lo` goes to target, the joint points towards pole"""
        S=s.carry(up).to_translation();T=Vector(target);a,b=s.len[up],s.len[lo];d=T-S;L=min(max(d.length,abs(a-b)+1e-4),(a+b)*.9995);d.normalize();c=(a*a+L*L-b*b)/(2*a*L);h=math.sqrt(max(0,1-c*c));p=Vector(pole);p=(p-d*p.dot(d)).normalized();yu=d*c+p*h;K=S+yu*a;yl=(S+d*L-K).normalized();x=yu.cross(yl)
        if x.length<1e-4:x=p.cross(d)
        x.normalize();s.fixed[up]=Matrix((x,yu,x.cross(yu))).transposed();s.fixed[lo]=Matrix((x,yl,x.cross(yl))).transposed();s.M={}
    def aim(s,n,y,z):s.fixed[n]=s.frame(y,z);s.M={}
    def foot(s,side,ankle,pitch=0,yaw=0,roll=0,toes=0,knee=None,plant=False,raw=False):
        """ankle place in Dhira's size (raw=True: real metres); pitch + points the toes down"""
        F=R3('Z',yaw)@R3('Y',roll)@R3('X',pitch);T=R3('Z',yaw)@R3('Y',roll)@R3('X',pitch-toes);ankle=Vector(ankle) if raw else s.ff(side,ankle)
        if s.sole:
            A,b=s.sole[side];low=min((A@np.array(F).T)[:,2].min(),(F@(s.rest[side+'Toes'].to_translation()-s.rest[side+'Foot'].to_translation())).z+(b@np.array(T).T)[:,2].min())+ankle.z
            if low<0 or plant:ankle.z-=low
        k=Vector(knee) if knee else R3('Z',yaw)@Vector((.12 if side=='Left' else -.12,-1,0));s.limb(side+'UpperLeg',side+'LowerLeg',ankle,k);s.fixed[side+'Foot']=F@s.rest[side+'Foot'].to_3x3();s.fixed[side+'Toes']=T@s.rest[side+'Toes'].to_3x3();s.M={}
    def hand(s,side,wrist,fingers,palm,elbow,raw=False):s.limb(side+'UpperArm',side+'LowerArm',Vector(wrist) if raw else s.fh(side,wrist),elbow);s.aim(side+'Hand',fingers,palm)
    def grip(s,side,centre,axis,palm,elbow,raw=False):
        """close the hand round a bar: centre of the grip, bar direction (towards the thumb side), way the palm faces"""
        a=Vector(axis).normalized();P=Vector(palm);P=(P-a*P.dot(a)).normalized();h=side+'Hand';r=s.rest[h].inverted()@s.rest[side+'HandProp'];off=r.to_translation();ax=(r.to_3x3()@Vector((0,1,0)));sx=1 if ax.x>0 else -1;x=a*sx;y=P.cross(x);q=Matrix((x,y,P)).transposed();s.fixed[h]=q
        c=Vector(centre) if raw else s.fh(side,Vector(centre));s.limb(side+'UpperArm',side+'LowerArm',c-q@off,elbow);s.M={};s.fist(side,1)
    FN=('Index','Middle','Ring','Little')
    def fist(s,side,k=1,spread=0,thumb=None):
        """0 open flat, 1 closed round a bar, 1.25 tight fist"""
        t=k if thumb is None else thumb
        for i,f in enumerate(s.FN):e=i*4*k;s.curl(side+f+'Metacarpal',(0,1,6,10)[i]*k);sp=(1.5-i)*spread*(1 if side=='Left' else -1);s.curl(side+f+'Proximal',62*k+e*.6-6*(1-k),sp);s.curl(side+f+'Intermediate',82*k-8*(1-k));s.curl(side+f+'Distal',52*k-10*(1-k))
        s.curl(side+'ThumbMetacarpal',22*t,0,0);s.curl(side+'ThumbProximal',34*t);s.curl(side+'ThumbDistal',44*t)
    def face(s,**k):s.keys.update(k)
    def tail(s,bend=0,sway=0,wave=0,ph=0,lift=0):
        n=sum(b.startswith('Tail') for b in s.rest)
        for i in range(n):f=(i+1)/n;j=i*10/n;s.curl('Tail%d'%(i+1),(bend*(.4+.6*f)+(lift if i<2 else 0)+wave*.6*math.sin(ph-j*.65))*10/n,(sway*(.4+.6*f)+wave*math.cos(ph-j*.6)*(.4+.8*f))*10/n)
    def write(s,frame=None):
        """send the pose to Blender (and key it)"""
        for n in s.order:
            m=s.mat(n);bm=s.carry(n).inverted()@m;pb=s.arm.pose.bones[n];l,q,_=bm.decompose();pb.rotation_mode='QUATERNION';q=q if frame is None or q.dot(s.last.get(n,q))>=0 else -q;s.last[n]=q.copy();pb.rotation_quaternion=q;mv=n in('Root','Hips') or n in s.loc
            if mv:pb.location=l
            if frame is not None:
                pb.keyframe_insert('rotation_quaternion',frame=frame)
                if mv:pb.keyframe_insert('location',frame=frame)
        if s.facemesh and s.facemesh.data.shape_keys:
            for k in s.facemesh.data.shape_keys.key_blocks[1:]:
                k.value=s.keys.get(k.name,0)
                if frame is not None:k.keyframe_insert('value',frame=frame)
```

```python file=rig/moves.py
# moves.py: the shared movements. Blender -b <work>/3_rigged.blend -P moves.py -- <work folder> <clip> [extra moves file]
# All numbers are in Dhira's size; pose.py fits them to the body. A character's own movements go in its src/moves_extra.py, which can use everything here.
import bpy,sys,os,math,json,numpy as np
sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from pose import *
A=sys.argv[sys.argv.index('--')+1:];W=A[0];ONLY=A[1] if len(A)>1 else None
P=Pose();arm=P.arm;face=P.facemesh;INFO=P.info;HOLD=INFO.get('hold','none');FPS=30;scene=bpy.context.scene;scene.render.fps=FPS;sin,cos,pi=math.sin,math.cos,math.pi;SLOW=INFO.get('tempo',max(.7,P.kl)**.5) # bigger bodies move slower
def ease(t):t=max(0,min(1,t));return t*t*(3-2*t)
def cyc(keys,t):
    """smooth looped curve through (phase, values)"""
    n=len(keys);k=[(a,np.array(b,float)) for a,b in keys];t%=1;i=max([j for j in range(n) if k[j][0]<=t],default=n-1);g=lambda j:(k[j%n][0]+j//n,k[j%n][1]);T=t if k[i][0]<=t else t+1
    (t0,a),(t1,b),(t2,c),(t3,d)=g(i-1),g(i),g(i+1),g(i+2);h=t2-t1;u=(T-t1)/h;m1=(c-a)/(t2-t0)*h;m2=(d-b)/(t3-t1)*h;return (2*u**3-3*u*u+1)*b+(u**3-2*u*u+u)*m1+(-2*u**3+3*u*u)*c+(u**3-u*u)*m2
def keyed(keys,f):
    """one-off curve through (frame, dict); values keep going smoothly, flat at the ends"""
    out={}
    for n in keys[0][1]:
        ks=[k for k in keys if n in k[1]];F=[k[0] for k in ks];v=[np.array(k[1][n],float) for k in ks]
        if len(F)==1:out[n]=v[0];continue
        i=max([j for j in range(len(F)) if F[j]<=f],default=0);i=min(i,len(F)-2);u=max(0,min(1,(f-F[i])/(F[i+1]-F[i])));h=F[i+1]-F[i];b,c=v[i],v[i+1]
        def slope(j):
            if j in(0,len(F)-1):return 0*b
            l,r=(v[j]-v[j-1])/(F[j]-F[j-1]),(v[j+1]-v[j])/(F[j+1]-F[j]);return np.where(l*r>0,2*l*r/(l+r+1e-12*np.sign(l+r+1e-30)),0)
        m1,m2=slope(i)*h,slope(i+1)*h;out[n]=(2*u**3-3*u*u+1)*b+(u**3-2*u*u+u)*m1+(-2*u**3+3*u*u)*c+(u**3-u*u)*m2
    return out
def full(keys):
    """a key holds whatever it leaves out; a key marked free=1 leaves those values to flow past it"""
    r=[];last={}
    for f,d in keys:
        if d.get('free'):r.append((f,{k:v for k,v in d.items() if k!='free'}));last.update(r[-1][1]);continue
        last={**last,**d};r.append((f,dict(last)))
    return r
# ---------------------------------------------------------------- cloth, tail and hair that follow with weight
class Chain:
    def __init__(s,c):s.n=c['n'];s.k=c['k'];s.g=c['g'];s.drag=c['d'];s.wind=c['w'];s.rad=c['r'];s.box=c['box'];s.p=None
    def target(s):
        q=[P.carry(s.n[0]).to_translation()]
        for n in s.n:m=P.mat(n);q.append(m@Vector((0,P.len[n],0)))
        return q
    def step(s,dt,wind,solids):
        T=s.target()
        if s.p is None:s.p=[v.copy() for v in T];s.v=[Vector() for _ in T];s.T=[v.copy() for v in T]
        h=dt/4
        for q in range(4):
            R=[a.lerp(b,(q+1)/4) for a,b in zip(s.T,T)];s.p[0]=R[0].copy()
            for i in range(1,len(s.p)):
                a=Vector((0,0,-s.g))+(wind*s.wind-s.v[i])*s.drag+(R[i]-s.p[i])*s.k;s.v[i]+=a*h;old=s.p[i].copy();x=old+s.v[i]*h;d=x-s.p[i-1];x=s.p[i-1]+d*(P.len[s.n[i-1]]/max(d.length,1e-6))
                if s.rad:
                    for a0,b0,r in solids:
                        ab=b0-a0;t=max(0,min(1,(x-a0).dot(ab)/ab.dot(ab)));c=a0+ab*t;e=x-c
                        if e.length<r+s.rad:x=c+e.normalized()*(r+s.rad)
                if s.box:
                    m=P.mat(s.box['bone'])@P.rest[s.box['bone']].inverted();r=m.inverted()@x;k=i/(len(s.p)-1)
                    for j,ax in enumerate('xyz'):
                        l=s.box.get(ax)
                        if l:
                            if l[0] is not None:r[j]=max(r[j],l[0]+l[1]*k)
                            if l[2] is not None:r[j]=min(r[j],l[2]+l[3]*k)
                    x=m@r
                s.p[i]=x;s.v[i]=(x-old)/h*.995
        s.T=T
    def apply(s):
        for i,n in enumerate(s.n):m=P.carry(n).to_3x3();y=(m@Vector((0,1,0))).normalized();d=(s.p[i+1]-P.carry(n).to_translation()).normalized();P.fixed[n]=y.rotation_difference(d).to_matrix()@m;P.M={}
SOL=INFO.get('solids') or {k:v*P.kl for k,v in dict(LeftUpperLeg=.074,RightUpperLeg=.074,LeftLowerLeg=.055,RightLowerLeg=.055,Chest=.085,Spine=.088,Hips=.09).items()}
def solids():
    s=[]
    for n,r in SOL.items():m=P.mat(n);s.append((m.to_translation(),m@Vector((0,P.len[n],0)),r))
    return s
CLIPS={};LOOPS=set();PRE={}
def clip(name,frames,loop,speed=0,scale=True):
    """speed: how fast the ground moves under it, for the wind. frames are stretched for bigger bodies unless scale=False"""
    def deco(fn):N=max(2,int(round(frames*(SLOW if scale else 1))));CLIPS[name]=(N,loop,speed*P.kl/(SLOW if scale else 1),fn,frames);return fn
    return deco
def curves(a):return [f for l in a.layers for s in l.strips for b in s.channelbags for f in b.fcurves] if hasattr(a,'layers') else list(a.fcurves)
def make(name):
    N,loop,speed,fn,F0=CLIPS[name];act=bpy.data.actions.new(name);act.use_fake_user=True;arm.animation_data_create();arm.animation_data.action=act;todo=[(arm,act)]
    if face and face.data.shape_keys:sk=face.data.shape_keys;kact=bpy.data.actions.new(name+'_face');kact.use_fake_user=True;sk.animation_data_create();sk.animation_data.action=kact;todo.append((sk,kact))
    ch=[Chain(c) for c in INFO['chains']];P.last={};wind=Vector((0,speed,0));pre=N*3 if loop else 25
    for g in range(-pre,N+1):
        f=g%N if loop else max(0,g);P.reset();fn(f/N if loop else f*F0/N,f*F0/N);S=solids() # movements are written in their own frame count
        for c in ch:c.step(1/FPS,wind+Vector((.12*sin(g*.21),.10*sin(g*.13+1),0)),S)
        for c in ch:c.apply()
        if g>=0:P.write(g)
    for o,a in todo:
        if loop: # the last frame is exactly the first one
            for fc in curves(a):fc.keyframe_points[-1].co.y=fc.keyframe_points[0].co.y;fc.update()
        t=o.animation_data.nla_tracks.new();t.name=name;st=t.strips.new(name,0,a);st.name=name;t.mute=True;o.animation_data.action=None
    print('A',name,'frames',N,'loop' if loop else 'once',flush=True)
def blink(f,at):
    k=0
    for a in at:
        d=f-a
        if 0<=d<=7:k=max(k,[.55,1,1,.8,.5,.25,.08,0][int(d)])
    return dict(BlinkLeft=k,BlinkRight=k)
# ---------------------------------------------------------------- arms: what each hand does, by what it holds
X=lambda side:1 if side=='Left' else -1
def hang(side,sw=0,br=0,curl=.28):x=X(side);P.hand(side,((.262+.004*sw)*x,-.035-.006*br,.545),(.10*x,-.22,-1),(-.85*x,.45,0),(.5*x,.9,0));P.fist(side,curl+.04*br,3,curl*.7)
def swing(side,s):x=X(side);P.hand(side,((.245-.02*s)*x,-.03+.135*s,.555+.03*abs(s)),(-.05*x,-.35+.5*s,-1),(-x,.1,0),(.35*x,1,.1));P.fist(side,.45,2,.35)
def pump(side,s):x=X(side);P.hand(side,((.225-.055*(1-s)*.5)*x,-.115+.215*s,.655+.14*s*s-.10*s),(-.25*(1-s)*x,-1+.75*(s+1)*.5,.75-1.1*(s+1)*.5),(-x,.1,0),(.55*x,1,-.15));P.fist(side,1.05)
def carry_staff(c,axis,palm=(1,0,0),elbow=(-.5,.8,-.2)):P.grip('Right',c,axis,palm,elbow)
def hold_right(how,s=0,br=0):
    """right hand with what it carries. how: stand, walk, run. s: swing -1..1"""
    if HOLD in('staff','spear','cane'):
        if how=='stand':carry_staff((-.275,-.165,.775),(-.06,-.10,1),(.55,-.8,0),(-.7,.6,-.6))
        elif how=='walk' and HOLD=='cane':carry_staff((-.275,-.20+.05*s,.775),(-.05,-.10-.10*s,1),(.55,-.8,0),(-.7,.6,-.6))
        elif how=='walk':carry_staff((-.262,-.06-.07*s,.555),(-.04,-1,.16),(1,0,.12),(-.3,1,.1))
        else:carry_staff((-.285,.03-.10*s,.63+.02*abs(s)),(-.10,-1,.30),(1,-.05,.3),(-.45,1,.25))
    elif HOLD in('onehand','shield'): # club, mace, sword: carried low and forward
        if how=='stand':carry_staff((-.285,-.12,.60),(-.10,-.93,.36),(1,-.05,.1),(-.45,1,-.1))
        elif how=='walk':carry_staff((-.285,-.10-.06*s,.61),(-.10,-.85,.52),(1,-.05,.1),(-.45,1,-.1))
        else:carry_staff((-.27,-.10-.12*s,.72+.03*abs(s)),(-.15,-.45,.89),(1,-.1,.1),(-.5,1,-.1))
    elif how=='stand':hang('Right',s,br)
    elif how=='walk':swing('Right',-s)
    else:pump('Right',-s)
def hold_left(how,s=0,br=0):
    if HOLD=='bow':
        if how=='stand':P.grip('Left',(.265,-.13,.60),(.02,-.16,1),(-1,0,0),(.4,1,-.1))
        else:P.grip('Left',(.265,-.09+.05*s,.60),(.02,-.55,.83),(-1,0,0),(.4,1,-.1))
    elif HOLD=='shield':P.grip('Left',(.215,-.265+.015*s,.80 if how!='run' else .84),(-.55,-.25,.80),(-.35,.90,.15),(.8,.35,-.5))
    elif how=='stand':hang('Left',s,br)
    elif how=='walk':swing('Left',s)
    else:pump('Left',s)
# ---------------------------------------------------------------- standing and going
@clip('Idle',120,True)
def idle(t,f):
    a=2*pi*t;br=sin(a*2);sw=sin(a);lk=sin(a-.7);P.hips(.012+.007*sw,.006,-.016-.003*br);P.turn('Hips',0,-6,1.5*sw);P.turn('Spine',2+.6*br,4,-1.2*sw);P.turn('Chest',-1-1.6*br,5,-.6*sw);P.turn('UpperChest',-1.2*br)
    P.turn('Neck',2,6*lk,0);P.turn('Head',-2+1.2*sin(a*2-.8),11*lk,2.5*sin(a-.3));P.turn('LeftEye',0,6*sin(a-.4));P.turn('RightEye',0,6*sin(a-.4));P.foot('Left',(.135,-.05,.095),yaw=16);P.foot('Right',(-.115,.045,.095),yaw=-20)
    P.turn('LeftShoulder',0,0,-2*br);P.turn('RightShoulder',0,0,2*br);hold_right('stand',sw,br);hold_left('stand',sw,br);P.tail(4+5*sin(a),8*sin(a),5,a*2);P.face(**blink(f,(34,96)),Smile=INFO.get('smile',.12)+.08*sin(a)*(INFO.get('smile',.12)>0),Angry=INFO.get('angry',0))
ANK={s:P.rest[s+'Foot'].to_translation() for s in('Left','Right')};BALL={s:P.rest[s+'Toes'].to_translation()-ANK[s] for s in ANK};HEEL={s:Vector((0,max(P.sole[s][0][:,1]),min(P.sole[s][0][:,2]))) for s in ANK} if P.sole else {};PATH={}
def gait(t,G,side,x,yaw):
    """While the foot is down it rolls heel, flat, ball and travels back at one steady speed, so it cannot slide."""
    t%=1;T,V,y0,roll,air=G;V=V*P.kl;x=P.ff(side,(x,0,0)).x;Y0=P.ff(side,(0,y0,0)).y;an=P.J['AN'][2]
    def down(q):p=float(np.interp(q,[r[0] for r in roll],[r[1] for r in roll]));v=(HEEL if p<0 else BALL)[side];r=R3('X',p)@v;return Y0+V*q+v.y-r.y,an,p,max(p,0)
    def foot0(q):y,z,p,k=down(q);P.foot(side,(x,y,z),pitch=p,yaw=yaw,toes=k,plant=True,raw=True);return(y,P.head(side+'Foot').z,p,k)
    if t<=T:foot0(t);return
    if (side,V) not in PATH:PATH[side,V]=[(q,foot0(q)) for q in(0,T*.5,T*.9,T)]+[(q,(P.ff(side,(0,y,0)).y,an+(z-.095)*P.kl,p,k)) for q,(y,z,p,k) in air]
    y,z,p,k=cyc(PATH[side,V],t);P.foot(side,(x,y,z),pitch=p,yaw=yaw,toes=k,raw=True)
WALK=(.60,.80,-.205,[(0,-17),(.08,0),(.36,0),(.48,18),(.60,46)],[(.72,(.135,.205,42,12)),(.86,(-.10,.155,6,0)),(.95,(-.205,.125,-14,0))])
def walk_(t,f,stiff=1.,lift=0.):
    a=2*pi*t;P.hips(.017*cos(a-.9),0,-.030+.014*cos(2*a-2.2));P.turn('Hips',3,-8*cos(a)*stiff,-3.5*cos(a-.9)*stiff);P.turn('Spine',2,5*cos(a)*stiff,2*cos(a-.9)*stiff);P.turn('Chest',2,8*cos(a)*stiff,1.5*cos(a-.9)*stiff);P.turn('Neck',-2,-2*cos(a)*stiff,0);P.turn('Head',-4+1.5*cos(2*a),-3*cos(a)*stiff,0)
    gait(t,WALK,'Left',.072,5);gait(t+.5,WALK,'Right',-.072,-5);s=cos(a+.12);hold_left('walk',s);hold_right('walk',s);P.tail(6,10*sin(a),6,a);P.face(**blink(f,(20,)),Smile=INFO.get('smile',.15),Angry=INFO.get('angry',0))
@clip('Walk',30,True,1.1)
def walk(t,f):walk_(t,f)
RUN=(.20,2.4,-.215,[(0,-7),(.035,0),(.09,0),(.20,40)],[(.29,(.345,.235,64,10)),(.43,(.335,.40,86,0)),(.60,(.09,.42,62,0)),(.77,(-.21,.325,20,0)),(.91,(-.325,.180,-9,0))])
@clip('Run',20,True,3.4)
def run(t,f):
    a=2*pi*t;P.hips(.010*cos(a-.7),-.02,-.028-.030*cos(2*a-1.35));P.turn('Hips',10,-13*cos(a),-3*cos(a-.7));P.turn('Spine',7,8*cos(a),2*cos(a-.7));P.turn('Chest',6,13*cos(a),2*cos(a-.7));P.turn('Neck',-7,-4*cos(a),0);P.turn('Head',-13+2*cos(2*a),-4*cos(a),0)
    gait(t,RUN,'Left',.055,2);gait(t+.5,RUN,'Right',-.055,-2);s=cos(a+.1);hold_left('run',s);hold_right('run',s);P.tail(-6+4*sin(2*a),7*sin(a),9,a);P.face(Angry=max(.22,INFO.get('angry',0)))
def lift_feet(K,f,feet=(('Left','lf','lp','ly'),('Right','rf','rp','ry'))):
    """feet from keys; a foot that travels is lifted, never dragged"""
    k,a,b=keyed(K,f),keyed(K,f-.5),keyed(K,f+.5)
    for s,n,q,w in feet:d=np.hypot(*(b[n]-a[n])[:2]);P.foot(s,Vector(k[n])+Vector((0,0,min(.05,max(0,d-.002)*1.6))),pitch=float(k.get(q,0)),yaw=float(k.get(w,0)),toes=max(0,float(k.get(q,0))))
    return k
def stage(K,f):
    """the usual start of a keyed movement: body first, then feet (legs are solved from where the hips are)"""
    torso(keyed(K,f));return lift_feet(K,f)
def torso(k):
    """h: hips place, hy: hips turn, sp, ch, hd: spine, chest, head as (pitch, yaw, roll)"""
    P.hips(*k['h']);P.turn('Hips',0,float(k.get('hy',0)));P.turn('Spine',*k['sp']);P.turn('Chest',*k['ch']);P.turn('Neck',*(k['hd']*.4));P.turn('Head',*(k['hd']*.6))
STAND=dict(h=(0,0,-.02),hy=0,sp=(2,0,0),ch=(0,0,0),hd=(-2,0,0),lf=(.125,-.04,.095),rf=(-.12,.04,.095),ly=12,ry=-14,lp=0,rp=0)
# ---------------------------------------------------------------- gestures
@clip('Talk',120,True)
def talk(t,f):
    a=2*pi*t;br=sin(a*2);P.hips(.008*sin(a),.004,-.016);P.turn('Hips',0,-3,1.2*sin(a));P.turn('Spine',2+1.5*sin(a*2+.4),3*sin(a),0);P.turn('Chest',-1.2*br,4*sin(a+.3),0);P.turn('Neck',2,3*sin(a+.6),0);P.turn('Head',-1+3.5*sin(a*3+.5),6*sin(a+.8),2.5*sin(a*2));P.foot('Left',(.13,-.045,.095),yaw=14);P.foot('Right',(-.12,.04,.095),yaw=-16)
    g=.5+.5*sin(a*2-.6);l=.5+.5*sin(a*2+1.4)
    for side,k in(('Left',l),('Right',g)):
        x=X(side)
        if side=='Right' and HOLD!='none' and HOLD!='bow':hold_right('stand',0,br);continue
        if side=='Left' and HOLD in('bow','shield'):hold_left('stand',0,br);continue
        P.hand(side,((.225+.05*k)*x,-.215-.05*k,.765+.075*k),((-.35+.5*k)*x,-1,.35+.25*k),(-.35*x,.25,.95),(.7*x,.7,-.7));P.fist(side,.22-.14*k,3+4*k,.15)
    m=max(0,.32*sin(a*7)+.25*sin(a*11+1))*(.6+.4*sin(a*2));P.tail(4,8*sin(a),5,a*2);P.face(**blink(f,(28,83)),MouthOpen=m,MouthO=.22*max(0,sin(a*5+2)),Smile=INFO.get('smile',.15),BrowUp=.25+.2*sin(a*2),Angry=INFO.get('angry',0))
@clip('Namaste',90,False)
def namaste(t,f):
    """palms together at the chest, a slow bow of the head, and back"""
    K=full([(0,dict(STAND,u=0,ey=0)),(24,dict(u=1,hd=(2,0,0),ey=0)),(42,dict(sp=(9,0,0),ch=(7,0,0),hd=(22,0,0),h=(0,.02,-.025),ey=1)),(56,dict(ey=1)),(70,dict(sp=(2,0,0),ch=(0,0,0),hd=(-2,0,0),h=(0,0,-.02),u=1,ey=0)),(90,dict(u=0))]);k=stage(K,f);u=ease(float(k['u']));M=P.mat('Chest')@P.rest['Chest'].inverted();R=M.to_3x3();J=P.J;S=Vector(J['SH']);h=P.ka
    for side in('Left','Right'):
        x=X(side);n=side+'Hand';pn=(P.rest[side+'HandProp'].to_translation()-P.rest[n].to_translation()).dot(P.rest[n].to_3x3()@Vector((0,0,1)));w1=M@Vector((x*max(pn*.55,.012*h),S.y-.235*h-J.get('chest_out',0),S.z-.135*h));w0=P.fh(side,(.262*x,-.035,.545));w=w0.lerp(w1,u)+Vector((.10*x,-.06,0))*h*sin(pi*u)
        P.hand(side,w,Vector((.10*x,-.22,-1)).lerp(R@Vector((0,-.42,1)),u),Vector((-.85*x,.45,0)).lerp(R@Vector((-x,0,0)),u),Vector((.5*x,.9,0)).lerp(R@Vector((1*x,.15,-.55)),u),raw=True);P.fist(side,.28*(1-u),3*(1-u),.2*(1-u))
    P.tail(4,3*sin(f*.07),4,f*.1);P.face(BlinkLeft=float(k['ey']),BlinkRight=float(k['ey']),Smile=.18)
@clip('Bless',120,True)
def bless(t,f):
    """right palm raised in blessing, almost still"""
    a=2*pi*t;br=sin(a*2);P.hips(.004*sin(a),.004,-.012-.002*br);P.turn('Spine',1.5,0,0);P.turn('Chest',-1-1.2*br,0,0);P.turn('Neck',2);P.turn('Head',1+1*sin(a),3*sin(a),1.2*sin(a));P.foot('Left',(.11,-.03,.095),yaw=10);P.foot('Right',(-.105,.025,.095),yaw=-12)
    P.hand('Right',(-.215,-.225,.93-.004*br),(-.05,-.16,1),(.12,-1,-.10),(-.7,.35,-1));P.fist('Right',.03,1.2,.05);hold_left('stand',0,br);P.tail(4,6*sin(a),4,a);P.face(**blink(f,(50,)),Smile=.22+.04*sin(a))
@clip('Cheer',40,True)
def cheer(t,f):
    a=2*pi*t;b=abs(sin(a));P.hips(0,0,-.05+.05*b);P.turn('Spine',-4+2*b);P.turn('Chest',-6+3*b,0,4*sin(a));P.turn('Head',-10+3*b,0,-3*sin(a));P.foot('Left',(.14,-.03,.095),yaw=14);P.foot('Right',(-.14,.03,.095),yaw=-14);z=1.34+.09*b
    if HOLD in('staff','spear','cane','onehand','shield'):P.grip('Right',(-.24,-.07,z),(-.12,-.15,1),(.9,-.4,0),(-1,.1,-.2))
    else:P.hand('Right',(-.24,-.07,z),(-.1,-.1,1),(.9,-.4,0),(-1,.1,-.2));P.fist('Right',1.2)
    if HOLD in('bow','shield'):hold_left('stand')
    else:P.hand('Left',(.24,-.07,1.34+.09*abs(cos(a))),(.1,-.1,1),(-.9,-.4,0),(1,.1,-.2));P.fist('Left',1.2)
    P.tail(-8,14*sin(a),8,a);P.face(MouthOpen=.55+.35*b,Smile=.7,BrowUp=.5)
# ---------------------------------------------------------------- fighting, for soldiers and minor enemies only
GS=dict(h=(0,0,-.07),hy=-16,sp=(8,-4,0),ch=(5,-6,0),hd=(-10,24,0),lf=(.12,-.16,.095),rf=(-.13,.13,.095),ly=6,ry=-34,lp=0,rp=0)
def guard_arms(br=0,s=0):
    if HOLD in('staff','spear','cane'):P.grip('Right',(-.16,-.16,.80+.004*br),(.25,-.75,.62),(.9,.35,.1),(-.9,.5,-.4));c=P.mat('RightHandProp').to_translation();slide_grip(c,Vector((.25,-.75,.62)).normalized(),-.27,(-.9,-.35,-.1),(.8,.2,-.6));return
    if HOLD in('onehand','shield'):P.grip('Right',(-.25,-.10,.93+.004*br),(-.30,-.25,.92),(.85,-.5,0),(-.75,.6,-.5))
    else:P.hand('Right',(-.17,-.25,.93+.004*br),(.1,-.5,.9),(1,.1,0),(-.6,.5,-1));P.fist('Right',1.2)
    if HOLD=='shield':P.grip('Left',(.13,-.33,.88+.004*br),(-.35,-.12,.93),(-.15,.98,.1),(.8,.2,-.6))
    elif HOLD=='bow':hold_left('stand',0,br)
    else:P.hand('Left',(.17,-.30,.90-.004*br),(-.1,-.6,.8),(-1,.1,0),(.6,.4,-1));P.fist('Left',1.1)
@clip('Guard',60,True)
def guard(t,f):
    a=2*pi*t;br=sin(a*2);k={n:np.array(v,float) for n,v in GS.items()};k['h']=np.array((.012*sin(a),0,-.075-.010*br));torso(k);P.foot('Left',GS['lf'],yaw=6);P.foot('Right',GS['rf'],yaw=-34);guard_arms(br);P.tail(-4,9*sin(a),6,a*2);P.face(Angry=max(.4,INFO.get('angry',0)),**blink(f,(40,)))
@clip('Strike',42,False)
def strike(t,f):
    """one heavy downward blow with the right hand; it lands at frame 17"""
    K=full([(0,dict(GS,c=(-.25,-.10,.93),x=(-.30,-.25,.92),p=(.85,-.5,0),e=(-.75,.6,-.5),l=(.17,-.30,.90),m=0)),(10,dict(h=(-.02,.05,-.05),hy=-36,sp=(-6,-14,0),ch=(-8,-18,-4),hd=(2,60,0),c=(-.25,.05,1.30),x=(-.10,.75,.62),p=(.75,-.55,.3),e=(-1,.2,.1),l=(.20,-.34,.98),m=.3)),
     (14,dict(free=1,c=(-.17,-.33,1.24),x=(-.02,-.35,.94))),(17,dict(h=(.01,-.10,-.14),hy=12,sp=(14,10,0),ch=(10,14,0),hd=(-16,-20,0),lf=(.12,-.30,.095),rf=(-.13,.14,.115),rp=22,c=(-.04,-.50,.80),x=(.05,-.95,-.10),p=(.95,.05,.1),e=(-.8,.4,-.5),l=(.24,-.05,.74),m=1)),(23,dict(c=(.02,-.46,.70),x=(.18,-.90,-.35),m=.5)),
     (42,dict(GS,c=(-.25,-.10,.93),x=(-.30,-.25,.92),p=(.85,-.5,0),e=(-.75,.6,-.5),l=(.17,-.30,.90),m=0))]);k=stage(K,f)
    if HOLD=='none' or HOLD=='bow':P.hand('Right',k['c'],k['x'],k['p'],k['e']);P.fist('Right',1.25)
    else:P.grip('Right',k['c'],k['x'],k['p'],k['e'])
    if HOLD=='shield':P.grip('Left',Vector(k['l'])+Vector((-.03,-.02,0)),(-.35,-.12,.93),(-.15,.98,.1),(.8,.2,-.6))
    elif HOLD=='bow':hold_left('stand')
    else:P.hand('Left',k['l'],(-.1,-.6,.8),(-1,.1,0),(.6,.4,-1));P.fist('Left',1.1)
    P.tail(-4+6*sin(f*.2),8*sin(f*.15),5,f*.25);P.face(Angry=.6+.4*float(k['m']),MouthOpen=.6*float(k['m']))
@clip('Hit',20,False)
def hit(t,f):
    """a knock: shoulder thrown back, a step, recovers"""
    K=full([(0,dict(GS,b=0)),(4,dict(h=(-.01,.09,-.09),hy=-30,sp=(-10,-10,4),ch=(-14,-14,6),hd=(14,34,-6),b=1)),(9,dict(h=(-.01,.10,-.11),rf=(-.14,.24,.095),b=.7)),(20,dict(GS,b=0))]);k=stage(K,f);guard_arms();b=float(k['b']);P.tail(-10*b,10*b,5,f*.3);P.face(BlinkLeft=.8*b,BlinkRight=.8*b,Angry=.5,MouthOpen=.5*b)
@clip('Yield',75,False)
def yield_(t,f):
    """beaten: the weapon hand opens (the game drops the weapon at frame 12), both palms come up, a step back, one knee bends, head lowers. Holds the last frame"""
    K=full([(0,dict(GS,u=0,o=0)),(10,dict(h=(0,.08,-.09),hy=-8,sp=(-6,0,0),ch=(-8,0,0),hd=(4,8,0),u=.3,o=1)),(26,dict(h=(0,.13,-.06),hy=0,rf=(-.13,.30,.095),lf=(.12,.02,.095),sp=(-4,0,0),ch=(-4,0,0),hd=(-4,0,0),u=1)),(48,dict(h=(0,.12,-.17),sp=(12,0,0),ch=(9,0,0),hd=(14,0,0),u=.8)),(75,dict(h=(0,.12,-.19),sp=(15,0,0),ch=(10,0,0),hd=(24,0,0),u=.62))]);k=stage(K,f);u=float(k['u'])
    for side in('Left','Right'):x=X(side);P.hand(side,Vector((.24*x,-.10,.66)).lerp(Vector((.27*x,-.28,1.06)),ease(u)),(.15*x,-.35,.5+.5*u),(-.15*x,-1,.25),(.8*x,.5,-.8));P.fist(side,1-.92*ease(float(k['o'])),6*u,.6*(1-u))
    P.tail(14*u,3,3,f*.1);P.face(Sad=.8*u,EyesWide=.4*(1-ease((f-26)/20))*u,BrowUp=.3*u)
def slide_grip(c,x,o,palm,elbow,near=-.10):
    """The left hand holds the staff at distance o from the right one; when the arm is too short it slides along until it reaches."""
    o,near=o*P.ka,near*P.ka
    def miss(q):w=c+x*q;P.grip('Left',w,x,palm,elbow,raw=True);return (P.mat('LeftHandProp').to_translation()-w).length
    if miss(o)<.0015 or miss(near)>.0015:miss(o);return
    a,b=o,near
    for _ in range(12):
        m=(a+b)/2
        if miss(m)<.0015:b=m
        else:a=m
    miss(b)
for x in A[2:]:
    if os.path.exists(x):exec(compile(open(x).read(),x,'exec'))
if __name__=='__main__' and ONLY:
    make(ONLY);INFO.setdefault('clips',{})[ONLY]=dict(frames=CLIPS[ONLY][0],loop=CLIPS[ONLY][1]);arm['info']=json.dumps(INFO);P.reset();P.write();bpy.ops.wm.save_as_mainfile(filepath=W+'/4_moves_%s.blend'%ONLY);print('A saved',flush=True)
```

```python file=rig/check.py
# check.py: numbers for one movement: feet on the floor, sliding, loops that join. Blender -b <work>/4_moves_<clip>.blend -P check.py -- <clip>
# Fails (prints FAIL) on: feet under the floor, a planted foot that changes speed in Walk or Run, a loop that does not join, a still pose, broken numbers.
import bpy,sys,os,json,numpy as np
sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from pose import find
n=sys.argv[sys.argv.index('--')+1].split(',')[0];arm,info=find();S=bpy.context.scene;fb=bpy.data.objects[arm.name+'_Body'];fc=bpy.data.objects.get(arm.name+'_Face');sk=fc.data.shape_keys if fc else None;c=info['clips'][n];size=max(b.tail_local.z for b in arm.data.bones)/1.46
for o in(arm,sk):
    if o and o.animation_data:
        for t in o.animation_data.nla_tracks:t.mute=t.name!=n
q=bpy.data.objects.new('Wake',None);S.collection.objects.link(q);bpy.context.view_layer.update() # a new object makes Blender notice the switched movement
g={x.index:x.name for x in fb.vertex_groups};ft={s:[v.index for v in fb.data.vertices if any(g[q.group] in(s+'Foot',s+'Toes') and q.weight>.3 for q in v.groups)] for s in('Left','Right')};N=c['frames'];cy={'Left':[],'Right':[]};Q=[];K=[];bad=[]
for f in range(N+1):
    S.frame_set(f);dg=bpy.context.evaluated_depsgraph_get();e=fb.evaluated_get(dg);m=e.to_mesh();a=np.empty(len(m.vertices)*3);m.vertices.foreach_get('co',a);a=a.reshape(-1,3);e.to_mesh_clear()
    for s in cy:cy[s].append(a[ft[s]])
    Q.append(np.array([list(b.matrix.to_translation())+list(b.matrix.to_quaternion()) for b in arm.pose.bones]));K.append([k.value for k in sk.key_blocks] if sk else [0])
Q=np.array(Q);K=np.array(K)
if not np.isfinite(Q).all():bad.append('broken numbers')
if np.abs(np.diff(Q,axis=0)).max()<1e-3:bad.append('nothing moves')
txt='C %-10s frames %d (%.2f s)'%(n,N,N/30)
for s in cy:
    v=np.array(cy[s]);lo=v[:,:,2].min()*1000;txt+=' | %s lowest %.0f mm'%(s,lo)
    if lo<-4*size and not info.get('flies'):bad.append(s+' foot under the floor')
    i=v[:-1,:,2].argmin(1);r=np.arange(len(i));on=(v[r,i,2]<.006*size)&(v[r+1,i,2]<.012*size)
    if on.sum() and n in('Walk','Run','March'):
        w=(v[r+1,i,1]-v[r,i,1])[on]*30;txt+=' ground speed %.2f m/s (%.2f to %.2f)'%(np.median(w),w.min(),w.max())
        if (np.abs(w-np.median(w))>.08*np.median(w)).sum()>1:bad.append(s+' foot slides') # one frame may be the moment of landing
j=np.linalg.norm(np.diff(Q[:,:,:3],axis=0),axis=2);bn=[b.name for b in arm.pose.bones];w=[(j[:,i].max()*1000/size,x,int(j[:,i].argmax())) for i,x in enumerate(bn) if x in('LeftLowerArm','RightLowerArm','LeftLowerLeg','RightLowerLeg','Head')];w=max(w);txt+=' | fastest joint %s %.0f mm at %d'%(w[1],w[0],w[2])
if c['loop']:
    d=np.linalg.norm(Q[0,:,:3]-Q[-1,:,:3],axis=1).max()*1000;txt+=' | loop gap %.2f mm'%d
    if d>1:bad.append('loop does not join')
print(txt,'|','FAIL '+', '.join(bad) if bad else 'pass',flush=True)
```

```python file=rig/export.py
# export.py: collect the movements in one file and write the game file. Blender -b <work>/3_rigged.blend -P export.py -- <work folder> <out folder> clip,clip,..
import bpy,sys,os,json
sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from pose import find
W,OUT,CL=sys.argv[sys.argv.index('--')+1:][:3];CL=CL.split(',');arm,info=find();N=arm.name;fc=bpy.data.objects.get(N+'_Face');sk=fc.data.shape_keys if fc else None;info['clips']={};end=1
for c in CL:
    with bpy.data.libraries.load(W+'/4_moves_%s.blend'%c) as (a,b):b.actions=[x for x in a.actions if x in(c,c+'_face')]
    for o,n in((arm,c),(sk,c+'_face')):
        if o is None or n not in bpy.data.actions:continue
        o.animation_data_create();act=bpy.data.actions[n];act.use_fake_user=True;t=o.animation_data.nla_tracks.new();t.name=c;s=t.strips.new(c,0,act);s.name=c
        if hasattr(s,'action_slot') and s.action_slot is None:s.action_slot=act.slots[0]
        t.mute=c!=CL[0]
        if o is arm:info['clips'][c]=int(round(act.frame_range[1]));end=max(end,info['clips'][c])
for i in bpy.data.images:
    if i.users and i.filepath:i.pack()
S=bpy.context.scene;S.render.fps=30;S.frame_start=0;S.frame_end=end;keep={arm}|{o for o in bpy.data.objects if o.type=='MESH' and o.name.startswith(N+'_')}
for o in list(bpy.data.objects):
    if o not in keep:bpy.data.objects.remove(o)
arm['info']=json.dumps(info);bpy.ops.outliner.orphans_purge(do_recursive=True);bpy.context.preferences.filepaths.save_version=0;bpy.ops.wm.save_as_mainfile(filepath=OUT+'/'+N+'_rigged.blend',compress=True)
for o in(arm,sk):
    if o and o.animation_data:
        for t in o.animation_data.nla_tracks:t.mute=False
bpy.ops.export_scene.gltf(filepath=OUT+'/'+N+'_game.glb',export_format='GLB',export_animation_mode='NLA_TRACKS',export_yup=True,export_skins=True,export_morph=True,export_morph_normal=True,export_def_bones=False,export_optimize_animation_size=True,export_force_sampling=True,export_frame_range=False,export_apply=False,export_tangents=False)
print('X files',[(f,round(os.path.getsize(OUT+'/'+f)/1e6,1)) for f in(N+'_rigged.blend',N+'_game.glb')],'movements',info['clips'],flush=True)
```

```python file=rig/studio.py
# The sculpt's studio (lights, backdrop) and a helper that renders views into one sheet.
import bpy,os
from mathutils import Vector
from math import sin,cos,pi
import shutil
FF=shutil.which('ffmpeg') or next((p for p in('/opt/homebrew/bin/ffmpeg','/usr/local/bin/ffmpeg') if os.path.exists(p)),'ffmpeg')
def gpu():
    """turn the graphics card on: Mac, NVIDIA, AMD or Intel; the processor when there is none"""
    p=bpy.context.preferences.addons['cycles'].preferences
    for k in('METAL','OPTIX','CUDA','HIP','ONEAPI'):
        try:p.compute_device_type=k;p.get_devices()
        except Exception:continue
        if any(d.type==k for d in p.devices):
            for d in p.devices:d.use=True
            return 'GPU'
    return 'CPU'
def studio(samples=24,engine='CYCLES'):
    s=bpy.context.scene;D=bpy.data
    def light(n,e,c,size,p,t):
        L=D.lights.new(n,'AREA');L.energy=e;L.color=c;L.shape='DISK';L.size=size;o=D.objects.new(n,L);s.collection.objects.link(o);o.location=p;o.rotation_euler=(Vector(t)-Vector(p)).to_track_quat('-Z','Y').to_euler();return o
    light('Key',92,(1,.9,.78),1.9,(-1.7,-2.9,2.6),(0,0,.85));light('Fill',30,(.72,.84,1),2.6,(2.8,-2.2,1.4),(0,0,.8)).visible_glossy=False
    light('RimA',120,(1,.78,.5),.9,(1.7,2.3,2.3),(0,0,1));light('RimB',70,(.7,.85,1),.9,(-2,2,1.7),(0,0,.9));light('EyeLight',7,(1,.97,.92),.4,(-.75,-3.2,2.1),(0,0,1.24))
    w=s.world or D.worlds.new('World');s.world=w;w.use_nodes=True;b=next((n for n in w.node_tree.nodes if n.bl_idname=='ShaderNodeBackground'),None)
    if b is None:b=w.node_tree.nodes.new('ShaderNodeBackground');o=w.node_tree.nodes.new('ShaderNodeOutputWorld');w.node_tree.links.new(b.outputs[0],o.inputs[0])
    b.inputs[0].default_value=(.62,.56,.47,1);b.inputs[1].default_value=.22
    pr=[(-9,0),(1.6,0)]+[(1.6+2.4*sin(i/24*pi/2),2.4-2.4*cos(i/24*pi/2)) for i in range(1,25)]+[(4,12)];v=[];f=[]
    for y,z in pr:v+=[(-14,y,z),(14,y,z)]
    for i in range(len(pr)-1):f.append((2*i,2*i+1,2*i+3,2*i+2))
    m=D.meshes.new('Floor');m.from_pydata(v,[],f);m.polygons.foreach_set('use_smooth',[True]*len(f));o=D.objects.new('Floor',m);s.collection.objects.link(o)
    fm=D.materials.new('FloorM');fm.use_nodes=True;q=next(n for n in fm.node_tree.nodes if n.bl_idname=='ShaderNodeBsdfPrincipled');q.inputs['Base Color'].default_value=(.085,.15,.145,1);q.inputs['Roughness'].default_value=.9;m.materials.append(fm)
    s.render.engine='CYCLES' if engine=='CYCLES' else 'BLENDER_EEVEE'
    if engine=='CYCLES':
        p=bpy.context.preferences.addons['cycles'].preferences;s.cycles.device=gpu();s.cycles.samples=samples;s.cycles.use_denoising=True;s.cycles.max_bounces=4;s.render.use_persistent_data=True
    s.view_settings.view_transform='AgX';s.view_settings.look='AgX - Medium High Contrast'
    c=D.objects.new('Cam',D.cameras.new('Cam'));s.collection.objects.link(c);s.camera=c;return c
def shot(path,loc,target,lens=100,size=(620,820)):
    s=bpy.context.scene;c=s.camera;c.location=loc;c.data.lens=lens;c.rotation_euler=(Vector(target)-Vector(loc)).to_track_quat('-Z','Y').to_euler();s.render.resolution_x,s.render.resolution_y=size;s.render.filepath=path;bpy.ops.render.render(write_still=True)
def sheet(out,files,cols):
    n=len(files);rows=[files[i:i+cols] for i in range(0,n,cols)];f=''
    k=0
    for r,row in enumerate(rows):f+=''.join('[%d]'%(k+i) for i in range(len(row)))+('hstack=%d'%len(row) if len(row)>1 else 'null')+'[r%d];'%r;k+=len(row)
    f+=''.join('[r%d]'%r for r in range(len(rows)))+('vstack=%d'%len(rows) if len(rows)>1 else 'null')
    os.system(FF+' -y -v error '+' '.join("-i '%s'"%q for q in files)+" -filter_complex '"+f+"' '"+out+"'")

def fit(U):
    """make lights, floor and exposure right for a character U times Dhira's height"""
    for o in bpy.context.scene.objects:
        if o.type=='LIGHT':o.location=o.location*U;o.data.energy*=U*U;o.data.size*=U
        elif o.name=='Floor':o.scale=(U,U,U)
```

```python file=rig/test_poses.py
# test_poses.py: the pictures to look at before calling a character finished. gpu.sh Blender -b <work>/3_rigged.blend -P test_poses.py -- <out.png> look|face|hands|bend [hide=Part,Part]
import sys,os,bpy;sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from studio import *;from pose import *
a=sys.argv[sys.argv.index('--')+1:];out,which=a[:2];P=Pose();arm=P.arm;J=P.J;H=max(v.co.z for o in (P.body,P.facemesh) if o for v in o.data.vertices);U=H/1.46;studio(24 if which=='look' else 12);fit(U);f=[];k=P.ka;h=P.kl
for x in a[2:]:
    if x.startswith('hide='):
        for n in x[5:].split(','):bpy.data.objects[arm.name+'_'+n].hide_render=True
if which=='hands':
    for o in bpy.data.objects:
        if o.parent is arm and o.parent_type=='BONE':o.hide_render=True
def snap(n,loc,tgt,lens,size,rot=0):P.write();arm.rotation_euler=(0,0,rot*pi/180);q=out[:-4]+'_%s.png'%n;shot(q,loc,tgt,lens,size);f.append(q)
body=dict(loc=(0,-5.6*U,1*U),tgt=(0,0,.76*U),lens=100,size=(420,560));E=J['EYE'];hs=(J['spine'][6][2]-J['spine'][5][2])/.245;ez=E[2]-.03*hs;fc=dict(loc=(-.25*hs,-1.3*hs+E[1],ez+.05*hs),tgt=(0,E[1]*.4,ez),lens=88,size=(420,420))
def stand():
    P.reset();P.hips(0,0,-.012)
    for s,x in(('Left',1),('Right',-1)):P.hand(s,(.30*x,-.03,.56),(.15*x,-.2,-1),(-.85*x,.45,0),(.5*x,.9,0));P.fist(s,.22,4,.15);P.foot(s,(.115*x,.01,.095),yaw=10*x)
    P.tail(5,10)
if which=='look':
    for n,r in(('front',0),('quarter',32),('side',90),('back',196)):stand();snap(n,**body,rot=r)
    stand();snap('face',**{**fc,'size':(560,560)});c=2
if which=='face':
    for n,v in(('calm',{}),('blink',dict(BlinkLeft=1,BlinkRight=1)),('half',dict(BlinkLeft=.5,BlinkRight=.5)),('smile',dict(Smile=1)),('talk',dict(MouthOpen=.6)),('open',dict(MouthOpen=1)),('o',dict(MouthO=1,BrowUp=.6)),('sad',dict(Sad=1,BlinkLeft=.2,BlinkRight=.2)),('angry',dict(Angry=1)),('wide',dict(EyesWide=1,BrowUp=.8)),('left',{}),('side',{})):
        stand();P.face(**v)
        if n=='left':P.turn('LeftEye',0,22);P.turn('RightEye',0,22)
        snap(n,**fc,rot=70 if n=='side' else 0)
if which=='hands':
    S=Vector(J['SH']);c=S+Vector((.06,-.27,.0))*k;cam=dict(loc=c+Vector((.10,-1.1,.30))*k,tgt=c+Vector((0,0,.075))*k,lens=88,size=(340,340))
    for n,g,sp in(('open',0,8),('half',.5,2),('bar',1,0),('fist',1.25,0)):
        for b,y in(('',-1),('b',1)):stand();P.hand('Left',c,(0,-.12,1),(0,y,.12),(.6,.3,-1),raw=True);P.fist('Left',g,sp);snap(n+b,**cam)
if which=='bend':
    stand();P.hips(0,.05,-.20)
    for s,x in(('Left',1),('Right',-1)):P.foot(s,(.15*x,.03,.095),yaw=12*x);P.hand(s,(.30*x,-.32,.72),(0,-1,0),(0,0,-1),(.6*x,.3,-.4))
    P.turn('Spine',14);P.turn('Chest',8);P.turn('Head',-16);snap('squat',**body,rot=35);snap('squat2',**body,rot=150)
    stand()
    for s,x in(('Left',1),('Right',-1)):P.hand(s,(.24*x,-.02,1.42),(.1*x,0,1),(0,-1,0),(1*x,.1,.1));P.turn(s+'Shoulder',0,0,-24*x)
    snap('up',**body);stand();P.foot('Left',(.09,-.30,.42),pitch=20);snap('step',**body,rot=70);stand();P.turn('Head',8,50,0);P.turn('Spine',0,22,0);P.turn('Chest',0,18,8);snap('twist',**body)
sheet(out,f,{'look':5,'face':6,'hands':8,'bend':5}[which]) if which!='look' else (sheet(out[:-4]+'_4.png',f[:4],4),os.system("%s -y -v error -i '%s' -i '%s' -filter_complex '[1]scale=560:560[b];[0][b]hstack' '%s'"%(FF,out[:-4]+'_4.png',f[4],out)))
```

```python file=rig/film.py
# film.py: pictures of a movement. gpu.sh Blender -b <work>/4_moves_<clip>.blend -P film.py -- <out.png> <clip> <frames a,b,c or a:b:step> <turns, degrees> [w,h] [samples] [camera x,y,z,tx,ty,tz,lens] [hide=Part,Part]
# The camera fits the character by itself when none is given. One row per turn.
import bpy,sys,os;sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from studio import *;from pose import find
a=sys.argv[sys.argv.index('--')+1:];hide=[x[5:].split(',') for x in a if x.startswith('hide=')];a=[x for x in a if not x.startswith('hide=')];out,clip,fr,turn=a[:4];size=tuple(int(v) for v in(a[4] if len(a)>4 else '300,400').split(','));sm=int(a[5]) if len(a)>5 else 8
arm,info=find();H=max(v.co.z for o in bpy.data.objects if o.type=='MESH' and o.name[len(arm.name):] in('_Body','_Face') for v in o.data.vertices);U=H/1.46;zoom=[float(v) for v in a[6].split(',')] if len(a)>6 else [0,-5.6*U,1.0*U,0,0,.78*U,95]
fs=list(range(*[int(v) for v in fr.split(':')])) if ':' in fr else [int(v) for v in fr.split(',')];fc=bpy.data.objects.get(arm.name+'_Face');sk=fc.data.shape_keys if fc else None
for o in(arm,sk):
    if o and o.animation_data:
        for t in o.animation_data.nla_tracks:t.mute=t.name!=clip
for h in(hide[0] if hide else []):bpy.data.objects[arm.name+'_'+h].hide_render=True
studio(sm);fit(U);root=bpy.data.objects.new('Turn',None);bpy.context.scene.collection.objects.link(root);arm.parent=root;files=[];ts=[float(v) for v in turn.split(',')]
for i,f in enumerate(fs):
    for j,tn in enumerate(ts):root.rotation_euler=(0,0,tn*pi/180);bpy.context.scene.frame_set(f);q=out[:-4]+'_%03d_%d.png'%(i,j);shot(q,zoom[:3],zoom[3:6],zoom[6],size);files.append(q)
if len(fs)<40:sheet(out,[q for j in range(len(ts)) for q in files[j::len(ts)]],len(fs))
```

```text file=rig/example/src/name.txt
Toy
```

```text file=rig/example/src/clips.txt
Idle,Walk,Strike
```

```text file=rig/example/src/size.txt
512
```

```json file=rig/example/src/joints.json
{"SH":[0.142,0.008,0.985],"EL":[0.292,0.026,0.79],"WR":[0.424,-0.012,0.602],"HP":[0.066,0.004,0.655],"KN":[0.092,-0.02,0.375],"AN":[0.106,0.022,0.095],"ball":[0.13,-0.0703,0.02],"toeEnd":[0.1457,-0.1386,0.012],"aF":[0.5669,-0.1632,-0.8074],"pN":[-0.822,-0.0484,-0.5674],"aS":[-0.0535,-0.9854,0.1616],"fingers":[[[0.4394,-0.0357,0.5817],[0.4643,-0.0546,0.5473],[0.475,-0.0639,0.5275],[0.479,-0.0712,0.5102],[0.4786,-0.0766,0.4968]],[[0.4435,-0.0241,0.5748],[0.4688,-0.0354,0.5391],[0.4818,-0.0416,0.5149],[0.4866,-0.0465,0.4939],[0.4863,-0.05,0.4775]],[[0.4425,-0.0108,0.5751],[0.4682,-0.0142,0.5381],[0.4806,-0.0167,0.5149],[0.4853,-0.0187,0.4947],[0.4851,-0.02,0.479]],[[0.438,0.0026,0.5804],[0.4642,0.0065,0.5422],[0.4737,0.0078,0.5241],[0.4774,0.0089,0.5084],[0.4774,0.0098,0.4961]]],"thumb":[[0.4301,-0.0415,0.585],[0.4373,-0.0764,0.56],[0.4466,-0.0946,0.5392],[0.4551,-0.1033,0.5259]],"EYE":[0.052,-0.089,1.262],"ER":0.0405,"spine":[[0,0.012,0.7],[0,0.01,0.755],[0,0.008,0.85],[0,0.01,0.94],[0,0.016,1.03],[0,0.026,1.115],[0,0.026,1.36]],"CL":[0.028,0.012,1.012]}
```

```python file=rig/example/src/build.py
# build.py of the test figure: a plain clay toy that proves the chain works. It shows the order of the calls, not the quality to aim for.
import sys,os,json;from parts import *
W=sys.argv[sys.argv.index('--')+1];J=json.load(open(os.path.dirname(os.path.abspath(__file__))+'/joints.json'));clean();N=[0]
def cap(a,b,ra,rb):
    """a tapered sausage from a to b"""
    a,b=np.array(a,float),np.array(b,float);d=b-a;l=np.linalg.norm(d);z=d/l;x=np.cross(z,[0,1,0] if abs(z[1])<.9 else [1,0,0]);x/=np.linalg.norm(x);y=np.cross(z,x);R=[]
    for t in np.linspace(0,1,17):
        q=np.pi*t;h,r=(-np.cos(q)*ra,np.sin(q)*ra) if t<.5 else (l-np.cos(q)*rb,np.sin(q)*rb);R.append((h,max(r,1e-3)))
    v=[a+z*h+(x*np.cos(k)+y*np.sin(k))*r for h,r in R for k in np.arange(16)*np.pi/8];N[0]+=1
    return mesh('c%d'%N[0],v,[(j*16+i,j*16+(i+1)%16,(j+1)*16+(i+1)%16,(j+1)*16+i) for j in range(16) for i in range(16)]+[tuple(range(15,-1,-1)),tuple(256+i for i in range(16))])
def part(name,caps,size,faces,colour,kind,uv,ray=(.006,.02)):
    """detailed part H_ (fine, coloured) and light part L_ (even quads) from the same sausages"""
    h=voxel(join(caps,'H_'+name),size,4);l=quad(dup(h,'L_'+name),faces);paint(h,colour,kind);return tag(l,['H_'+name],ray,uv)
sp=J['spine'];g=lambda k,s:[J[k][0]*s,*J[k][1:]];S=(1,-1)
skin=lambda p,n:hexc('#b8713f')*(1+.12*np.sin(p[:,2:3]*40)*np.cos(p[:,:1]*30));shirt=lambda p,n:np.where(p[:,2:3]>.72,hexc('#2f6f73'),hexc('#d8c7a0'))
body=[cap(sp[0],sp[2],.10,.09),cap(sp[2],sp[4],.09,.105),cap(sp[4],(0,.02,1.16),.05,.045)]
for s in S:body+=[cap((.03*s,.012,.99),g('SH',s),.06,.055),cap(g('SH',s),g('EL',s),.05,.04),cap(g('EL',s),g('WR',s),.04,.028),cap(g('HP',s),g('KN',s),.075,.055),cap(g('KN',s),g('AN',s),.052,.036)]
part('Body',body,.008,2600,shirt,'Cloth',1)
hands=[];feet=[]
for s in S:
    m=lambda p:(p[0]*s,p[1],p[2]);hands.append(cap(g('WR',s),np.mean([m(f[1]) for f in J['fingers']],0),.024,.030))
    for f in J['fingers']:hands+=[cap(m(f[i]),m(f[i+1]),.0115-.0012*i,.0105-.0012*i) for i in range(1,4)]
    hands+=[cap(m(J['thumb'][i]),m(J['thumb'][i+1]),.014-.001*i,.013-.001*i) for i in range(3)]
    feet+=[cap((J['AN'][0]*s,J['AN'][1]+.02,.045),(J['ball'][0]*s,J['ball'][1],.032),.045,.032),cap(g('AN',s),(J['AN'][0]*s,J['AN'][1],.05),.036,.044),cap((J['ball'][0]*s,J['ball'][1],.03),(J['toeEnd'][0]*s,J['toeEnd'][1]+.02,.026),.030,.026)]
part('Hands',hands,.0028,3000,skin,'Skin',1.3,(.003,.01));f=part('Feet',feet,.005,900,skin,'Skin',1)
for o in(f,D.objects['H_Feet']):a=co(o);a[:,2]=np.maximum(a[:,2],.004);put(o,a)
part('Head',[cap((0,.02,1.21),(0,.03,1.31),.105,.12),cap((0,-.09,1.215),(0,-.10,1.21),.02,.018)],.006,1400,skin,'Skin',2)
e=[cap(np.add(g('EYE',s),(0,.006,0)),np.add(g('EYE',s),(0,-.006,0)),.034,.034) for s in S];h=join(e,'H_Eyes');l=dup(h,'L_Eyes');E=np.array(J['EYE'])
paint(h,lambda p,n:np.where(np.hypot(abs(p[:,0])-E[0],p[:,2]-E[2])[:,None]<.013,hexc('#1a0e08'),hexc('#f2ece0')),'Eye');tag(l,['H_Eyes'],(.003,.01),1.2)
# lids: a shell round the top of each eye that turns down over it. One face shape per eye; the resting face is the first one
q=[grid('lid',12,6,lambda u,v,s=s:np.array(g('EYE',s))+.043*np.array([np.cos(np.pi*u)*np.cos(.1+1.4*v),-np.sin(np.pi*u)*np.cos(.1+1.4*v),np.sin(.1+1.4*v)])) for s in S]
h=join(q,'H_Lids');l=dup(h,'L_Lids');paint(h,skin,'Skin');tag(l,['H_Lids'],(.003,.01),.8);l.shape_key_add(name='Basis');p=co(l)
for s,n in zip(S,('BlinkLeft','BlinkRight')):
    a=p.copy();on=a[:,0]*s>0;c=np.array(g('EYE',s));d=a[on]-c;t=np.radians(-80);d=np.c_[d[:,0],d[:,1]*np.cos(t)+d[:,2]*np.sin(t),-d[:,1]*np.sin(t)+d[:,2]*np.cos(t)];d[:,1]=-abs(d[:,1]);a[on]=c+d
    k=l.shape_key_add(name=n);k.data.foreach_set('co',a.ravel());k.value=0
h=lathe('H_Staff',[((0,0,z),.014+.002*(i%2)) for i,z in enumerate(np.linspace(0,1.5,31))]);l=lathe('L_Staff',[((0,0,z),.0155) for z in(0,.5,1,1.5)],10)
for o in(h,l):put(o,co(o)+[.6,0,0])
paint(h,hexc('#8a5a2b'),'Wood');tag(l,['H_Staff'],(.006,.014),.6);save(W+'/1_parts.blend')
```

```python file=rig/example/src/rig.py
# rig.py of the test figure: skeleton, one weight rule per part, two game meshes and one thing held
import sys,os,json;from skeleton import *
W=sys.argv[sys.argv.index('--')+1];J=json.load(open(os.path.dirname(os.path.abspath(__file__))+'/joints.json'));r=Rig('Toy',J,hold='staff');r.create();L=lambda n:D.objects['L_'+n]
r.skin(L('Body'));r.hands(L('Hands'));r.feet(L('Feet'));r.rigid(L('Head'),'Head');r.rigid(L('Lids'),'Head');r.rigid(L('Eyes'),'*Eye')
r.merge(['L_Lids','L_Head','L_Eyes'],'Face');r.merge(['L_Body','L_Hands','L_Feet'],'Body');r.prop('L_Staff','Staff','RightHandProp',(.6,0,.75),(0,0,1));r.finish(W+'/3_rigged.blend')
```
