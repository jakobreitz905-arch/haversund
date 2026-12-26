#!/usr/bin/env python3
"""Musik des Spiels: selbst komponiert und mit eigenen, rechnerisch erzeugten Instrumenten gespielt."""
import sys,os
sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from klang import *
import klang
HT={'C':0,'D':2,'E':4,'F':5,'G':7,'A':9,'B':11}
def hz(n):
    k=HT[n[0]];i=1
    while n[i] in '#b':k+=1 if n[i]=='#' else -1;i+=1
    return 440.0*2**((k+12*(int(n[i:])+1)-69)/12)
def halb(n,h):
    f=hz(n)*2**(h/12);return f
_C={}
def merk(fn):
    def g(f,d,v,*a):
        k=(fn.__name__,round(f,2),round(d,2),round(v,1),a)
        if k not in _C:_C[k]=fn(f,d,max(round(v,1),.1),*a)
        return _C[k]
    return g
def _ende(y,d,tau):
    """Ton nach d Sekunden abdaempfen"""
    n=n_(d);
    if n<len(y):y[n:]*=(np.exp(-np.arange(len(y)-n)/SR/tau)).reshape((-1,)+(1,)*(y.ndim-1))
    return y
def _part(f,D,teile):
    t=zeit(D);y=np.zeros(len(t))
    for fk,tau,a,ph in teile:
        if fk<15000 and abs(a)>1e-4:y+=a*np.sin(2*np.pi*fk*t+ph)*np.exp(-t/tau)
    return y
@merk
def gitarre(f,d,v):
    D=min(d+.35,3.2);tau=2.3*(110/f)**.42;p=.17;te=[]
    for k in range(1,min(34,int(9500/f))+1):
        fk=k*f*np.sqrt(1+4e-5*k*k);a=abs(np.sin(np.pi*k*p))/k**(1.55-.45*v)*(1+.5*np.exp(-((fk-108)/30)**2)+.45*np.exp(-((fk-210)/45)**2)+.35*np.exp(-((fk-2400)/900)**2));te.append((fk,tau/(1+.26*(k-1)**1.08),a,k*.9))
    y=_part(f,D,te);z=bp(weiss(.02),1200,5200)*ab(.02,.004,.0006)*.10*v;y[:len(z)]+=z;y*=np.minimum(zeit(D)/.0016,1);return _ende(y,d,.085)*v*.62
@merk
def klavier(f,d,v):
    D=min(d+.6,4.5);te=[];t1=1.15*(220/f)**.5;t2=3.8*(220/f)**.45
    for k in range(1,min(28,int(9000/f))+1):
        fk=k*f*np.sqrt(1+3.2e-4*(f/262)**.8*k*k);a=abs(np.sin(np.pi*k/8.1))**.6/k**.75*np.exp(-fk/(1300+3600*v));z=1+.13*(k-1)
        te+=[(fk*1.0003,t1/z,a*.62,k*1.7),(fk*.9997,t2/z,a*.34,k*2.3)]
    y=_part(f,D,te);z=tp(weiss(.05),900)*ab(.05,.010,.001)*.18*v;y[:len(z)]+=z;y*=np.minimum(zeit(D)/.003,1);return _ende(y,d,.16)*v*.66
@merk
def akkordeon(f,d,v):
    D=d+.14;t=zeit(D);y=np.zeros(len(t));vib=1+.0016*np.sin(2*np.pi*5.1*t)
    for ct,s in ((-6.5,.8),(0,1.0),(7.0,.8)):
        fr=f*2**(ct/1200)
        for k in range(1,min(22,int(7500/f))+1):
            fk=fr*k;a=1/k**.95*(.55+.9*np.exp(-((fk-1350)/750)**2)+.25*np.exp(-((fk-2900)/900)**2));y+=s*a*np.sin(2*np.pi*fk*t*1.0+k*k*.61+ct+.35*k*np.sin(2*np.pi*.23*t))
    h=np.minimum(t/.055,1)**1.4*(.82+.18*np.sin(np.pi*np.clip(t/max(d,.1),0,1)))*(1+.05*np.sin(2*np.pi*5.3*t))
    h=h*np.where(t>d,np.clip(1-(t-d)/.14,0,1)**1.5,1);return y*h*v*.17
@merk
def streicher(f,d,v,an=.28,aus=.5,hell=2300):
    D=d+aus;t=zeit(D);y=np.zeros((len(t),2));r=np.random.default_rng(int(f*10))
    for i in range(5):
        fr=f*2**(r.uniform(-8,8)/1200)*(1+.0032*np.sin(2*np.pi*r.uniform(4.6,5.8)*t+r.uniform(0,6))*np.minimum(t/.5,1));ph=lauf(fr)+r.uniform(0,6);x=np.zeros(len(t))
        for k in range(1,min(26,int(6500/f))+1):x+=np.sin(k*ph)/k*np.exp(-(k*f/hell)**1.1)
        p=(i+.5)/5;y[:,0]+=x*np.cos(p*np.pi/2);y[:,1]+=x*np.sin(p*np.pi/2)
    h=np.minimum(t/an,1)**1.3*np.where(t>d,np.clip(1-(t-d)/aus,0,1)**1.6,1);return y*h[:,None]*v*.12
def kurz(f,d,v):return streicher(f,min(d,.13),v,.018,.16,3600)*1.35
def zitter(f,d,v):
    y=streicher(f,d,v,.10,.3,3200).copy();t=np.arange(len(y))/SR;return y*(.55+.45*np.abs(np.sin(2*np.pi*7.2*t)))[:,None]
@merk
def floete(f,d,v):
    D=d+.16;t=zeit(D);vi=np.clip((t-.22)/.35,0,1);ph=lauf(f*(1+.0045*vi*np.sin(2*np.pi*5.0*t)));y=np.sin(ph)+.26*np.sin(2*ph+.4)+.10*np.sin(3*ph+1)+.035*np.sin(4*ph);y=y*(1+.06*vi*np.sin(2*np.pi*5.0*t+1))
    y+=bp(weiss(D),max(f*.8,200),min(f*4,9000))*.045+bp(weiss(D),2500,7000)*.02*np.exp(-t/.05);h=np.minimum(t/.055,1)**1.5*np.where(t>d,np.clip(1-(t-d)/.16,0,1)**1.4,1)*(.86+.14*np.sin(np.pi*np.clip(t/max(d,.1),0,1)));return y*h*v*.42
