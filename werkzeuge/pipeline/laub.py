#!/usr/bin/env python3
"""Zeichnet den Laub-Atlas (4x4 Felder) komplett selbst: Blaetter, Zweige, Graeser, Blumen."""
import math,os
import numpy as np
from PIL import Image,ImageDraw
from scipy import ndimage
ZIEL=os.path.join(os.path.dirname(os.path.abspath(__file__)),'..','..','texturen')
C=512;S=3;G=C*S
class Feld:
    def __init__(s,seed):
        s.b=Image.new('RGBA',(G,G),(0,0,0,0));s.d=ImageDraw.Draw(s.b);s.r=np.random.default_rng(seed);s.ph=seed*1.7
    def u(s,a,b):return float(s.r.uniform(a,b))
    def poly(s,p,f):s.d.polygon([(x*G,y*G) for x,y in p],fill=tuple(int(max(0,min(255,c))) for c in f)+(255,))
    def lin(s,p,w,f):s.d.line([(x*G,y*G) for x,y in p],fill=tuple(int(max(0,min(255,c))) for c in f)+(255,),width=max(1,int(w*G)),joint='curve')
def mal(c,k):return tuple(x*k for x in c)
def blatt(F,x,y,w,L,B,c,form='oval',rippe=True,hell=1.0):
    """Blatt von (x,y) in Richtung w; zwei Haelften mit unterschiedlichem Licht."""
    dx,dy=math.cos(w),math.sin(w);nx,ny=-dy,dx;n=10;li=[];re=[]
    for i in range(n+1):
        t=i/n
        if form=='oval':b=math.sin(math.pi*t**.85)**.9
        elif form=='herz':b=(math.sin(math.pi*min(1,t**.58))**.8)*(1.12-.15*t) if t<.98 else 0
        elif form=='raute':b=(t/.38 if t<.38 else ((1-t)/.62)**1.15)
        elif form=='lanze':b=math.sin(math.pi*t**.7)
        else:b=math.sin(math.pi*t)
        z=1+(.10*math.sin(i*2.9) if form in('herz','raute') and 0<i<n else 0)
        k=.10*L*math.sin(math.pi*t)*(1 if form!='herz' else .4)
        cx,cy=x+dx*L*t+nx*k,y+dy*L*t+ny*k
        li.append((cx+nx*B*b*z/2,cy+ny*B*b*z/2));re.append((cx-nx*B*b*z/2,cy-ny*B*b*z/2))
    mi=[((a[0]+b[0])/2,(a[1]+b[1])/2) for a,b in zip(li,re)]
    F.poly(li+mi[::-1],mal(c,1.10*hell));F.poly(re+mi[::-1],mal(c,.86*hell))
    if rippe:F.lin(mi[:-1],.0022,mal(c,1.42*hell))
def zweigwerk(F,n,form,L,B,farben,R=.40,ast=(74,58,40),gruppe=5,haengt=0):
    # duenne Aeste von der Mitte nach aussen, daran Blaetter
    for lage in range(3):
        k=int(n*(.36,.34,.30)[lage]);hell=(.62,.84,1.08)[lage]
        for i in range(k):
            a=F.u(0,2*math.pi);form_r=1+.15*math.sin(a*3+F.ph)+.11*math.sin(a*5+F.ph*2.3)+.07*math.sin(a*9+F.ph*3.1);q=min(.455,R*form_r)*math.sqrt(F.u(0,1))*(1.0,.97,.90)[lage]
            x,y=.5+math.cos(a)*q,.5+math.sin(a)*q
            if lage==0 and i%4==0:F.lin([(.5+math.cos(a)*q*.2,.5+math.sin(a)*q*.2),(x,y)],.0035,mal(ast,.8))
            w0=a+F.u(-.9,.9)+(haengt*(math.pi/2-a) if haengt else 0)
            for j in range(gruppe):
                w=w0+(j-(gruppe-1)/2)*.62+F.u(-.25,.25);l=L*F.u(.72,1.18)
                c=farben[int(F.u(0,len(farben)-.01))];xx,yy=x+F.u(-.02,.02),y+F.u(-.02,.02)
                if math.hypot(xx+math.cos(w)*l-.5,yy+math.sin(w)*l-.5)>.485:continue
                blatt(F,xx,yy,w,l,B*F.u(.85,1.15),mal(c,F.u(.86,1.12)),form,True,hell)
