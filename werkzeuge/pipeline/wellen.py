#!/usr/bin/env python3
"""Kachelbare Wellen-Neigungen (RG = Hauptwellen, BA = zweite Lage)."""
import os
import numpy as np
from PIL import Image
Z=os.path.join(os.path.dirname(os.path.abspath(__file__)),'..','..');N=512;r=np.random.default_rng(8)
ky=np.fft.fftfreq(N)[:,None]*N;kx=np.fft.rfftfreq(N)[None]*N;k=np.hypot(kx,ky);k[0,0]=1
def lage(w,lo,hi,beta):
    d=np.abs((kx*np.cos(w)+ky*np.sin(w))/k)**1.6;a=np.where((k>=lo)&(k<=hi),k**-beta,0)*(.15+d);h=np.fft.irfft2(a*np.exp(2j*np.pi*r.random(a.shape)),(N,N));h/=h.std();h=np.sign(h)*np.abs(h)**.95+.18*h*h
    gx=np.roll(h,-1,1)-np.roll(h,1,1);gy=np.roll(h,-1,0)-np.roll(h,1,0);s=max(gx.std(),gy.std());return np.clip(gx/s*.155+.5,0,1),np.clip(gy/s*.155+.5,0,1)
a=lage(.6,2,90,1.9);b=lage(2.0,3,150,1.7);Image.fromarray((np.stack([*a,*b],-1)*255).astype(np.uint8),'RGBA').save(Z+'/texturen/wellen.png')