@merk
def epiano(f,d,v):
    D=min(d+.5,4.5);t=zeit(D);I=(1.5*v)*np.exp(-t/.45)+.18;y=np.sin(2*np.pi*f*t+I*np.sin(2*np.pi*f*t))*np.exp(-t/(1.9*(220/f)**.35))+.14*v*np.sin(2*np.pi*f*7.02*t)*np.exp(-t/.10)+.25*np.sin(2*np.pi*f*.5*t)*np.exp(-t/.5);return _ende(y*np.minimum(t/.004,1),d,.18)*v*.5
@merk
def bass(f,d,v):
    D=min(d+.25,3.0);te=[(f*k,(1.05*(55/f)**.3)/(1+.35*(k-1)),a,k*.4) for k,a in ((1,1.0),(2,.62),(3,.36),(4,.20),(5,.12),(6,.07),(8,.03))];y=_part(f,D,te);z=tp(weiss(.04),1100)*ab(.04,.008,.001)*.16;y[:len(z)]+=z;return _ende(y*np.minimum(zeit(D)/.005,1),d,.07)*v*.85
@merk
def ebass(f,d,v):
    D=d+.1;te=[(f*k,.75/(1+.22*(k-1)),1/k**.9*np.exp(-f*k/1500),k*.7) for k in range(1,20)];y=weich(_part(f,D,te)*np.minimum(zeit(D)/.003,1),1.5);return _ende(y,d,.035)*v*.62
@merk
def glocken(f,d,v):return _part(f,2.6,[(f,1.0,1,0),(f*2.756,.42,.30,.3),(f*5.404,.17,.16,.9),(f*8.93,.06,.07,.2)])*np.minimum(zeit(2.6)/.001,1)*v*.42
@merk
def blaeser(f,d,v):
    D=d+.22;t=zeit(D);y=np.zeros(len(t));fc=260+(650+1900*v)*np.minimum(t/.05,1)*(.45+.55*np.exp(-t/.22))
    for ct in (-5,4):
        ph=lauf(np.full(len(t),f*2**(ct/1200))*(1+.002*np.sin(2*np.pi*4.7*t+ct)))
        for k in range(1,min(30,int(6000/f))+1):y+=np.sin(k*ph+k*.4)/k**.8/(1+np.exp((k*f-fc)/260))
    h=np.minimum(t/.032,1)**1.3*np.where(t>d,np.clip(1-(t-d)/.22,0,1)**1.6,1);return weich(y*h*.35,1.3)*v*.55
# Schlagwerk
def _sch(n,v):
    k=('s',n,round(v,1))
    if k in _C:return _C[k]
    if n=='gross':y=np.sin(lauf(44+95*np.exp(-zeit(.45)/.028)))*ab(.45,.13,.001)+.25*bp(weiss(.45),1200,4200)*ab(.45,.004,.0004)
    elif n=='klein':y=moden(.3,[(188,.050,.7),(331,.036,.45)])+.75*bp(weiss(.3),1300,8500)*ab(.3,.062,.0006)
    elif n=='hut':y=hp(weiss(.09),7200)*ab(.09,.016,.0005)*.55
    elif n=='huta':y=hp(weiss(.34),6500)*ab(.34,.095,.001)*.45
    elif n=='besen':y=bp(weiss(.34),1800,8500)*(ab(.34,.070,.016))*.5
    elif n=='rassel':y=bp(weiss(.10),4500,11000)*glocke(.10,.035,.016)*.45
    elif n=='rahmen':y=moden(.6,[(78,.16,1.1),(127,.10,.55),(173,.075,.38),(239,.05,.25)])+.35*bp(weiss(.6),280,2200)*ab(.6,.014,.0008)
    elif n=='rand':y=moden(.25,[(238,.045,.6),(402,.030,.5),(655,.018,.3)])+.40*bp(weiss(.25),900,5200)*ab(.25,.012,.0005)
    elif n=='tomt':y=np.sin(lauf(66+42*np.exp(-zeit(.6)/.06)))*ab(.6,.17,.0012)+.22*bp(weiss(.6),400,2600)*ab(.6,.010,.0005)
    elif n=='tomh':y=np.sin(lauf(98+60*np.exp(-zeit(.45)/.05)))*ab(.45,.12,.0012)+.22*bp(weiss(.45),500,3000)*ab(.45,.009,.0005)
    elif n=='pauke':y=moden(1.8,[(73.4,.55,1.1),(110.1,.36,.5),(146,.26,.3),(196,.15,.18)])+.2*bp(weiss(1.8),150,1200)*ab(1.8,.018,.001)
    elif n=='holz':y=moden(.10,[(1150,.012,.6),(1840,.008,.4),(2900,.005,.2)])
    elif n=='becken':y=(bp(weiss(2.4),3200,12000)*.6+sum(np.sin(2*np.pi*q*zeit(2.4)) for q in (3170,4230,5410,6890,8020))*.03)*ab(2.4,.62,.002)
    elif n=='tick':y=moden(.05,[(2600,.004,.5),(4100,.003,.4)])
    _C[k]=y*v;return _C[k]
