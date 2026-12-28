# Worked example: Dhira through the kit, stage 1. The light parts come from kit/base, the detailed ones from Dhira's sculpt.
import sys,os,json;from parts import *
W=sys.argv[sys.argv.index('--')+1];ART=os.path.dirname(os.path.dirname(os.environ['PYTHONPATH'].split(':')[0]+'/'));clean()
def bring(path,pick):
    with D.libraries.load(path) as (a,b):b.objects=[n for n in a.objects if pick(n)]
    return [link(o) for o in b.objects]
for o in bring(ART+'/kit/base/vanara_light.blend',lambda n:n.startswith('L_')):o.parent=None;[o.modifiers.remove(m) for m in list(o.modifiers)]
PARTS=['Body','Tufts','Hands','Feet','Head','Hair','Dhoti','Scarf','Sash','Pleats','Cord','Conch','Leather','Wraps','Staff','Eyes']
for o in bring(ART+'/dhira/Dhira_sculpt.blend',lambda n:n in PARTS):o.name='H_'+o.name;o.parent=None;o.matrix_world.identity()
for n in('H_Conch','H_Cord'):D.objects[n]['no_shadow']=1
L=lambda n:D.objects['L_'+n]
for n,src,ray,uv in(('Body',['H_Body','H_Tufts'],(.022,.05),.85),('Hands',['H_Hands'],None,1.35),('Feet',['H_Feet'],None,1.1),('Scalp',['H_Head','H_Hair'],(.02,.045),.75),('Ears',['H_Head'],None,1.2),('Dhoti',['H_Dhoti'],(.012,.03),.9),('Pleats',['H_Pleats'],None,1),('Cord',['H_Cord'],None,.6),('Conch',['H_Conch'],None,1.4),('Leather',['H_Leather'],None,1),('Wraps',['H_Wraps'],(.008,.02),.8),('Staff',['H_Staff'],(.006,.014),.8)):tag(L(n),src,ray,uv)
tag(L('Face'),['H_Head'],(.004,.012),2.3,front=True);tag(L('Eyes'),['H_Eyes'],(.003,.008),1.5);L('Eyes')['keep_uv']=1;tag(L('Scarf'),['H_Scarf'],None,.9,1.55,['H_Scarf']);tag(L('Sash'),['H_Sash'],None,1,1.35,['H_Sash'])
save(W+'/1_parts.blend')
