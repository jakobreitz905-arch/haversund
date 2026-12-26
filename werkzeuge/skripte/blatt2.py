import os
AUS=os.environ.get("AUS","/tmp/haversund").rstrip("/")+"/"
import sys,glob
from PIL import Image
L=AUS;aus=sys.argv[1];sp=int(sys.argv[2]);f=[]
for n in sys.argv[3:]:f+=sorted(glob.glob(L+n+'_[0-9]*.png'))
b=[Image.open(x).convert('RGB') for x in f];w,h=b[0].size;z=(len(b)+sp-1)//sp;a=Image.new('RGB',(w*sp,h*z))
for i,x in enumerate(b):a.paste(x.resize((w,h)),(i%sp*w,i//sp*h))
a.save(L+aus);print(len(b),'Bilder',a.size)