class Stueck:
    def __init__(s,bpm,schlaege,saat_=5,nach=6.0):s.b=60.0/bpm;s.L=schlaege*s.b;s.t=np.zeros((n_(s.L+nach),2));s.h=np.zeros((n_(s.L+nach),2));s.r=np.random.default_rng(saat_)
    def ton(s,ins,n,wo,d,v=.7,pan=0.0,hall_=.25,mensch=.006):
        f=hz(n) if isinstance(n,str) else n;y=ins(f,d*s.b,min(max(v*(1+s.r.normal(0,.05)),.1),1.0));s._rein(y,wo,pan,hall_,mensch)
    def _rein(s,y,wo,pan,hall_,mensch):
        i=max(0,n_(wo*s.b+s.r.normal(0,mensch)));w=(pan+1)*np.pi/4;e=min(len(s.t),i+len(y))
        if y.ndim==1:y=np.stack([y*np.cos(w),y*np.sin(w)],1)*1.1
        s.t[i:e]+=y[:e-i];s.h[i:e]+=y[:e-i]*hall_
    def trom(s,n,wo,v=.7,pan=0.0,hall_=.12):s._rein(_sch(n,min(max(v*(1+s.r.normal(0,.07)),.05),1)),wo,pan,hall_,.004)
    def linie(s,ins,text,wo,v=.7,pan=0.0,hall_=.3,legato=.96,okt=0):
        for w in text.replace('|',' ').split():
            n,d=w.split(':');d=float(d)
            if n!='-':s.ton(ins,hz(n)*2**okt,wo,d*legato,v,pan,hall_)
            wo+=d
        return wo
    def fertig(s,name,schleifig=True,dauer=2.4,hell=4500,menge=.55,rms=-19.0):
        n=s.h.shape[0];x=s.t+hall(s.h,1.0,dauer,hell,.02)[:n]*0
        ir=antwort(dauer,hell);w=np.stack([sg.fftconvolve(s.h[:,c],ir[:,c])[:n] for c in range(2)],1);x=s.t+w*menge
        x=ringschluss(x,s.L) if schleifig else raus(x,0,1.2);x=np.stack([hp(x[:,c],32) for c in range(2)],1) if not schleifig else x
        tief=np.concatenate([x[-SR:],x,x[:SR]]);x=x-.42*np.stack([tp(tief[:,c],95,1) for c in range(2)],1)[SR:-SR]
        g=10**(rms/20)/np.sqrt(np.mean(x**2));x=x*g;x=np.tanh(x*1.05)/1.05;schreibe(name,x,min(.92,float(np.max(np.abs(x)))),.42)
AK={'Dm':('D3','A3','D4','F4'),'Bb':('Bb2','F3','Bb3','D4'),'C':('C3','G3','C4','E4'),'Gm':('G2','D3','Bb3','D4'),'A7':('A2','E3','G3','C#4'),'F':('F2','C3','A3','C4'),'Am':('A2','E3','A3','C4'),'D':('D3','A3','D4','F#4'),'G':('G2','D3','B3','D4'),'A':('A2','E3','A3','C#4'),'Bm':('B2','F#3','B3','D4')}
FL={'Dm':('A3','D4','F4'),'Bb':('Bb3','D4','F4'),'C':('G3','C4','E4'),'Gm':('Bb3','D4','G4'),'A7':('A3','C#4','G4'),'F':('A3','C4','F4'),'Am':('A3','C4','E4'),'D':('A3','D4','F#4'),'G':('B3','D4','G4'),'A':('A3','C#4','E4'),'Bm':('B3','D4','F#4')}
THEMA_A='D4:1 F4:1 A4:1 | A4:2 G4:1 | F4:1.5 G4:.5 F4:1 | E4:2 C4:1 | D4:1 F4:1 A4:1 | Bb4:2 A4:1 | G4:1 F4:1 E4:1 | D4:3'
THEMA_A2='D4:1 F4:1 A4:1 | A4:2 G4:1 | F4:1.5 G4:.5 F4:1 | E4:2 C4:1 | C5:2 A4:1 | Bb4:1 A4:1 G4:1 | A4:1.5 G4:.5 E4:1 | D4:3'
THEMA_B='C5:2 A4:1 | G4:1.5 A4:.5 C5:1 | Bb4:2 G4:1 | A4:2 F4:1 | D5:2 Bb4:1 | C5:1.5 Bb4:.5 A4:1 | Bb4:1 A4:1 G4:1 | A4:2 E4:1'
A1='Dm Dm Bb C Dm Gm A7 Dm'.split();A2='Dm Dm Bb C F Gm A7 Dm'.split();B1='F C Gm Dm Bb F Gm A7'.split()
def walzer(s,ak,wo,v=.55,pan=-.25):
    for i,a in enumerate(ak):
        c=AK[a];m=(0,1,2,3,2,1)
        for k,q in enumerate(m):s.ton(gitarre,c[q],wo+i*3+k*.5,1.6 if k==0 else 1.1,v*(1.15 if k==0 else .72+.1*(k==2)),pan,.22)
def flaeche(s,ak,wo,takt,v=.32,okt=0,ins=streicher):
    for i,a in enumerate(ak):
        for n in FL[a]:s.ton(ins,hz(n)*2**okt,wo+i*takt,takt*.97,v,0,.5)
def titel():
    saat(1);s=Stueck(92,96)
    walzer(s,A1,0,.55);walzer(s,A2,24,.55);walzer(s,B1,48,.55);walzer(s,A2,72,.58)
    s.linie(klavier,THEMA_A,0,.42,.18,.45);s.linie(akkordeon,THEMA_A2,24,.62,.10,.35);s.linie(akkordeon,THEMA_B,48,.62,.10,.35);s.linie(akkordeon,THEMA_A2,72,.66,.10,.35);s.linie(klavier,THEMA_A2,72,.34,.22,.45,okt=1)
    flaeche(s,A1[4:],12,3,.22);flaeche(s,A2,24,3,.28);flaeche(s,B1,48,3,.36);flaeche(s,A2,72,3,.36)
    for wo,ak in ((24,A2),(48,B1),(72,A2)):
        for i,a in enumerate(ak):f=hz(AK[a][0]);f=f/2 if f>80 else f;s.ton(bass,f,wo+i*3,2.6,.62,0,.12);(i%2==1) and s.ton(bass,f*1.5,wo+i*3+2,.9,.42,0,.12)
    for wo,t in ((48,'- F5 - C5 - D5 - A5'),(72,'A5 - F5 - C6 - E5 D5')):
        for i,n in enumerate(t.split()):
            if n!='-':s.ton(glocken,n,wo+i*3+1,2,.30,.45,.6)
    for i in range(8,32):s.trom('rahmen',i*3,.30 if i<16 else .40);s.trom('rand',i*3+2,.10+.05*(i%2));i>=16 and s.trom('rassel',i*3+1,.16,.3)
    s.fertig('mus_titel',True,2.6,4500,.55,-19.5)
