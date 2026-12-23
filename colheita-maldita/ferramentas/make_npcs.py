from PIL import Image, ImageDraw
import os
base='/home/hatch/workspace/colheita-maldita/v05/Colheita_Maldita/assets/sprites'
NPCS={
 'marta': dict(hair=(178,172,166), torso=(122,74,118), legs=(86,52,84), accent=(46,140,140)),
 'jorge': dict(hair=(38,32,30),   torso=(52,92,150),  legs=(96,70,44), accent=(232,184,64)),
 'lucia': dict(hair=(168,74,44),  torso=(216,222,228),legs=(84,98,120),accent=(196,48,44)),
 'tome':  dict(hair=(196,158,92), torso=(66,110,64),  legs=(54,66,48), accent=(224,122,44)),
 'rita':  dict(hair=(40,36,44),   torso=(196,120,44), legs=(70,58,84), accent=(240,220,120)),
 'anselmo':dict(hair=(210,208,200),torso=(52,50,58),  legs=(44,42,50), accent=(230,226,210)),
 'cida':  dict(hair=(96,52,30),   torso=(44,140,150), legs=(60,80,70), accent=(255,180,90)),
 'beto':  dict(hair=(24,22,20),   torso=(150,60,44),  legs=(52,60,74), accent=(220,220,220)),
 'nina':  dict(hair=(220,170,70), torso=(90,150,90),  legs=(120,90,60),accent=(255,120,140)),
 'onofre':dict(hair=(160,150,140),torso=(110,84,52),  legs=(66,58,44), accent=(140,180,120)),
}
def tint(px,target,base_lum=105):
    r,g,b,a=px; lum=.3*r+.59*g+.11*b
    f=max(.18,min(1.65,lum/base_lum))
    return (min(255,int(target[0]*f)),min(255,int(target[1]*f)),min(255,int(target[2]*f)),a)
for npc,pal in NPCS.items():
    for direction in ['front','back','side']:
        im=Image.open(f'{base}/player_{direction}.png').convert('RGBA')
        w,h=im.size; out=Image.new('RGBA',(w,h)); src=im.load(); dst=out.load()
        for y in range(h):
            for x in range(w):
                r,g,b,a=src[x,y]
                if a<10: dst[x,y]=(0,0,0,0); continue
                lum=.3*r+.59*g+.11*b
                skin=r>150 and g>95 and b>65 and r>g+22
                if lum<=20 or skin:
                    dst[x,y]=(r,g,b,a); continue
                if r>105 and g<85 and b<85 and r>g+45:      # lenço vermelho -> cor do NPC
                    dst[x,y]=tint((r,g,b,a),pal['accent'],95)
                elif y<h*.37 and lum<135:                    # cabelo
                    dst[x,y]=tint((r,g,b,a),pal['hair'],62)
                elif y<h*.70:                                # torso/jaqueta
                    dst[x,y]=tint((r,g,b,a),pal['torso'],92)
                else:                                        # pernas
                    dst[x,y]=tint((r,g,b,a),pal['legs'],80)
        d=ImageDraw.Draw(out)
        if npc=='marta' and direction!='side':  # coque
            d.ellipse([w*.36,0,w*.64,h*.10],fill=pal['hair']+(255,),outline=(70,64,60,255))
        if npc=='lucia' and direction=='front': # cruz do jaleco
            cx,cy=w*.68,h*.47; d.rectangle([cx-2,cy-7,cx+2,cy+7],fill=(196,48,44,255))
            d.rectangle([cx-7,cy-2,cx+7,cy+2],fill=(196,48,44,255))
        if npc=='tome' and direction=='front':  # barba
            d.ellipse([w*.34,h*.285,w*.66,h*.385],fill=(150,108,62,200))
        out.save(f'{base}/npc_{npc}_{direction}.png',optimize=True)
# folha de contato
sheet=Image.new('RGB',(760,300),(74,102,60)); d=ImageDraw.Draw(sheet)
names=['player']+list(NPCS)
for i,n in enumerate(names):
    for j,dirn in enumerate(['front','back','side']):
        p=f'{base}/player_{dirn}.png' if n=='player' else f'{base}/npc_{n}_{dirn}.png'
        im=Image.open(p); im.thumbnail((46,92))
        sheet.paste(im,(20+i*150+j*48,30),im)
    d.text((20+i*150,140),n,fill=(255,240,200))
    if n!='player':
        im=Image.open(f'{base}/npc_{n}_front.png'); im.thumbnail((90,150))
        sheet.paste(im,(30+i*150,165),im)
sheet.save('/home/hatch/workspace/colheita-maldita/qa/npc-sheet.png')
print('npc sprites done')
