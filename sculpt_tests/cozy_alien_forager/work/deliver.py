from PIL import Image,ImageDraw,ImageFont
B='/Users/nitishpradhan/Desktop/game/sculpt_tests/cozy_alien_forager/'
S=Image.open(B+'reference/sheet.png').convert('RGB');G=Image.open(B+'work/big.png').convert('RGB')
F=ImageFont.truetype('/System/Library/Fonts/Helvetica.ttc',26);n=6;ch=721
def cell(c,r,x0,x1):return G.crop((int(c*900+x0),int(r*ch+24),int(c*900+x1),int((r+1)*ch-4)))
R=[('Front',(185,138,310,402),cell(1,3,170,730)),('Back',(860,138,310,402),cell(3,3,170,730)),('Side',(572,138,212,402),cell(2,3,230,680)),('Face',(222,155,236,150),cell(0,1,0,900))]
H=860;o=Image.new('RGB',(2760,1830),(60,56,52));d=ImageDraw.Draw(o)
for (t,b,m),(X,Y,h) in zip(R,[(10,10,H),(1390,10,H),(10,920,H),(1160,920,500)]):
    a=S.crop((b[0],b[1],b[0]+b[2],b[1]+b[3]));a=a.resize((round(a.width*h/a.height),h),3);m=m.resize((round(m.width*h/m.height),h),3)
    if t=='Face':m=m.resize((790,round(790*m.height/m.width)),3)
    o.paste(a,(X,Y+40));o.paste(m,(X+a.width+6,Y+40));d.text((X+6,Y+4),t+': sheet left, model right',fill='white',font=F);print(t,X+a.width+6+m.width)
o.save(B+'models/alien_picture.png')
