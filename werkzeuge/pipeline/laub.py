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
def laub0(F):zweigwerk(F,150,'oval',.072,.040,[(76,104,38),(88,118,44),(66,94,36),(104,128,50)])
def bluete(F):
    zweigwerk(F,130,'oval',.068,.036,[(84,116,46),(98,128,54)])
    for i in range(330):
        a=F.u(0,6.283);q=.42*math.sqrt(F.u(0,1));x,y=.5+math.cos(a)*q,.5+math.sin(a)*q;r=F.u(.009,.015);h=F.u(.80,1.05)
        for k in range(5):
            w=k*2*math.pi/5+a;F.poly([(x+math.cos(w)*r+math.cos(t)*r*.72,y+math.sin(w)*r+math.sin(t)*r*.72) for t in np.linspace(0,6.283,9)],mal((238,214,220),h*F.u(.94,1.04)))
        F.poly([(x+math.cos(t)*r*.35,y+math.sin(t)*r*.35) for t in np.linspace(0,6.283,7)],(206,164,92))
def linde(F):zweigwerk(F,118,'herz',.064,.060,[(78,110,40),(92,124,46),(70,100,38),(112,136,56)],gruppe=4)
def birke(F):zweigwerk(F,185,'raute',.044,.034,[(98,124,46),(114,138,54),(86,112,42),(132,146,60)],gruppe=5,haengt=.45)
def nadelast(F,x,y,w,L,n,nl,c,dick=.0032,ast=(70,50,34),spreiz=.95):
    dx,dy=math.cos(w),math.sin(w);F.lin([(x,y),(x+dx*L,y+dy*L)],.0060,ast)
    for i in range(n):
        t=i/n
        for s in(-1,1):
            a=w+s*(spreiz-.35*t)+F.u(-.16,.16);l=nl*(1-.45*t)*F.u(.8,1.15);px,py=x+dx*L*t,y+dy*L*t
            F.lin([(px,py),(px+math.cos(a)*l,py+math.sin(a)*l)],dick,mal(c,F.u(.72,1.18)))
def fichte(F):
    # Zweig von oben gesehen, waechst von unten (y=1) nach oben. Zwischen den Seitentrieben bleiben echte Luecken, sonst wird er in der Ferne zur Platte
    F.lin([(.5,1.0),(.5,.05)],.010,(66,48,34))
    for lage,h in((0,.60),(1,1.0)):
        n=10
        for i in range(n):
            t=(i+(.5 if lage==0 else 0))/n
            for s in(-1,1):
                y=.965-.90*t+F.u(-.012,.012);L=(.43*(1-t)**.75+.045)*F.u(.80,1.10)*(.86 if lage==0 else 1);w=-math.pi/2+s*(.98-.30*t+F.u(-.08,.08));sp=mal((52,78,46),h)
                nadelast(F,.5,y,w,L,int(34*L/.45)+5,.026,sp,.0046,spreiz=1.05)
                for q,l2 in((.38,.36),(.66,.26)):
                    if L>.16:
                        for z in(-1,1):nadelast(F,.5+math.cos(w)*L*q,y+math.sin(w)*L*q,w+z*.72,L*l2*F.u(.8,1.1),int(20*L*l2/.16)+3,.022,mal((58,86,50),h),.0042)
                nadelast(F,.5+math.cos(w)*L*.86,y+math.sin(w)*L*.86,w,L*.18,6,.022,mal((92,126,66),h),.0042) # helle Triebspitzen
    nadelast(F,.5,.12,-math.pi/2,.08,10,.026,(92,126,66),.0044)
def fichte_vorhang(F):
    # Ast von der Seite: oben der Ast (links Stamm, rechts Spitze), daran haengen Triebe herab
    F.lin([(0,.055),(.5,.045),(1,.075)],.012,(62,46,32))
    for lage,h in((0,.55),(1,.80),(2,1.06)):
        n=17
        for i in range(n):
            x=(i+F.u(.1,.9))/n;H=(.50+.42*math.sin(math.pi*min(1,x*.95+.12)))*(1-.62*max(0,x-.55)/.45)*F.u(.55,1.05)*(1,.88,.70)[lage];w=math.pi/2-.20+F.u(-.16,.16)
            if x+math.cos(w)*H>.98:H=max(.10,(.98-x)/max(math.cos(w),.05))
            H=min(H,.92);nadelast(F,x,.05,w,H,int(46*H)+4,.030,mal((50,76,45),h),.0048,spreiz=.80)
            nadelast(F,x+math.cos(w)*H*.90,.05+math.sin(w)*H*.90,w,.05,5,.022,mal((88,120,64),h),.0044)
        for i in range(12):x=(i+F.u(0,1))/12;nadelast(F,x,.05,-.30+F.u(-.3,.3),.085,8,.024,mal((60,90,52),h),.0046)
