import struct,sys,collections
f=open(sys.argv[1],'rb');m,v,a,b,c=struct.unpack('<4sIIII',f.read(20));fl,base=struct.unpack('<IQ',f.read(12));d=struct.unpack('<Q',f.read(8))[0] if v>=3 else None
if d:f.seek(d)
else:f.read(64)
n=struct.unpack('<I',f.read(4))[0];L=[]
for i in range(n):
    l=struct.unpack('<I',f.read(4))[0];p=f.read(l).rstrip(b'\0').decode();o,s=struct.unpack('<QQ',f.read(16));f.read(20);L.append((s,p))
print('PCK',v,n,'Dateien',sum(s for s,_ in L)/1e6,'MB')
g=collections.Counter();z=collections.Counter()
import re
for s,p in L:
    q=p.replace('res://','');k=re.sub(r'-[0-9a-f]{32}','',q.split('/')[-1]);k=('.godot/'+('stadt' if 0 else k.split('.')[-1]) if q.startswith('.godot') else q.split('/')[0]+'/*.'+q.split('.')[-1]);g[k]+=s;z[k]+=1
for k,s in g.most_common(22):print('%8.1f MB %5d %s'%(s/1e6,z[k],k))
for s,p in sorted(L,reverse=True)[:int(sys.argv[2]) if len(sys.argv)>2 else 25]:print('%8.2f MB %s'%(s/1e6,p))
