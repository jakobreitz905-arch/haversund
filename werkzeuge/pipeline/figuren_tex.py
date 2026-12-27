#!/usr/bin/env python3
"""Wandelt die Rocketbox-Texturen (MIT, Microsoft) in kleine WebP-Dateien um.
Police_Female_02 ist eine Kopie des Ordners Security_Female_01 (gleiche Dateien, hier mit der Aufschrift WACHE).
Farbe -> <k>_<teil>_f.webp, Normale (RG) + Glanz (B) -> <k>_<teil>_n.webp. Uniformen bekommen die Aufschrift WACHE.
Fremde Motive auf zwei T-Shirts, ein kleines Logo und eine Taetowierung sind durch eigene ersetzt oder entfernt."""
import os,sys,glob
from multiprocessing import Pool
import numpy as np
from PIL import Image,ImageDraw,ImageFont
SPIEL=os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))));R=os.environ.get('AVATARE','/home/user/lager/rocketbox/avatare/');Z=SPIEL+'/figuren/tex/';SCHRIFT=SPIEL+'/schrift/BarlowCondensed-SemiBold.ttf'
HAUPT={'Female_Adult_04','Male_Adult_20','Female_Adult_07','Male_Adult_04','Gardener_Male_01','Male_Adult_05','Female_Adult_09','Female_Adult_14','Male_Adult_03','Business_Male_04','Police_Male_03','Pilot_Male_03','Police_Female_02'}
# Rollen mit Gespraechen und haeufige Gegner: Gesicht in doppelter Aufloesung
NAH={'Male_Adult_08','Business_Female_02','Business_Male_02','Business_Male_06','Female_Adult_13','Female_Adult_03','Female_Adult_12','Construction_Female_01','Construction_Male_06','Construction_Male_08','Construction_Male_03','Construction_Male_07','Male_Adult_09','Male_Adult_11','Male_Adult_02','Security_Male_01','Security_Female_01','Delivery_Male_01','Male_Adult_10','Male_Adult_13','Female_Adult_11','Sports_Female_02','Business_Female_04','Male_Adult_01','Male_Adult_12','Female_Adult_01','Female_Adult_05','Female_Adult_08','Male_Adult_07','Male_Adult_14','Pilot_Male_01'}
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
NEU={'Medical_Male_02','Medical_Female_03','Medical_Female_02','Medical_Male_03','Fire_Male_02','Fire_Female_02','Sports_Male_02','Sports_Male_03','Male_Adult_17','Male_Adult_16','Construction_Male_04','Construction_Male_06','Construction_Male_08','Pilot_Male_01'}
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
def rose(z,x,y,r,hell,dunkel):
    """Kompassrose: vier lange, vier kurze Spitzen, jede zur Haelfte beschattet."""
    from math import sin,cos,pi
    for lang,ver in ((.62,pi/4),(1.0,0)):
        for i in range(4):
            w=i*pi/2+ver;s1=(x+r*lang*cos(w),y+r*lang*sin(w))
            for v,f in((-1,hell),(1,dunkel)):z.polygon([(x,y),s1,(x+r*.24*cos(w+v*pi/4),y+r*.24*sin(w+v*pi/4))],fill=f)
def schrift(z,x,y,h,b,text,f):
    """Text mittig in ein Feld der Hoehe h und Breite b."""
    s=ImageFont.truetype(SCHRIFT,int(h*1.4));bb=z.textbbox((0,0),text,font=s);k=min(b/(bb[2]-bb[0]),h/(bb[3]-bb[1]));s=ImageFont.truetype(SCHRIFT,int(h*1.4*k));bb=z.textbbox((0,0),text,font=s);z.text((x-(bb[0]+bb[2])/2,y-(bb[1]+bb[3])/2),text,font=s,fill=f)