def tag():
    saat(2);s=Stueck(84,72,11,7);ak=[('G2','D3','A3','B3'),('F#2','D3','A3','D4'),('E3','B3','D4','G4'),('C3','G3','D4','E4')];gang=[0,1,2,3,0,1,2,3,0,1,2,3,0,3,1,1,0]
    for i,k in enumerate(gang):
        c=ak[k]
        if i==16:
            for q,n in enumerate(c):s.ton(gitarre,n,i*4+q*.12,5,.5,-.2,.35)
            break
        for e,q in enumerate((0,1,2,3,1,2,3,2)):s.ton(gitarre,c[q],i*4+e*.5,1.8 if e==0 else 1.2,(.50 if e==0 else .36)+(.05 if i>3 else 0),-.2,.28)
        i>3 and s.ton(bass,hz(c[0])/(2 if hz(c[0])>100 else 1),i*4,3.4,.42,0,.12)
    s.linie(floete,'D5:1.5 B4:.5 A4:1 G4:1 | A4:2 F#4:2 | G4:1 A4:.5 B4:.5 D5:2 | E5:1.5 D5:.5 B4:2 | D5:1.5 B4:.5 A4:1 G4:1 | A4:1 B4:1 A4:2 | B4:1 A4:.5 G4:.5 E4:2 | G4:3 -:1',16,.42,.2,.5);s.linie(floete,'B4:1.5 D5:.5 E5:2 | G4:1.5 A4:.5 B4:2 | A4:3 F#4:1 | G4:4',48,.40,.2,.5)
    for i in range(4,17):
        for n in {0:('B3','D4','G4'),1:('A3','D4','F#4'),2:('B3','E4','G4'),3:('G3','C4','E4')}[gang[i]]:s.ton(streicher,n,i*4,3.9 if i<16 else 5,.17,0,.5)
    for wo,n in ((3,'D6'),(11,'B5'),(14.5,'A5'),(31,'D6'),(46,'G5'),(63,'B5'),(65,'D6')):s.ton(glocken,n,wo,2,.22,.5,.7)
    s.fertig('mus_tag',False,2.4,4500,.5,-21)
def nacht():
    saat(3);s=Stueck(66,68,12,8);G=[('A2',('G3','B3','C4','E4')),('F2',('A3','C4','E4','G4')),('D3',('F3','A3','C4','E4')),('E2',('G#3','B3','D4','F4'))];gang=[0,0,1,1,2,2,3,3,0,0,1,1,2,3,0,0,0]
    for i,k in enumerate(gang):
        b,c=G[k];letzt=i==16
        for q,n in enumerate(c):
            s.ton(epiano,n,i*4+q*.03,3.6 if letzt else 2.3,.34,-.15+q*.1,.4)
            if not letzt:s.ton(epiano,n,i*4+2.5+q*.02,1.3,.22,-.15+q*.1,.4)
        s.ton(bass,b,i*4,2.2,.50,0,.12);not letzt and s.ton(bass,hz(b)*(1.5 if i%2 else 2),i*4+2.5,1.2,.36,0,.12)
        for n in c[1:]:s.ton(streicher,hz(n)*(2 if i%4>1 else 1),i*4,3.9,.10,0,.6)
        if i>1 and not letzt:s.trom('besen',i*4+1,.26,.25);s.trom('besen',i*4+3,.30,.25);s.trom('besen',i*4+3.67,.14,.25);s.trom('gross',i*4,.18)
    s.linie(klavier,'-:2 E5:1 D5:1 | C5:3 -:1 | -:2 A4:1 C5:1 | B4:3 G4:1 | A4:3 -:1 | -:1 F4:1 A4:1 C5:1 | B4:2 G#4:2 | E4:3 -:1',0,.30,.25,.6);s.linie(floete,'-:2 E5:1 G5:1 | E5:2.5 D5:.5 C5:1 | C5:3 A4:1 | G4:3 -:1 | A4:1 C5:1 E5:2 | D5:1.5 B4:.5 G#4:2 | A4:4 | -:4 | -:4',32,.32,.1,.65)
    s.fertig('mus_nacht',False,3.0,3600,.55,-21.5)
def spannung():
    saat(4);s=Stueck(96,64,13)
    for i in range(16):
        o=['D2','D2','D2','Eb2','D2','D2','C2','D2'] if i%4<3 else ['Bb1','Bb1','Bb1','C2','Bb1','Bb1','A1','A1']
        for k,n in enumerate(o):s.ton(kurz,hz(n)*2,i*4+k*.5,.4,.52 if k%4==0 else .34,-.2,.25,.003)
        for k in range(8):s.trom('tick',i*4+k*.5,.30 if k%2==0 else .14,.4,.25)
        if i%2==0:s.trom('pauke',i*4,.42 if i%4==0 else .28,0,.35)
        if i%4==3:s.trom('tomt',i*4+3,.30,-.2,.3);s.trom('tomt',i*4+3.5,.38,-.2,.3)
        s.ton(bass,'D2' if i%4<3 else 'Bb1',i*4,3.8,.40,0,.1)
    for i,(n,m) in enumerate((('A4','D5'),('Bb4','D5'),('A4','Eb5'),('G4','D5'),('A4','E5'),('Bb4','F5'),('A4','Eb5'),('G#4','D5'))):s.ton(streicher,n,i*8,7.8,.20,.2,.6);s.ton(streicher,m,i*8+2,5.6,.13,.4,.6)
    for w,n in ((6,'F4'),(7,'E4'),(22,'F4'),(23,'Eb4'),(38,'A4'),(39,'G#4'),(54,'F4'),(55,'Eb4')):s.ton(klavier,n,w,2.5,.30,.3,.7)
    s.fertig('mus_spannung',True,2.6,3200,.55,-20.5)
