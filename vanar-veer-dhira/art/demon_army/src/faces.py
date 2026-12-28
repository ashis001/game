# faces.py: living faces and hands for table.py's models: real eyes with lids, a mouth that opens (lips cut along a line, gums, teeth, tongue), ears, fingers.
# Same numbers as table.py (untouched model, scaled to `read`). eye: (x from the middle, y, z, radius, share of looking forward). line(ax,y) -> height of the lips, ax = distance from the middle
import numpy as np
A=dict
def step(x,a,b):x=np.clip((np.asarray(x,float)-a)/(b-a),0,1);return x*x*(3-2*x)
F={
'CaveTroll':A(sink=0.66,cx=.065,eye=(.148,-.30,2.222,.040,.55),lid=(.17,.95),ear=[(.27,-.10,2.22),(.42,.03,2.33)],ear_part=lambda ax,y,z:(ax>.23)&(y>-.16)&(y<.09)&(z>2.13)&(z<2.42),
  line=lambda ax,y:1.998+.098*step(ax,.05,.165),corner=-.13,wide=.30,pivot=(.0,.04,2.02),chin=(.0,-.33,1.88),soft=.10,teeth=(7,.026,.036),
  L=A(Thumb=[(1.03,.23,.97),(.975,.165,.86),(.955,.125,.75)],Index=[(1.29,.14,.70),(1.25,.13,.58),(1.13,.13,.44)],Middle=[(1.30,.31,.68),(1.25,.32,.57),(1.13,.33,.42)],Ring=[(1.30,.43,.66),(1.26,.44,.57),(1.17,.44,.47)])),
'Minotaur':A(sink=0.6,cx=0,eye=(.098,-.335,1.886,.025,.45),lid=(.17,.95),ear=[(.165,-.15,1.96),(.30,-.15,1.955)],ear_part=lambda ax,y,z:(ax>.150)&(y>-.215)&(y<-.085)&(z>1.90)&(z<1.99),
  line=lambda ax,y:1.706+.030*step(y,-.44,-.29),corner=-.285,wide=.12,pivot=(0,-.17,1.80),chin=(0,-.42,1.68),soft=.05,teeth=(9,.013,.018),
  L=A(Thumb=[(.615,.115,1.01),(.60,.105,.94),(.585,.112,.868)],Middle=[(.77,.19,.92),(.73,.18,.83),(.635,.155,.752)])),
'LizardWarrior':A(sink=0.68,cx=0,eye=(.104,-.507,1.680,.026,.35),lid=(.24,.95),
  line=lambda ax,y:1.588-.006*step(y,-.62,-.42),corner=-.385,wide=.20,pivot=(0,-.29,1.565),chin=(0,-.64,1.54),soft=.05,teeth=(17,.014,.030)),
'GoblinShaman':A(sink=0.64,cx=.067,eye=(.064,-.178,1.011,.0205,.6),lid=(.20,.95),ear=[(.115,-.05,1.03),(.27,.04,1.09)],ear_part=lambda ax,y,z:(ax>.105)&(z>.94)&(z<1.12)&(y>-.12)&(y<.08),
  line=lambda ax,y:.8965-.003*step(ax,.02,.06),corner=-.158,wide=.066,pivot=(0,-.07,.945),chin=(0,-.20,.85),soft=.022,teeth=(7,.0075,.013),
  L=A(Thumb=[(.42,-.05,.48),(.397,-.085,.43),(.388,-.096,.383)],Index=[(.487,-.06,.39),(.458,-.075,.34),(.42,-.078,.295)],Middle=[(.495,.0,.385),(.470,-.015,.33),(.405,-.025,.283)])),
'Gargoyle':A(sink=0.42,cx=0,eye=(.100,-.712,1.115,.030,.65),lid=(.17,.95),ear=[(.19,-.51,1.14),(.33,-.50,1.34)],ear_part=lambda ax,y,z:(ax>.185)&(y>-.585)&(y<-.46)&(z>1.05)),
'Hellhound':A(sink=0.6,cx=0,eye=(.080,-.777,.692,.0205,.45),lid=(.20,.95),ear=[(.135,-.665,.86),(.175,-.675,1.02)],ear_part=lambda ax,y,z:(ax>.075)&(z>.835)&(y>-.76)&(y<-.605)),
}