def auflage(b,mitte,w,h,malen,m=6):
    """Zeichnet malen(z,breite,hoehe) sechsfach vergroessert und setzt es verkleinert auf den Stoff."""
    t=Image.new('RGBA',(w*m,h*m),(0,0,0,0));malen(ImageDraw.Draw(t),w*m,h*m);t=t.resize((w,h),Image.LANCZOS);b.paste(t,(int(mitte[0]-w/2),int(mitte[1]-h/2)),t)
def aermel(z,w,h):
    """Aermelschild der Stadtwache Haversund."""
    def form(e):return [(w*(.5+(x-.5)*(1-e)),h*(.5+(y-.5)*(1-e*w/h))) for x,y in((0,.03),(.5,0),(1,.03),(1,.60),(.965,.74),(.86,.85),(.69,.935),(.5,1),(.31,.935),(.14,.85),(.035,.74),(0,.60))]
    z.polygon(form(0),fill=(206,172,70));z.polygon(form(.085),fill=(20,28,46));schrift(z,w*.5,h*.175,h*.115,w*.68,'WACHE',(226,228,232))
    r=w*.315;y=h*.545;z.ellipse([w*.5-r,y-r,w*.5+r,y+r],outline=(206,172,70),width=int(w*.022));rose(z,w*.5,y,r*.93,(232,234,238),(138,146,160));schrift(z,w*.5,h*.865,h*.05,w*.40,'HAVERSUND',(206,172,70))
def brust(z,w,h):
    """Silberne Marke an der Brust."""
    z.ellipse([0,0,w,h],fill=(92,96,102));z.ellipse([w*.035,h*.028,w*.965,h*.972],fill=(196,199,204));z.ellipse([w*.10,h*.08,w*.90,h*.92],outline=(120,124,130),width=int(w*.02))
    rose(z,w*.5,h*.62,w*.29,(74,80,90),(128,133,141));z.rectangle([w*.05,h*.215,w*.95,h*.375],fill=(28,34,46));schrift(z,w*.5,h*.295,h*.10,w*.70,'WACHE',(232,234,238))
def namen(z,w,h):
    z.rectangle([0,0,w,h],fill=(186,189,194));z.rectangle([w*.012,h*.06,w*.988,h*.94],outline=(120,124,130),width=int(h*.05));schrift(z,w*.5,h*.5,h*.42,w*.8,'STADTWACHE HAVERSUND',(52,58,68))
def sauber(b,ziel,quelle):
    """Entfernt einen fremden Aufdruck: Grundton aus der Umgebung, feine Struktur aus einem unbedruckten Stueck desselben Stoffs."""
    from scipy.ndimage import gaussian_filter as g
    a=np.asarray(b,np.float32).copy();x0,y0,x1,y1=ziel;w,h=x1-x0,y1-y0;R=max(w,h);X0,Y0,X1,Y1=max(0,x0-R),max(0,y0-R),min(a.shape[1],x1+R),min(a.shape[0],y1+R);u=a[Y0:Y1,X0:X1];m=np.ones(u.shape[:2],np.float32);m[y0-Y0:y1-Y0,x0-X0:x1-X0]=0
    si=max(8.,min(w,h)*.22);n=g(m,si)+1e-4;grund=np.stack([g(u[...,c]*m,si)/n for c in range(3)],2)[y0-Y0:y1-Y0,x0-X0:x1-X0];q=a[quelle[1]:quelle[1]+h,quelle[0]:quelle[0]+w][::-1];fein=q-np.stack([g(q[...,c],si*.5) for c in range(3)],2)
    yy,xx=np.mgrid[0:h,0:w];f=np.clip(np.minimum(np.minimum(xx,w-1-xx),np.minimum(yy,h-1-yy))/(min(w,h)*.10),0,1)[...,None];a[y0:y1,x0:x1]=a[y0:y1,x0:x1]*(1-f)+(grund+fein)*f;return Image.fromarray(np.clip(a,0,255).astype(np.uint8))
