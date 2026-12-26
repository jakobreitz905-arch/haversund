"""Zeichnet den Stadtplan (Minikarte und grosse Karte) aus dem Flaechenraster des Stadtbaukastens."""
import sys,json,numpy as np
from PIL import Image,ImageDraw,ImageFilter
from scipy import ndimage as nd
B='/home/user/lager/bau/';Z='/home/user/spiel/texturen/'
K=np.fromfile(B+'karte.raw',np.uint8).reshape(4096,4096)
yy,xx=np.mgrid[0:4096,0:4096];K[(K==0)&(yy>2990)&(xx>1400)&(xx<1480)]=7
# weicher Waldrand
r0=np.random.default_rng(9);ns=sum(nd.zoom(r0.random((n+3,n+3)),4096/n,order=1)[:4096,:4096]*g for n,g in ((24,.6),(70,.4)));K[(K==14)&(yy>830+ns*150)]=0;del yy,xx
F={0:(150,168,122),1:(236,226,204),2:(204,193,172),3:(222,210,186),4:(226,205,168),5:(176,182,140),6:(196,190,178),7:(72,108,124),8:(226,208,164),9:(150,104,84),10:(214,190,150),11:(228,216,186),12:(196,188,172),13:(134,160,104),14:(98,128,92),15:(58,74,88)}
L=np.array([F.get(i,(255,0,255)) for i in range(256)],np.float32);a=L[K]
# Haeuser: helle Kante oben links, Schatten unten rechts; Ufer: hellere Linie
h=(K==9);sh=np.roll(np.roll(h,7,0),5,1)&~h;a[sh]*=.80;kante=h&~nd.binary_erosion(h,iterations=3);a[kante]*=.66
dach=nd.distance_transform_edt(h);a[h]*=(1.0+np.clip(dach[h]/26.,0,1)*.16)[:,None]
w=(K==7);d=nd.distance_transform_edt(w);a[w]*=(1.16-np.clip(d[w]/240.,0,1)*.30)[:,None];ufer=(d>0)&(d<4);a[ufer]=a[ufer]*.4+np.array([210,224,222])*.6
sf=(K==15);ks=sf&~nd.binary_erosion(sf,iterations=3);a[ks]=(214,206,190);s=(K==1);rand=s&~nd.binary_erosion(s,iterations=2);a[rand]*=.80
rng=np.random.default_rng(4)
wald=np.argwhere(K[::4,::4]==14)*4;p=wald[rng.choice(len(wald),min(5200,len(wald)),replace=False)]
im=Image.fromarray(np.clip(a,0,255).astype(np.uint8));z=ImageDraw.Draw(im)
def baum(x,y,r,c):
    z.ellipse([x-r+3,y-r+4,x+r+3,y+r+4],fill=tuple(int(v*.72) for v in c));z.ellipse([x-r,y-r,x+r,y+r],fill=c)
for y,x in p[np.argsort(p[:,0])]:
    q=rng.uniform(.88,1.10);baum(int(x),int(y),int(rng.integers(9,17)),tuple(int(v*q) for v in (86,120,84)))
for code,n,c in ((13,420,(112,146,86)),(0,900,(120,148,98)),(5,520,(138,158,108))):
    q=np.argwhere(K[::4,::4]==code)*4;q=q[rng.choice(len(q),min(n,len(q)),replace=False)]
    for y,x in q:
        if K[max(0,y-20):y+20,max(0,x-20):x+20].min()!=code or K[max(0,y-20):y+20,max(0,x-20):x+20].max()!=code:continue
        t=rng.uniform(.9,1.1);baum(int(x),int(y),int(rng.integers(8,15)),tuple(int(v*t) for v in c))
fest=np.isin(K,(1,2,3,4,9,10,11,15));q=np.asarray(im).copy();q[fest]=np.clip(a,0,255).astype(np.uint8)[fest];im=Image.fromarray(q)
im=im.resize((2048,2048),Image.LANCZOS);im=Image.blend(im,im.filter(ImageFilter.GaussianBlur(1)),.2);im.save(Z+'karte.webp',quality=90,method=6);print('karte',im.size)
