from PIL import Image
z=Image.open('../work/z.png').resize((1800,1800));q=Image.open('../work/z1.png').resize((900,900))
L=[Image.open(f'../reference/line_{i}.png').convert('RGB') for i in(0,1)]
o=Image.new('RGB',(1800,1650),(255,255,255));o.paste(L[0].resize((610,900)),(145,-20));o.paste(z.crop((900,0,1800,825)),(900,0));o.paste(q.crop((0,40,900,865)),(0,825));o.paste(z.crop((900,900,1800,1725)),(900,825));o.save('../work/zz.png')
