# frames + title + sound -> ../final/{OUT}.mp4
import os,shutil,subprocess as sp
from PIL import Image,ImageDraw,ImageFont,ImageFilter
import sound as S
H=os.path.dirname(os.path.abspath(__file__));A=H+'/all';shutil.rmtree(A,ignore_errors=True);os.makedirs(A);n=0
Image.new('RGB',(1920,804)).save(H+'/black.jpg')
def add(p):
    global n;os.symlink(p,f'{A}/{n:05d}.jpg');n+=1
[add(H+'/black.jpg') for _ in range(24)]
for k,c in S.D.items():
    if k=='s11':[add(H+'/black.jpg') for _ in range(32)]
    for f in range(1,c+1):p=f'{H}/fr/{k}/{f:04d}.jpg';assert os.path.exists(p),p;add(p)
[add(H+'/black.jpg') for _ in range(14)]
F=ImageFont.truetype('/System/Library/Fonts/Supplemental/Baskerville.ttc',74);txt='THE REFLECTION';sp_=26
W=sum(F.getlength(c)+sp_ for c in txt)-sp_
def card(b,mir=0):
    im=Image.new('L',(1920,804));d=ImageDraw.Draw(im);x=(1920-W)/2
    for c in txt:d.text((x,330),c,font=F,fill=255);x+=F.getlength(c)+sp_
    m=im.crop((0,320,1920,425)).transpose(Image.FLIP_TOP_BOTTOM);g=Image.linear_gradient('L').resize((1920,105)).point(lambda v:int((255-v)*.30));bl=Image.new('L',(1920,105));bl.paste(m,(0,0),g);im.paste(bl.filter(ImageFilter.GaussianBlur(1.6)),(int(mir),423))
    return Image.merge('RGB',[im.point(lambda v,k=k:int(v*b*k)) for k in(.93,.89,.80)])
os.makedirs(H+'/ti',exist_ok=True)
TF=184 if S.HI else 101;OFF=6.65 if S.HI else 3.3;OUT='toby_horror_hindi' if S.HI else 'toby_horror'
for f in range(TF):
    t=f/24;b=min(1,max(0,(t-.35)/.9));j=0
    for a in(1.55,1.77,2.15):
        if a<=t<a+.09:b*=.35;j=9
    if t>=2.15:j=(1 if t<2.2 else 0)*9+14*min(1,(t-2.15)/(OFF-2.1))   # its mirror image no longer matches
    if t>OFF:b*=(0 if int(t*24)%3 else .5) if t<OFF+.25 else 0
    card(b,j).save(f'{H}/ti/{f:03d}.jpg',quality=97);add(f'{H}/ti/{f:03d}.jpg')
g=f"[0:v]fade=in:24:30,eq=gamma=1.14:saturation=1.03,format=gbrp,split[a][b];[b]curves=all='0/0 .55/0 1/1',gblur=sigma=26[g];[a][g]blend=all_mode=screen:all_opacity=.38,curves=r='0/0 .25/.235 .75/.765 1/1':b='0/.012 .25/.265 .75/.735 1/.98',vignette=angle=PI/5.2,noise=alls=4:allf=t,pad=1920:1080:0:138:black,format=yuv420p[v]"
S_=sp.run(f"cd {H} && python3 sound.py && ffmpeg -v error -y -i audio_raw.wav -af 'volume=4.5dB,aresample=192000,alimiter=limit=0.70:attack=1:release=90:level=disabled,aresample=48000' -t {n/24} audio.wav && ffmpeg -v error -y -framerate 24 -i all/%05d.jpg -i audio.wav -filter_complex \"{g}\" -map '[v]' -map 1:a -c:v libx264 -crf 18 -preset slow -maxrate 14M -bufsize 28M -c:a aac -b:a 256k -movflags +faststart -shortest ../final/{OUT}.mp4",shell=True);print(n,n/24)
