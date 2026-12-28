# sita.py: puts Sita Mata's head and shoulders together. make(what) returns the human and leaves the parts H_<name> in the file.
# Royal parts are separate: Tiara TiaraGems Tikka HairChains Nath Jhumkas Choker Rani Veil Jasmine can each be hidden for the forest years.
import sys,os;sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from parts import *;from human import *
import look,human as HM
HM.hairline=look.hairline
import face;HM.skin_look=face.skin_look
from shapes import Bunch
ROYAL=('Tiara','Tikka','HairChains','Nath','Jhumkas','Choker','Rani','Veil')
def part(name,kind,make,**k):
    """kind: name of a kit material, or a material of its own"""
    b=Bunch();make(b,True);own=not isinstance(kind,str);o=b.out('H_'+name,'Cloth' if own else kind,1.17)
    if own:o.data.materials.clear();o.data.materials.append(kind)
    return o
def make(what,**over):
    clean();h=human('Sita',**{**look.BODY,**over},scalp='cap');face.gloss(h)
    for n in(n for m in D.materials if m.name=='K_Eye' for n in m.node_tree.nodes if n.bl_idname=='ShaderNodeBsdfPrincipled'):n.inputs['Coat Weight'].default_value=.35;n.inputs['Roughness'].default_value=.18;n.inputs['Specular IOR Level'].default_value=.3
    import sari;sari.trim_body(h);sari.blouse(h,part);sari.sari(h,part) # always first: she is never shown undressed
    for m in('hair','gold','veil','jasmine'):
        if m in what:__import__(m).wear(h,part)
    import hair,gold;F=hair.Flow(h);face.lash_lines(h);face.brows(h,F,gold.caster(h));return h
