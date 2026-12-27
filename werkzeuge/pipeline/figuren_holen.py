#!/usr/bin/env python3
"""Holt Texturen aus der Rocketbox-Bibliothek (Microsoft, MIT) in den Lagerordner.
figuren_holen.py <Liste aller Dateien (git ls-tree -r --name-only)> <Ziel> <Teil, z.B. head> <Figur> ..."""
import sys,os,re,urllib.request
from concurrent.futures import ThreadPoolExecutor
B='https://raw.githubusercontent.com/microsoft/Microsoft-Rocketbox/master/'
liste,ziel,teil,namen=sys.argv[1],sys.argv[2],sys.argv[3],sys.argv[4:]
alle=[z.strip() for z in open(liste)];jobs=[]
for n in namen:
    quelle='Security_Female_01' if n=='Police_Female_02' else n
    jobs+=[(z,os.path.join(ziel,n,os.path.basename(z))) for z in alle if re.search(r'/%s/Textures/[^/]*_%s_[a-z]+\.tga$'%(quelle,teil),z)]
jobs=list({z:(q,z) for q,z in jobs}.values())
def hole(j):
    os.makedirs(os.path.dirname(j[1]),exist_ok=True)
    if not os.path.exists(j[1]):urllib.request.urlretrieve(B+j[0],j[1]+'.teil');os.replace(j[1]+'.teil',j[1])
    return os.path.getsize(j[1])
with ThreadPoolExecutor(6) as po:print(len(jobs),'Dateien,',sum(po.map(hole,jobs))//2**20,'MiB')
