from PIL import Image;import os
f=[p for p in('run','first_person','tower','climb','scene','kala') if os.path.exists(f'shots/p_{p}.png')];W,H=960,540;s=Image.new('RGB',(W*2+12,(H+12)*((len(f)+1)//2)-12),'white')
for i,p in enumerate(f):s.paste(Image.open(f'shots/p_{p}.png').convert('RGB').resize((W,H),Image.LANCZOS),(i%2*(W+12),i//2*(H+12)))
s.save('../art/level1/Level1_green.png');print(f)
