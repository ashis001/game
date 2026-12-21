import bpy, sys, os, glob, mathutils
root = sys.argv[sys.argv.index("--")+1]
for f in sorted(glob.glob(os.path.join(root, "*", "*.fbx"))):
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.ops.import_scene.fbx(filepath=f)
    bpy.context.view_layer.update()
    mn=[1e9]*3; mx=[-1e9]*3
    for o in bpy.data.objects:
        if o.type!='MESH': continue
        for c in o.bound_box:
            w=o.matrix_world @ mathutils.Vector(c)
            for i in range(3): mn[i]=min(mn[i],w[i]); mx[i]=max(mx[i],w[i])
    print("DIM", os.path.basename(f), "size(x,y,z)=%.2f %.2f %.2f"%tuple(mx[i]-mn[i] for i in range(3)), "min=%.2f %.2f %.2f"%tuple(mn))
