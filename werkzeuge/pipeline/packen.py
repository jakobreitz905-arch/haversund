#!/usr/bin/env python3
"""Fasst Farbe+Rauheit und Normale+Hoehe+Schatten zu zwei Paketen zusammen (nur 2 Texturzugriffe je Schicht)."""
import os,json
import numpy as np
from concurrent.futures import ThreadPoolExecutor
from PIL import Image
Image.MAX_IMAGE_PIXELS=None
Z=os.path.join(os.path.dirname(os.path.abspath(__file__)),'..','..')
with ThreadPoolExecutor(3) as ex:f,n,o=ex.map(lambda k:np.asarray(Image.open(f'{Z}/werkzeuge/quellbilder/welt_{k}.jpg')),('farbe','normal','orm'))
a=Image.fromarray(np.dstack([f,o[...,1]]),'RGBA');b=Image.fromarray(np.dstack([n[...,0],n[...,1],n[...,2],o[...,0]]),'RGBA')
def s(q):q[0].save(f'{Z}/texturen/{q[1]}.webp',quality=93,alpha_quality=90,method=2,exact=True)
with ThreadPoolExecutor(2) as ex:list(ex.map(s,((a,'welt_a'),(b,'welt_b'))))
S=json.load(open(Z+'/daten/schichten.json'))
open(Z+'/shader/schichten.gdshaderinc','w').write('// automatisch erzeugt von packen.py\nconst float SM[48]={'+','.join(f"{x['meter']:.4f}" for x in S)+'};\nconst float MET[48]={'+','.join('1.0' if x['metall'] else '0.0' for x in S)+'};\n')
