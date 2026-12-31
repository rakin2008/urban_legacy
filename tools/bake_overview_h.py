"""Render original layout11 Godot geometry to a no-label cached UI texture."""
import json,sys
from pathlib import Path
from PIL import Image, ImageDraw
src=Path(sys.argv[1]); dest=Path(sys.argv[2])
d=json.loads(src.read_text())
size=1024
scale=size/15000.
im=Image.new("RGB",(size,size),(30,43,46))
draw=ImageDraw.Draw(im)
palette=[(68,87,91),(77,100,66),(57,84,72),(43,83,66),(146,128,89)]
def xy(x,z):return ((x+7500)*scale,(z+7500)*scale)
for x,z,region,height,water,legacy in d["cells"]:
 cx,cy=xy(x,z)
 color=(42,99,126) if water>.5 else tuple(int(max(0,min(255,c+height*.55))) for c in palette[region])
 if legacy:color=(84,96,98)
 radius=100*scale*.75
 draw.rectangle((cx-radius,cy-radius,cx+radius,cy+radius),fill=color)
for i,road in enumerate(d["roads"]):
 if (i//2)%5:continue
 draw.line([xy(*p) for p in road],fill=(123,139,136),width=1,joint="curve")
for line in d["diagonals"]:
 draw.line([xy(*p) for p in line],fill=(125,143,139),width=1,joint="curve")
for line in d["arterials"]:
 draw.line([xy(*p) for p in line],fill=(203,183,125),width=3,joint="curve")
for k in ("roundabout","flyover"):
 x,y=xy(*d[k])
 draw.ellipse((x-3,y-3,x+3,y+3),outline=(209,199,168),width=1)
im.save(dest,optimize=True)
print("Overview texture",dest,im.size,"original layout",len(d["roads"]),"road traces")