def fichte_ganz(F):
    # ganzer Baum fuer die Ferne: gestaffelte, haengende Aeste, innen dunkel, Spitzen heller
    F.lin([(.5,1.0),(.5,.02)],.016,(58,44,32))
    for lage,h in((0,.42),(1,.70),(2,1.0)):
        n=27
        for i in range(n):
            for s in(-1,1):
                t=min(1,max(0,(i+F.u(-.55,.55)+.3*lage)/n));y=.035+.90*t;R=(.028+.43*t**.88)*(1,.92,.80)[lage]
                L=R*F.u(.62,1.10);steig=.16-.62*t+F.u(-.12,.12);p=[(.5+s*L*q,y-steig*L*q+.10*L*q*q*(1 if t>.3 else -.4)) for q in np.linspace(0,1,8)]
                F.lin(p,.0056,mal((44,66,40),h))
                for q in np.linspace(.02,1,max(5,int(L*60))):
                    q=min(1,max(0,q+F.u(-.03,.03)));k=min(6,int(q*7));x=p[k][0]+(p[k+1][0]-p[k][0])*(q*7-k);yy=p[k][1]+(p[k+1][1]-p[k][1])*(q*7-k);H=F.u(.020,.058)*(1-.45*q)*(.6+.6*t);c=mal((50,76,45) if q<.80 else (80,110,60),h*F.u(.72,1.22))
                    F.lin([(x,yy),(x+s*H*F.u(-.1,.6),yy+H)],.0058,c);F.lin([(x,yy),(x+s*H*F.u(.3,.8),yy-H*F.u(.0,.4))],.0046,c)
    F.lin([(.5,.06),(.5,.004)],.006,(80,110,60))
def kiefer(F):
    # lockere Nadelbueschel mit Himmel dazwischen
    for lage,h in((0,.60),(1,.85),(2,1.12)):
        for i in range((13,12,10)[lage]):
            a=F.u(0,6.283);q=.35*math.sqrt(F.u(.02,1));x,y=.5+math.cos(a)*q,.5+math.sin(a)*q;w0=a+F.u(-.6,.6)
            if lage<2:F.lin([(.5+math.cos(a)*q*.3,.5+math.sin(a)*q*.3),(x,y)],.0055,mal((92,62,40),h))
            for k in range(46):
                w=w0+F.u(-2.0,2.0);l=F.u(.065,.120);F.lin([(x,y),(x+math.cos(w)*l,y+math.sin(w)*l)],.0036,mal((66,94,60),h*F.u(.72,1.22)))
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
def duene(F):halme(F,150,.92,.0085,[(116,122,82),(100,111,72),(132,131,92),(86,98,62)],neig=.62,x0=.26,x1=.74,aehre=(150,136,96))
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
Z=[laub0,bluete,linde,birke,fichte,kiefer,gras,duene,efeu,farn,schilf,welk,lambda F:blumen(F,[(240,236,228),(226,190,60)],26),lambda F:blumen(F,[(188,44,34),(86,96,186),(204,60,44)],26),fichte_vorhang,fichte_ganz]
def main():
    A=np.zeros((C*4,C*4,4),np.float32)
    for n,f in enumerate(Z):
        F=Feld(n+3);f(F);a=np.asarray(F.b,np.float32)/255
        al=a[...,3:4];rgb=a[...,:3]*al
        rgb=rgb.reshape(C,S,C,S,3).mean((1,3));al=al.reshape(C,S,C,S,1).mean((1,3));col=rgb/np.maximum(al,1e-4)
        # Rand der Zelle freihalten (unten duerfen Halme anstossen)
        al[:3]=0
        if n!=14:al[:,:3]=0;al[:,-3:]=0
        if n not in(4,6,7,9,10,12,13,15):al[-3:]=0
        # Farbe unter durchsichtige Bereiche ziehen
        fest=al[...,0]>.35;idx=ndimage.distance_transform_edt(~fest,return_distances=False,return_indices=True);voll=col[idx[0],idx[1]];w=np.clip(ndimage.distance_transform_edt(~fest)/60,0,1)[...,None];voll=voll*(1-w)+col[fest].mean(0)*w
        col=np.where(fest[...,None],col,voll);y,x=n//4*C,n%4*C;A[y:y+C,x:x+C]=np.concatenate([col,al],-1)
        print(n,round(float(al.mean()),3),[round(float(c),3) for c in col[fest].mean(0)],flush=True)
    Image.fromarray((np.clip(A,0,1)*255+.5).astype(np.uint8),'RGBA').save(ZIEL+'/laub.png',optimize=True)
main()
