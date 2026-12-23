from PIL import Image, ImageDraw
import math
B='/home/hatch/workspace/colheita-maldita/v06/Colheita_Maldita/assets/sprites'
def canvas(w,h): 
    im=Image.new('RGBA',(w,h),(0,0,0,0)); return im,ImageDraw.Draw(im)
# arco (apontando p/ direita, corda à esquerda)
im,d=canvas(70,130)
pts=[]
for i in range(41):
    t=i/40; ang=-1.25+t*2.5
    pts.append((18+math.cos(ang)*30,65+math.sin(ang)*58))
d.line(pts,fill=(122,84,46,255),width=9,joint='curve')
d.line(pts,fill=(160,116,66,255),width=4,joint='curve')
d.line([pts[0],pts[-1]],fill=(235,228,205,255),width=3)
d.rectangle([38,58,52,72],fill=(96,64,36,255))
im.save(f'{B}/weapon_bow.png',optimize=True)
# flecha horizontal
im,d=canvas(90,24)
d.line([8,12,74,12],fill=(150,110,64,255),width=5)
d.polygon([(74,4),(90,12),(74,20)],fill=(196,204,212,255),outline=(110,118,126,255))
d.polygon([(8,12),(22,3),(24,12),(22,21)],fill=(196,64,52,255))
im.save(f'{B}/weapon_arrow.png',optimize=True)
# pistola
im,d=canvas(96,64)
d.rounded_rectangle([18,14,88,34],5,fill=(58,62,68,255),outline=(30,32,36,255),width=3)
d.rectangle([78,20,94,30],fill=(40,42,48,255))
d.polygon([(26,34),(48,34),(42,60),(22,60)],fill=(96,64,40,255),outline=(58,38,22,255))
d.rectangle([30,8,42,15],fill=(40,42,48,255))
for x in range(58,84,7): d.line([x,17,x,31],fill=(90,96,104,255),width=3)
im.save(f'{B}/weapon_pistol.png',optimize=True)
# espingarda
im,d=canvas(150,56)
d.rounded_rectangle([52,16,146,30],6,fill=(70,74,80,255),outline=(36,38,42,255),width=3)
d.rounded_rectangle([66,30,112,42],6,fill=(122,84,46,255),outline=(74,48,26,255),width=3)
d.polygon([(52,20),(14,34),(6,50),(30,52),(56,36)],fill=(140,96,54,255),outline=(74,48,26,255))
d.rectangle([138,12,146,18],fill=(40,42,48,255))
im.save(f'{B}/weapon_shotgun.png',optimize=True)
# rifle
im,d=canvas(160,56)
d.rounded_rectangle([58,18,156,30],5,fill=(52,56,60,255),outline=(28,30,34,255),width=3)
d.polygon([(58,22),(18,36),(10,52),(36,52),(62,34)],fill=(110,76,44,255),outline=(66,44,24,255))
d.rectangle([76,30,92,46],fill=(44,46,50,255))
d.rounded_rectangle([92,6,124,17],5,fill=(36,38,42,255),outline=(90,96,104,255),width=2)
d.ellipse([124,8,132,15],fill=(140,200,235,255))
d.rectangle([148,14,156,20],fill=(36,38,42,255))
im.save(f'{B}/weapon_rifle.png',optimize=True)
# caixa de munição
im,d=canvas(72,60)
d.rounded_rectangle([6,16,66,56],6,fill=(92,104,62,255),outline=(52,62,36,255),width=3)
d.rectangle([6,16,66,28],fill=(74,86,50,255))
for i,x in enumerate((18,32,46)):
    d.polygon([(x,8),(x+5,8),(x+7,20),(x-2,20)],fill=(214,164,64,255),outline=(140,104,36,255))
d.rectangle([24,36,48,48],fill=(232,222,192,255))
im.save(f'{B}/icon_ammo.png',optimize=True)
print('weapons ok')
