#!/usr/bin/env python3
"""Zeichnet das App-Symbol: Leuchtturm ueber dem Meer in der Abendsonne."""
import os
from PIL import Image,ImageDraw,ImageFilter
Z=os.path.join(os.path.dirname(os.path.abspath(__file__)),'..','..');N=2048
b=Image.new('RGB',(N,N));d=ImageDraw.Draw(b)
def m(a,c,t):return tuple(int(a[i]+(c[i]-a[i])*t) for i in range(3))
for y in range(N):
    t=y/N;c=m((28,44,74),(232,142,82),min(1,(t/.62)**1.5)) if t<.62 else m((150,92,70),(14,34,46),min(1,(t-.62)/.25)**.7);d.line([(0,y),(N,y)],fill=c)
g=Image.new('L',(N,N),0);ImageDraw.Draw(g).ellipse([N*.10,N*.38,N*.58,N*.86],fill=150);g=g.filter(ImageFilter.GaussianBlur(170));b.paste((255,206,140),(0,0),g);d=ImageDraw.Draw(b)
d.ellipse([N*.27,N*.51,N*.41,N*.65],fill=(255,232,186))
for i in range(26):
    y=N*(.625+i*.012);w=N*(.20-.004*i)*(.6+.4*((i*7)%5)/4);x=N*.34+((i*37)%11-5)*N*.004;d.line([(x-w/2,y),(x+w/2,y)],fill=m((255,206,140),(60,74,80),i/26),width=int(N*.0055))
s=Image.new('L',(N,N),0);sd=ImageDraw.Draw(s);cx=N*.70;sd.polygon([(cx,N*.255),(0,N*.06),(0,N*.30)],fill=70);sd.polygon([(cx,N*.255),(N,N*.20),(N,N*.32)],fill=80);s=s.filter(ImageFilter.GaussianBlur(26));b.paste((255,238,196),(0,0),s);d=ImageDraw.Draw(b)
def tr(y0,y1,w0,w1,f):d.polygon([(cx-w0,y0),(cx+w0,y0),(cx+w1,y1),(cx-w1,y1)],fill=f)
y0,y1,w0,w1=N*.33,N*.78,N*.055,N*.088
for i in range(5):
    a=i/5;e=(i+1)/5;tr(y0+(y1-y0)*a,y0+(y1-y0)*e,w0+(w1-w0)*a,w0+(w1-w0)*e,(176,46,38) if i%2 else (238,228,208))
sh=Image.new('L',(N,N),0);ImageDraw.Draw(sh).polygon([(cx+w0*.25,y0),(cx+w0,y0),(cx+w1,y1),(cx+w1*.25,y1)],fill=110);sh=sh.filter(ImageFilter.GaussianBlur(22));b.paste((40,34,52),(0,0),sh);d=ImageDraw.Draw(b)
d.rectangle([cx-N*.078,y0-N*.018,cx+N*.078,y0+N*.004],fill=(34,38,44));d.rectangle([cx-N*.040,N*.225,cx+N*.040,y0-N*.018],fill=(255,226,150))
for q in(-.040,-.014,.012,.036):d.rectangle([cx+N*q,N*.225,cx+N*(q+.005),y0-N*.018],fill=(34,38,44))
d.polygon([(cx-N*.056,N*.226),(cx+N*.056,N*.226),(cx,N*.165)],fill=(34,38,44));d.ellipse([cx-N*.010,N*.150,cx+N*.010,N*.170],fill=(34,38,44))
d.polygon([(N*.50,N*.80),(N*.58,N*.765),(N*.82,N*.765),(N*.92,N*.81),(N,N*.83),(N,N),(N*.40,N)],fill=(22,28,34));d.polygon([(0,N*.90),(N*.30,N*.87),(N*.6,N*.93),(N,N*.90),(N,N),(0,N)],fill=(13,20,27))
b=b.resize((1024,1024),1);k=Image.new('L',(1024*2,1024*2),0);ImageDraw.Draw(k).rounded_rectangle([200,200,1848,1848],radius=370,fill=255);k=k.resize((1024,1024),1);r=Image.new('RGBA',(1024,1024),(0,0,0,0));r.paste(b.resize((824,824),1),(100,100));r.putalpha(k);r.save(Z+'/texturen/icon.png')
