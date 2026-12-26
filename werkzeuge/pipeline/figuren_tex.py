#!/usr/bin/env python3
"""Wandelt die Rocketbox-Texturen (MIT, Microsoft) in kleine WebP-Dateien um.
Police_Female_02 ist eine Kopie des Ordners Security_Female_01 (gleiche Dateien, hier mit der Aufschrift WACHE).
Farbe -> <k>_<teil>_f.webp, Normale (RG) + Glanz (B) -> <k>_<teil>_n.webp. Uniformen bekommen die Aufschrift WACHE."""
import os,sys,glob
from multiprocessing import Pool
import numpy as np
from PIL import Image,ImageDraw,ImageFont
R='/home/user/lager/rocketbox/avatare/';Z='/home/user/spiel/figuren/tex/';SCHRIFT='/home/user/spiel/schrift/BarlowCondensed-SemiBold.ttf'
HAUPT={'Female_Adult_04','Male_Adult_20','Female_Adult_07','Male_Adult_04','Gardener_Male_01','Male_Adult_05','Female_Adult_09','Female_Adult_14','Male_Adult_03','Business_Male_04','Police_Male_03','Pilot_Male_03','Police_Female_02'}
TEIL={'body':'koerper','head':'kopf','opacity':'haar','helmet':'helm','tools':'werkzeug','equipment':'ausruestung','equpiment':'ausruestung','hat':'hut','glasses':'brille'}
IMPORT='''[remap]

importer="texture"
type="CompressedTexture2D"

[params]

compress/mode=2
compress/high_quality=%s
compress/lossy_quality=0.7
compress/normal_map=0
compress/channel_pack=0
mipmaps/generate=true
mipmaps/limit=-1
roughness/mode=0
process/fix_alpha_border=true
process/premult_alpha=false
process/size_limit=0
detect_3d/compress_to=0
'''
def lade(p,g,modus='RGB'):
    b=Image.open(p).convert(modus);return b.resize((g,g),Image.LANCZOS) if b.width!=g else b
