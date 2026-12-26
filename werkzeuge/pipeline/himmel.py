#!/usr/bin/env python3
"""Berechnet Himmelsfarben (Rayleigh, Mie, Ozon, Mehrfachstreuung) fuer alle Sonnenhoehen
und kachelbare Rauschbilder. Ausgabe: daten/himmel.bin, daten/himmel.json, texturen/rauschen.png"""
import json,os
import numpy as np
from PIL import Image
Z=os.path.join(os.path.dirname(os.path.abspath(__file__)),'..','..')
RG,RT=6360.,6460.;BR=np.array([5.802,13.558,33.1])*1e-3;BMS=3.996e-3*1.7;BMA=.444e-3*1.7;BO=np.array([.650,1.881,.085])*1e-3;HR,HM=8.,1.2;GM=.78
def dichte(h):return np.exp(-h/HR),np.exp(-h/HM),np.maximum(0,1-np.abs(h-25)/15)
def ext(h):r,m,o=dichte(h);return r[...,None]*BR+m[...,None]*(BMS+BMA)+o[...,None]*BO
def ende(r,mu):
    d=r*r*(mu*mu-1)+RT*RT;return np.maximum(0,-r*mu+np.sqrt(np.maximum(0,d)))
def boden(r,mu):
    d=r*r*(mu*mu-1)+RG*RG;return (mu<0)&(d>0),-r*mu-np.sqrt(np.maximum(0,d))
# Durchlaessigkeit
TH,TM=64,256
def tau_direkt(r,mu,n=80):
    L=ende(r,mu);t=(np.arange(n)+.5)/n;s=0
    for a in t:x=L*a;rr=np.sqrt(r*r+x*x+2*r*mu*x);s=s+ext(np.maximum(0,rr-RG))
    return np.exp(-s*(L/n)[...,None])
hh=np.linspace(0,1,TH)**2*(RT-RG);mm=np.linspace(-.25,1,TM);R0,M0=np.meshgrid(RG+hh,mm,indexing='ij');TL=tau_direkt(R0,M0);b,_=boden(R0,M0-0);TL=np.where(b[...,None]&(M0[...,None]<-.0),TL*0,TL)
def bil(A,a,b):
    a=np.clip(a,0,A.shape[0]-1.001);b=np.clip(b,0,A.shape[1]-1.001);i=a.astype(int);j=b.astype(int);f=(a-i)[...,None];g=(b-j)[...,None]
    return (A[i,j]*(1-g)+A[i,j+1]*g)*(1-f)+(A[i+1,j]*(1-g)+A[i+1,j+1]*g)*f
def T(h,mu):return bil(TL,np.sqrt(np.clip(h/(RT-RG),0,1))*(TH-1),(mu+.25)/1.25*(TM-1))
# Mehrfachstreuung nach Hillaire
MH,MS=24,48
def mehrfach():
    out=np.zeros((MH,MS,3));n=64;k=np.arange(n)+.5;z=1-2*k/n;ph=k*2.399963;D=np.stack([np.sqrt(1-z*z)*np.cos(ph),z,np.sqrt(1-z*z)*np.sin(ph)],-1)
    H=np.linspace(0,1,MH)**2*(RT-RG);MU=np.linspace(-.25,1,MS)
    for i,h in enumerate(H):
        r=RG+max(h,.01);mu=D[:,1];g,tg=boden(r,mu);L=np.where(g,tg,ende(np.full(n,r),mu));N=24
        for j,ms in enumerate(MU):
            s=np.array([np.sqrt(1-ms*ms),ms,0]);tr=np.ones((n,3));l2=np.zeros((n,3));f=np.zeros((n,3));dt=L/N
            for q in range(N):
                x=(q+.5)*dt;p=np.stack([D[:,0]*x,r+D[:,1]*x,D[:,2]*x],-1);rr=np.linalg.norm(p,axis=1);hq=np.maximum(0,rr-RG);e=ext(hq);a,m,_=dichte(hq);sc=a[:,None]*BR+m[:,None]*BMS;tt=np.exp(-e*dt[:,None]);msq=(p@s)/rr
                S=sc*T(hq,msq)/(4*np.pi);l2+=tr*(S-S*tt)/e;f+=tr*(sc-sc*tt)/e;tr*=tt
            p=np.stack([D[:,0]*L,r+D[:,1]*L,D[:,2]*L],-1);nn=p/np.linalg.norm(p,axis=1,keepdims=True);nd=np.maximum(0,nn@s);l2+=np.where(g[:,None],tr*T(np.zeros(n),nn@s)*nd[:,None]*.18/np.pi,0)
            out[i,j]=l2.mean(0)/(1-f.mean(0))
    return out
