#!/usr/bin/env python3
"""Zweites Album: Stuecke fuer Tageszeiten, Orte, Kaempfe und vier Radiosender. Alles selbst gesetzt; Melodien entstehen aus festen Motiven und Akkordfolgen."""
import sys,os,json
sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from klang import *
import klang,musik
from musik import *
from musik import _part,_ende,_sch,_C
# ---------------------------------------------------------------- weitere Instrumente
@merk
def klarinette(f,d,v):
    D=d+.13;t=zeit(D);vi=np.clip((t-.25)/.4,0,1);ph=lauf(f*(1+.003*vi*np.sin(2*np.pi*4.8*t)));y=np.zeros(len(t))
    for k in range(1,min(18,int(6000/f))+1):y+=np.sin(k*ph+k*.7)*((1.0 if k%2 else .16)/k**1.15)*np.exp(-k*f/(1400+1600*v))
    y+=bp(weiss(D),700,4000)*.012;h=np.minimum(t/.045,1)**1.4*np.where(t>d,np.clip(1-(t-d)/.13,0,1)**1.4,1)*(.88+.12*np.sin(np.pi*np.clip(t/max(d,.1),0,1)));return y*h*v*.62
@merk
def trompete(f,d,v):
    D=d+.12;t=zeit(D);vi=np.clip((t-.3)/.4,0,1);ph=lauf(f*(1+.006*vi*np.sin(2*np.pi*5.2*t)-.02*np.exp(-t/.02)));y=np.zeros(len(t))
    for k in range(1,min(22,int(8000/f))+1):fk=k*f;y+=np.sin(k*ph+k*.3)/k**.7*(.25+1.0*np.exp(-((fk-1500)/700)**2)+.5*np.exp(-((fk-2700)/600)**2))
    h=np.minimum(t/.028,1)**1.2*np.where(t>d,np.clip(1-(t-d)/.12,0,1)**1.4,1);return y*h*v*.26
@merk
def vibrafon(f,d,v):
    D=min(d+1.6,4.0);t=zeit(D);y=_part(f,D,[(f,1.7*(330/f)**.35,1,0),(f*4,.35,.22*v,.4),(f*10,.06,.05*v,.2)]);y*=1+.32*np.sin(2*np.pi*5.4*t);return _ende(y*np.minimum(t/.002,1),d+.7,.25)*v*.42
@merk
def orgel(f,d,v):
    D=d+.05;t=zeit(D);le=2*np.pi*6.6*t;y=np.zeros((len(t),2))
    for m,a in ((.5,.75),(1,1.0),(1.5,.55),(2,.6),(3,.22),(4,.25),(6,.08),(8,.12)):
        if f*m<9000:
            for c,q in ((0,0),(1,1.3)):y[:,c]+=a*np.sin(2*np.pi*f*m*t+.45*m*np.sin(le+q))
    y=y*(1+.16*np.sin(le))[:,None];k=hp(weiss(.012),1500)*.5*ab(.012,.003,.0003);y[:len(k)]+=k[:,None];h=np.minimum(t/.006,1)*np.where(t>d,np.clip(1-(t-d)/.05,0,1),1);return weich(y*h[:,None]*.28,1.2)*v*.5
@merk
def egitarre(f,d,v):
    D=min(d+.4,3.0);t=zeit(D);te=[]
    for k in range(1,min(30,int(7500/f))+1):te.append((k*f*np.sqrt(1+3e-5*k*k),1.5*(196/f)**.3/(1+.16*(k-1)),abs(np.sin(np.pi*k*.13))/k**.85*(1+.8*np.exp(-((k*f-2600)/900)**2)),k*.8))
    y=_part(f,D,te)*(1+.22*np.sin(2*np.pi*7.5*t));y[:n_(.015)]+=bp(weiss(.015),1500,6000)*ab(.015,.003,.0004)*.2;return _ende(weich(y*np.minimum(t/.0012,1),1.4),d,.10)*v*.5
def tief(f,d,v):return egitarre(f,d,v)
@merk
def mandoline(f,d,v):
    D=min(d+.3,1.6);te=[]
    for ct in (1.0,1.0021):
        for k in range(1,min(20,int(10000/f))+1):te.append((k*f*ct*np.sqrt(1+6e-5*k*k),.65*(440/f)**.4/(1+.22*(k-1)),abs(np.sin(np.pi*k*.11))/k**.9,k*.9*ct))
    y=_part(f,D,te);z=bp(weiss(.012),2000,7000)*ab(.012,.003,.0004)*.18;y[:len(z)]+=z;return _ende(y*np.minimum(zeit(D)/.001,1),d,.07)*v*.42
@merk
def harfe(f,d,v):
    D=min(d+1.4,4.0);y=_part(f,D,[(k*f,1.7*(200/f)**.4/(1+.42*(k-1)),1/k**1.7,k*.5) for k in range(1,min(16,int(6000/f))+1)]);return _ende(y*np.minimum(zeit(D)/.0025,1),d+.9,.3)*v*.55
@merk
def pfeifen(f,d,v):
    D=d+.10;t=zeit(D);vi=np.clip((t-.15)/.3,0,1);y=np.sin(lauf(f*(1+.009*vi*np.sin(2*np.pi*5.6*t)-.03*np.exp(-t/.03))))+.03*np.sin(lauf(np.full(len(t),2*f)));y+=bp(weiss(D),f*.85,f*1.2)*.10;h=np.minimum(t/.04,1)*np.where(t>d,np.clip(1-(t-d)/.10,0,1),1);return y*h*v*.34
@merk
def flaechen(f,d,v,hell=1500):
    D=d+1.2;t=zeit(D);r=np.random.default_rng(int(f*3));y=np.zeros((len(t),2))
    for i in range(6):
        fr=f*2**(r.uniform(-11,11)/1200);x=np.zeros(len(t));p0=r.uniform(0,6)
        for k in range(1,min(18,int(5000/f))+1):x+=np.sin(k*2*np.pi*fr*t+p0*k)/k*np.exp(-(k*f/(hell*(1+.35*np.sin(2*np.pi*.11*t+i)))))
        p=(i+.5)/6;y[:,0]+=x*np.cos(p*np.pi/2);y[:,1]+=x*np.sin(p*np.pi/2)
    h=np.minimum(t/.9,1)**1.4*np.where(t>d,np.clip(1-(t-d)/1.2,0,1)**1.6,1);return y*h[:,None]*v*.11
