from PIL import Image
import numpy as np
from scipy import ndimage
import os, json
src='/home/hatch/workspace/colheita-maldita/original/Colheita_Maldita/assets/concept/atlas_conceitual.png'
out='/home/hatch/workspace/colheita-maldita/v02/Colheita_Maldita/assets/sprites'
im=Image.open(src).convert('RGBA'); a=np.asarray(im)
mask=ndimage.binary_dilation(a[:,:,3]>35, iterations=2)
lab,n=ndimage.label(mask); objs=ndimage.find_objects(lab)
items=[]
for i,sl in enumerate(objs,1):
    area=int((lab[sl]==i).sum()); y0,y1=sl[0].start,sl[0].stop; x0,x1=sl[1].start,sl[1].stop
    if area>220 and (x1-x0)>10 and (y1-y0)>10: items.append((y0,x0,y1,x1))
items.sort()
names={
0:'tile_grass_flowers',2:'tile_grass',1:'tile_dirt_edge',7:'tile_dirt',8:'tile_stone_dirt',3:'tile_asphalt',4:'tile_road_cracked',9:'tile_gravel',10:'tile_dirt_grass',5:'tile_stream',11:'tile_shore',
12:'tree_green',15:'tree_green2',16:'tree_autumn',14:'tree_pink',13:'tree_pine',20:'stump',25:'rock_big',31:'rock_small',19:'bush',23:'bush_berries',21:'bush2',22:'bush_flowers',24:'mailbox',17:'lamp',26:'barrier',18:'car',28:'fence',27:'fence2',30:'plant_sprout_wild',
32:'house',34:'barn',33:'house_ruined',36:'store',35:'clinic',37:'tower',38:'greenhouse',
39:'crate',40:'crate2',41:'barrel',44:'campfire',47:'bed',48:'workbench',50:'shelf',43:'barrel_blue',49:'spool',46:'well',53:'fence_small',52:'sign',54:'bench',55:'trash',51:'cart',
57:'player_front',56:'player_back',58:'player_side',59:'player_side2',
61:'zombie1_front',62:'zombie1_back',75:'zombie1_side',64:'zombie2_front',65:'zombie2_back',69:'zombie2_side',67:'zombie3_front',66:'zombie3_back',70:'zombie3_side',63:'zombie4_front',68:'zombie5_front',71:'zombie6_front',76:'zombie6_side',60:'zombie_brute',
81:'cow',88:'chicken',89:'pig',82:'sheep',90:'dog',84:'horse',
83:'crop_sprout',78:'crop_corn_mid',79:'crop_corn',91:'crop_tomato_mid',80:'crop_tomato',95:'crop_pumpkin_mid',92:'crop_pumpkin',85:'crop_pumpkins',93:'soil',86:'soil2',96:'sunflowers',
115:'icon_axe',114:'icon_hammer',104:'icon_watering',99:'icon_lantern',100:'icon_flashlight',108:'icon_medkit',109:'icon_can',113:'icon_backpack',136:'icon_map',102:'icon_shovel',103:'icon_hoe',98:'icon_fishing',111:'icon_rope',116:'icon_key'
}
manifest={}
for idx,name in names.items():
    y0,x0,y1,x1=items[idx]
    # tighten to real alpha
    sub=a[y0:y1,x0:x1]; ys,xs=np.where(sub[:,:,3]>8)
    yy0,yy1,xx0,xx1=ys.min(),ys.max()+1,xs.min(),xs.max()+1
    crop=im.crop((x0+xx0,y0+yy0,x0+xx1,y0+yy1))
    if name.startswith('tile_'):
        w,h=crop.size; s=min(w,h)-14; left=(w-s)//2; top=(h-s)//2
        crop=crop.crop((left,top,left+s,top+s)).resize((64,64),Image.LANCZOS)
        # tiles must be opaque
        bg=Image.new('RGBA',(64,64),(70,90,55,255)); bg.alpha_composite(crop); crop=bg
    crop.save(os.path.join(out,name+'.png'),optimize=True)
    manifest[name]={'index':idx,'size':crop.size}
print(json.dumps(manifest,indent=1))
print('files',len(manifest))