ML=mehrfach()
def M(h,mu):return bil(ML,np.sqrt(np.clip(h/(RT-RG),0,1))*(MH-1),(mu+.25)/1.25*(MS-1))
def himmel(el,Dx,n=40,mie=1.0):
    """Strahldichte je Richtung (Einstrahlung = pi)"""
    s=np.array([np.cos(el),np.sin(el),0]);r=RG+.05;mu=Dx[...,1];L=ende(np.full(mu.shape,r),mu);c=(Dx@s);pr=3/(16*np.pi)*(1+c*c);pm=3/(8*np.pi)*((1-GM**2)*(1+c*c))/((2+GM**2)*np.maximum(1e-4,1+GM**2-2*GM*c)**1.5)
    out=np.zeros(Dx.shape);tr=np.ones(Dx.shape);u0=0
    for q in range(n):
        u=((q+1)/n)**2;dt=(u-u0)*L;x=(u0+(u-u0)*.5)*L;u0=u;p=Dx*x[...,None]+np.array([0,r,0]);rr=np.linalg.norm(p,axis=-1);hq=np.maximum(0,rr-RG);e=ext(hq);a,m,_=dichte(hq);msq=(p@s)/rr
        TS=T(hq,msq);S=(a[...,None]*BR*pr[...,None]+m[...,None]*BMS*pm[...,None]*mie)*TS+(a[...,None]*BR+m[...,None]*BMS)*M(hq,msq);tt=np.exp(-e*dt[...,None]);out+=tr*(S-S*tt)/e;tr*=tt
    return out*np.pi
NA,NE=48,48;EL=np.concatenate([np.linspace(-14,-2,13),np.linspace(-1,8,19),np.array([10,12,15,18,22,26,31,36,42,48,55,62])]);NS=len(EL)
az=(np.linspace(0,1,NA)**1.5)*np.pi;ev=(np.linspace(0,1,NE)**2)*np.pi/2+np.radians(.02);A,E=np.meshgrid(az,ev,indexing='xy')
D=np.stack([np.cos(E)*np.cos(A),np.sin(E),np.cos(E)*np.sin(A)],-1);V=np.zeros((NS,NE,NA,4),np.float16);tab=[]
# Umgebungslicht: Integration ueber Halbkugel fuer Normalen oben, zur Sonne, weg, seitlich, unten
k=np.arange(900)+.5;y=k/900;ph=k*2.399963;DI=np.stack([np.sqrt(1-y*y)*np.cos(ph),y,np.sqrt(1-y*y)*np.sin(ph)],-1)
for i,e in enumerate(np.radians(EL)):
    V[i,...,:3]=himmel(e,D);V[i,...,3]=1;L=himmel(e,DI,28,.75)
    def irr(n):return (L*np.maximum(0,DI@np.array(n,float))[:,None]).mean(0)*2
    t=T(np.array([.02]),np.array([np.sin(e)]))[0];tw=T(np.array([2.2]),np.array([np.sin(e)+.02]))[0]
    scheibe=np.clip((np.degrees(e)+.8)/1.3,0,1)
    tab.append(dict(el=float(EL[i]),sonne=[float(x*scheibe) for x in t],wolke=[float(x) for x in tw],oben=[float(x) for x in irr((0,1,0))],hin=[float(x) for x in irr((1,0,0))],weg=[float(x) for x in irr((-1,0,0))],seite=[float(x) for x in (irr((0,0,1))+irr((0,0,-1)))/2]))
V.tofile(Z+'/daten/himmel.bin');json.dump(dict(na=NA,ne=NE,ns=NS,tab=tab),open(Z+'/daten/himmel.json','w'))
for q in tab:
    if q['el'] in(-8,-4,-1,0,2,4.5,10,31,55):print(q['el'],'Sonne',np.round(q['sonne'],3),'oben',np.round(q['oben'],4),'hin',np.round(q['hin'],4))
# Rauschbild 512, kachelbar: R fbm grob, G fbm fein, B Zellen, A Wellenhoehe
rng=np.random.default_rng(3);N=512
def sp(beta,lo,hi):
    f=np.fft.fftfreq(N)[:,None]*N,np.fft.rfftfreq(N)[None]*N;q=np.hypot(*f);q[0,0]=1;a=np.where((q>=lo)&(q<=hi),q**-beta,0);w=np.fft.irfft2(a*np.exp(2j*np.pi*rng.random(a.shape)),(N,N));return (w-w.mean())/w.std()
def st(a):r=np.argsort(np.argsort(a.ravel())).reshape(a.shape)/a.size;return r
P=rng.random((90,2))*N;yy,xx=np.mgrid[:N,:N];d=np.full((N,N),1e9)
for p in P:
    dx=np.abs(xx-p[0]);dy=np.abs(yy-p[1]);d=np.minimum(d,np.hypot(np.minimum(dx,N-dx),np.minimum(dy,N-dy)))
img=np.stack([st(sp(1.75,1,60)),st(sp(1.35,6,250)),1-d/d.max(),st(sp(1.5,3,90))],-1);Image.fromarray((img*255).astype(np.uint8),'RGBA').save(Z+'/texturen/rauschen.png')