def anker(z,x,y,r,f):
    b=r*.15;z.ellipse([x-r*.21,y-r,x+r*.21,y-r*.58],outline=f,width=max(1,int(b*.8)));z.rectangle([x-b/2,y-r*.60,x+b/2,y+r*.84],fill=f);z.rectangle([x-r*.42,y-r*.42,x+r*.42,y-r*.42+b],fill=f);z.arc([x-r*.74,y-r*.62,x+r*.74,y+r*.86],18,162,fill=f,width=max(1,int(b*1.15)))
    for s in(-1,1):z.polygon([(x+s*r*.95,y+r*.10),(x+s*r*.48,y+r*.30),(x+s*r*.86,y+r*.62)],fill=f)
def hafenshirt(z,w,h):
    f=(158,161,168,150);z.ellipse([w*.17,0,w*.83,h*.66],outline=f,width=int(w*.012));z.ellipse([w*.20,h*.03,w*.80,h*.63],outline=f,width=int(w*.005));anker(z,w*.5,h*.33,h*.22,f);schrift(z,w*.5,h*.755,h*.105,w*.96,'ALTER HAFEN',(196,120,62,190));schrift(z,w*.5,h*.90,h*.055,w*.6,'HAVERSUND',f)
def segelshirt(z,w,h):
    f=(74,77,74,175);z.ellipse([w*.14,0,w*.86,h*.69],outline=f,width=int(w*.02));z.ellipse([w*.20,h*.057,w*.80,h*.633],outline=f,width=int(w*.006));rose(z,w*.5,h*.345,w*.27,(74,77,74,185),(74,77,74,110));schrift(z,w*.5,h*.79,h*.10,w*.94,'SEGELSCHULE',f);schrift(z,w*.5,h*.925,h*.06,w*.6,'HAVERSUND',f)
def flicken(b,mitte,w,h,rand=6):
    """Deckt ein kleines fremdes Zeichen mit der Stoff-Farbe ringsum ab (Mittelwert je Zeile zwischen linkem und rechtem Rand)."""
    a=np.asarray(b,np.float32).copy();x0,y0=int(mitte[0]-w/2),int(mitte[1]-h/2);x1,y1=x0+int(w),y0+int(h);l=a[y0:y1,x0-rand:x0].mean(1);r=a[y0:y1,x1:x1+rand].mean(1);t=np.linspace(0,1,x1-x0)[None,:,None]
    k=a[y0:y1,max(0,x0-(x1-x0)-rand):max(0,x0-(x1-x0)-rand)+(x1-x0)];fein=(k-k.mean((0,1)))*.6 if k.shape[:2]==(y1-y0,x1-x0) else 0.;a[y0:y1,x0:x1]=l[:,None]*(1-t)+r[:,None]*t+fein;return Image.fromarray(np.clip(a,0,255).astype(np.uint8))
def runde_marke(z,w,h,grund,rand,oben,unten,zeichen):
    """Rundes Abzeichen mit Schrift oben und unten."""
    z.ellipse([0,0,w,h],fill=rand);z.ellipse([w*.05,h*.05,w*.95,h*.95],fill=grund);z.ellipse([w*.13,h*.13,w*.87,h*.87],outline=rand,width=int(w*.015));zeichen(z,w*.5,h*.5,w*.24);schrift(z,w*.5,h*.215,h*.085,w*.52,oben,rand);schrift(z,w*.5,h*.80,h*.075,w*.46,unten,rand)
def welle(z,x,y,r):
    """Rettungsring mit Welle, eigenes Zeichen des Rettungsdienstes."""
    z.ellipse([x-r,y-r,x+r,y+r],fill=(236,238,240));z.ellipse([x-r*.55,y-r*.55,x+r*.55,y+r*.55],fill=(24,58,148))
    for i in range(4):z.pieslice([x-r,y-r,x+r,y+r],i*90+32,i*90+58,fill=(226,92,44))
    z.ellipse([x-r*.55,y-r*.55,x+r*.55,y+r*.55],fill=(24,58,148));z.arc([x-r*.42,y-r*.12,x+r*.02,y+r*.26],180,360,fill=(236,238,240),width=int(r*.12));z.arc([x-r*.02,y-r*.12,x+r*.42,y+r*.26],180,360,fill=(236,238,240),width=int(r*.12))
