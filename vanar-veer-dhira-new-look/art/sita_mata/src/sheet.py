# sheet.py: hand-over picture. python3 sheet.py <folder/name of view.py's pictures> <out.png>
import sys,os;from PIL import Image,ImageDraw,ImageFont
A=os.path.dirname(os.path.abspath(__file__));R=Image.open(A+'/../reference/Sita_Mata_face_sheet.png').convert('RGB');o,out=sys.argv[1:3]
def on(n):q=Image.open(o+'_%s.png'%n).convert('RGBA');b=Image.new('RGBA',q.size,(246,238,222,255));b.alpha_composite(q);return b.convert('RGB')
def box(mx,cy,u,cx,cz,w,h):return R.crop(tuple(int(round(v)) for v in(mx+(cx-w/2)/u,cy-(cz+h/2)/u,mx+(cx+w/2)/u,cy-(cz-h/2)/u)))
B=dict(m=box(394.1,685.8,1/.9216,-91,120,632,944),s=box(630,327.5,2.775,70,105,640,860),r=box(710.6,652,2.846,0,75,640,800),e=box(710.6,969.5,2.88,0,75,640,800))
def row(c,h):
    q=[(i.resize((round(i.width*h/i.height),h),3),t) for i,t in c];W=sum(i.width for i,_ in q)+10*(len(q)-1);r=Image.new('RGB',(W,h+40),(250,246,236));d=ImageDraw.Draw(r);x=0;f=ImageFont.truetype('/System/Library/Fonts/Helvetica.ttc',26)
    for i,t in q:r.paste(i,(x,40));d.text((x+8,6),t,fill=(70,40,20),font=f);x+=i.width+10
    return r
a=row([(B['m'],'Sheet'),(on('m'),'3D'),(B['s'],'Sheet, side'),(on('s'),'3D, side')],1100);b=row([(B['r'],'Sheet, resolute'),(on('r'),'3D, resolute'),(B['e'],'Sheet, serene'),(on('e'),'3D, serene'),(on('b'),'3D, blink'),(on('t'),'3D, talking')],620)
W=max(a.width,b.width);a,b=(q if q.width==W else q.resize((W,round(q.height*W/q.width)),3) for q in(a,b));i=Image.new('RGB',(W,a.height+b.height+8),(250,246,236));i.paste(a,(0,0));i.paste(b,(0,a.height+8));i.save(out)
