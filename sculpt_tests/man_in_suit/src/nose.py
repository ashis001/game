# nose close up: colour sheet, sketch, model front | sheet side, sketch side, model side | three quarter  ../work/nose.png
from PIL import Image
z=Image.open('../work/z.png');q=Image.open('../work/z1.png').convert('RGB');C=Image.open('../reference/sheet_calm.png').convert('RGB');s=z.width/2/ (900/6.14*1.0) if 0 else None
L=[Image.open(f'../reference/line_{i}.png').convert('RGB') for i in(0,1)]
o=Image.new('RGB',(2000,1200));Z=600/36;w=500
A=(329.5,171,359.5,207);B=(674,171,704,207)
o.paste(C.resize((w,600),3,box=A),(0,0));o.paste(L[0].resize((w,600),3,box=[(A[0]-300)*10,(A[1]-112)*10,(A[2]-300)*10,(A[3]-112)*10]),(500,0))
o.paste(C.resize((w,600),3,box=B),(0,600));o.paste(L[1].resize((w,600),3,box=[(B[0]-670)*10,(B[1]-112)*10,(B[2]-670)*10,(B[3]-112)*10]),(500,600))
k=z.width/1800;o.paste(z.crop([int(v*k) for v in(1257,430,1443,653)]).convert('RGB').resize((w,600),3),(1000,0));o.paste(z.crop([int(v*k) for v in(1000,1330,1186,1553)]).convert('RGB').resize((w,600),3),(1000,600))
k=q.width/900;o.paste(q.crop([int(v*k) for v in(270,420,480,672)]).resize((w,600),3),(1500,0));o.save('../work/nose.png')
