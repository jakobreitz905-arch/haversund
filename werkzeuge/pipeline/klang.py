"""Kleine Klangwerkstatt: Bausteine fuer die selbst erzeugten Geraeusche und Musikstuecke."""
import os
import numpy as np, soundfile as sf
from scipy import signal as sg
SR=44100
Z=os.path.join(os.path.dirname(os.path.abspath(__file__)),'..','..','ton','')
rng=np.random.default_rng(7)
def saat(n):
    global rng
    rng=np.random.default_rng(n);return rng
def n_(d):return int(round(d*SR))
def zeit(d):return np.arange(n_(d))/SR
def weiss(d):return rng.standard_normal(n_(d))
def farbig(d,e):
    """Rauschen mit Spektrum 1/f^e (0 weiss, 1 rosa, 2 braun)"""
    n=n_(d);X=np.fft.rfft(rng.standard_normal(n));f=np.fft.rfftfreq(n,1/SR);f[0]=f[1];X*=np.maximum(f,18.0)**(-e/2);x=np.fft.irfft(X,n);return x/np.std(x)
def bp(x,lo,hi,o=2):return sg.sosfilt(sg.butter(o,[lo,min(hi,SR*.49)],'band',fs=SR,output='sos'),x)
def tp(x,f,o=2):return sg.sosfilt(sg.butter(o,min(f,SR*.49),'low',fs=SR,output='sos'),x)
def hp(x,f,o=2):return sg.sosfilt(sg.butter(o,f,'high',fs=SR,output='sos'),x)
def ab(d,tau,an=.0015):
    """Anschlag und exponentielles Ausklingen"""
    t=zeit(d);return np.minimum(t/an,1.0)*np.exp(-t/tau)*np.minimum((d-t)/min(.025,d*.25),1.0)
def glocke(d,m,b):t=zeit(d);return np.exp(-.5*((t-m)/b)**2)
def moden(d,liste):
    """Summe gedaempfter Eigenschwingungen: (Frequenz, Abklingzeit, Staerke)"""
    t=zeit(d);y=np.zeros(len(t))
    for f,tau,a in liste:y+=a*np.sin(2*np.pi*f*t+rng.uniform(0,.6))*np.exp(-t/tau)
    return y*np.minimum(t/.0008,1.0)*np.minimum((d-t)/min(.03,d*.25),1.0)
def lauf(f):
    """Phase zu einem Frequenzverlauf"""
    return 2*np.pi*np.cumsum(f)/SR
def zug(d,punkte):
    """Verlauf durch Stuetzpunkte [(Zeit,Wert)]"""
    t=zeit(d);p=np.array(punkte,float);return np.interp(t,p[:,0],p[:,1])
def dazu(ziel,x,ab_,st=1.0):
    i=n_(ab_)
    if i>=len(ziel):return ziel
    e=min(len(ziel),i+len(x));ziel[i:e]+=x[:e-i]*st;return ziel
def norm(x,p=.9):m=np.max(np.abs(x));return x*(p/m) if m>0 else x
def weich(x,g=1.5):return np.tanh(x*g)/np.tanh(g)
def raus(x,ein=.0,aus=.01):
    x=np.array(x,float);n=n_(aus)
    if n>0:x[-n:]=(x[-n:].T*np.linspace(1,0,n)**1.5).T
    n=n_(ein)
    if n>0:x[:n]=(x[:n].T*np.linspace(0,1,n)).T
    return x
_ir={}
def antwort(dauer,hell,breit=True):
    k=(dauer,hell,breit)
    if k in _ir:return _ir[k]
    r=np.random.default_rng(99);n=n_(dauer*1.25);t=np.arange(n)/SR;o=np.zeros((n,2))
    for lo,hi,fak in ((90,350,1.15),(350,1200,1.0),(1200,3500,.72),(3500,9000,.42)):
        if lo>hell:continue
        for c in range(2):o[:,c]+=bp(r.standard_normal(n),lo,min(hi,hell*1.2),2)*np.exp(-6.9*t/(dauer*fak))*(1.0 if lo<1200 else .8)
    if not breit:o[:,1]=o[:,0]
    vor=np.minimum(t/.012,1.0);o*=vor[:,None]
    for _ in range(9):
        i=n_(r.uniform(.006,.055));c=r.integers(0,2);o[i,c]+=r.uniform(3,7)*(1 if r.random()<.5 else -1)
    o/=np.sqrt(np.sum(o**2,0)).mean();_ir[k]=o;return o
def hall(x,menge=.2,dauer=1.4,hell=5000,vor=.01):
    """Raumklang; Ergebnis zweikanalig und um den Nachhall verlaengert"""
    x=np.asarray(x,float)
    if x.ndim==1:x=np.stack([x,x],1)
    ir=antwort(dauer,hell);v=n_(vor);n=len(x)+len(ir)+v;o=np.zeros((n,2));o[:len(x)]+=x
    for c in range(2):y=sg.fftconvolve(x[:,c],ir[:,c]);o[v:v+len(y),c]+=y*menge
    return o
def mono(x):return x if x.ndim==1 else x.mean(1)
def schleife(x,f):
    """Nahtlose Schleife: das Ende wird in den Anfang geblendet"""
    n=n_(f);w=np.linspace(0,1,n);a=np.sqrt(w);b=np.sqrt(1-w)
    if x.ndim==2:a=a[:,None];b=b[:,None]
    y=x[:-n].copy();y[:n]=x[:n]*a+x[-n:]*b;return y
def ringschluss(x,laenge):
    """Nachhall hinter dem Ende wieder an den Anfang legen (Musikschleifen)"""
    n=n_(laenge);y=x[:n].copy();r=x[n:]
    while len(r):k=min(len(r),n);y[:k]+=r[:k];r=r[k:]
    return y
def schreibe(name,x,p=.9,q=.45):
    x=np.asarray(x,float);x=norm(x-np.mean(x,0),p).astype(np.float32)
    with sf.SoundFile(Z+name+'.ogg','w',SR,1 if x.ndim==1 else x.shape[1],format='OGG',subtype='VORBIS') as f:
        try:f.compression_level=1.0-q
        except Exception:pass
        for i in range(0,len(x),16384):f.write(x[i:i+16384])
    print(f'{name:18s} {len(x)/SR:6.2f} s  Pegel {20*np.log10(np.sqrt(np.mean(x**2))+1e-9):6.1f} dB')
