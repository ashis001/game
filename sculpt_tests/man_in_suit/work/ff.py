from PIL import Image
a=Image.open('../work/f.png')
o=Image.new('RGB',(1800,1400))
for i,b in enumerate([(250,170,650,480),(1150,170,1550,480),(230,740,630,1050),(1130,740,1530,1050)]):o.paste(a.crop(b).resize((900,698),3),((i%2)*900,(i//2)*700))
o.save('../work/ff.png')
