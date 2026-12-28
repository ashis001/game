import sys
from PIL import Image
p=sys.argv[1]
names=[f'{p}_idle_25_01.png']+[f'{p}_walk_25_{f:02d}.png' for f in (9,25)]+[f'{p}_walk_90_{f:02d}.png' for f in (9,25)]
W=Image.new('RGB',(2100,600))
for i,n in enumerate(names): W.paste(Image.open(n).convert('RGB'),(420*i,0))
W.save(p+'_sheet.png')