def jagd():
    saat(5);s=Stueck(138,96,14);W={'Em':('E2','G3','B3','E4'),'C':('C2','G3','C4','E4'),'D':('D2','F#3','A3','D4'),'B7':('B1','F#3','A3','D#4'),'Am':('A1','A3','C4','E4'),'G':('G1','G3','B3','D4')};G='Em Em C D Em Em C B7 Em Em C D Am C B7 B7 Em Em C D Am C B7 Em'.split()
    for i,a in enumerate(G):
        c=W[a];g=hz(c[0]);f=[1,1,1.5,1,2,1,1.5,1]
        for k in range(8):s.ton(ebass,g*f[k],i*4+k*.5,.42,.66 if k%2==0 else .50,0,.06,.003)
        for k in range(4):
            for n in c[1:]:s.ton(akkordeon,n,i*4+k+.5,.26,.36,.3,.18,.004)
        for k in (0,1.5,2):s.trom('gross',i*4+k,.62)
        i%4==3 and s.trom('gross',i*4+3.5,.5)
        for k in (1,3):s.trom('klein',i*4+k,.50)
        for k in range(16):s.trom('hut',i*4+k*.25,(.34,.14,.24,.14)[k%4],.3,.05)
        if i%8==7:
            for k in range(6):s.trom('tomh' if k<3 else 'tomt',i*4+2.5+k*.25,.42+.06*k,.3-.12*k,.2)
        if i%8==0:s.trom('becken',i*4,.40,-.3,.2)
    r1='E4:.5 G4:.5 B4:.5 E5:.5 D5:.5 B4:.5 G4:.5 F#4:.5 | E4:.5 G4:.5 B4:.5 E5:.5 F#5:.5 E5:.5 D5:.5 B4:.5 | C5:.5 B4:.5 G4:.5 E4:.5 C5:.5 B4:.5 G4:.5 E4:.5 | D5:.5 A4:.5 F#4:.5 A4:.5 D5:.5 E5:.5 F#5:.5 A5:.5'
    s.linie(kurz,r1,32,.55,-.3,.25);s.linie(kurz,'A4:.5 C5:.5 E5:.5 A5:.5 G5:.5 E5:.5 C5:.5 A4:.5 | G4:.5 C5:.5 E5:.5 G5:.5 E5:.5 C5:.5 G4:.5 E4:.5 | F#4:.5 A4:.5 B4:.5 D#5:.5 F#5:.5 D#5:.5 B4:.5 A4:.5 | B4:.25 B4:.25 B4:.5 D#5:.25 D#5:.25 D#5:.5 F#5:.25 F#5:.25 F#5:.5 A5:.5 B5:.5',48,.58,-.3,.25);s.linie(kurz,r1,64,.58,-.3,.25);s.linie(kurz,'A4:.5 C5:.5 E5:.5 A5:.5 G5:.5 E5:.5 C5:.5 A4:.5 | G4:.5 C5:.5 E5:.5 G5:.5 E5:.5 C5:.5 G4:.5 E4:.5 | F#4:.5 A4:.5 B4:.5 D#5:.5 F#5:.5 D#5:.5 B4:.5 A4:.5 | E5:.5 B4:.5 G4:.5 F#4:.5 E4:2',80,.58,-.3,.25)
    s.linie(blaeser,'E3:1.5 G3:.5 F#3:2 | E3:1.5 G3:.5 B3:2 | C4:1.5 B3:.5 G3:2 | A3:2 D3:2 | A3:1.5 B3:.5 C4:2 | G3:1.5 A3:.5 C4:2 | B3:1.5 A3:.5 F#3:2 | E3:3 -:1',64,.62,.15,.25)
    s.linie(akkordeon,'E5:3 D5:1 | B4:4 | C5:3 B4:1 | A4:4',16,.40,.25,.35)
    s.fertig('mus_jagd',True,1.3,4000,.40,-17.5)
def kampf():
    saat(6);s=Stueck(114,64,15);G=['D','D','Bb','C','D','D','F','A','D','D','Bb','C','G','F','A','A'];W={'D':'D2','Bb':'Bb1','C':'C2','F':'F2','A':'A1','G':'G1'}
    for i,a in enumerate(G):
        f=hz(W[a])
        for k in (0,.75,1.5,2,2.75,3.5):s.ton(ebass,f,i*4+k,.40,.70,0,.06,.003)
        s.ton(blaeser,f*2,i*4,.55,.72,-.2,.2);s.ton(blaeser,f*3,i*4,.55,.60,.2,.2);s.ton(blaeser,f*2,i*4+1.5,.35,.60,-.2,.2);s.ton(blaeser,f*3,i*4+1.5,.35,.5,.2,.2);i%2 and s.ton(blaeser,f*2.38,i*4+3,.8,.55,0,.2)
        for k,q in ((0,'gross'),(.5,'tomt'),(1,'klein'),(1.5,'tomt'),(1.75,'tomt'),(2,'gross'),(2.5,'tomh'),(3,'klein'),(3.5,'tomt'),(3.75,'tomh')):s.trom(q,i*4+k,{'gross':.72,'klein':.46}.get(q,.40),{'tomh':.35,'tomt':-.35}.get(q,0),.16)
        for k in range(8):s.trom('hut',i*4+k*.5,.24 if k%2==0 else .13,.3,.05)
        i%4==0 and s.trom('becken',i*4,.42,.3,.2)
    s.linie(zitter,'A4:4 | A4:2 Bb4:2 | Bb4:4 | G4:4 | A4:4 | A4:2 D5:2 | C5:4 | C#5:4 | D5:4 | D5:2 E5:2 | F5:4 | E5:4 | D5:4 | C5:4 | C#5:4 | E5:4',0,.42,.1,.35)
    s.linie(kurz,'D5:.5 D5:.5 F5:.5 E5:.5 D5:.5 C5:.5 A4:1 | D5:.5 D5:.5 F5:.5 G5:.5 A5:1 F5:1 | D5:.5 D5:.5 F5:.5 E5:.5 D5:.5 Bb4:.5 F4:1 | E5:.5 E5:.5 G5:.5 F5:.5 E5:.5 C5:.5 G4:1',32,.55,-.3,.25)
    s.fertig('mus_kampf',True,1.5,3800,.42,-17.5)
