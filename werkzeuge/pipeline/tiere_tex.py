#!/usr/bin/env python3
"""Wandelt die Tiertexturen der Rocketbox-Sammlung (MIT, Microsoft) um: Farbe -> T_<Name>_f.webp, Hoehenbild bzw. Normale + Glanz -> T_<Name>_n.webp."""
import os,sys,glob
from multiprocessing import Pool
import numpy as np
from PIL import Image
sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from figuren_tex import IMPORT
R='/home/user/lager/rocketbox/tiere/';Z='/home/user/spiel/figuren/tex/'
def mach(n):
    o=R+n+'/';such=lambda k:(sorted(glob.glob(o+'*_%s*.tga'%k)) or [None])[0];g=512
    f=Image.open(such('color')).convert('RGB').resize((g,g),Image.LANCZOS);f.save(Z+'T_%s_f.webp'%n,quality=88,method=4)
    if such('normal'):q=np.asarray(Image.open(such('normal')).convert('RGB').resize((g//2,g//2),Image.LANCZOS)).copy()
    else:
        h=np.asarray(Image.open(such('bump')).convert('L').resize((g//2,g//2),Image.LANCZOS),np.float32)/255;s=3.0;dx=(np.roll(h,-1,1)-np.roll(h,1,1))*s;dy=(np.roll(h,-1,0)-np.roll(h,1,0))*s;l=np.sqrt(dx*dx+dy*dy+1);q=np.stack([(-dx/l*.5+.5)*255,(dy/l*.5+.5)*255,np.zeros_like(h)],2).astype(np.uint8)
    sp=such('specular');q[...,2]=np.clip(np.asarray(Image.open(sp).convert('L').resize((g//2,g//2),Image.LANCZOS),np.float32)*1.5,0,255) if sp else 40
    Image.fromarray(q).save(Z+'T_%s_n.webp'%n,quality=90,method=4)
    for k in 'fn':
        p=Z+'T_%s_%s.webp.import'%(n,k)
        if not os.path.exists(p):open(p,'w').write(IMPORT%'false')
    return n
if __name__=='__main__':
    with Pool(4) as p:print(*p.imap_unordered(mach,sorted(os.listdir(R)) if len(sys.argv)<2 else sys.argv[1:]))
