from PIL import Image;import glob
f=sorted(glob.glob('shots/poses/*.png'));W,H=300,300
if f:
    s=Image.new('RGB',(W*8,H*((len(f)+7)//8)))
    for i,p in enumerate(f):s.paste(Image.open(p).convert('RGB').crop((280,0,1000,720) if len(__import__("sys").argv)<2 else (160,0,1120,720)).resize((W,H)),(i%8*W,i//8*H))
    s.save('shots/poses.png');print(len(f))