def flamme(z,x,y,r):
    """Eimer mit Flamme, eigenes Zeichen der Feuerwehr."""
    z.polygon([(x-r*.62,y-r*.05),(x+r*.62,y-r*.05),(x+r*.44,y+r*.95),(x-r*.44,y+r*.95)],fill=(232,226,206));z.polygon([(x,y-r*1.1),(x+r*.40,y-r*.45),(x+r*.26,y-r*.10),(x-r*.28,y-r*.10),(x-r*.38,y-r*.50),(x-r*.12,y-r*.62)],fill=(244,178,52))
def ausweis(z,w,h):
    z.rounded_rectangle([0,0,w,h],int(h*.12),fill=(206,214,226));z.rectangle([w*.04,h*.08,w*.96,h*.30],fill=(38,98,120));schrift(z,w*.36,h*.19,h*.12,w*.56,'KLINIK HAVERSUND',(236,240,244))
    z.rectangle([w*.66,h*.38,w*.92,h*.90],fill=(150,160,172));z.ellipse([w*.73,h*.44,w*.85,h*.64],fill=(88,96,108));z.pieslice([w*.68,h*.64,w*.90,h*1.12],180,360,fill=(88,96,108))
    for i in range(3):z.rectangle([w*.08,h*(.46+.15*i),w*(.52-.09*i),h*(.51+.15*i)],fill=(96,108,124))
def zahl(z,w,h,n,name):
    schrift(z,w*.5,h*.40,h*.62,w*.80,n,(226,228,230));schrift(z,w*.5,h*.88,h*.13,w*.96,name,(226,228,230))
def trikot(z,w,h):
    schrift(z,w*.5,h*.38,h*.40,w*.92,'TANG & TAU',(196,52,30));schrift(z,w*.5,h*.80,h*.18,w*.70,'REEDERSTUBE',(196,52,30))
def blau(b):
    """Dunkler Stoff wird marineblau, Haut und helle Streifen bleiben."""
    a=np.asarray(b,np.float32);l=a.mean(2,keepdims=True);s=a.max(2,keepdims=True)-a.min(2,keepdims=True);m=np.clip((95-l)/30,0,1)*np.clip((26-s)/10,0,1);n=l*1.25*np.array([.66,.78,1.06])+np.array([3,5,10.])
    return Image.fromarray(np.clip(a*(1-m)+n*m,0,255).astype(np.uint8))
