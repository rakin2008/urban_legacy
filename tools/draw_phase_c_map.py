import json, math, sys
from PIL import Image,ImageDraw,ImageFont
from pathlib import Path
source=Path(sys.argv[1] if len(sys.argv)>1 else 'layout11.json')
data=json.loads(source.read_text())
im=Image.new('RGB',(1600,1080),'#111c25');d=ImageDraw.Draw(im)
fontdir='/usr/share/fonts/truetype/dejavu/'
def font(n,b=False):return ImageFont.truetype(fontdir+('DejaVuSans-Bold.ttf' if b else 'DejaVuSans.ttf'),n)
def text(x,y,s,n=20,c='#e6eced',b=False):d.text((x,y),s,font=font(n,b),fill=c)
text(44,31,'URBAN LEGACY',36,b=True)
text(46,81,'PHASE C  /  GENERATED WORLD LAYOUT',19,'#9fb9c8',True)
text(46,110,'15 km × 15 km  •  225 km²  •  technical map, not a gameplay screenshot',18,'#c1cccf')
palette=[(88,108,105),(109,137,77),(75,101,78),(54,100,79),(181,162,119)]
def render(bounds,size,overview=False):
    x0,z0,x1,z1=bounds
    m=Image.new('RGB',(size,size),'#66795b');p=ImageDraw.Draw(m)
    scale=size/(x1-x0)
    def xy(x,z):return ((x-x0)*scale,(z-z0)*scale)
    radius=max(3,100*scale*.78)
    for x,z,r,h,w,old in data['cells']:
        if x<x0-150 or x>x1+150 or z<z0-150 or z>z1+150:continue
        cx,cy=xy(x,z)
        color=(44,115,137) if w>.53 else tuple(int(min(255,max(0,c+h*.72))) for c in palette[r])
        if old:color=(117,123,126)
        p.rectangle((cx-radius,cy-radius,cx+radius,cy+radius),fill=color)
    for i,line in enumerate(data['roads']):
        if overview and (i//2)%5!=0:continue
        pts=[xy(x,z) for x,z in line if z0-100<z<z1+100 and x0-100<x<x1+100]
        if len(pts)>1:p.line(pts,fill='#b2b6ae' if overview else '#444b50',width=1 if overview else max(2,int(scale*15)),joint='curve')
    for line in data['arterials']:
        pts=[xy(x,z) for x,z in line if z0-100<z<z1+100 and x0-100<x<x1+100]
        if len(pts)>1:p.line(pts,fill='#f3ce86',width=max(2,int(scale*15)),joint='curve')
    if not overview:
        for line in data['diagonals']:
            pts=[xy(x,z) for x,z in line if z0-100<z<z1+100 and x0-100<x<x1+100]
            if len(pts)>1:p.line(pts,fill='#565e63',width=max(2,int(scale*6)),joint='curve')
        for name in ['roundabout','flyover']:
            x,z=data[name];cx,cy=xy(x,z)
            p.ellipse((cx-8,cy-8,cx+8,cy+8),outline='#ffdc90',width=3)
            p.text((cx+12,cy-12),name.title(),font=font(14,True),fill='#faf1d5',stroke_width=2,stroke_fill='#243137')
    if overview:
        for i,(name,x,z) in enumerate(data['destinations'],1):
            cx,cy=xy(x,z)
            p.ellipse((cx-12,cy-12,cx+12,cy+12),fill='#142734',outline='#f3db9c',width=2)
            p.text((cx,cy),str(i),font=font(13,True),fill='#ffffff',anchor='mm')
    return m
overview=render((-7500,-7500,7500,7500),850,True);im.paste(overview,(46,157))
d.rectangle((45,156,896,1007),outline='#9aaeb4',width=2)
# 3 km scale bar
d.rectangle((65,957,235,965),fill='#f8f5e5')
text(65,971,'3 km',16,'#fff5de',True)
text(860,171,'N',22,'#fff5de',True)
detail=render((300,500,1900,2100),444)
im.paste(detail,(928,173));d.rectangle((927,172,1372,617),outline='#90aab4',width=2)
text(928,143,'URBAN DETAIL  /  1.6 KM',19,b=True)
text(928,642,'20 RESERVED DESTINATION ANCHORS',17,b=True)
for j,(name,x,z) in enumerate(data['destinations']):
    col=j//10;row=j%10
    text(930+col*318,680+row*27,f'{j+1:02d}  {name}',17)
# legend in slim space beside detail
for j,(label,col) in enumerate(zip(['City','Village','Hill','Woodland','Coast','Old hubs'],palette+[(117,123,126)])):
    y=183+j*43
    d.rounded_rectangle((1395,y,1417,y+22),radius=4,fill=col)
    text(1425,y-1,label,16)
text(1392,466,'Gold: arterials',15,'#f3ce86')
text(1392,498,'Gray: roads',15,'#c2cbce')
text(928,974,'Reserved anchors are not finished destination attractions.',16,'#9fb9c8')
text(46,1030,'Layout generated from Godot world coordinates  •  region shading & overview road sampling for readability',17,'#a4b6be')
im.save(sys.argv[2] if len(sys.argv)>2 else 'UrbanLegacy_PhaseC_Map.png')
