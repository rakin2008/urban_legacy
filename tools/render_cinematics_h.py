"""Original stylized cinematic motion plates for Urban Legacy; no external media."""
from PIL import Image,ImageDraw,ImageFont,ImageOps
from pathlib import Path
import math, random, json, subprocess, concurrent.futures, sys
P=Path(__file__).resolve().parents[1]; OUT=P/'assets/cinematics'; TMP=P/'evidence/HV/plates'
OUT.mkdir(exist_ok=True); TMP.mkdir(parents=True,exist_ok=True)
W,H=960,540
FONT=P/'assets/fonts/BarlowCondensed_700Bold.ttf'; BN=P/'assets/fonts/bn.ttf'
def f(s): return ImageFont.truetype(str(FONT),s)
def bn(s): return ImageFont.truetype(str(BN),s)
def lerp(a,b,t):return tuple(int(x+(y-x)*t) for x,y in zip(a,b))
def landscape(seed,theme):
 r=random.Random(seed); im=Image.new('RGB',(W,H)); d=ImageDraw.Draw(im)
 skies={'coast':((36,100,140),(248,205,145)),'hills':((49,89,123),(237,187,134)),'wetland':((38,72,100),(221,191,147)),'city':((31,56,91),(244,177,118)),'night':((11,22,53),(101,85,128))}
 sky=skies.get(theme,((48,91,122),(244,205,151)))
 for y in range(H): d.line((0,y,W,y),fill=lerp(*sky,min(1,y/310)))
 sun=(150+seed%650,120); d.ellipse((sun[0]-29,sun[1]-29,sun[0]+29,sun[1]+29),fill=(255,220,153))
 for i in range(14):
  x=r.randrange(-120,W);y=r.randrange(40,180);l=r.randrange(30,180)
  d.rounded_rectangle((x,y,x+l,y+r.randrange(2,6)),radius=3,fill=lerp(sky[0],sky[1],.7))
 horizon=298
 if theme in ('hills','tea','forest'):
  for row in range(4):
   points=[(-40,H)]; step=60; base=200+row*30
   for x in range(-40,W+80,step): points.append((x,base-r.randrange(15,100)*(1-row*.12)))
   points.extend([(W+80,H),(-40,H)])
   d.polygon(points,fill=lerp((98,139,140),(24,64,58),row/3))
  if theme=='tea':
   for i in range(12):
    y=325+i*18
    d.arc((-150-i*10,y-70,W+200+i*10,y+100),0,180,fill=(98,146,93),width=4+i//5)
 elif theme in ('city','heritage','metro','night','studio'):
  for row in range(2):
   base=300+row*55; x=-20
   while x<W:
    w=r.randrange(30,110); h=r.randrange(55,180) if theme!='heritage' else r.randrange(45,105)
    c=lerp((124,128,137),(42,58,72),row)
    d.rectangle((x,base-h,x+w,base),fill=c)
    d.polygon((x-4,base-h,x+w//2,base-h-12,x+w+4,base-h),fill=lerp(c,(202,164,116),.32))
    for wx in range(x+8,x+w-5,17):
     for wy in range(base-h+15,base-7,22):d.rectangle((wx,wy,wx+6,wy+9),fill=(208,173,119) if r.random()<.4 else (74,96,113))
    x+=w+r.randrange(5,15)
  if theme=='metro':
   d.rectangle((0,318,W,345),fill=(44,62,76));d.line((0,322,W,322),fill=(197,181,151),width=4)
   for x in range(25,W,160): d.rectangle((x,345,x+12,430),fill=(70,79,88))
   d.rounded_rectangle((125,277,805,323),radius=12,fill=(201,215,206))
   d.rectangle((125,309,805,315),fill=(42,128,99))
   for x in range(145,780,55): d.rounded_rectangle((x,285,x+39,302),radius=4,fill=(43,76,96))
  d.polygon([(400,350),(560,350),(960,540),(0,540)],fill=(41,48,57))
  for i in range(7):
   y=365+i*i*4;d.line((480,y,480,y+5+i*2),fill=(230,198,135),width=2+i//3)
 elif theme in ('coast','river','wetland','island'):
  for row in range(3):
   points=[(-50,horizon-row*15)]+[(x,horizon-row*15-r.randrange(0,25)) for x in range(0,W+80,80)]+[(W+80,420),(-50,420)]
   d.polygon(points,fill=lerp((75,124,125),(97,146,148),row*.3))
  for y in range(horizon,H):
   d.line((0,y,W,y),fill=lerp((87,145,151),(21,80,101),(y-horizon)/(H-horizon)))
  for i in range(180):
   y=r.randrange(horizon,H);x=r.randrange(W);l=r.randrange(5,60)*(.3+(y-horizon)/240)
   d.line((x,y,x+l,y),fill=lerp((51,110,128),(164,190,181),r.random()*.6),width=1)
  if theme in ('coast','island'):
   d.polygon([(0,395),(175,375),(450,440),(660,H),(0,H)],fill=(209,172,119))
   d.line([(0,395),(175,375),(450,440),(660,H)],fill=(230,224,191),width=5)
  for i in range(4):
   x=r.randrange(180,800);y=r.randrange(310,410);s=(y-290)/100
   d.polygon([(x-40*s,y),(x+47*s,y),(x+29*s,y+11*s),(x-26*s,y+11*s)],fill=(45,48,52))
   d.rectangle((x-9*s,y-20*s,x+18*s,y),fill=(224,197,159))
  if theme=='island':
   x,y=685,362; d.polygon([(x-105,y),(x+99,y),(x+75,y+18),(x-70,y+18)],fill=(36,57,73))
   for k,w in enumerate([166,132,96]):
    yy=y-21*(k+1);d.rounded_rectangle((x-w/2,yy,x+w/2,yy+20),radius=3,fill=(224,217,184))
    for j in range(int(x-w/2+8),int(x+w/2-8),15):d.rectangle((j,yy+5,j+8,yy+13),fill=(49,82,101))
 else:
  for row in range(4):
   base=280+row*43; d.polygon([(0,base)]+[(x,base+r.randrange(-15,15)) for x in range(0,W+80,80)]+[(W,H),(0,H)],fill=lerp((108,150,102),(47,88,61),row/3))
  for j in range(15):
   y=320+j*15;d.line((0,y,W,y+10),fill=(99,138,74),width=3)
  for x in [100,285,720,850]:
   y=292+r.randrange(-8,20);d.rectangle((x,y-24,x+45,y+12),fill=(198,154,110));d.polygon([(x-5,y-23),(x+22,y-41),(x+52,y-23)],fill=(88,62,53))
 # Foreground trees add a recognizable silhouette and depth.
 if theme not in ('city','metro','night','studio'):
  for i in range(10):
   x= r.choice([r.randrange(-15,180),r.randrange(790,980)]); y=r.randrange(352,530); s=(y-240)/150
   d.line((x,y,x-4*s,y-55*s),fill=(53,56,44),width=max(2,int(5*s)))
   for j in range(7):
    a=x+r.randrange(-18,18)*s;b=y-55*s+r.randrange(-14,14)*s;q=r.randrange(10,20)*s
    d.ellipse((a-q,b-q,a+q,b+q),fill=lerp((24,60,58),(65,105,66),r.random()))
 # Deliberate film-style vignetting by transparent gradient.
 ov=Image.new('RGBA',(W,H)); od=ImageDraw.Draw(ov)
 for y in range(H):
  a=int(22+93*max(0,(y-360)/180))
  od.line((0,y,W,y),fill=(9,20,35,a))
 return Image.alpha_composite(im.convert('RGBA'),ov).convert('RGB')
def label(im,small,title,sub=''):
 d=ImageDraw.Draw(im);d.rectangle((45,86,51,169),fill=(238,184,96));d.text((65,87),small.upper(),font=f(21),fill=(244,192,106),stroke_width=1,stroke_fill=(11,25,41))
 d.text((65,116),title,font=f(46),fill=(250,241,221),stroke_width=2,stroke_fill=(15,28,42))
 if sub:d.text((65,173),sub,font=bn(24),fill=(240,233,218),stroke_width=1,stroke_fill=(15,28,42))
 return im
def cast(im,person,small,title,sub):
 # Existing author-owned game portrait assets, framed against a bespoke scene.
 p=P/'assets/art'/f'{person}.webp'
 if p.exists():
  pic=ImageOps.fit(Image.open(p).convert('RGB'),(300,350),centering=(.5,.32))
  d=ImageDraw.Draw(im);d.rounded_rectangle((584,68,906,441),radius=7,fill=(236,181,99));im.paste(pic,(595,79))
 return label(im,small,title,sub)
def rival(im,name,team,ability,seed):
 d=ImageDraw.Draw(im); colors=[(108,204,211),(236,181,101),(161,154,239),(117,204,152),(231,142,124)]
 c=colors[seed%len(colors)];cx,cy=735,249
 d.rounded_rectangle((558,75,910,442),radius=16,fill=(15,35,50),outline=c,width=3)
 for i in range(4):d.ellipse((cx-113+i*15,cy-113+i*15,cx+113-i*15,cy+113-i*15),outline=lerp(c,(15,35,50),i*.19),width=2)
 # Fictional stylized avatar, sports/arcade iconography only.
 d.ellipse((cx-32,cy-77,cx+32,cy-13),fill=(182,141,110));d.pieslice((cx-35,cy-80,cx+35,cy-4),180,360,fill=(36,45,55))
 d.polygon([(cx-90,cy+80),(cx-72,cy+1),(cx-29,cy-13),(cx+29,cy-13),(cx+72,cy+1),(cx+90,cy+80)],fill=c)
 d.polygon([(cx-35,cy+10),(cx,cy+48),(cx+35,cy+10),(cx,cy+22)],fill=(30,45,61))
 d.text((cx,409),ability,font=f(24),anchor='mm',fill=c)
 label(im,'FICTIONAL ARCADE RIVAL',team,name)
 return im
def finish_card(im,title,sub):
 d=ImageDraw.Draw(im);d.rounded_rectangle((70,104,890,392),radius=18,fill=(18,37,52),outline=(219,174,103),width=2)
 d.text((480,164),'URBAN LEGACY',font=f(27),fill=(231,178,103),anchor='mm')
 d.text((480,238),title,font=f(48),fill=(250,241,224),anchor='mm')
 d.text((480,307),sub,font=bn(26),fill=(227,233,222),anchor='mm')
 return im
themes=['hills','city','tea','coast','river','forest','river','fields','heritage','heritage','river','fields','fields','wetland','heritage','river','fields','heritage','fields','coast','wetland','tea','island']
data=json.loads((P/'story/planning/area_encounter_cinematics_design.json').read_text())
jobs=[]
chapter_names=['COMMERCE COLLEGE','CLASS 5 TO 10','MADHABDI CREW','FAMILY CALLS','PRIVATE FILES','RAN AND RASHMILA']
chapter_themes=['city','fields','studio','city','night','river']
people=['RAN','Tamim','Hyper','Ummamma','RAN','Rashmila']
for i,name in enumerate(chapter_names):
 jobs.append(dict(key=f'chapter_{i}',name=name,theme=chapter_themes[i],person=people[i],kind='chapter',seconds=12,seed=100+i,subtitle='নতুন অধ্যায় শুরু'))
for i,st in enumerate([20,24,25,26,21]):
 jobs.append(dict(key=f'metro_intro_{st}',name=['MIRPUR METRO','PALLABI METRO','KAZIPARA METRO','AGARGAON METRO','EAST METRO'][i],theme='metro',kind='metro',seconds=9,seed=300+i,subtitle='স্টেশন থেকে শহরের পথে'))
for i,x in enumerate(data['area_intros']):
 jobs.append(dict(key=x['seen_key'],name=x['destination'].upper(),theme=themes[i],kind='area',seconds=12,seed=400+i,subtitle='নতুন গন্তব্য',rival=x['fictional_area_boss'],team=x['fictional_rival_team'],ability=x['fantasy_ability']))
for i,x in enumerate(data['chapter_intros']):
 jobs.append(dict(key=x['chapter_id'],name=['CAMPUS DAYS','THE OLD CREW','HPX LEAGUE','COMMUNITY','THE LONG JOURNEY','ISLAND HORIZON'][i],theme=chapter_themes[i],kind='future_chapter',seconds=12,seed=500+i,subtitle='নতুন গল্পের অধ্যায়',rival=x['boss'],team=x['rival_team'],ability=x['fantasy_ability']))
# Mission-specific media belongs to actual new campaign phase W, rather than legacy missions.
def render(j):
 key=j['key']; dest=OUT/(key+'.ogv')
 if dest.exists() and dest.stat().st_size>10000:return key
 seed=j['seed']; sec=j['seconds']//3; theme=j['theme']
 a=label(landscape(seed,theme),'CHAPTER' if j['kind']=='chapter' else 'ARRIVAL' if j['kind'] in ('area','metro') else 'NEW CAMPAIGN',j['name'],j['subtitle'])
 if 'rival' in j:b=rival(landscape(seed+73,theme),j['rival'],j['team'],j['ability'],seed)
 elif 'person' in j:b=cast(landscape(seed+73,theme),j['person'],'YOUR STORY',j['person'],'নিজের দলের সঙ্গে এগিয়ে চলো')
 else:b=label(landscape(seed+73,theme),'CITY TRANSIT','NEXT STOP','শহরের নতুন পথ')
 c=finish_card(landscape(seed+126,theme),j['name'],'নতুন গল্প তোমার অপেক্ষায়')
 imgs=[a,b,c]; cmds=['ffmpeg','-hide_banner','-loglevel','error','-y','-threads','1']
 for i,im in enumerate(imgs):
  path=TMP/f'{key}_{i}.jpg'; im.save(path,quality=92);cmds.extend(['-i',str(path)])
 filters=[]
 for i in range(3):
  filters.append(f"[{i}:v]scale=1440:810,zoompan=z='1.02+on*0.0010':x='(iw-iw/zoom)*{.2+i*.3}':y='(ih-ih/zoom)*0.5':d={sec*24}:s=640x360:fps=24,setsar=1,fade=t=in:st=0:d=0.20,fade=t=out:st={sec-.2}:d=0.20[v{i}]")
 filters.append('[v0][v1][v2]concat=n=3:v=1:a=0[out]')
 cmds+=['-filter_complex_threads','1','-filter_complex',';'.join(filters),'-map','[out]','-an','-c:v','libtheora','-q:v','7','-pix_fmt','yuv420p','-threads','1',str(dest)]
 subprocess.run(cmds,check=True);return key
if __name__=='__main__':
 (OUT/'catalog.json').write_text(json.dumps(jobs,ensure_ascii=False,indent=2))
 with concurrent.futures.ThreadPoolExecutor(max_workers=4) as e:
  for k in e.map(render,jobs):print(k,flush=True)