def schild(b,mitte,w,h,winkel,rand=0,text='WACHE'):
    """Deckt eine alte Aufschrift mit Stoff-Farbe ab und schreibt WACHE darueber."""
    a=np.asarray(b,np.float32);x,y=int(mitte[0]),int(mitte[1]);u=a[max(0,y-int(h*2)):y+int(h*2),max(0,x-int(w)):x+int(w)].reshape(-1,3);d=u[u.sum(1)<200];f=np.median(d,0) if len(d) else np.array([30,30,34.])
    m=4;t=Image.new('RGBA',(int((w+10)*m),int((h+8)*m)),(0,0,0,0));z=ImageDraw.Draw(t);z.rectangle([0,0,t.width-1,t.height-1],fill=tuple(int(c) for c in f)+(255,))
    if rand:z.rectangle([3*m,2*m,t.width-3*m,t.height-2*m],outline=(222,224,230,255),width=int(rand*m))
    g=int(h*m*1.05);s=ImageFont.truetype(SCHRIFT,g);bb=z.textbbox((0,0),text,font=s);k=min((w*.88*m)/(bb[2]-bb[0]),(h*.80*m)/(bb[3]-bb[1]));s=ImageFont.truetype(SCHRIFT,int(g*k));bb=z.textbbox((0,0),text,font=s)
    z.text(((t.width-bb[2]-bb[0])/2,(t.height-bb[3]-bb[1])/2),text,font=s,fill=(222,224,230,255));t=t.rotate(winkel,expand=True,resample=Image.BICUBIC);t=t.resize((t.width//m,t.height//m),Image.LANCZOS)
    b.paste(t,(x-t.width//2,y-t.height//2),t)
def wappen(b,x0=1330,y0=1500):
    """Aermelabzeichen: Kompassrose und WACHE statt der urspruenglichen Aufschrift (Masse in Fuenftel-Pixeln ab x0,y0)."""
    k=b.crop((x0,y0,x0+200,y0+190)).resize((1000,950),Image.LANCZOS);z=ImageDraw.Draw(k);d=(27,22,25);g=(214,184,52);w=(214,216,222)
    z.ellipse([222,275,628,681],fill=d);z.rectangle([612,282,716,672],fill=d);z.ellipse([232,285,618,671],outline=g,width=11);z.ellipse([262,315,588,641],outline=(150,130,44),width=4)
    from math import sin,cos,pi
    for r,ver in ((92,pi/4),(150,0)):
        p=[(425+(r if i%2==0 else r*.26)*cos(i*pi/4+ver),478+(r if i%2==0 else r*.26)*sin(i*pi/4+ver)) for i in range(8)];z.polygon(p,fill=(150,152,160) if ver else w)
    for i in range(4):z.polygon([(425,478),(425+150*cos(i*pi/2),478+150*sin(i*pi/2)),(425+39*cos(i*pi/2+pi/4),478+39*sin(i*pi/2+pi/4))],fill=(120,122,130))
    s=ImageFont.truetype(SCHRIFT,96);t=Image.new('L',(380,100),0);q=ImageDraw.Draw(t);bb=q.textbbox((0,0),'WACHE',font=s);q.text(((380-bb[2]-bb[0])/2,(100-bb[3]-bb[1])/2),'WACHE',font=s,fill=255);t=t.rotate(-90,expand=True);k.paste(w,(614,287),t)
    b.paste(k.resize((200,190),Image.LANCZOS),(x0,y0))
def blau(b):
    """Dunkler Stoff wird marineblau, Haut und helle Streifen bleiben."""
    a=np.asarray(b,np.float32);l=a.mean(2,keepdims=True);s=a.max(2,keepdims=True)-a.min(2,keepdims=True);m=np.clip((95-l)/30,0,1)*np.clip((26-s)/10,0,1);n=l*1.25*np.array([.66,.78,1.06])+np.array([3,5,10.])
    return Image.fromarray(np.clip(a*(1-m)+n*m,0,255).astype(np.uint8))
def mach(name):
    o=R+name+'/';k=[f for f in os.listdir(o) if f.endswith('_body_color.tga')];k.sort();kz=k[0].split('_')[0];h=name in HAUPT;aus=[]
    def suche(teil,art):
        for n in (f'{kz}_{teil}_{art}.tga',f'{kz}_{teil}_{art}_a.tga'):
            if os.path.exists(o+n):return o+n
        q=glob.glob(o+f'*_{teil}_{art}.tga')+glob.glob(o+f'*_{teil}_{art}_a.tga')+glob.glob(o+f'*_{teil}_opacity_{art}.tga');return q[0] if q else None
    for te,zi in TEIL.items():
        f=suche(te,'color')
        if not f:continue
        haar=te in('opacity','glasses');gf={'koerper':1024,'kopf':1024 if h else 512,'haar':512}.get(zi,512);b=lade(f,2048 if (name.startswith('Police') and te in('body','head')) or (name=='Police_Female_02' and te=='hat') else gf,'RGBA' if haar else 'RGB')
        if name=='Police_Male_03' and te=='body':
            schild(b,(1023,443),246,78,180,3);schild(b,(1251.7,1157.4),74,21,8,1.4);b=blau(b)
        if name=='Police_Male_03' and te=='head':schild(b,(1421,1912),100,33,0);wappen(b);b=blau(b)
        if name=='Police_Female_01' and te=='body':
            schild(b,(976,912),146,44,-2);schild(b,(307.5,1096.5),104,35,0);schild(b,(1754,1096.5),104,35,0);schild(b,(1110,1843),250,98,-94);b=blau(b)
        if name=='Police_Female_01' and te in('helmet','head','equipment'):b=blau(b)
        if name=='Police_Female_02' and te=='body':
            schild(b,(1022.5,514.3),276,72,180,3);schild(b,(832,988.5),98,27,-14,1.4);b=blau(b)
        if name=='Police_Female_02' and te=='hat':schild(b,(1229.5,811.4),276,72,0,3);b=blau(b)
        if b.width!=gf:b=b.resize((gf,gf),Image.LANCZOS)
        p=f'{Z}{name}_{zi}_f.webp';b.save(p,quality=88,method=4);aus.append(p)
        n=suche(te,'normal');s=suche(te,'specular');gn={'koerper':1024 if h else 512,'kopf':512 if h else 256}.get(zi,256)
        if n and zi!='haar':
            q=np.asarray(lade(n,gn)).copy();g=np.asarray(lade(s,gn,'L'),np.float32) if s else np.full((gn,gn),40.);q[...,2]=np.clip(g*2.2,0,255);p=f'{Z}{name}_{zi}_n.webp';Image.fromarray(q).save(p,quality=90,method=4);aus.append(p)
    for p in aus:
        if not os.path.exists(p+'.import'):open(p+'.import','w').write(IMPORT%('true' if h and ('kopf_f' in p) else 'false'))
    return name,len(aus),sum(os.path.getsize(p) for p in aus)//1024
if __name__=='__main__':
    n=sorted(os.listdir(R)) if len(sys.argv)<2 else sys.argv[1:]
    with Pool(4) as po:
        for r in po.imap_unordered(mach,n):print(*r,'KB',flush=True)
    Image.new('RGB',(8,8),(128,128,60)).save(Z+'flach_n.webp',lossless=True)
    if not os.path.exists(Z+'flach_n.webp.import'):open(Z+'flach_n.webp.import','w').write(IMPORT%'false')