def finale():
    saat(7);s=Stueck(164,144,16);ak=A1+A2+B1+['Dm','Dm','C','C','Bb','Bb','A7','A7']+A2+['Gm','Gm','Dm','Dm','Bb','C','Dm','Dm']
    for i,a in enumerate(ak):
        c=AK[a];f=hz(c[0]);f=f/2 if f>80 else f
        s.ton(ebass,f,i*3,.9,.66,0,.08,.003);s.ton(ebass,f*(1.5 if i%2 else 1),i*3+1.5,.8,.50,0,.08,.003);z=(1,2,3,2,3,2)
        for k in range(6):s.ton(kurz,hz(c[z[k]])*2,i*3+k*.5,.4,.40 if k in (0,3) else .27,-.35,.22,.003)
        s.trom('gross',i*3,.70);s.trom('rahmen',i*3+1.5,.55,-.1,.2);s.trom('klein' if i%2 else 'rand',i*3+2,.40,.1);
        for k in range(6):s.trom('rassel',i*3+k*.5,.26 if k%2==0 else .14,.35,.06)
        i%8==0 and (s.trom('becken',i*3,.45,.3,.25),s.trom('pauke',i*3,.55,0,.3))
        if i%8==7:
            for k in range(4):s.trom('tomt',i*3+1+k*.5,.40+.08*k,-.2,.2)
    flaeche(s,ak,0,3,.34)
    s.linie(blaeser,THEMA_A,0,.60,0,.3,okt=-1);s.linie(blaeser,THEMA_A2,24,.62,0,.3,okt=-1);s.linie(akkordeon,THEMA_A2,24,.50,.25,.3);s.linie(streicher,THEMA_B,48,.62,.1,.4,okt=1);s.linie(blaeser,THEMA_B,48,.52,-.1,.3,okt=-1)
    s.linie(zitter,'A4:6 | G4:6 | F4:6 | E4:6',72,.44,.1,.35);s.linie(blaeser,'D3:3 F3:3 | C3:3 E3:3 | Bb2:3 D3:3 | A2:3 C#3:3',72,.62,-.1,.3)
    s.linie(blaeser,THEMA_A2,96,.66,0,.3,okt=-1);s.linie(akkordeon,THEMA_A2,96,.56,.25,.3);s.linie(streicher,THEMA_A2,96,.55,.1,.4,okt=1);s.linie(blaeser,'Bb3:2 G3:1 | D4:3 | A3:2 F3:1 | D4:3 | D4:2 Bb3:1 | E4:2 C4:1 | D4:3 | -:3',120,.62,0,.3);s.linie(streicher,'G5:2 D5:1 | Bb5:3 | F5:2 D5:1 | A5:3 | F5:2 D5:1 | G5:2 E5:1 | D5:6',120,.55,.1,.4)
    s.fertig('mus_finale',True,1.8,4000,.45,-17.5)
def signale():
    def st(bpm=120,d=8,saat_=3):saat(saat_+50);return Stueck(bpm,d,saat_,3.0)
    s=st();s.ton(glocken,'A5',0,1,.45,-.1,.4);s.ton(glocken,'D6',.36,1,.50,.1,.4);s.ton(gitarre,'D4',0,1.5,.35,0,.3);s.ton(gitarre,'A4',.36,1.5,.35,0,.3);_kurz(s,'ziel',1.6,-22)
    s=st(112,12,4)
    for k,n in enumerate(('D4','F#4','A4','D5')):s.ton(gitarre,n,k*.25,3,.6,-.2,.3);s.ton(glocken,hz(n)*2,k*.25,2,.30,.3,.5)
    for n in ('D3','A3','D4','F#4','A4'):s.ton(akkordeon,n,1,2.6,.42,.1,.35);s.ton(streicher,n,1,3.2,.34,0,.5)
    s.linie(akkordeon,'A4:.5 B4:.5 A4:.5 F#4:.5 D5:1.6',1,.50,.15,.35);s.trom('pauke',1,.5,0,.4);s.trom('pauke',3,.55,0,.4);s.trom('becken',3,.25,.2,.3);s.ton(bass,'D2',1,2,.6);s.ton(bass,'D2',3,2,.6);_kurz(s,'erfolg',4.2,-18)
    s=st(84,10,5);s.linie(klavier,'A3:.75 G3:.75 F3:.75 D3:3',0,.55,0,.5);s.linie(klavier,'D2:1.5 Bb1:.75 D2:3',0,.45,0,.4)
    for n in ('D3','F3','A3'):s.ton(streicher,n,1.5,3,.34,0,.5)
    s.trom('pauke',0,.5,0,.4);s.trom('pauke',2.25,.42,0,.4);_kurz(s,'scheitern',4.6,-19)
    s=st(150,10,6)
    for k,n in enumerate(('A5','D6','C#6','A5','E6')):s.ton(glocken,n,k*.5,2,.42,-.3+.15*k,.7);s.ton(epiano,hz(n)/2,k*.5,2,.18,0,.5)
    _kurz(s,'fund',2.9,-22)
    s=st(132,8,7)
    for n,v in (('D3',.7),('Eb3',.55),('A3',.55),('D2',.7)):s.ton(blaeser,n,0,.5,v,0,.35);s.ton(blaeser,n,.75,1.4,v,0,.35)
    s.trom('pauke',0,.6,0,.4);s.trom('pauke',.75,.7,0,.4);s.trom('klein',.75,.3);s.ton(zitter,'Eb5',.75,1.6,.36,.2,.4);s.ton(zitter,'D5',.75,1.6,.36,-.2,.4);_kurz(s,'fahndung',2.2,-18)
    s=st(104,10,8)
    for k,n in enumerate(('F3','A3','C4','F4','A4','C5')):s.ton(gitarre,n,k*.17,3,.50,-.2+.08*k,.35)
    for n in ('F3','C4','A4'):s.ton(streicher,n,.4,3,.30,0,.5)
    s.ton(glocken,'C6',1.05,2,.30,.3,.6);s.ton(bass,'F2',0,3,.5);_kurz(s,'entkommen',3.4,-20)