def laub0(F):zweigwerk(F,300,'oval',.072,.040,[(76,104,38),(88,118,44),(66,94,36),(104,128,50)])
def bluete(F):
    zweigwerk(F,130,'oval',.068,.036,[(84,116,46),(98,128,54)])
    for i in range(330):
        a=F.u(0,6.283);q=.42*math.sqrt(F.u(0,1));x,y=.5+math.cos(a)*q,.5+math.sin(a)*q;r=F.u(.009,.015);h=F.u(.80,1.05)
        for k in range(5):
            w=k*2*math.pi/5+a;F.poly([(x+math.cos(w)*r+math.cos(t)*r*.72,y+math.sin(w)*r+math.sin(t)*r*.72) for t in np.linspace(0,6.283,9)],mal((238,214,220),h*F.u(.94,1.04)))
        F.poly([(x+math.cos(t)*r*.35,y+math.sin(t)*r*.35) for t in np.linspace(0,6.283,7)],(206,164,92))
def linde(F):zweigwerk(F,250,'herz',.064,.060,[(78,110,40),(92,124,46),(70,100,38),(112,136,56)],gruppe=4)
def birke(F):zweigwerk(F,300,'raute',.046,.035,[(98,124,46),(114,138,54),(86,112,42),(132,146,60)],gruppe=5,haengt=.45)
def nadelast(F,x,y,w,L,n,nl,c,dick=.0032,ast=(70,50,34),spreiz=.95):
    dx,dy=math.cos(w),math.sin(w);F.lin([(x,y),(x+dx*L,y+dy*L)],.0060,ast)
    for i in range(n):
        t=i/n
        for s in(-1,1):
            a=w+s*(spreiz-.35*t)+F.u(-.16,.16);l=nl*(1-.45*t)*F.u(.8,1.15);px,py=x+dx*L*t,y+dy*L*t
            F.lin([(px,py),(px+math.cos(a)*l,py+math.sin(a)*l)],dick,mal(c,F.u(.72,1.18)))
def fichte(F):
    # Zweig waechst von unten (y=1) nach oben
    F.lin([(.5,1.0),(.5,.06)],.011,(72,52,36))
    for lage,h in((0,.66),(1,1.0)):
        for i in range(13):
            t=i/13
            for s in(-1,1):
                y=.99-.90*t+F.u(-.012,.012);L=(.36*(1-t)**.8+.05)*F.u(.62,1.12)*(1 if lage else 1.0);w=-math.pi/2+s*(.86-.22*t+F.u(-.10,.10))
                nadelast(F,.5,y,w,L,int(30*L/.45)+6,.046,mal((56,82,46),h),.0040)
                for q in(.34,.60):
                    if L>.18:nadelast(F,.5+math.cos(w)*L*q,y+math.sin(w)*L*q,w-s*.62,L*.36,11,.036,mal((62,90,50),h),.0036);nadelast(F,.5+math.cos(w)*L*q,y+math.sin(w)*L*q,w+s*.62,L*.30,9,.034,mal((58,86,48),h),.0036)
    nadelast(F,.5,.12,-math.pi/2,.09,14,.05,(70,98,54),.0038)
def kiefer(F):
    for lage,h in((0,.62),(1,.85),(2,1.1)):
        for i in range(26):
            a=F.u(0,6.283);q=.33*math.sqrt(F.u(0,1));x,y=.5+math.cos(a)*q,.5+math.sin(a)*q
            for k in range(62):
                w=F.u(0,6.283);l=F.u(.07,.125);F.lin([(x,y),(x+math.cos(w)*l,y+math.sin(w)*l)],.0030,mal((70,96,62),h*F.u(.75,1.2)))
def halme(F,n,hoehe,breite,farben,neig=.35,x0=.12,x1=.88,aehre=None):
    for i in range(n):
        x=F.u(x0,x1);h=hoehe*F.u(.45,1.0)*(1-.55*abs(x-.5));b=breite*F.u(.7,1.2);k=(x-.5)*neig+F.u(-.16,.16);c=mal(farben[int(F.u(0,len(farben)-.01))],F.u(.70,1.16));p=[];q=[]
        for j in range(9):
            t=j/8;cx=x+k*t*t;cy=1.0-h*t*(1-.10*abs(k)*t);w=b*(1-t**1.6)*.5+.0007;p.append((cx-w,cy));q.append((cx+w,cy))
        m=[((a[0]+b2[0])/2,(a[1]+b2[1])/2) for a,b2 in zip(p,q)]
        F.poly(p+m[::-1],mal(c,1.12));F.poly(q+m[::-1],mal(c,.84))
        if aehre and F.u(0,1)<.45:
            ex,ey=m[-1];F.poly([(ex-.007,ey+.01),(ex,ey-.07),(ex+.007,ey+.01)],aehre)
