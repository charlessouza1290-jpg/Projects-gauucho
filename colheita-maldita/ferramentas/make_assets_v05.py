from PIL import Image, ImageDraw
import math, random
B='/home/hatch/workspace/colheita-maldita/v05/Colheita_Maldita/assets/sprites'
random.seed(7)
def load(n): return Image.open(f'{B}/{n}.png').convert('RGBA')

# placa de fronteira: poste + tábuas com seta
im=Image.new('RGBA',(150,170),(0,0,0,0)); d=ImageDraw.Draw(im)
d.rectangle([68,58,82,168],fill=(96,66,40,255),outline=(58,38,22,255),width=3)
for i,(y,w) in enumerate([(18,138),(52,118)]):
    x0=75-w//2
    d.rounded_rectangle([x0,y,x0+w,y+30],5,fill=(128,92,54,255),outline=(70,48,28,255),width=3)
    for k in range(14):
        gx=x0+6+random.random()*(w-12); gy=y+5+random.random()*20
        d.line([gx,gy,gx+12,gy+1],fill=(104,72,42,160),width=2)
    # seta entalhada
    ay=y+15
    if i==0: d.polygon([(x0+w-26,ay-8),(x0+w-8,ay),(x0+w-26,ay+8)],fill=(255,226,160,255))
    else: d.polygon([(x0+26,ay-8),(x0+8,ay),(x0+26,ay+8)],fill=(255,226,160,255))
d.ellipse([52,158,98,170],fill=(70,96,54,255))
im.save(f'{B}/sign_border.png',optimize=True)

# destroços do avião: fuselagem quebrada, asa, cauda, ferrugem
im=Image.new('RGBA',(420,240),(0,0,0,0)); d=ImageDraw.Draw(im)
d.ellipse([30,196,390,236],fill=(60,50,40,120))                 # sombra/terra queimada
d.polygon([(60,190),(150,120),(330,104),(392,150),(360,196),(120,206)],fill=(168,176,182,255),outline=(70,78,84,255))
d.polygon([(150,120),(330,104),(392,150),(300,142),(180,150)],fill=(196,204,210,255))
d.polygon([(96,196),(40,120),(86,104),(150,178)],fill=(140,150,158,255),outline=(70,78,84,255))  # asa
d.polygon([(330,104),(392,40),(416,52),(392,150)],fill=(178,64,52,255),outline=(96,36,30,255))    # cauda vermelha
d.polygon([(352,96),(392,52),(404,60),(380,116)],fill=(240,235,225,255))
for i in range(7):  # janelinhas
    x=170+i*30; d.rounded_rectangle([x,128,x+17,146],5,fill=(44,58,70,255),outline=(110,118,124,255),width=2)
d.rounded_rectangle([128,140,162,196],8,fill=(52,62,72,255),outline=(110,118,124,255),width=3)     # porta aberta
for i in range(90):  # ferrugem e sujeira
    x=random.randint(50,390); y=random.randint(104,204)
    r=random.randint(2,7); d.ellipse([x-r,y-r,x+r,y+r],fill=(150,84,50,random.randint(60,150)))
for i in range(26):  # mato crescendo
    x=random.randint(30,400); y=random.randint(196,228)
    d.line([x,y,x-4,y-14],fill=(74,110,56,255),width=3); d.line([x,y,x+5,y-11],fill=(92,128,66,255),width=3)
im.save(f'{B}/plane_wreck.png',optimize=True)

# torre de rádio: torre de vigia + antena + prato
tower=load('tower'); im=Image.new('RGBA',(190,330),(0,0,0,0)); d=ImageDraw.Draw(im)
t=tower.copy(); t.thumbnail((150,230)); im.alpha_composite(t,(20,100))
d.line([95,104,95,18],fill=(90,96,102,255),width=6)
for y in (34,52,70):
    d.line([95-(y//2),y,95+(y//2),y],fill=(120,128,134,255),width=4)
d.ellipse([118,44,168,84],fill=(196,204,210,255),outline=(90,96,102,255),width=4)
d.line([143,64,168,50],fill=(90,96,102,255),width=4)
d.ellipse([88,8,102,22],fill=(224,64,52,255))
im.save(f'{B}/radio_tower.png',optimize=True)

# tenda dos exilados
im=Image.new('RGBA',(190,150),(0,0,0,0)); d=ImageDraw.Draw(im)
d.ellipse([8,128,182,148],fill=(60,80,46,140))
d.polygon([(95,18),(178,132),(12,132)],fill=(122,116,78,255),outline=(74,70,46,255))
d.polygon([(95,18),(178,132),(95,132)],fill=(104,98,64,255))
d.polygon([(95,66),(126,132),(64,132)],fill=(46,42,30,255))
d.polygon([(95,66),(126,132),(95,132)],fill=(62,56,40,255))
d.line([95,18,95,66],fill=(74,70,46,255),width=4)
for x in (30,160):
    d.line([x,132,x-12 if x<95 else x+12,144],fill=(90,80,60,255),width=3)
im.save(f'{B}/tent.png',optimize=True)

# machado reforçado: machado do atlas com faixa de ferro e brilho
im=load('icon_axe'); d=ImageDraw.Draw(im); w,h=im.size
d.rectangle([w*.52,h*.06,w*.98,h*.30],fill=(200,208,216,90))
d.line([w*.30,h*.62,w*.62,h*.30],fill=(150,158,166,255),width=5)
im.save(f'{B}/icon_axe2.png',optimize=True)
# regador grande: maior e azul reforçado
im=load('icon_watering'); big=im.resize((round(im.width*1.25),round(im.height*1.25)),Image.LANCZOS)
d=ImageDraw.Draw(big); d.ellipse([big.width*.62,big.height*.08,big.width*.92,big.height*.34],fill=(120,190,235,160))
big.save(f'{B}/icon_watering2.png',optimize=True)
print('assets v05 ok')