@merk
def synth(f,d,v):
    D=d+.18;t=zeit(D);y=np.zeros(len(t));fc=700+3200*v*np.exp(-t/.35)+500*np.sin(2*np.pi*.4*t)
    for ct in (-7,6):
        ph=lauf(f*2**(ct/1200)*(1+.004*np.clip((t-.2)/.3,0,1)*np.sin(2*np.pi*5.5*t)))
        for k in range(1,min(26,int(9000/f))+1):y+=np.sin(k*ph)/k/(1+np.exp((k*f-fc)/300))
    h=np.minimum(t/.008,1)*np.where(t>d,np.clip(1-(t-d)/.18,0,1)**1.4,1);return y*h*v*.24
@merk
def sbass(f,d,v):
    D=d+.06;t=zeit(D);y=np.zeros(len(t));fc=180+1500*v*np.exp(-t/.11)
    for k in range(1,min(40,int(5000/f))+1):y+=np.sin(2*np.pi*k*f*t)/k/(1+np.exp((k*f-fc)/110))
    h=np.minimum(t/.004,1)*np.where(t>d,np.clip(1-(t-d)/.06,0,1),1);return weich(y*h+.35*np.sin(2*np.pi*f*t)*h,1.3)*v*.55
def _mehr(n,v):
    k=('s',n,round(v,1))
    if k in _C:return
    if n=='klatsch':y=sum(np.pad(bp(weiss(.2),900,5200)*ab(.2,.035 if i==3 else .006,.0004),(n_(.011*i),n_(.011*(3-i)))) for i in range(4))*.8
    elif n=='wumm':y=np.sin(lauf(48+140*np.exp(-zeit(.32)/.018)))*ab(.32,.12,.0008)*1.1+.15*hp(weiss(.32),2500)*ab(.32,.003,.0003)
    elif n=='ride':y=(hp(weiss(.9),6000)*.22+sum(np.sin(2*np.pi*q*zeit(.9)) for q in (3510,4720,6130,7440))*.035)*ab(.9,.24,.0006)
    elif n=='conga':y=np.sin(lauf(205+60*np.exp(-zeit(.3)/.012)))*ab(.3,.075,.0008)+.2*bp(weiss(.3),800,3000)*ab(.3,.006,.0004)
    elif n=='congat':y=np.sin(lauf(148+50*np.exp(-zeit(.4)/.015)))*ab(.4,.11,.0008)+.2*bp(weiss(.4),500,2200)*ab(.4,.008,.0004)
    elif n=='schelle':y=hp(weiss(.16),7000)*ab(.16,.035,.0008)*.5+moden(.16,[(5400,.03,.12),(6900,.025,.1),(8300,.02,.08)])
    elif n=='taiko':y=np.sin(lauf(58+55*np.exp(-zeit(1.2)/.05)))*ab(1.2,.32,.0012)*1.2+.35*bp(weiss(1.2),180,1500)*ab(1.2,.022,.0008)
    elif n=='stampf':y=np.sin(lauf(52+40*np.exp(-zeit(.35)/.03)))*ab(.35,.07,.002)+.3*tp(weiss(.35),600)*ab(.35,.03,.001)
    else:return
    _C[k]=y*v
class St(Stueck):
    swing=0.0
    def trom(s,n,wo,v=.7,pan=0.0,hall_=.12):
        v2=min(max(v*(1+s.r.normal(0,.07)),.05),1);_mehr(n,v2);s._rein(_sch(n,v2) if ('s',n,round(v2,1)) not in _C else _C[('s',n,round(v2,1))],s.sw(wo),pan,hall_,.004)
    def ton(s,ins,n,wo,d,v=.7,pan=0.0,hall_=.25,mensch=.006):super().ton(ins,n,s.sw(wo),d,v,pan,hall_,mensch)
    def sw(s,wo):
        if s.swing<=0:return wo
        g=np.floor(wo);r=wo-g;return g+(r*(1+s.swing) if r<=.5 else .5*(1+s.swing)+(r-.5)*(1-s.swing))
# ---------------------------------------------------------------- Akkorde
TON={'C':0,'C#':1,'Db':1,'D':2,'D#':3,'Eb':3,'E':4,'F':5,'F#':6,'Gb':6,'G':7,'G#':8,'Ab':8,'A':9,'A#':10,'Bb':10,'B':11}
ART={'':(0,4,7),'m':(0,3,7),'7':(0,4,7,10),'m7':(0,3,7,10),'j':(0,4,7,11),'6':(0,4,7,9),'m6':(0,3,7,9),'o':(0,3,6,9),'h':(0,3,6,10),'s':(0,5,7),'9':(0,4,7,10,14),'m9':(0,3,7,10,14),'j9':(0,4,7,11,14)}
def akk(a):
    r=a[:2] if len(a)>1 and a[1] in '#b' else a[:1];return TON[r],ART[a[len(r):]]
def mhz(m):return 440.0*2**((m-69)/12)
def lage(a,mitte,n=4,vor=None):
    """Akkordtoene rund um eine Mitte, moeglichst nah an der vorigen Lage"""
    g,iv=akk(a);alle=sorted({m for m in range(mitte-9,mitte+10) if (m-g)%12 in {i%12 for i in iv}});best=None;bk=1e9
    for i in range(0,max(1,len(alle)-n+1)):
        l=alle[i:i+n];k=abs(np.mean(l)-mitte)+(sum(abs(x-y) for x,y in zip(l,vor)) if vor and len(vor)==len(l) else 0)
        if k<bk:bk=k;best=l
    return best
def grund(a,tief=36):
    g,_=akk(a);m=g
    while m<tief:m+=12
    return m