def _kurz(s,name,d,rms):
    n=n_(d);ir=antwort(1.8,4500);w=np.stack([sg.fftconvolve(s.h[:,c],ir[:,c])[:n] for c in range(2)],1);x=raus(s.t[:n]+w*.5,0,min(.6,d*.3));x*=10**(rms/20)/np.sqrt(np.mean(x**2));schreibe(name,np.tanh(x*1.05)/1.05,min(.9,float(np.max(np.abs(x)))),.42)
# ---------------------------------------------------------------- Strassenmusik (einkanalig, erklingt am Ort der Musiker)
@merk
def summen(f,d,v,vokal='u'):
    """Gesummte oder gesungene Stimme: Obertoene durch Vokalformanten, mit Beben und Hauch"""
    D=d+.22;t=zeit(D);r=np.random.default_rng(int(f*7+len(vokal)));fr=f*(1+.007*np.sin(2*np.pi*r.uniform(5.0,5.7)*t+r.uniform(0,6))*np.minimum(t/.35,1)-.035*np.exp(-t/.05));ph=lauf(fr);F={'u':((330,90,1.0),(780,120,.35),(2450,250,.05)),'o':((430,100,1.0),(860,130,.6),(2500,260,.09)),'a':((720,130,1.0),(1180,150,.75),(2650,280,.18))}[vokal];y=np.zeros(len(t))
    for k in range(1,min(26,int(5200/f))+1):y+=np.sin(k*ph+k*k*.3)/k**.75*sum(a*np.exp(-((k*f-c)/b)**2*.5) for c,b,a in F)
    y+=bp(weiss(D),900,3800)*.012;h=np.minimum(t/.09,1)**1.3*np.where(t>d,np.clip(1-(t-d)/.22,0,1)**1.5,1);return y*h*v*.5
GR={'G':('G2','G3','B3','D4'),'D':('D3','F#3','A3','D4'),'C':('C3','G3','C4','E4'),'Em':('E3','G3','B3','E4'),'Am':('A2','A3','C4','E4'),'B7':('B2','A3','B3','D#4'),'D7':('D3','F#3','C4','D4'),'F':('F2','A3','C4','F4'),'Dm':('D3','A3','D4','F4'),'E7':('E3','G#3','D4','E4'),'Bb':('Bb2','F3','Bb3','D4'),'Gm':('G2','G3','Bb3','D4'),'A7':('A2','G3','C#4','E4'),'A':('A2','A3','C#4','E4')}
def _melodie(s,ins,text,wo,v,okt=0):
    return s.linie(ins,text,wo,v,0,.18,.93,okt)
def _platz(s,name,rms=-17.0):
    x=ringschluss(s.t,s.L);x=hp(x.mean(1),70);x=np.concatenate([x[:0],x]);x=x*10**(rms/20)/np.sqrt(np.mean(x**2));schreibe(name,np.tanh(x*1.05)/1.05,.9,.38)
