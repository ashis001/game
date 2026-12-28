from PIL import Image
import os; H=os.path.dirname(os.path.abspath(__file__)); G=H+'/../game/'; T=Image.open(G+'assets/world/title.png')
for src,out,size,tw,x,y in (('L2','cover_landscape_1920x1080',(1920,1080),1010,860,330),('P2','cover_portrait_800x1200',(800,1200),720,40,70),('Q2','cover_square_800x800',(800,800),600,190,10)):
    a=Image.open(G+'shots/%s.png'%src).convert('RGB').resize(size,Image.LANCZOS); t=T.resize((tw,tw*T.height//T.width),Image.LANCZOS); a.paste(t,(x,y),t); a.save(H+'/'+out+'.png')
    if src=='L2': a.resize((1280,720),Image.LANCZOS).save(H+'/load.jpg',quality=82)
