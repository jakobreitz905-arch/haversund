# Laedt Godot 4.8 und aus dem grossen Vorlagenpaket nur die benoetigten Teile (Mac, Linux) in den aktuellen Ordner
import urllib.request,struct,sys,os
B='https://github.com/godotengine/godot/releases/download/4.8-stable/'
def rng(u,a,b,f=None):
    r=urllib.request.Request(u,headers={'User-Agent':'downloader','Range':f'bytes={a}-{b}'})
    x=urllib.request.urlopen(r,timeout=60)
    if f is None:return x.headers.get('Content-Range'),x.read()
    with open(f,'wb') as o:
        while True:
            c=x.read(1<<20)
            if not c:break
            o.write(c)
U=B+'Godot_v4.8-stable_export_templates.tpz'
cr,_=rng(U,0,0);tot=int(cr.split('/')[1]);base=tot-66000;_,t=rng(U,base,tot-1)
i=t.rfind(b'PK\x05\x06');n,sz,off=struct.unpack('<HII',t[i+10:i+20]);d=t[off-base:off-base+sz];p=0;E={}
while p<len(d) and d[p:p+4]==b'PK\x01\x02':
    m=struct.unpack('<H',d[p+10:p+12])[0];cs,us,nl,el,cl=struct.unpack('<IIHHH',d[p+20:p+34]);lo=struct.unpack('<I',d[p+42:p+46])[0];E[d[p+46:p+46+nl].decode()]=(m,cs,us,lo);p+=46+nl+el+cl
import zlib
os.makedirs('templates',exist_ok=True)
for k in ('templates/macos.zip','templates/linux_release.x86_64','templates/version.txt'):
    m,cs,us,lo=E[k];_,h=rng(U,lo,lo+29);nl,el=struct.unpack('<HH',h[26:30]);s=lo+30+nl+el
    rng(U,s,s+cs-1,'tmp.bin')
    raw=open('tmp.bin','rb').read();raw=zlib.decompress(raw,-15) if m==8 else raw
    assert len(raw)==us,(k,len(raw),us);open(k,'wb').write(raw);print(k,len(raw),flush=True)
os.remove('tmp.bin')
rng(B+'Godot_v4.8-stable_linux.x86_64.zip',0,10**10,'godot.zip');print('godot',os.path.getsize('godot.zip'))