def strasse():
    # Kaiwalzer: Akkordeon, G-Dur, drei Viertel
    s=Stueck(172,96,31,3.0);A='D4:1 G4:1 B4:1 | D5:2 B4:1 | C5:1 B4:1 A4:1 | B4:3 | D4:1 F#4:1 A4:1 | C5:2 A4:1 | B4:1 A4:1 G4:1 | A4:3 | D4:1 G4:1 B4:1 | D5:2 G5:1 | E5:1 D5:1 C5:1 | B4:3 | C5:1 E5:1 C5:1 | B4:1 D5:1 B4:1 | A4:1 F#4:1 A4:1 | G4:3'
    B='E4:1 G4:1 B4:1 | E5:2 D#5:1 | E5:1 D5:1 B4:1 | G4:3 | A4:1 C5:1 E5:1 | D5:2 B4:1 | C5:1 A4:1 F#4:1 | B4:3 | E4:1 G4:1 B4:1 | E5:2 F#5:1 | G5:1 F#5:1 E5:1 | D5:3 | C5:1 E5:1 G5:1 | F#5:1 D5:1 B4:1 | A4:1 B4:1 A4:1 | G4:3'
    w=_melodie(s,akkordeon,A,0,.72);_melodie(s,akkordeon,B,w,.72)
    for i,c in enumerate('G G D G D D7 G D G G C G C G D G Em Em Em Em Am G D7 B7 Em Em C D C G D G'.split()):
        b,*r=GR[c];s.ton(akkordeon,b if i%2==0 else hz(r[0])/2,i*3,.7,.62,0,.12)
        for k in (1,2):
            for n in r:s.ton(akkordeon,n,i*3+k,.38,.26,0,.12)
    _platz(s,'sz_akkordeon1')
    # Shanty: d-Moll, vier Viertel
    s=Stueck(116,64,32,3.0);A='A3:1 | D4:1.5 E4:.5 F4:1 D4:1 | A4:2 F4:1 D4:1 | E4:1.5 F4:.5 E4:1 C4:1 | D4:3 A3:1 | D4:1.5 E4:.5 F4:1 G4:1 | A4:2 C5:1 A4:1 | G4:1 E4:1 C4:1 E4:1 | D4:3 A4:1'
    B='D5:1.5 C5:.5 A4:1 F4:1 | G4:2 E4:2 | F4:1.5 G4:.5 A4:1 F4:1 | E4:3 A4:1 | D5:1.5 C5:.5 A4:1 F4:1 | G4:1 A4:1 G4:1 E4:1 | F4:1 D4:1 E4:1 C#4:1 | D4:3'
    w=_melodie(s,akkordeon,A.replace('A3:1 |','',1),0,.74);_melodie(s,akkordeon,B,w,.74)
    for i,c in enumerate('Dm Dm C Dm Dm F C Dm Dm C F A7 Dm C A7 Dm'.split()):
        b,*r=GR[c]
        for q in (0,2):s.ton(akkordeon,b if q==0 else hz(r[0])/2,i*4+q,.7,.66,0,.12)
        for q in (1,3):
            for n in r:s.ton(akkordeon,n,i*4+q,.34,.28,0,.12)
    _platz(s,'sz_akkordeon2')
    # Gitarre am Brunnen: a-Moll, gezupft
    s=Stueck(92,64,33,4.0)
    for i,c in enumerate('Am C G Em F C G Am Am C G Em F G C E7'.split()):
        b,*r=GR[c];m=[b,r[0],r[1],r[2],r[0],r[2],r[1],r[0]]
        for k,n in enumerate(m):s.ton(gitarre,n,i*4+k*.5,1.4 if k else 3.2,.62 if k in (0,4) else .42,0,.22)
    _melodie(s,gitarre,'E5:1.5 D5:.5 C5:2 | E5:1 G5:1 E5:2 | D5:1.5 C5:.5 B4:2 | G4:1 B4:1 E5:2 | C5:1.5 B4:.5 A4:2 | G4:1 C5:1 E5:2 | D5:1 B4:1 G4:1 B4:1 | A4:4 | E5:1.5 D5:.5 C5:2 | G5:1 A5:1 G5:2 | D5:1 E5:1 D5:1 B4:1 | G4:4 | A4:1 C5:1 F5:2 | E5:1 D5:1 B4:2 | C5:1.5 D5:.5 E5:2 | E5:2 G#4:2',0,.66);_platz(s,'sz_gitarre1')
    # Am Strandfeuer: Gitarre mit gesummter Melodie
    s=Stueck(84,64,34,4.0)
    for i,c in enumerate('C G Am F C G F C Am F C G F C G C'.split()):
        b,*r=GR[c]
        for q,st in ((0,.62),(1.5,.34),(2,.46),(3,.40),(3.5,.30)):
            for k,n in enumerate((b,*r) if q in (0,2) else r):s.ton(gitarre,n,i*4+q+k*.018,1.3,st,0,.2)
    M='G4:1 E4:1 G4:1 A4:1 | G4:2 D4:2 | E4:1 C4:1 E4:1 A4:1 | A4:3 G4:1 | G4:1 E4:1 G4:1 C5:1 | B4:2 G4:2 | A4:1 G4:1 F4:1 D4:1 | E4:4 | C5:1.5 B4:.5 A4:2 | A4:1 G4:1 F4:2 | G4:1.5 F4:.5 E4:2 | D4:4 | F4:1 A4:1 C5:1 A4:1 | G4:2 E4:2 | D4:1 E4:1 D4:1 B3:1 | C4:4'
    for ins,o,v in ((summen,0,.62),(summen,-1,.55)):_melodie(s,ins,M,.03*(o+1),v,o)
    _platz(s,'sz_feuer')
    # Chor vor der Kirche: vierstimmig, F-Dur
    s=Stueck(76,64,35,5.0);S='C5:2 A4:1 Bb4:1 | C5:2 F5:2 | E5:1 D5:1 C5:1 Bb4:1 | A4:4 | A4:2 Bb4:1 C5:1 | D5:2 Bb4:2 | A4:1 C5:1 G4:2 | F4:4 | C5:2 D5:1 E5:1 | F5:2 C5:2 | D5:1 F5:1 E5:1 D5:1 | C5:4 | A4:1 Bb4:1 C5:2 | D5:1 C5:1 Bb4:1 A4:1 | G4:2 E4:2 | F4:4'
    A_='F4:2 F4:2 | F4:2 A4:2 | G4:2 E4:2 | F4:4 | F4:2 F4:2 | F4:2 G4:2 | F4:2 E4:2 | C4:4 | F4:2 G4:2 | A4:2 F4:2 | F4:2 G4:2 | E4:4 | F4:2 F4:2 | F4:2 D4:2 | D4:2 C4:2 | C4:4';T='A3:2 D4:2 | C4:2 C4:2 | C4:2 G3:2 | C4:4 | C4:2 A3:2 | Bb3:2 D4:2 | C4:2 Bb3:2 | A3:4 | A3:2 Bb3:2 | C4:2 A3:2 | Bb3:2 B3:2 | G3:4 | C4:2 A3:2 | Bb3:2 F3:2 | G3:2 Bb3:2 | A3:4';Q='F3:2 D3:2 | A2:2 F2:2 | C3:2 C3:2 | F2:4 | F3:2 F3:2 | Bb2:2 G2:2 | C3:2 C3:2 | F2:4 | F3:2 C3:2 | F3:2 A2:2 | Bb2:2 G2:2 | C3:4 | F3:2 A2:2 | Bb2:2 D3:2 | G2:2 C3:2 | F2:4'
    for text,v,vo in ((S,.62,'a'),(A_,.50,'o'),(T,.52,'o'),(Q,.62,'o')):
        for k in range(2):s.linie(lambda f,d,v2,vo=vo,k=k:summen(f*2**((k*11-5)/1200),d,v2,vo),text,.02+.025*k,v*.8,0,.5,.97)
    x=hall(ringschluss(s.t,s.L).mean(1),.35,2.2,3500,.02);x=ringschluss(x,s.L).mean(1);schreibe('sz_chor',np.tanh(x*10**(-17/20)/np.sqrt(np.mean(x**2))*1.05)/1.05,.9,.38)
if __name__=='__main__':
    for w in sys.argv[1:] or ['titel','tag','nacht','spannung','jagd','kampf','finale','signale','strasse']:globals()[w]()