def stoff(b,ziel,quelle):
    """Fuellt ein Feld mit gespiegelt gekacheltem Stoff aus einem unbedruckten Stueck."""
    x0,y0,x1,y1=ziel;q=np.asarray(b.crop(quelle));q=np.concatenate([q,q[:,::-1]],1);q=np.concatenate([q,q[::-1]],0);w,h=x1-x0,y1-y0;b.paste(Image.fromarray(np.tile(q,(h//q.shape[0]+1,w//q.shape[1]+1,1))[:h,:w]),(x0,y0));return b
def dreh(b,mitte,w,h,winkel,text,f,grund=(0,0,0,0),fuell=.94):
    """Gedrehte Aufschrift."""
    t=Image.new('RGBA',(w*5,h*5),grund);schrift(ImageDraw.Draw(t),w*2.5,h*2.5,h*(3.4 if grund[3] else 4.8),w*5*fuell,text,f);t=t.rotate(winkel,expand=True,resample=Image.BICUBIC);t=t.resize((t.width//5,t.height//5),Image.LANCZOS);b.paste(t,(int(mitte[0]-t.width/2),int(mitte[1]-t.height/2)),t)
def neu_motive(name,b):
    """Fremde Namen, Wappen und Logos auf der Kleidung durch eigene ersetzen (Masse in 2048er Pixeln)."""
    if name in('Medical_Male_02','Medical_Female_03'):
        for x,y in((1175,1055),(1748,1112)):
            b=flicken(b,(x,y),80,114);auflage(b,(x,y),82,82,lambda z,w,h:runde_marke(z,w,h,(24,58,148),(232,204,96),'RETTUNG','HAVERSUND',welle))
        dreh(b,(1016,631),404,84,182.5,'RETTUNGSDIENST',(20,24,34),(212,214,214,255))
    if name=='Medical_Female_02':auflage(b,(1223,60),124,66,ausweis)
    if name=='Medical_Male_03':auflage(b,(1455,2005),127,67,ausweis)
    if name.startswith('Fire_'):
        for x in((283,1256),(1759,1256)):auflage(b,x,104,132,lambda z,w,h:(z.rounded_rectangle([0,0,w,h],int(w*.30),fill=(214,186,70)),z.rounded_rectangle([w*.05,h*.04,w*.95,h*.96],int(w*.26),fill=(134,26,30)),schrift(z,w*.5,h*.17,h*.10,w*.66,'FEUERWEHR',(232,226,206)),flamme(z,w*.5,h*.50,w*.25),schrift(z,w*.5,h*.85,h*.075,w*.60,'HAVERSUND',(232,226,206))))
        if name=='Fire_Male_02':b=stoff(b,(918,466,1138,524),(790,560,900,618));dreh(b,(1027,495),226,46,180,'FEUERWEHR',(214,210,196,235))
        else:b=stoff(b,(944,480,1106,508),(950,512,1100,526))
    if name in('Sports_Male_02','Sports_Male_03'):
        b=stoff(b,(919,1168,990,1194),(919,1198,990,1222));b=stoff(b,(1060,1144,1129,1229),(1060,1080,1129,1140));b=stoff(b,(874,1240,1176,1374),(852,1243,882,1374));b=stoff(b,(888,744,1156,838),(985,842,1060,872));b=stoff(b,(1662,372,1736,396),(1560,330,1620,360));b=stoff(b,(578,876,599,950),(603,876,624,950))
        auflage(b,(1024,1306),262,110,trikot);dreh(b,(1022,792),252,62,180,'SV HAVERSUND',(222,224,228,255));auflage(b,(1094,1186),58,58,lambda z,w,h:(z.ellipse([0,0,w,h],fill=(196,52,30)),rose(z,w*.5,h*.5,w*.42,(236,236,236),(170,170,170))))
    if name=='Male_Adult_17':
        from math import sin,cos,radians
        f=tuple(int(c) for c in np.median(np.asarray(b.crop((1050,1050,1064,1062))).reshape(-1,3),0));w=radians(-13);ImageDraw.Draw(b).polygon([(1108+x*cos(w)-y*sin(w),1042+x*sin(w)+y*cos(w)) for x,y in((-43,-18),(43,-18),(43,18),(-43,18))],fill=f)
    if name=='Male_Adult_16':b=sauber(b,(850,1050,1200,1545),(850,240))
    if name=='Construction_Male_04':b=flicken(b,(1736,284),28,48);b=flicken(b,(1162,1460),30,50)
    if name=='Construction_Male_06':b=flicken(b,(1786,274),28,48);b=flicken(b,(946,1282),28,48)
    if name=='Construction_Male_08':b=flicken(b,(1741,273),28,48)
    if name=='Pilot_Male_01':auflage(b,(918,2018),164,60,lambda z,w,h:(z.rounded_rectangle([0,0,w,h],int(h*.15),fill=(206,214,226)),schrift(z,w*.5,h*.5,h*.36,w*.84,'FÄHRLINIE HAVERSUND',(34,52,84))))
    return b
def mach(name):
    o=R+name+'/';k=[f for f in os.listdir(o) if '_body_color' in f and f.endswith('.tga')] or [f for f in os.listdir(o) if '_head_color' in f];k.sort();kz=k[0].split('_')[0];h=name in HAUPT;aus=[]
    def suche(teil,art):
        for n in (f'{kz}_{teil}_{art}.tga',f'{kz}_{teil}_{art}_a.tga',f'{kz}_{teil}_{art}_blue.tga'):
            if os.path.exists(o+n):return o+n
        q=glob.glob(o+f'*_{teil}_{art}.tga')+glob.glob(o+f'*_{teil}_{art}_a.tga')+glob.glob(o+f'*_{teil}_opacity_{art}.tga');return q[0] if q else None
    for te,zi in TEIL.items():
        f=suche(te,'color')
        if not f:continue
        haar=te in('opacity','glasses');gf={'koerper':1024,'kopf':1024 if h or name in NAH else 512,'haar':512}.get(zi,512);b=lade(f,2048 if (name.startswith('Police') and te in('body','head')) or (name=='Police_Female_02' and te=='hat') or (te=='body' and (name in('Male_Adult_09','Female_Adult_08','Male_Adult_06') or name in NEU)) else gf,'RGBA' if haar else 'RGB')
        if name=='Police_Male_03' and te=='body':
            schild(b,(1023,443),246,78,180,3);schild(b,(1251.7,1157.4),74,21,8,1.4);b=blau(b)
            for x in(289.8,1761.8):auflage(b,(x,1046.5),124,150,aermel)
            st=tuple(int(c) for c in np.median(np.asarray(b.crop((1085,975,1115,1005))).reshape(-1,3),0));auflage(b,(1163.4,905),84,62,lambda z,w,h:z.rounded_rectangle([0,0,w,h],60,fill=st))
            auflage(b,(1163.4,917),78,98,brust);auflage(b,(895,955.5),80,20,namen)
        if name=='Male_Adult_09' and te=='body':   # Aufdruck erinnerte an eine bekannte Spielfigur
            b=sauber(b,(890,1085,1200,1395),(890,390));b=sauber(b,(1095,1605,1255,1712),(880,1605));b=sauber(b,(182,1505,264,1706),(290,1505));auflage(b,(1036,1230),236,250,hafenshirt);auflage(b,(222,1600),52,66,lambda z,w,h:anker(z,w*.5,h*.5,h*.46,(52,58,78,165)))
        if name=='Male_Adult_06' and te=='body':b=sauber(b,(1218,1640,1274,1704),(1140,1640))
        if name=='Female_Adult_08' and te=='body':
            b=sauber(b,(880,970,1178,1306),(880,140));auflage(b,(1024,1112),214,236,segelshirt)
        if name=='Police_Male_03' and te=='head':schild(b,(1421,1912),100,33,0);wappen(b);b=blau(b)
        if name=='Police_Female_01' and te=='body':
            schild(b,(976,912),146,44,-2);schild(b,(307.5,1096.5),104,35,0);schild(b,(1754,1096.5),104,35,0);schild(b,(1110,1843),250,98,-94);b=blau(b)
        if name=='Police_Female_01' and te in('helmet','head','equipment'):b=blau(b)
        if name=='Police_Female_02' and te=='body':
            schild(b,(1022.5,514.3),276,72,180,3);schild(b,(832,988.5),98,27,-14,1.4);b=blau(b)
        if name=='Police_Female_02' and te=='hat':schild(b,(1229.5,811.4),276,72,0,3);b=blau(b)
        if te=='body':b=neu_motive(name,b)
        if b.width!=gf:b=b.resize((gf,gf),Image.LANCZOS)
        p=f'{Z}{name}_{zi}_f.webp';b.save(p,quality=88,method=4);aus.append(p)
        n=suche(te,'normal');s=suche(te,'specular');gn={'koerper':1024 if h else 512,'kopf':512 if h or name in NAH else 256}.get(zi,256)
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
