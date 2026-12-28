# sheet_fight.py out.png name name ...: puts test pictures from shots/fight side by side
import sys,os
from PIL import Image
f=[p for p in (f'shots/fight/{n}.png' for n in sys.argv[2:]) if os.path.exists(p)];W,H=960,540;s=Image.new('RGB',(W*2+12,(H+12)*((len(f)+1)//2)-12),'white')
for i,p in enumerate(f):s.paste(Image.open(p).convert('RGB').resize((W,H),Image.LANCZOS),(i%2*(W+12),i//2*(H+12)))
s.save(sys.argv[1]);print(f)
