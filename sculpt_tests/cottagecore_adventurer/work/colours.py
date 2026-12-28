# colours.py [mode]: colour of the sheet and of the front match picture at the same places
import sys,numpy as np
from PIL import Image
R='/Users/nitishpradhan/Desktop/game/sculpt_tests/cottagecore_adventurer/';m=sys.argv[1] if len(sys.argv)>1 else 'light'
S=np.asarray(Image.open(R+'reference/sheet.png').convert('RGB')).astype(int);r=Image.open(R+f'src/out_adventurer/{m}_match0_raw.png').convert('RGB').resize((306,427),3);T=np.asarray(r).astype(int)
for n,x,y,q in [('forehead',300,216,2),('cheek',272,238,2),('chin',296,256,2),('hat',300,150,3),('brimtop',290,171,1),('under',225,215,3),('band',290,162,1),('hair',255,203,3),('hairR',345,235,2),('scarf',290,280,3),('scarfend',333,325,2),('green',262,345,5),('greenR',320,400,4),('sleeve',220,325,3),('shirt',188,350,3),('strap',262,302,2),('bag',375,400,3),('trouser',262,440,3),('trouserR',335,478,3),('patchO',257,458,3),('patchG',335,458,3),('boot',268,520,2),('toe',250,533,3),('hand',170,380,2)]:
    f=lambda I,a,b:np.median(I[b-q:b+q+1,a-q:a+q+1].reshape(-1,3),0).astype(int);a=f(S,x,y);b=f(T,x-143,y-128);print('%-9s sheet #%02x%02x%02x  model #%02x%02x%02x  ratio %s'%(n,*a,*b,np.round((a/255.)**2.2/((b/255.)**2.2+1e-3),2)))