def gras(F):halme(F,190,.80,.0125,[(92,112,46),(106,124,52),(80,100,42),(134,134,70)])
def duene(F):halme(F,150,.92,.0085,[(150,146,92),(134,138,84),(168,158,104),(118,126,76)],neig=.62,x0=.26,x1=.74,aehre=(182,160,108))
def efeu(F):zweigwerk(F,380,'herz',.043,.042,[(50,78,34),(60,90,38),(44,68,32),(74,100,44)],R=.45,gruppe=4)
def farn(F):
    for i in range(13):
        w=-math.pi/2+(i-6)*.235+F.u(-.05,.05);L=F.u(.62,.86);x,y=.5,.99;c=mal((74,106,42),F.u(.72,1.12));n=24
        for j in range(n):
            t=j/n;ww=w+(i-6)*.05*t*3;px,py=x,y;x+=math.cos(ww)*L/n;y+=math.sin(ww)*L/n+.004*t
            F.lin([(px,py),(x,y)],.0045,mal(c,.7));l=.115*math.sin(math.pi*min(1,t*.86+.14))**.8*(1-.25*t)
            for s in(-1,1):blatt(F,x,y,ww+s*1.12,l,.021,mal(c,F.u(.9,1.1)),'lanze',False)
def schilf(F):halme(F,62,.98,.019,[(116,126,64),(134,140,76),(100,112,56)],neig=.28,x0=.18,x1=.82,aehre=(120,84,56))
def blumen(F,farben,n):
    halme(F,90,.62,.0085,[(94,116,50),(108,126,54),(82,104,44)])
    for i in range(n):
        x=F.u(.14,.86);h=F.u(.45,.88);y=1-h;F.lin([(x+F.u(-.05,.05),1),(x,y)],.0042,(88,110,48));r=F.u(.026,.040);c=farben[int(F.u(0,len(farben)-.01))]
        k=11 if c[0]>225 and c[2]>190 else 6
        for j in range(k):
            w=j*2*math.pi/k;F.poly([(x+math.cos(w)*r*.62+math.cos(t)*r*.5,y+math.sin(w)*r*.45+math.sin(t)*r*.42) for t in np.linspace(0,6.283,9)],mal(c,F.u(.82,1.05)))
        F.poly([(x+math.cos(t)*r*.34,y+math.sin(t)*r*.27) for t in np.linspace(0,6.283,9)],(216,172,52) if k==11 else mal(c,.45))
def welk(F):zweigwerk(F,190,'oval',.066,.036,[(150,98,42),(168,118,50),(128,80,38),(180,140,62)],gruppe=3)
Z=[laub0,bluete,linde,birke,fichte,kiefer,gras,duene,efeu,farn,schilf,welk,lambda F:blumen(F,[(240,236,228),(226,190,60)],26),lambda F:blumen(F,[(188,44,34),(86,96,186),(204,60,44)],26),efeu,gras]
def main():
    A=np.zeros((C*4,C*4,4),np.float32)
    for n,f in enumerate(Z):
        F=Feld(n+3);f(F);a=np.asarray(F.b,np.float32)/255
        al=a[...,3:4];rgb=a[...,:3]*al
        rgb=rgb.reshape(C,S,C,S,3).mean((1,3));al=al.reshape(C,S,C,S,1).mean((1,3));col=rgb/np.maximum(al,1e-4)
        # Rand der Zelle freihalten (unten duerfen Halme anstossen)
        al[:3]=0;al[:,:3]=0;al[:,-3:]=0
        if n not in(4,6,7,9,10,12,13,15):al[-3:]=0
        # Farbe unter durchsichtige Bereiche ziehen
        fest=al[...,0]>.35;idx=ndimage.distance_transform_edt(~fest,return_distances=False,return_indices=True);voll=col[idx[0],idx[1]];w=np.clip(ndimage.distance_transform_edt(~fest)/60,0,1)[...,None];voll=voll*(1-w)+col[fest].mean(0)*w
        col=np.where(fest[...,None],col,voll);y,x=n//4*C,n%4*C;A[y:y+C,x:x+C]=np.concatenate([col,al],-1)
        print(n,round(float(al.mean()),3),[round(float(c),3) for c in col[fest].mean(0)],flush=True)
    Image.fromarray((np.clip(A,0,1)*255+.5).astype(np.uint8),'RGBA').save(ZIEL+'/laub.png',optimize=True)
main()
