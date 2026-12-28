import sys
from PIL import Image
o,c,w,*f=sys.argv[1:]; c=int(c); w=int(w); I=[Image.open(x).convert('RGB') for x in f]; h=int(w*I[0].height/I[0].width); S=Image.new('RGB',(c*w,-(-len(I)//c)*h))
for i,a in enumerate(I): S.paste(a.resize((w,h)),(i%c*w,i//c*h))
S.save(o,quality=88)
