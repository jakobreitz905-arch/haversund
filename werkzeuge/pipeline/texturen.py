#!/usr/bin/env python3
"""Baut aus den Poly-Haven-Texturen (CC0) die drei Material-Pakete des Spiels.
Jede Schicht ist 1024x1024. Reihenfolge = Schichtnummer in Stadtbau und Shader."""
import sys,glob,json,os
import numpy as np
from PIL import Image
QUELLE='/home/user/lager/polyhaven/tex/';ZIEL=os.path.join(os.path.dirname(os.path.abspath(__file__)),'..','..')
KATALOG=os.path.join(os.environ.get('AUS','/tmp/haversund'),'catalog','textures.json')   # Liste von api.polyhaven.com/assets?t=textures
# Name, Poly-Haven-Kennung, neutral (einfaerbbar), Metall
S=[('ZIEGEL_ROT','brick_wall_006',0,0),('ZIEGEL_ALT','church_bricks_03',0,0),('ZIEGEL_DUNKEL','red_brick_03',0,0),('ZIEGEL_SCHWARZ','brick_wall_10',0,0),
('ZIEGEL_ROST','red_bricks_04',0,0),('ZIEGEL_HELL','whitewashed_brick',1,0),('ZIEGEL_GELB','yellow_bricks',0,0),('PUTZ','painted_plaster_wall',1,0),
('PUTZ_ALT','worn_plaster_wall',1,0),('PUTZ_WEISS','white_rough_plaster',0,0),('BRETT_V','white_planks_clean',1,0),('BRETT_H','blue_painted_planks',1,0),
('BRETT_GRAU','wood_planks_grey',0,0),('DIELE_DUNKEL','dark_wooden_planks',0,0),('DIELE_WARM','wood_floor_worn',0,0),('PARKETT','herringbone_parquet',0,0),
('HOLZ','wood_table_worn',1,0),('DACH_ROT','ceramic_roof_01',0,0),('DACH_BRAUN','roof_tiles_14',1,0),('DACH_SCHIEFER','grey_roof_tiles_02',0,0),
('DACH_GRAU','roof_slates_03',0,0),('QUADER','medieval_blocks_03',0,0),('GRANIT','granite_tile_03',1,0),('FELDSTEIN','rough_block_wall',0,0),
('FELS','rock_face_03',1,0),('PFLASTER','cobblestone_floor_08',0,0),('PFLASTER_DUNKEL','cobblestone_pavement',0,0),('PFLASTER_ALT','cobblestone_05',0,0),
('GEHWEG','concrete_pavement_02',0,0),('GEHWEG_BRAUN','concrete_pavers_02',0,0),('KLINKER','floor_klinkers_04',0,0),('ASPHALT','asphalt_04',1,0),
('KIES','gravel_ground_01',0,0),('SAND','damp_beach_sand',1,0),('SAND_HELL','sand_01',0,0),('LAUB','leaves_forest_ground',0,0),
('WIESE','forrest_ground_01',0,0),('ERDE','park_dirt',0,0),('BETON','concrete_wall_008',1,0),('BETON_FEIN','granular_concrete',1,0),
('WELLBLECH','corrugated_iron_02',1,0),('ROST','rusty_metal_02',0,0),('RIFFELBLECH','metal_plate',1,1),('ROLLADEN','painted_metal_shutter',1,0),
('LACKMETALL','green_metal_rust',1,0),('FLIESEN','floor_tiles_06',0,0),('SCHACHBRETT','checkered_pavement_tiles',0,0),('GLATT',None,1,0)]
N=1024;SP=8;ZE=6
MASS={'PFLASTER':1.45,'PFLASTER_ALT':2.0} # abweichende Kachelgroessen in Metern
def lin(a):return np.where(a<=.04045,a/12.92,((a+.055)/1.055)**2.4)
def srgb(a):a=np.clip(a,0,1);return np.where(a<=.0031308,a*12.92,1.055*a**(1/2.4)-.055)
def lade(i,k):
    f=sorted(glob.glob(f'{QUELLE}{i}/*_{k}_1k.*'));assert f,(i,k)
    return np.asarray(Image.open(f[0]).convert('RGB').resize((N,N),1),np.float32)/255
def main():
    T=json.load(open(KATALOG));A=[Image.new('RGB',(N*SP,N*ZE)) for _ in range(3)];info=[];rng=np.random.default_rng(5)
    for n,(name,i,neutral,met) in enumerate(S):
        if i:
            d=lade(i,'diff');no=lade(i,'nor_gl');arm=lade(i,'arm');m=(T[i].get('dimensions') or [2000,2000])[0]/1000
            if neutral:
                l=lin(d);g=l.mean((0,1),keepdims=True);l=l/np.maximum(g,1e-4)*.5;
                # Farbstich entfernen, Struktur behalten
                y=(l*np.array([.2126,.7152,.0722])).sum(-1,keepdims=True);l=y*.75+l*.25;d=srgb(l)
        else:
            z=np.zeros((N,N));
            for s in (4,16,64,256):
                q=rng.normal(size=(s,s));q=np.asarray(Image.fromarray(np.tile(q,(3,3)).astype(np.float32)).resize((N*3,N*3),3))[N:2*N,N:2*N];z+=q*.5
            z=(z-z.mean())/z.std();d=np.repeat(srgb(.5+.012*z)[...,None],3,2).astype(np.float32)
            gx=(np.roll(z,-1,1)-np.roll(z,1,1))*.06;gy=(np.roll(z,-1,0)-np.roll(z,1,0))*.06;v=np.stack([-gx,gy,np.ones_like(gx)],-1);v/=np.linalg.norm(v,axis=-1,keepdims=True);no=v*.5+.5
            arm=np.stack([np.ones_like(z),np.clip(.5+.035*z,0,1),np.zeros_like(z)],-1);m=1.0
        m=MASS.get(name,m);x=n%SP*N;y=n//SP*N
        # Hoehe grob aus Helligkeit/AO: steuert Pfuetzen und Uebergaenge
        h=arm[...,0]*.6+(d.mean(-1)-d.mean())*.8+.2
        for a,b in zip(A,(d,np.stack([no[...,0],no[...,1],np.clip(h,0,1)],-1),np.stack([arm[...,0],arm[...,1],arm[...,2]],-1))):a.paste(Image.fromarray((np.clip(b,0,1)*255+.5).astype(np.uint8)),(x,y))
        info.append(dict(name=name,quelle=i,meter=m,metall=met,mittel=[round(float(c),3) for c in lin(d).mean((0,1))]));print(n,name,i,m,info[-1]['mittel'],flush=True)
    for a,k in zip(A,('farbe','normal','orm')):a.save(f'{ZIEL}/werkzeuge/quellbilder/welt_{k}.jpg',quality=94,subsampling=0)
    json.dump(info,open(f'{ZIEL}/daten/schichten.json','w'),indent=0)
    with open(f'{ZIEL}/werkzeuge/stadtbau/schichten.h','w') as o:
        o.write('// automatisch erzeugt von texturen.py\n#pragma once\nenum Schicht{'+','.join(f'{s[0]}={k}' for k,s in enumerate(S))+',SCHICHTEN};\nstatic const float SM[SCHICHTEN]={'+','.join(f"{x['meter']}f" for x in info)+'};\n')
main()
