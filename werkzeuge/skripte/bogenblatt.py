import os
AUS=os.environ.get("AUS","/tmp/haversund").rstrip("/")+"/"
# python3 -I bogenblatt.py <name> <spalten> <breite je bild> [von] [bis]  -> scratchpad/h.png
import sys,glob
from PIL import Image,ImageDraw
S=AUS;n,sp,b=sys.argv[1],int(sys.argv[2]),int(sys.argv[3]);f=sorted(glob.glob(S+f'bf_{n}_*.jpg'));v=int(sys.argv[4]) if len(sys.argv)>4 else 0;z=int(sys.argv[5]) if len(sys.argv)>5 else 999
f=f[v:z];h=b*9//16;o=Image.new('RGB',(sp*b,(len(f)+sp-1)//sp*h))
for i,p in enumerate(f):
    im=Image.open(p).convert('RGB').resize((b,h),1);ImageDraw.Draw(im).text((4,2),str(v+i),fill=(255,60,60));o.paste(im,(i%sp*b,i//sp*h))
o.save(S+'h.png');print(len(f),o.size)
