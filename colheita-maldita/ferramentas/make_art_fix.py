from PIL import Image, ImageDraw, ImageFilter
import random, math
random.seed(42)
B='/home/hatch/workspace/colheita-maldita/v06/Colheita_Maldita/assets/sprites'
def load(n): return Image.open(f'{B}/{n}.png').convert('RGBA')
def texture(im,amount=900,alpha=46):
    d=ImageDraw.Draw(im);w,h=im.size;px=im.load()
    for _ in range(amount):
        x,y=random.randrange(w),random.randrange(h)
        if px[x,y][3]>40:
            c=random.choice([(0,0,0),(255,255,255),(90,60,30)])
            d.point((x,y),fill=c+(alpha,))
            if random.random()<.5: d.point((min(w-1,x+1),y),fill=c+(alpha//2,))
    return im
def outline(im,color=(38,30,20,255)):
    a=im.split()[3]
    grow=a.filter(ImageFilter.MaxFilter(5))
    out=Image.new('RGBA',im.size,(0,0,0,0))
    solid=Image.new('RGBA',im.size,color)
    out.paste(solid,(0,0),grow);out.alpha_composite(im)
    return out
# objetos existentes: textura + contorno estilo atlas
for name,amt in [('plane_wreck',2600),('sign_border',700),('tent',900),
                 ('radio_tower',700),('weapon_bow',300),('weapon_pistol',260),
                 ('weapon_shotgun',340),('weapon_rifle',340),('icon_ammo',260)]:
    im=texture(load(name),amt)
    im=outline(im)
    im.save(f'{B}/{name}.png',optimize=True)
# avião: mais destroço — asa quebrada, fumaça, vegetação por cima
im=load('plane_wreck');d=ImageDraw.Draw(im)
for i in range(46):
    x=random.randint(20,400);y=random.randint(170,232)
    d.line([x,y,x-5,y-16],fill=(70,106,52,255),width=4)
    d.line([x,y,x+6,y-12],fill=(92,128,64,255),width=3)
for i in range(30):
    x=random.randint(60,380);y=random.randint(96,150)
    r=random.randint(3,9);d.ellipse([x-r,y-r,x+r,y+r],fill=(70,66,62,90))
im.save(f'{B}/plane_wreck.png',optimize=True)
# facão (melee)
im=Image.new('RGBA',(110,70),(0,0,0,0));d=ImageDraw.Draw(im)
d.polygon([(30,44),(92,10),(104,16),(52,54)],fill=(205,214,222,255),outline=(96,106,116,255))
d.polygon([(52,54),(104,16),(96,34),(44,60)],fill=(168,178,188,255))
d.line([38,50,96,20],fill=(240,246,250,255),width=3)
d.rounded_rectangle([6,44,36,60],6,fill=(96,64,40,255),outline=(58,38,22,255),width=3)
for x in (14,22,30): d.line([x,46,x,58],fill=(70,46,28,255),width=3)
im=outline(texture(im,220));im.save(f'{B}/icon_machete.png',optimize=True)
# picareta
im=Image.new('RGBA',(96,96),(0,0,0,0));d=ImageDraw.Draw(im)
d.line([24,88,62,34],fill=(140,96,54,255),width=11)
d.line([24,88,62,34],fill=(170,122,72,255),width=5)
pts=[]
for i in range(31):
    t=i/30;ang=-2.5+t*2.2
    pts.append((62+math.cos(ang)*34,34+math.sin(ang)*26))
d.line(pts,fill=(150,158,166,255),width=10,joint='curve')
d.line(pts,fill=(198,206,214,255),width=4,joint='curve')
im=outline(texture(im,220));im.save(f'{B}/icon_pickaxe.png',optimize=True)
print('art fix ok')
