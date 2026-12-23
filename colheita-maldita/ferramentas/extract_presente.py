from PIL import Image
import os
src='/home/hatch/workspace/colheita-maldita/presente-v06/artes'
out='/home/hatch/workspace/colheita-maldita/v06/Colheita_Maldita/assets'
os.makedirs(out+'/art',exist_ok=True)
def alpha_from_black(im,thr=28):
    im=im.convert('RGBA');px=im.load();w,h=im.size
    for y in range(h):
        for x in range(w):
            r,g,b,a=px[x,y];lum=max(r,g,b)
            if lum<thr: px[x,y]=(r,g,b,0)
            elif lum<thr+36: px[x,y]=(r,g,b,int(255*(lum-thr)/36))
    return im
# capa (input_1) e logo (input_3)
cover=Image.open(f'{src}/input_file_1.png').convert('RGB')
cover.thumbnail((1280,1280));cover.save(f'{out}/art/cover.webp',quality=86)
logo=alpha_from_black(Image.open(f'{src}/input_file_3.png'))
logo=logo.crop(logo.getbbox());logo.thumbnail((1024,1024))
logo.save(f'{out}/art/logo.webp',quality=90)
# espantalho: folha 4x4 (input_4)
sheet=alpha_from_black(Image.open(f'{src}/input_file_4.png'))
W,H=sheet.size;cw,ch=W//4,H//4
for r in range(4):
    for c in range(4):
        cell=sheet.crop((c*cw,r*ch,(c+1)*cw,(r+1)*ch))
        bbox=cell.getbbox()
        if bbox: cell=cell.crop(bbox)
        cell.thumbnail((220,260))
        cell.save(f'{out}/sprites/scarecrow_{r*4+c}.png',optimize=True)
# props (input_5): grade 3x2 aprox
props=alpha_from_black(Image.open(f'{src}/input_file_5.png'))
W,H=props.size
names=[('prop_lantern',0,0),('prop_corn',1,0),('prop_talisman',2,0),
       ('prop_barrel',0,1),('prop_fence',1,1),('prop_pumpkin',2,1)]
for name,c,r in names:
    cell=props.crop((c*W//3,r*H//2,(c+1)*W//3,(r+1)*H//2))
    bbox=cell.getbbox()
    if bbox: cell=cell.crop(bbox)
    cell.thumbnail((200,240))
    cell.save(f'{out}/sprites/{name}.png',optimize=True)
print('presente extraído:',os.listdir(out+'/art'))