LEITER={'dur':(0,2,4,5,7,9,11),'moll':(0,2,3,5,7,8,10),'dor':(0,2,3,5,7,9,10),'mixo':(0,2,4,5,7,9,10),'pent':(0,2,4,7,9),'mpent':(0,3,5,7,10),'blues':(0,3,5,6,7,10)}
def melodie(ak,ton,art,takt,motive,saat_,mitte=74,schluss=True,dicht=1.0,weite=9):
    """Motive (Rhythmen je zwei Takte) + Akkordfolge -> Noten [(Ort,Dauer,Midi)]. Takte 1-2 werden in 5-6 aufgenommen, das Ende schliesst auf dem Grundton."""
    r=np.random.default_rng(saat_);sk=[m for m in range(mitte-weite,mitte+weite+1) if (m-TON[ton])%12 in LEITER[art]];o=[];alt=mitte;ges={};N=len(ak)
    for z in range(0,N,2):
        ph=(z//2)%4;mo=motive[{0:0,1:1,2:0,3:2}[ph]%len(motive)];wo=z*takt
        kont=ges.get(ph%2 if ph==2 else ('x',z)) if ph==2 else None;linie=[]
        for i,(p,d) in enumerate(mo):
            t=int(p//takt);a=ak[min(z+t,N-1)];g,iv=akk(a);ct={(g+x)%12 for x in iv};stark=(p%takt) in (0,takt/2) or d>=1.5
            if kont is not None and i<len(kont):ziel=kont[i]
            else:ziel=alt+r.choice([-4,-3,-2,-1,1,2,3,4,5,-5],p=[.06,.10,.17,.14,.14,.17,.10,.06,.03,.03])
            ziel=ziel*.86+mitte*.14;q=[m for m in sk if not stark or m%12 in ct] or sk;m=min(q,key=lambda x:abs(x-ziel)+(.9 if x==alt else 0))
            linie.append(m);alt=m
            if r.random()<=dicht or stark:o.append([wo+p,d,m])
        ges[ph]=linie
    if schluss and o:
        z=[m for m in sk if m%12==TON[ton]];l=o[-1];l[2]=min(z,key=lambda x:abs(x-l[2]));l[1]=max(l[1],takt*N-l[0]-.2)
    return o
def spiel(s,ins,noten,wo,v=.5,pan=0.0,h=.35,okt=0,leg=.94,zier=0.0,r=None):
    for p,d,m in noten:s.ton(ins,mhz(m+12*okt),wo+p,d*leg,v*(1.08 if p%2==0 else .94),pan,h)
# Rhythmen: je zwei Takte, (Ort, Dauer)
R4=[[(0,1.5),(1.5,.5),(2,1),(3,1),(4,2),(6,1),(7,1)],[(0,1),(1,1),(2,1.5),(3.5,.5),(4,3)],[(0,.5),(.5,.5),(1,1),(2,1),(3,1),(4,3.5)]]
R4L=[[(0,3),(3,1),(4,2.5),(6.5,1.5)],[(1,1),(2,2),(4,3.5)],[(0,2),(2,1),(3,1),(4,3.5)]]
R4S=[[(.5,.5),(1,.5),(1.5,1),(2.5,.5),(3,.5),(3.5,1.5),(5.5,.5),(6,1.5)],[(0,.5),(.5,.5),(1.5,1),(3,.5),(3.5,2.5)],[(0,1),(1.5,.5),(2,.5),(2.5,.5),(3,.5),(3.5,.5),(4,2.5)]]
R4B=[[(0,.75),(.75,.75),(1.5,1),(2.5,.5),(3,1),(4,.75),(4.75,.75),(5.5,2)],[(0,.5),(.5,.5),(1,.5),(1.5,.5),(2,2),(4,1),(5,1),(6,1.5)],[(0,.75),(.75,.75),(1.5,.5),(2,.5),(2.5,.5),(3,1),(4,3)]]
R3=[[(0,1),(1,1),(2,1),(3,2),(5,1)],[(0,1.5),(1.5,.5),(2,1),(3,3)],[(0,1),(1,1),(2,1),(3,2.8)]]
R3L=[[(0,2),(2,1),(3,3)],[(0,1),(1,2),(3,2),(5,1)],[(0,2),(2,1),(3,2.8)]]
# ---------------------------------------------------------------- Begleitungen
def zupf(s,ak,wo,takt,ins,v=.45,pan=-.25,muster=None,mitte=55,h=.25):
    l=None;mu=muster or ([0,2,3,2,4,2,3,2] if takt==4 else [0,2,3,4,3,2])
    for i,a in enumerate(ak):
        l=lage(a,mitte+5,4,l);k=[grund(a,40 if mitte>50 else 36)]+l;st=takt/len(mu)
        for j,q in enumerate(mu):s.ton(ins,mhz(k[q]),wo+i*takt+j*st,(takt*.8 if j==0 else st*2.4),v*(1.2 if j==0 else .8 if j%2 else .95),pan,h)
def bassl(s,ak,wo,takt,ins=bass,art='halb',v=.6,saat_=3):
    r=np.random.default_rng(saat_)
    for i,a in enumerate(ak):
        g=grund(a,28);w=wo+i*takt;n=ak[(i+1)%len(ak)];z=grund(n,28)
        if art=='halb':
            s.ton(ins,mhz(g),w,takt*.48,v,0,.08);s.ton(ins,mhz(g+7 if g+7<48 else g-5),w+takt/2,takt*.42,v*.85,0,.08)
        elif art=='walz':s.ton(ins,mhz(g if i%2==0 else (g+7 if g+7<48 else g-5)),w,takt*.8,v,0,.08)
        elif art=='geh':
            iv=akk(a)[1];l=[g,g+iv[1],g+iv[2],z+(1 if r.random()<.5 else -1)]
            for k,m in enumerate(l):s.ton(ins,mhz(m if m<50 else m-12),w+k,.92,v*(1.05 if k%2==0 else .92),0,.06)
        elif art=='bossa':
            for p,d,m in ((0,1.4,g),(1.5,.5,g+7 if g+7<48 else g-5),(2,1.4,g+7 if g+7<48 else g-5),(3.5,.5,g)):s.ton(ins,mhz(m),w+p,d*.92,v*(1 if p in (0,2) else .75),0,.06)
        elif art=='acht':
            for k in range(8):s.ton(ins,mhz(g+(12 if k in (3,7) else 0)),w+k*.5,.42,v*(1 if k%2==0 else .8),0,.05,.003)
        elif art=='disko':
            for k in range(8):s.ton(ins,mhz(g+(12 if k%2 else 0)),w+k*.5,.36,v*(.95 if k%2==0 else .85),0,.05,.003)
        elif art=='funk':
            for p,d,m in ((0,.4,g),(.75,.2,g),(1.5,.35,g+10),(2,.4,g),(2.75,.2,g+7),(3.25,.2,g+10),(3.5,.4,g+12)):s.ton(ins,mhz(m),w+p,d,v*(1 if p in (0,2) else .8),0,.05,.003)
        elif art=='lang':s.ton(ins,mhz(g),w,takt*.95,v,0,.1)
def akkorde(s,ak,wo,takt,ins,orte,d=.4,v=.35,pan=.2,mitte=64,n=4,h=.25):
    l=None
    for i,a in enumerate(ak):
        l=lage(a,mitte,n,l)
        for p in orte:
            for q,m in enumerate(l):s.ton(ins,mhz(m),wo+i*takt+p+q*.012,d,v*(1.0 if p==orte[0] else .85),pan,h)
def flae(s,ak,wo,takt,ins=streicher,v=.2,mitte=62,n=3,h=.5):
    l=None
    for i,a in enumerate(ak):
        l=lage(a,mitte,n,l)
        for m in l:s.ton(ins,mhz(m),wo+i*takt,takt*.98,v,0,h)
def schlag(s,takte,wo,muster,takt=4,v=1.0,fuell=8):
    """muster: {Trommel:[(Ort,Staerke[,Seite])]}"""
    for i in range(takte):
        for n,l in muster.items():
            for x in l:
                if fuell and i%fuell==fuell-1 and x[0]>=takt-1 and n in ('klein','gross','wumm','klatsch'):continue
                s.trom(n,wo+i*takt+x[0],x[1]*v,x[2] if len(x)>2 else 0.0)
        if fuell and i%fuell==fuell-1:
            for k in range(4):s.trom('tomh' if k<2 else 'tomt',wo+i*takt+takt-1+k*.25,(.30+.07*k)*v,.3-.2*k)
SWING={'ride':[(0,.34,.3),(1,.30,.3),(1.5,.20,.3),(2,.34,.3),(3,.30,.3),(3.5,.20,.3)],'hut':[(1,.34,-.2),(3,.34,-.2)],'besen':[(1,.22),(3,.24)],'gross':[(0,.16),(2,.13)]}
BESEN={'besen':[(0,.12),(1,.26),(2,.12),(3,.28),(3.5,.12)],'gross':[(0,.20),(2.5,.14)],'hut':[(1,.16,.3),(3,.16,.3)]}
BOSSA={'rand':[(0,.20,.2),(1.5,.20,.2),(3,.20,.2)],'rassel':[(k*.5,.16 if k%2 else .24,-.3) for k in range(8)],'gross':[(0,.30),(1.5,.18),(2,.30),(3.5,.18)]}
BEAT={'gross':[(0,.62),(2,.55),(2.5,.45)],'klein':[(1,.48),(3,.50)],'hut':[(k*.5,.30 if k%2==0 else .17,.3) for k in range(8)]}
SURF={'gross':[(0,.62),(1.5,.4),(2,.6)],'klein':[(1,.5),(1.5,.3),(3,.52)],'ride':[(k*.5,.30 if k%2==0 else .2,.3) for k in range(8)]}
DISKO={'wumm':[(0,.75),(1,.72),(2,.75),(3,.72)],'klatsch':[(1,.40),(3,.42)],'hut':[(k*.25,.22 if k%4==0 else .11,.3) for k in range(16)],'huta':[(.5,.24,.3),(1.5,.24,.3),(2.5,.24,.3),(3.5,.24,.3)]}
LOFI={'gross':[(0,.46),(1.75,.26),(2.5,.40)],'klein':[(1,.30),(3,.32)],'hut':[(k*.5,.18 if k%2==0 else .10,.25) for k in range(8)]}
WALZ={'rahmen':[(0,.30)],'besen':[(1,.14),(2,.16)],'schelle':[(2,.10,.3)]}
POLKA={'gross':[(0,.45),(2,.42)],'klein':[(1,.26),(3,.28)],'schelle':[(k*.5,.12,.3) for k in range(8)]}
def ende(s,ins,a,wo,v=.5,mitte=60,d=6):
    for q,m in enumerate([grund(a,36)]+lage(a,mitte,4)):s.ton(ins,mhz(m),wo+q*.10,d,v,-.2+q*.1,.5)
# ---------------------------------------------------------------- die Stuecke
def morgen():
    saat(21);ak='C Am7 F G C Am7 Dm7 G'.split();b='F G Em7 Am F G C C'.split();s=St(72,4*33,21,8);w=0
    zupf(s,ak,w,4,klavier,.34,-.1,[0,2,3,4,3,2,3,4],52,.4);w+=32;zupf(s,ak,w,4,klavier,.36,-.1,[0,2,3,4,3,2,3,4],52,.4);flae(s,ak,w,4,streicher,.16);spiel(s,klarinette,melodie(ak,'C','dur',4,R4L,5,72),w,.40,.2,.5);bassl(s,ak,w,4,bass,'lang',.36)
    w+=32;zupf(s,b,w,4,klavier,.38,-.1,[0,2,3,4,3,2,3,4],52,.4);flae(s,b,w,4,streicher,.22);spiel(s,streicher,melodie(b,'C','dur',4,R4L,8,76),w,.34,.1,.5);bassl(s,b,w,4,bass,'lang',.40)
    w+=32;zupf(s,ak,w,4,klavier,.34,-.1,[0,2,3,4,3,2,3,4],52,.4);flae(s,ak,w,4,streicher,.18);spiel(s,klavier,melodie(ak,'C','dur',4,R4L,5,72),w,.36,.2,.5,1);spiel(s,klarinette,melodie(ak,'C','dur',4,R4L,5,72),w,.34,-.2,.5);ende(s,klavier,'C',128,.36);s.fertig('mus_morgen',False,3.0,4200,.55,-21.5)
def kaiwalzer():
    saat(22);A='G Em C D G Em Am D'.split();B='C G Am Em C G D D7'.split();s=St(126,3*49,22,6);w=0
    for teil,mel,ins,ok in ((A,31,None,0),(A,31,klarinette,0),(B,33,akkordeon,0),(A,31,klarinette,0),(B,33,mandoline,1),(A,31,akkordeon,0)):
        zupf(s,teil,w,3,gitarre,.46,-.25);w>0 and bassl(s,teil,w,3,bass,'walz',.50);w>=48 and schlag(s,8,w,WALZ,3,1,0);w>=48 and flae(s,teil,w,3,streicher,.14)
        if ins:spiel(s,ins,melodie(teil,'G','dur',3,R3,mel,72),w,.44,.15,.4,ok)
        w+=24
    ende(s,gitarre,'G',144,.45);s.fertig('mus_kaiwalzer',False,2.2,4500,.5,-20.5)
def gassen():
    saat(23);A='Dm9 G9 Cj9 Am7 Dm9 G9 Cj9 A7'.split();B='Fj Fm6 Em7 A7 Dm9 G9 Cj9 Cj9'.split();s=St(104,4*41,23,6);w=0
    for teil,mel,ins,ok in ((A,41,None,0),(A,41,vibrafon,0),(B,42,floete,0),(A,41,vibrafon,0),(A,44,gitarre,0)):
        akkorde(s,teil,w,4,gitarre,[0,1.5,3],.7,.30,-.3,60,4,.2);bassl(s,teil,w,4,bass,'bossa',.52);w>0 and schlag(s,8,w,BOSSA,4,.9,0);w>=64 and flae(s,teil,w,4,streicher,.10,67)
        if ins:spiel(s,ins,melodie(teil,'C','dur',4,R4S,mel,74),w,.46,.2,.4,ok)
        w+=32
    ende(s,vibrafon,'Cj9',160,.34,64);s.fertig('mus_gassen',False,1.8,4800,.45,-20.5)
def abend():
    saat(24);A='Am9 Dm9 G9 Cj9 Fj Bh E7 Am9'.split();B='Dm9 G9 Cj9 Am7 Bh E7 Am9 E7'.split();s=St(92,4*41,24,7);s.swing=.33;w=0
    for teil,mel,ins,ok in ((A,51,None,0),(A,51,trompete,0),(B,52,trompete,0),(A,53,klavier,1),(A,51,trompete,0)):
        akkorde(s,teil,w,4,klavier,[0,1.5] if w%64 else [0,2.5],1.2,.26,-.2,60,4,.35);bassl(s,teil,w,4,bass,'geh',.54,w+3);schlag(s,8,w,SWING if w>0 else BESEN,4,.8,0)
        if ins:spiel(s,ins,melodie(teil,'A','moll',4,R4S,mel,72),w,.40,.15,.5,ok)
        w+=32
    ende(s,klavier,'Am9',160,.32);s.fertig('mus_abend',False,2.2,3800,.5,-21)
def nacht2():
    saat(25);A='Fm9 Dbj Abj Eb9 Fm9 Dbj Bbm7 C7'.split();s=St(60,4*25,25,8);w=0
    for i in range(3):
        flae(s,A,w,4,flaechen,.20,60,3,.6);akkorde(s,A,w,4,vibrafon,[0],3.4,.26,-.2,65,4,.6);bassl(s,A,w,4,bass,'lang',.42)
        if i:spiel(s,[None,vibrafon,floete][i],melodie(A,'F','moll',4,R4L,60+i,76,True,.8),w,.32,.25,.7)
        if i:schlag(s,8,w,{'besen':[(1,.16),(3,.18)],'tick':[(k*.5,.07,.4) for k in range(8)]},4,1,0)
        w+=32
    ende(s,vibrafon,'Fm9',96,.28,65);s.fertig('mus_nacht2',False,3.2,3200,.6,-22)
def nacht3():
    saat(26);A='Em9 Cj9 Am9 Bm7 Em9 Cj9 D Bm7'.split();s=St(78,4*33,26,8);s.swing=.2;w=0
    for i in range(4):
        akkorde(s,A,w,4,epiano,[0,2.5],1.4,.30,-.2,62,4,.4);bassl(s,A,w,4,ebass,'halb',.40);i and schlag(s,8,w,LOFI,4,.75,0);flae(s,A,w,4,flaechen,.12,55)
        if i in (1,3):spiel(s,klavier,melodie(A,'E','moll',4,R4L,71,76,True,.85),w,.30,.25,.6)
        if i==2:spiel(s,trompete,melodie(A,'E','moll',4,R4L,73,72),w,.28,.2,.6)
        w+=32
    ende(s,epiano,'Em9',128,.3);s.fertig('mus_nacht3',False,2.4,3400,.5,-21.5)
def wald():
    saat(27);A='D Bm G A D F#m G A'.split();B='Bm G D A Bm G Em7 A'.split();s=St(66,4*33,27,8);w=0
    for i,teil in enumerate((A,A,B,A)):
        zupf(s,teil,w,4,harfe,.40,-.2,[0,2,3,4,3,2,4,3],57,.5);flae(s,teil,w,4,streicher,.14 if i<2 else .20,62);i>0 and spiel(s,floete if i!=2 else klarinette,melodie(teil,'D','dur',4,R4L,81 if i!=2 else 83,76),w,.36,.2,.6);bassl(s,teil,w,4,bass,'lang',.32)
        w+=32
    for wo in (6,22,46,70,95,118):s.ton(glocken,'A5',wo,2,.16,.5,.8)
    ende(s,harfe,'D',128,.4);s.fertig('mus_wald',False,3.4,4200,.65,-22)
def strand():
    saat(28);A='F C Dm Bb F C Bb C'.split();B='Bb C Am Dm Bb C F F'.split();s=St(100,4*33,28,5);s.swing=.18;w=0
    for i,teil in enumerate((A,A,B,A)):
        akkorde(s,teil,w,4,mandoline,[0,1,1.5,2.5,3,3.5],.4,.24,-.3,67,4,.2);bassl(s,teil,w,4,bass,'halb',.50);i and schlag(s,8,w,{'rassel':[(k*.5,.14,.3) for k in range(8)],'conga':[(1.5,.24,-.2),(3,.2,-.2)],'congat':[(0,.26,.2),(2,.24,.2)],'klatsch':[(1,.10),(3,.12)]},4,1,0)
        spiel(s,[pfeifen,pfeifen,klarinette,pfeifen][i],melodie(teil,'F','dur',4,R4B,91 if i!=2 else 93,77 if i!=2 else 72),w,.40,.15,.35) if i else None
        w+=32
    ende(s,gitarre,'F',128,.45);s.fertig('mus_strand',False,1.6,5000,.4,-20.5)
def regentag():
    saat(29);A='Cm9 Fm7 Bb7 Ebj Abj Fm7 G7 Cm9'.split();s=St(80,4*33,29,7);s.swing=.24;w=0
    for i in range(4):
        akkorde(s,A,w,4,epiano,[0,1.75],1.6,.30,-.25,61,4,.35);bassl(s,A,w,4,ebass,'halb',.44);i and schlag(s,8,w,LOFI,4,.8,0);i%2 and spiel(s,vibrafon,melodie(A,'C','moll',4,R4S,101,75,True,.75),w,.34,.25,.5);i==2 and spiel(s,gitarre,melodie(A,'C','moll',4,R4L,103,70),w,.44,.2,.4)
        w+=32
    ende(s,epiano,'Cm9',128,.3);s.fertig('mus_regentag',False,2.0,3200,.45,-21.5)
def schleichen():
    saat(30);A='Em Em C B7 Em Em Am B7'.split();s=St(84,4*16,30);s.swing=.3
    for w in (0,32):
        for i,a in enumerate(A):
            g=grund(a,40)
            for p,m in ((0,g),(1,g+3 if a!='C' else g+4),(1.5,g+4 if a!='C' else g+5),(2,g+7),(3,g+6 if i%2 else g+10)):s.ton(kurz,mhz(m),w+i*4+p,.4,.50,-.2,.25,.003);s.ton(bass,mhz(m-12),w+i*4+p,.35,.42,0,.08)
            s.trom('tick',w+i*4+1,.3,.3,.3);s.trom('tick',w+i*4+3,.34,.3,.3);s.trom('besen',w+i*4+2,.14)
        spiel(s,klarinette if w==0 else vibrafon,melodie(A,'E','moll',4,[[(1.5,.5),(2,.5),(2.5,1.5),(5.5,.5),(6,.5),(6.5,1.5)],[(3,.5),(3.5,.5),(4,2.5)],[(1.5,.5),(2,.5),(2.5,.5),(3,.5),(4,3)]],111,66 if w==0 else 76,False,.9),w,.40,.25,.5)
    flae(s,A+A,0,4,flaechen,.10,52);s.fertig('mus_schleichen',True,2.2,3400,.5,-21)
def spannung2():
    saat(31);A='Dm Dm Bb A Dm Dm Gm A'.split();s=St(108,4*16,31)
    for i in range(16):
        g=grund(A[i%8],38)
        for k in range(8):s.ton(kurz,mhz(g+(0,0,12,0,0,7,0,1)[k]),i*4+k*.5,.35,.46 if k%4==0 else .30,-.25,.25,.003)
        for k in (0,1.5,3):s.trom('taiko',i*4+k,.36 if k==0 else .24,0,.3)
        for k in range(8):s.trom('tick',i*4+k*.5,.16,.4,.2)
        i%4==3 and s.trom('taiko',i*4+3.5,.42,.2,.3)
    flae(s,A+A,0,4,zitter,.20,64,3,.4);spiel(s,trompete,melodie(A,'D','moll',4,R4L,121,69,False),32,.34,.2,.55);bassl(s,A+A,0,4,ebass,'lang',.40);s.fertig('mus_spannung2',True,2.2,3400,.5,-20)
def jagd2():
    saat(32);A='Em Em Am Em C D Em B7'.split();B='Am Am Em Em C C B7 B7'.split();s=St(168,4*32,32);w=0
    for i,teil in enumerate((A,A,B,A)):
        bassl(s,teil,w,4,ebass,'acht',.60);schlag(s,8,w,SURF,4,.95,8);akkorde(s,teil,w,4,orgel,[.5,1.5,2.5,3.5] if i!=2 else [0],.3 if i!=2 else 3.6,.24,.3,64,3,.15)
        if i==0:
            for t in range(8):
                g=grund(teil[t],40)
                for k,m in enumerate((0,0,3,5,7,5,3,0) if teil[t][-1:]=='m' else (0,0,4,5,7,5,4,0)):s.ton(egitarre,mhz(g+m+12),w+t*4+k*.5,.45,.58,-.2,.45,.003)
        else:spiel(s,egitarre,melodie(teil,'E','moll',4,R4B,131 if i!=2 else 133,67),w,.62,-.2,.5)
        w+=32
    s.trom('becken',0,.4,-.3,.2);s.fertig('mus_jagd2',True,1.5,4600,.45,-17.5)
def jagd3():
    saat(33);A='Am7 Am7 D9 D9 Fj G Am7 E7'.split();s=St(122,4*32,33);w=0
    for i in range(4):
        bassl(s,A,w,4,ebass,'funk',.66);schlag(s,8,w,{'gross':[(0,.65),(.75,.4),(2.5,.55)],'klein':[(1,.5),(3,.52),(3.75,.2)],'hut':[(k*.25,.26 if k%2==0 else .13,.3) for k in range(16)],'conga':[(1.75,.26,-.3),(2.25,.22,-.3)],'congat':[(3.25,.26,-.3)]},4,.95,8)
        akkorde(s,A,w,4,egitarre,[.5,.75,1.75,2.5,3.25],.14,.30,.35,66,3,.1);i%2 and akkorde(s,A,w,4,blaeser,[0,.75,3.5],.25,.46,-.1,64,3,.2)
        if i in (1,3):spiel(s,trompete,melodie(A,'A','dor',4,R4S,141,74,False),w,.46,.1,.3)
        if i==2:spiel(s,orgel,melodie(A,'A','mpent',4,R4S,143,72,False),w,.44,.15,.25)
        flae(s,A,w,4,zitter,.13,72,2);w+=32
    s.fertig('mus_jagd3',True,1.2,4800,.35,-17.5)
def kampf2():
    saat(34);A='Em Em G A Em Em C D'.split();s=St(132,4*24,34);w=0
    for i in range(3):
        for t,a in enumerate(A):
            g=grund(a,28)
            for p,m in ((0,0),(.5,0),(.75,0),(1.5,3 if a[-1:]=='m' else 4),(2,5),(2.5,0),(2.75,0),(3.5,-2)):s.ton(ebass,mhz(g+m),w+t*4+p,.32,.70,0,.05,.003);s.ton(egitarre,mhz(g+m+12),w+t*4+p,.32,.50,-.3,.15,.003);s.ton(egitarre,mhz(g+m+19),w+t*4+p,.32,.36,.3,.15,.003)
        schlag(s,8,w,{'gross':[(0,.72),(.75,.5),(2,.66),(2.75,.5)],'klein':[(1,.56),(3,.58)],'hut':[(k*.5,.28 if k%2==0 else .16,.3) for k in range(8)]},4,1,4);s.trom('becken',w,.45,.2,.2)
        i and spiel(s,[None,orgel,trompete][i],melodie(A,'E','mpent',4,R4B,151+i,71,False),w,.50,.1,.3);i==2 and akkorde(s,A,w,4,blaeser,[0,1.5],.4,.50,0,60,3,.2);w+=32
    s.fertig('mus_kampf2',True,1.3,4400,.38,-17)
def kampf3():
    saat(35);A='Cm Cm Ab Bb Cm Cm Fm G7'.split();s=St(100,4*24,35);w=0
    for i in range(3):
        for t in range(8):
            for p,v in ((0,.75),(.75,.45),(1.5,.6),(2,.4),(2.5,.55),(3,.7),(3.5,.5)):s.trom('taiko',w+t*4+p,v,(-.3 if p%1 else .1),.25)
            for k in range(16):s.trom('tick',w+t*4+k*.25,.16 if k%4 else .28,.35,.1)
            t%2 and s.trom('klein',w+t*4+3,.5);g=grund(A[t],36)
            for k in range(8):s.ton(kurz,mhz(g+(0,0,7,0,8 if t%4==2 else 7,0,3,0)[k]),w+t*4+k*.5,.3,.5,-.25,.2,.003)
        akkorde(s,A,w,4,blaeser,[0,2.5] if i else [0],.7,.60,0,58,3,.3);bassl(s,A,w,4,ebass,'acht',.46);i and spiel(s,[None,zitter,blaeser][i],melodie(A,'C','moll',4,R4,161+i,70,False),w,.52,.1,.35);w+=32
    s.trom('becken',0,.5,.2,.25);s.fertig('mus_kampf3',True,1.8,3800,.45,-17)
# ---- Radio: Kutterfunk (Folk), Welle Haversund (Beat und Surf), Nachtstudio (Jazz), Deck 7 (Disko) ----
def r_folk1():
    saat(41);A='D D G D D A D A'.split();B='G D A D G D A D'.split();s=St(120,4*48,41,3);w=0
    for i,teil in enumerate((A,A,B,B,A,B)):
        bassl(s,teil,w,4,bass,'halb',.62);akkorde(s,teil,w,4,akkordeon if i%2 else gitarre,[1,3],.35,.30,-.3,62,3,.15);schlag(s,8,w,POLKA,4,1.1,8);spiel(s,[mandoline,akkordeon,akkordeon,klarinette,mandoline,akkordeon][i],melodie(teil,'D','dur',4,[[(0,.5),(.5,.5),(1,.5),(1.5,.5),(2,1),(3,1),(4,.5),(4.5,.5),(5,.5),(5.5,.5),(6,2)],[(0,1),(1,.5),(1.5,.5),(2,1),(3,1),(4,3)],[(0,.5),(.5,.5),(1,.5),(1.5,.5),(2,.5),(2.5,.5),(3,1),(4,3)]],201 if teil is A else 203,74),w,.54,.15,.25);w+=32
    s.fertig('rad_folk1',True,1.4,5200,.35,-17.5)
def r_folk2():
    saat(42);A='Am Am G G Am Am Em Am'.split();B='C G Am Em F C G Am'.split();s=St(96,4*40,42,4);w=0
    for i,teil in enumerate((A,A,B,A,B)):
        zupf(s,teil,w,4,gitarre,.46,-.25);bassl(s,teil,w,4,bass,'halb',.55);i and schlag(s,8,w,{'stampf':[(0,.6),(2,.55)],'klatsch':[(1,.22),(3,.24)],'rahmen':[(1.5,.2),(3.5,.2)]},4,1,0);m=melodie(teil,'A','moll',4,R4,211 if teil is A else 213,69)
        if i in (1,3):spiel(s,lambda f,d,v:summen(f,d,v,'o'),m,w,.60,.1,.4,-1);spiel(s,akkordeon,m,w,.30,.25,.3)
        elif i==0:spiel(s,mandoline,m,w,.48,.2,.3)
        else:
            for o in (-1,0):spiel(s,lambda f,d,v:summen(f,d,v,'a'),m,w,.52,.12*o,.45,o)
        w+=32
    s.fertig('rad_folk2',True,1.8,4600,.42,-18)
def r_folk3():
    saat(43);A='G C G D G C D G'.split();B='Em C G D Em C D D'.split();s=St(150,3*64,43,3);w=0
    for i,teil in enumerate((A,A,B,B,A,A,B,A)):
        zupf(s,teil,w,3,mandoline,.34,-.3,[0,2,3,4,3,2],62,.15);bassl(s,teil,w,3,bass,'walz',.58);schlag(s,8,w,{'rahmen':[(0,.36)],'schelle':[(1,.2,.3),(2,.22,.3)]},3,1,0);spiel(s,[akkordeon,akkordeon,floete,klarinette,akkordeon,floete,klarinette,akkordeon][i],melodie(teil,'G','dur',3,R3,221 if teil is A else 223,74),w,.52,.15,.3);w+=24
    s.fertig('rad_folk3',True,1.5,5000,.36,-17.5)
def _beat(name,sa,bpm,ton,art,A,B,ins,mel,stil,b='acht',form='AABA',beg=None,swing=0.0,rms=-17):
    saat(sa);n=len(form);s=St(bpm,32*n,sa,3);s.swing=swing;w=0
    for i,c in enumerate(form):
        t=(A if c=='A' else B).split();bassl(s,t,w,4,ebass if b!='geh' else bass,b,.60);schlag(s,8,w,stil,4,.95,8)
        for bi,orte,d,v,p,mi in (beg or []):akkorde(s,t,w,4,bi,orte,d,v,p,mi,3,.18)
        spiel(s,ins[i%len(ins)],melodie(t,ton,art,4,mel,sa*10+(1 if c=='A' else 5)+(2 if c=='C' else 0),72),w,.52,.12,.32);w+=32
    s.fertig(name,True,1.4,4800,.38,rms)
def r_beat1():_beat('rad_beat1',44,144,'E','moll','Em Em D D C C B7 B7','G G D D Am Am B7 B7',[egitarre,egitarre,orgel,egitarre,orgel],R4B,SURF,'acht','AABAB',[(orgel,[0],3.6,.18,.3,64)])
def r_beat2():_beat('rad_beat2',45,128,'A','mixo','A A D D A A E7 E7','F#m F#m D D Bm7 Bm7 E7 E7',[orgel,trompete,egitarre,orgel,trompete],R4S,BEAT,'halb','AABAB',[(egitarre,[1,3],.16,.36,-.3,64),(klavier,[0,1.5,2.5],.4,.28,.3,60)])
def r_beat3():_beat('rad_beat3',46,112,'C','dur','C Am F G C Am F G','F G Em7 Am F G C C',[klarinette,egitarre,trompete,klarinette],R4,BEAT,'halb','AABA',[(gitarre,[0,1,1.5,2.5,3,3.5],.3,.26,-.3,62),(orgel,[0],3.6,.14,.3,67)],.12)
def r_jazz1():_beat('rad_jazz1',47,164,'F','dur','F6 D7 Gm7 C7 Am7 D7 Gm7 C7','Bb6 Bo F6 D7 G9 G9 Gm7 C7',[trompete,klavier,vibrafon,trompete,klarinette],R4S,SWING,'geh','AABAB',[(klavier,[0,1.5],.4,.26,-.25,62)],.34,-18.5)
def r_jazz2():_beat('rad_jazz2',48,132,'Bb','dur','Bbj G7 Cm7 F7 Dm7 G7 Cm7 F7','Ebj Eo Bbj G7 C9 C9 F7 F7',[klarinette,vibrafon,klarinette,klavier],R4S,BOSSA,'bossa','AABA',[(gitarre,[0,1.5,3],.5,.30,-.3,60)],0,-18.5)
def r_jazz3():_beat('rad_jazz3',49,70,'D','moll','Dm9 Gm7 C9 Fj Bbj Eh A7 Dm9','Gm7 C9 Fj Bbj Eh A7 Dm9 A7',[trompete,klavier,trompete],R4L,BESEN,'halb','ABA',[(klavier,[0,2.5],1.4,.28,-.2,62)],.3,-19.5)
def _disko(name,sa,bpm,ton,A,B,form,ins,b='disko',arp=True):
    saat(sa);s=St(bpm,32*len(form),sa,3);w=0
    for i,c in enumerate(form):
        t=(A if c=='A' else B).split();bassl(s,t,w,4,sbass,b,.64);schlag(s,8,w,DISKO,4,.95 if i else .8,8);flae(s,t,w,4,flaechen,.16,62,3,.3)
        if arp:
            l=None
            for j,a in enumerate(t):
                l=lage(a,72,4,l)
                for k in range(16):s.ton(synth,mhz(l[(0,2,1,3,2,1,3,2)[k%8]]),w+j*4+k*.25,.16,.22+.08*(k%4==0),.35 if k%2 else -.35,.25,.002)
        i and akkorde(s,t,w,4,epiano,[.5,1.5,2.5,3.5],.25,.26,.2,64,3,.15);i and spiel(s,ins[i%len(ins)],melodie(t,ton,'moll',4,R4B,sa*10+(1 if c=='A' else 5),74),w,.50,0,.35);i%2==1 and flae(s,t,w,4,streicher,.14,76,2,.3);w+=32
    s.fertig(name,True,1.5,5200,.35,-17)
def r_disko1():_disko('rad_disko1',50,118,'A','Am Am F G Am Am F E7','Dm Dm Am Am F G E7 E7','AABAB',[synth,synth,streicher])
def r_disko2():_disko('rad_disko2',51,124,'C','Cm Ab Eb Bb Cm Ab Eb Bb','Fm Fm Cm Cm Ab Ab G7 G7','AABAB',[synth,floete,synth],'disko',True)
def r_disko3():_disko('rad_disko3',52,104,'E','Em9 Cj9 G D Em9 Cj9 Am7 Bm7','Cj9 D Em Em Cj9 D Bm7 Em','AABA',[synth,vibrafon],'funk',False)
# ---- Musik an Orten: einkanalig, erklingt aus dem Raum ----
def cafe():
    from musik import _platz
    saat(61);A='Cj9 Am7 Dm7 G7 Em7 A7 Dm7 G7'.split();B='Fj Fm6 Em7 A7 Dm7 G7 Cj9 Cj9'.split();s=St(104,4*32,61,4);s.swing=.26
    for i,t in enumerate((A,A,B,A)):bassl(s,t,i*32,4,klavier,'halb',.42);akkorde(s,t,i*32,4,klavier,[1,3],.5,.28,0,60,3,.1);spiel(s,klavier,melodie(t,'C','dur',4,R4S,611 if t is A else 613,77),i*32,.46,0,.1)
    _platz(s,'sz_cafe',-18)
def kneipe():
    from musik import _platz
    saat(62);A='G G C G G D D7 G'.split();B='C C G G D D G G'.split();s=St(178,3*32,62,3)
    for i,t in enumerate((A,B,A,B)):bassl(s,t,i*24,3,akkordeon,'walz',.5);akkorde(s,t,i*24,3,akkordeon,[1,2],.35,.24,0,62,3,.1);spiel(s,akkordeon,melodie(t,'G','dur',3,R3,621 if t is A else 623,74),i*24,.62,0,.1);schlag(s,8,i*24,{'stampf':[(0,.4)],'klatsch':[(1,.12),(2,.12)]},3,1,0)
    _platz(s,'sz_kneipe',-17)
def spieluhr():
    from musik import _platz
    saat(63);A='F C Dm Am Bb F C F'.split();s=St(112,3*16,63,4)
    for i in range(2):zupf(s,A,i*24,3,glocken,.22,0,[0,2,3,4,3,2],70,.1);spiel(s,glocken,melodie(A,'F','dur',3,R3,631,84),i*24,.5,0,.2)
    _platz(s,'sz_spieluhr',-20)
ALLES=['morgen','kaiwalzer','gassen','abend','nacht2','nacht3','wald','strand','regentag','schleichen','spannung2','jagd2','jagd3','kampf2','kampf3','r_folk1','r_folk2','r_folk3','r_beat1','r_beat2','r_beat3','r_jazz1','r_jazz2','r_jazz3','r_disko1','r_disko2','r_disko3','cafe','kneipe','spieluhr']
if __name__=='__main__':
    l=sys.argv[1:] or ALLES
    if len(l)==1 and '/' in l[0]:k,n=map(int,l[0].split('/'));l=ALLES[k::n]
    for w in l:globals()[w]()
