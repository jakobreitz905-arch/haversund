#!/usr/bin/env python3
"""Zeichnet alle Schilder, Plakate, Tafeln und Kennzeichen der Stadt in ein Bild (alles eigene Entwuerfe)."""
import os,math,random
from PIL import Image,ImageDraw,ImageFont,ImageFilter
FO='/home/user/lager/schrift/';W=os.path.dirname(os.path.abspath(__file__));SS=2
def F(n,s):return ImageFont.truetype(FO+n+'.ttf',int(s*SS))
PF='PlayfairDisplaySC-Bold';AB='AbrilFatface-Regular';BC='BarlowCondensed-SemiBold';BM='BarlowCondensed-Medium';AS='AlfaSlabOne-Regular';LI='Limelight-Regular';DM='DMSerifDisplay-Regular';SE='SpecialElite-Regular';CV='Caveat'
bilder=[]
def fertig(k,im):bilder.append((k,im.resize((im.width//SS,im.height//SS),Image.LANCZOS)))
def text(k,t,f=PF,h=128,sp=0):
    fo=F(f,h*.74);x=0;d=ImageDraw.Draw(Image.new('L',(4,4)));
    w=sum(d.textlength(c,font=fo)+sp*SS for c in t);im=Image.new('RGBA',(int(w)+16*SS,h*SS),(255,255,255,0));d=ImageDraw.Draw(im);b=d.textbbox((0,0),'HÄ',font=fo);y=(h*SS-(b[3]-b[1]))/2-b[1];x=8*SS
    for c in t:d.text((x,y),c,font=fo,fill=(255,255,255,255));x+=d.textlength(c,font=fo)+sp*SS
    fertig(k,im)
def tafel(w,h,bg):im=Image.new('RGBA',(w*SS,h*SS),bg+(255,));return im,ImageDraw.Draw(im)
def mitte(d,t,f,y,fill,w):
    g=f.size
    while d.textlength(t,font=f)>(w-24)*SS and g>8:g-=1;f=f.font_variant(size=g)
    d.text(((w*SS-d.textlength(t,font=f))/2,y*SS+(0)),t,font=f,fill=fill)
L={'kaffee':('KAFFEE & KUCHEN',PF),'schiff':('SCHIFFSBEDARF',PF),'fisch':('FRISCHER FISCH',PF),'buch':('BÜCHER',AB),'baeck':('BÄCKEREI',AB),'blumen':('BLUMEN',DM),'friseur':('FRISEUR',LI),'apotheke':('APOTHEKE',PF),'optik':('OPTIKER',BC),
'schuhe':('SCHUHMACHER',PF),'tee':('TEE & GEWÜRZE',DM),'antik':('ANTIQUITÄTEN',PF),'uhren':('UHRMACHER',PF),'rad':('FAHRRÄDER',AS),'musik':('MUSIKHAUS',LI),'kaese':('KÄSELADEN',AB),'wein':('WEINHANDLUNG',PF),'naeh':('NÄHSTUBE',DM),'post':('POST',AS),
'kondi':('KONDITOREI',AB),'segel':('SEGELMACHER',PF),'papier':('PAPIERWAREN',DM),'spiel':('SPIELZEUG',AS),'leih':('LEIHHAUS',PF),'wasch':('WASCHSALON',BC),'lotse':('GASTHAUS ZUM LOTSEN',PF),'anker':('ZUM TROCKENEN ANKER',PF),'hotel':('HOTEL SEEBLICK',LI),
'bote':('HAVERSUNDER BOTE',PF),'rathaus':('RATHAUS',PF),'wache':('STADTWACHE',BC),'hafenamt':('HAFENAMT',PF),'museum':('HEIMATMUSEUM',PF),'zoll':('ZOLLHAUS',PF),'fischhalle':('FISCHHALLE',AS),'kino':('LICHTSPIELE',LI),'foto':('FOTOHAUS',BC),'eisen':('EISENWAREN',AS),
'raeucher':('RÄUCHEREI',PF),'boot':('BOOTSVERLEIH',AS),'rolvering':('ROLVERING KONTOR',PF),'schmiede':('SCHLOSSEREI',AS),'hut':('HÜTE & MÜTZEN',DM),'krabbe':('KRABBENBUDE',AS),'eis':('EISDIELE',LI),'depot':('STRASSENBAHN-DEPOT',AS),'tamms':('BOOTSBAU TAMMS',AS)}
for k,(t,f) in L.items():text(k,t,f,128,3)
for i in range(1,10):text(f'halle{i}',f'HALLE {i}',BC,96,2)
for k,t in {'s_mathilde':'MATHILDE','s_wellenreiter':'WELLENREITER','s_seeigel':'SEEIGEL','s_ms':'MS KALTE JUNE','s_hv27':'HV 27','s_hv12':'HV 12','s_havern':'HAVERSUND','c_rolv':'ROLVERING','c_nord':'NORDFRACHT','c_kai':'KAI & KREDE','taxi':'TAXI','wachewagen':'STADTWACHE','bahn':'1  STRAND – HAFEN','nichtbetreten':'BETRETEN VERBOTEN','parken':'NUR FÜR ANWOHNER','cafezu':'GEÖFFNET','notruf':'HAFENWACHT 110'}.items():text(k,t,BC,72,2)
for n in ('Wallstraße','Kirchgasse','Salzstraße','Am Kai','Westwall','Böttchergasse','Glockengasse','Ankergasse','Seilergasse','Ostwall','Fassgang','Netzgang','Küstergang','Ratsgang','Wachgang','Teergang','Lotsengang','Fischgang','Zollgang','Birkenweg','Möwenweg','Heckenweg','Strandstraße','Nordstraße','Hafenstraße','Werftstraße','Brennerweg','Marktplatz','Waldpfad'):
    f=F(BC,58);w=int(ImageDraw.Draw(Image.new('L',(4,4))).textlength(n,font=f)/SS)+56;im,d=tafel(w,88,(18,48,104));d.rounded_rectangle([5*SS,5*SS,(w-5)*SS,83*SS],10*SS,outline=(238,238,230),width=3*SS);mitte(d,n,f,6,(240,240,232),w);fertig('st_'+n,im)
# Kennzeichen
random.seed(4)
for i in range(20):
    z=2047 if i==0 else random.randint(100,9899);im,d=tafel(256,60,(236,236,228));d.rectangle([0,0,26*SS,60*SS],fill=(30,70,120));d.polygon([(13*SS,14*SS),(20*SS,34*SS),(6*SS,34*SS)],fill=(240,240,240));d.rectangle([6*SS,38*SS,20*SS,42*SS],fill=(240,240,240));t=f'HV {z}';f=F(BC,56);d.text((26*SS+(230*SS-d.textlength(t,font=f))/2,-6*SS),t,font=f,fill=(20,20,22));d.rectangle([0,0,256*SS-1,60*SS-1],outline=(30,30,30),width=2*SS);fertig(f'kz{i}',im)
im,d=tafel(256,60,(236,236,228));t='WACHE 7';f=F(BC,56);mitte(d,t,f,-6,(20,40,90),256);fertig('kz_wache',im)
# Ausleger (Symbole auf farbigem Schild)
def symbol(k,bg,fg,zeichne,t=''):
    im,d=tafel(256,256,bg);d.rectangle([8*SS,8*SS,248*SS,248*SS],outline=fg,width=4*SS);zeichne(d,fg,SS)
    if t:mitte(d,t,F(PF,30),204,fg,256)
    fertig(k,im)
def anker(d,c,s):
    d.ellipse([112*s,40*s,144*s,72*s],outline=c,width=8*s);d.rectangle([123*s,70*s,133*s,196*s],fill=c);d.rectangle([92*s,88*s,164*s,98*s],fill=c);d.arc([66*s,90*s,190*s,206*s],10,170,fill=c,width=11*s);d.polygon([(56*s,150*s),(88*s,152*s),(66*s,180*s)],fill=c);d.polygon([(200*s,150*s),(168*s,152*s),(190*s,180*s)],fill=c)
def tasse(d,c,s):
    d.rounded_rectangle([70*s,110*s,166*s,184*s],16*s,fill=c);d.arc([148*s,120*s,200*s,166*s],-90,90,fill=c,width=9*s);d.rounded_rectangle([56*s,188*s,184*s,198*s],5*s,fill=c)
    for x in(94,118,142):d.line([(x*s,98*s),((x+8)*s,84*s),((x-4)*s,70*s),((x+4)*s,54*s)],fill=c,width=6*s,joint='curve')
def fisch(d,c,s):
    d.ellipse([52*s,92*s,176*s,160*s],fill=c);d.polygon([(166*s,126*s),(212*s,88*s),(212*s,164*s)],fill=c);d.ellipse([72*s,112*s,84*s,124*s],fill=(40,60,80));d.arc([84*s,98*s,122*s,154*s],-60,60,fill=(40,60,80),width=4*s)
def buch(d,c,s):
    d.polygon([(48*s,80*s),(124*s,96*s),(124*s,188*s),(48*s,170*s)],fill=c);d.polygon([(208*s,80*s),(132*s,96*s),(132*s,188*s),(208*s,170*s)],fill=c)
def brezel(d,c,s):
    d.arc([54*s,70*s,140*s,170*s],20,340,fill=c,width=16*s);d.arc([116*s,70*s,202*s,170*s],200,520,fill=c,width=16*s);d.line([(92*s,182*s),(150*s,112*s)],fill=c,width=15*s);d.line([(164*s,182*s),(106*s,112*s)],fill=c,width=15*s)
def krug(d,c,s):
    d.rounded_rectangle([78*s,86*s,158*s,192*s],8*s,fill=c);d.arc([140*s,104*s,196*s,168*s],-90,90,fill=c,width=12*s)
    for x in(84,108,132,152):d.ellipse([(x-16)*s,62*s,(x+18)*s,96*s],fill=c)
def schluessel(d,c,s):d.ellipse([54*s,92*s,120*s,158*s],outline=c,width=14*s);d.rectangle([116*s,118*s,204*s,132*s],fill=c);d.rectangle([176*s,130*s,186*s,156*s],fill=c);d.rectangle([194*s,130*s,204*s,150*s],fill=c)
def schere(d,c,s):
    d.line([(84*s,60*s),(158*s,166*s)],fill=c,width=12*s);d.line([(172*s,60*s),(98*s,166*s)],fill=c,width=12*s);d.ellipse([66*s,156*s,112*s,202*s],outline=c,width=9*s);d.ellipse([144*s,156*s,190*s,202*s],outline=c,width=9*s)
def stiefel(d,c,s):d.polygon([(92*s,56*s),(146*s,56*s),(146*s,140*s),(196*s,164*s),(196*s,192*s),(92*s,192*s)],fill=c)
def uhr(d,c,s):
    d.ellipse([64*s,60*s,192*s,188*s],outline=c,width=10*s);d.line([(128*s,124*s),(128*s,84*s)],fill=c,width=8*s);d.line([(128*s,124*s),(158*s,140*s)],fill=c,width=8*s)
def note(d,c,s):d.ellipse([66*s,156*s,104*s,186*s],fill=c);d.ellipse([146*s,142*s,184*s,172*s],fill=c);d.rectangle([96*s,72*s,104*s,172*s],fill=c);d.rectangle([176*s,58*s,184*s,158*s],fill=c);d.polygon([(96*s,72*s),(184*s,58*s),(184*s,82*s),(96*s,96*s)],fill=c)
def rad(d,c,s):
    for x in(82,174):d.ellipse([(x-34)*s,116*s,(x+34)*s,184*s],outline=c,width=7*s)
    d.line([(82*s,150*s),(112*s,100*s),(158*s,100*s),(174*s,150*s)],fill=c,width=7*s);d.line([(112*s,100*s),(128*s,150*s),(158*s,100*s)],fill=c,width=7*s);d.line([(82*s,150*s),(128*s,150*s)],fill=c,width=7*s);d.line([(150*s,84*s),(170*s,84*s)],fill=c,width=7*s)
G=(16,58,44);Bl=(20,48,86);Ro=(112,24,20);Cr=(238,226,196);Go=(224,182,96);Sw=(26,28,30);Oc=(168,112,34)
for a in(('h_tasse',G,Go,tasse,'KAFFEE'),('h_anker',Bl,Cr,anker,''),('h_fisch',(196,206,208),(38,62,84),fisch,'FISCH'),('h_buch',Ro,Go,buch,'BÜCHER'),('h_brezel',Oc,Cr,brezel,''),('h_krug',Sw,Go,krug,'GASTHAUS'),('h_schluessel',Sw,Cr,schluessel,''),('h_schere',Cr,Ro,schere,''),('h_stiefel',G,Cr,stiefel,''),('h_uhr',Bl,Go,uhr,''),('h_note',Ro,Cr,note,''),('h_rad',Cr,G,rad,'')):symbol(*a)
# Kreidetafeln
def kreide(k,kopf,z):
    im,d=tafel(320,448,(34,38,36));random.seed(k)
    for _ in range(260):
        x=random.random()*320*SS;y=random.random()*448*SS;d.line([(x,y),(x+random.randint(20,90)*SS,y+random.randint(-8,8)*SS)],fill=(42+random.randint(0,7),)*3+(255,),width=random.randint(2,9)*SS)
    mitte(d,kopf,F(CV,70),18,(236,232,220),320);d.line([(70*SS,104*SS),(250*SS,101*SS)],fill=(226,190,120),width=3*SS);y=124
    for a,b in z:d.text((26*SS,y*SS),a,font=F(CV,40),fill=(232,230,222));f=F(CV,40);d.text(((296)*SS-d.textlength(b,font=f),y*SS),b,font=f,fill=(236,206,140));y+=54
    fertig(k,im)
kreide('t_cafe','Heute',[('Zimtknoten','2,80'),('Apfelkuchen','3,90'),('Kakao','3,50'),('Fischsuppe','8,50'),('Waffeln','4,20')])
kreide('t_anker','Heute Abend',[('Labskaus','9,80'),('Dunkles Bier','3,60'),('Dart ab 20 Uhr',''),('Kein Anlegen',''),('an der Theke!','')])
kreide('t_fisch','Frisch vom Kutter',[('Scholle','6,40'),('Krabben','7,90'),('Hering','2,10'),('Makrele','4,30'),('Kabeljau','8,80')])
# Plakate
def plakat(k,bg,f):im,d=tafel(384,544,bg);f(d,SS,im);fertig(k,im)
def welle(d,s,y,c,a=10,n=3,w=384):d.polygon([(0,544*s)]+[(x*s,(y+a*math.sin(x/w*2*math.pi*n))*s) for x in range(0,w+1,6)]+[(w*s,544*s)],fill=c)
def p1(d,s,im):
    d.ellipse([112*s,70*s,272*s,230*s],fill=(240,196,96));d.polygon([(70*s,330*s),(314*s,330*s),(276*s,392*s),(108*s,392*s)],fill=(150,40,32));d.rectangle([186*s,150*s,194*s,330*s],fill=(60,44,36));d.polygon([(200*s,160*s),(200*s,312*s),(300*s,312*s)],fill=(244,236,214));d.polygon([(180*s,190*s),(180*s,312*s),(104*s,312*s)],fill=(232,216,184));welle(d,s,384,(28,78,104));welle(d,s,416,(20,58,84),8,4);mitte(d,'HAFENFEST',F(AS,50),12,(250,240,214),384);mitte(d,'14. – 16. August · Alter Hafen',F(BC,28),470,(250,240,214),384);mitte(d,'Eintritt frei',F(CV,34),500,(240,196,96),384)
plakat('p_fest',(44,116,134),p1)
def p2(d,s,im):
    mitte(d,'VERMISST',F(AS,58),14,(150,30,24),384);d.rectangle([60*s,110*s,324*s,340*s],fill=(206,196,176));d.ellipse([132*s,170*s,252*s,300*s],fill=(70,64,60));d.polygon([(142*s,200*s),(150*s,138*s),(186*s,180*s)],fill=(70,64,60));d.polygon([(242*s,200*s),(234*s,138*s),(198*s,180*s)],fill=(70,64,60))
    for x in(166,206):d.ellipse([x*s,214*s,(x+16)*s,236*s],fill=(214,190,70));d.ellipse([(x+6)*s,216*s,(x+10)*s,234*s],fill=(20,20,20))
    d.polygon([(186*s,246*s),(198*s,246*s),(192*s,254*s)],fill=(200,130,130));mitte(d,'Kater Muck',F(DM,46),352,(40,36,34),384);mitte(d,'schwarz, frech, liebt Hering.',F(CV,34),414,(40,36,34),384);mitte(d,'Finderlohn: ein Kuchen im Café',F(CV,32),454,(40,36,34),384)
plakat('p_kater',(238,230,210),p2)
def p3(d,s,im):
    for i in range(26):d.line([(0,(120+i*12)*s),(384*s,(100+i*15)*s)],fill=(34+i,42+i*2,58+i*2),width=8*s)
    d.polygon([(176*s,150*s),(208*s,150*s),(222*s,400*s),(162*s,400*s)],fill=(12,14,20));d.polygon([(192*s,150*s),(384*s,84*s),(384*s,190*s)],fill=(236,206,120));d.rectangle([172*s,132*s,212*s,152*s],fill=(236,206,120));mitte(d,'LICHTSPIELE ZEIGEN',F(LI,24),18,(236,206,120),384);mitte(d,'Nebel über',F(DM,56),398,(238,234,224),384);mitte(d,'Haversund',F(DM,56),454,(238,234,224),384)
plakat('p_nebel',(24,30,44),p3)
def p4(d,s,im):
    d.rectangle([0,0,384*s,250*s],fill=(24,52,92));d.polygon([(40*s,210*s),(344*s,210*s),(320*s,170*s),(64*s,170*s)],fill=(228,228,224));
    for i,c in enumerate(((180,60,40),(60,110,90),(200,150,60),(180,60,40))):d.rectangle([(96+i*50)*s,130*s,(140+i*50)*s,170*s],fill=c)
    mitte(d,'ROLVERING KONTOR',F(PF,32),286,(24,52,92),384);mitte(d,'Wir bewegen',F(DM,52),340,(40,40,44),384);mitte(d,'Haversund.',F(DM,52),392,(40,40,44),384);mitte(d,'Seit 1911 · Reederei & Lager',F(BM,26),482,(90,90,96),384)
plakat('p_rolv',(236,232,222),p4)
def p5(d,s,im):
    mitte(d,'KONZERT',F(AS,64),16,(250,232,190),384);mitte(d,'Die Wattwürmer',F(CV,60),110,(250,232,190),384)
    for i in range(7):y=220+i*24;d.arc([(40+i*6)*s,(y-40)*s,(344-i*6)*s,(y+40)*s],200,340,fill=(250,190-i*12,90),width=6*s)
    mitte(d,'Seemannslieder, laut und schief',F(BC,27),424,(250,232,190),384);mitte(d,'Freitag, Zum trockenen Anker',F(BC,30),470,(250,190,90),384)
plakat('p_konzert',(120,34,40),p5)
def p6(d,s,im):
    mitte(d,'HAVERSUNDER BOTE',F(PF,31),18,(24,24,26),384);d.line([(20*s,66*s),(364*s,66*s)],fill=(24,24,26),width=3*s);mitte(d,'LEUCHTTURM',F(AS,46),80,(24,24,26),384);mitte(d,'BLIEB DUNKEL',F(AS,44),136,(24,24,26),384);d.rectangle([30*s,206*s,354*s,380*s],fill=(120,120,116));d.polygon([(180*s,230*s),(204*s,230*s),(214*s,380*s),(170*s,380*s)],fill=(40,40,42))
    for y in range(396,524,13):d.line([(30*s,y*s),((184-(y*7)%30)*s,y*s)],fill=(110,110,108),width=4*s);d.line([(200*s,y*s),((354-(y*11)%40)*s,y*s)],fill=(110,110,108),width=4*s)
plakat('p_bote',(228,222,206),p6)
def p7(d,s,im):
    d.ellipse([72*s,60*s,312*s,300*s],fill=(222,226,210));d.ellipse([142*s,96*s,242*s,214*s],fill=(214,170,140));d.pieslice([130*s,76*s,254*s,200*s],180,360,fill=(150,146,140));d.polygon([(92*s,300*s),(130*s,226*s),(254*s,226*s),(292*s,300*s)],fill=(140,40,50));mitte(d,'GRETE HARMS',F(AS,42),322,(250,248,238),384);mitte(d,'Ein Hafen für alle.',F(CV,46),384,(250,220,120),384);mitte(d,'Bürgermeisterwahl',F(BC,30),462,(250,248,238),384)
plakat('p_wahl',(38,96,84),p7)
def p8(d,s,im):
    mitte(d,'STURMWARNUNG',F(AS,40),24,(250,250,246),384)
    for i in range(3):d.polygon([(110*s,(130+i*84)*s),(274*s,(130+i*84)*s),(192*s,(196+i*84)*s)],fill=(20,22,26))
    mitte(d,'Boote doppelt festmachen!',F(BC,34),404,(20,22,26),384);mitte(d,'Hafenamt Haversund',F(BM,28),468,(20,22,26),384)
plakat('p_sturm',(214,120,30),p8)
# Uhr, Karte, Warnschilder
im,d=tafel(256,256,(240,236,222));d.ellipse([4*SS,4*SS,252*SS,252*SS],outline=(24,24,26),width=7*SS)
for i in range(12):
    a=i*math.pi/6;r0=96 if i%3 else 84;d.line([((128+r0*math.sin(a))*SS,(128-r0*math.cos(a))*SS),((128+112*math.sin(a))*SS,(128-112*math.cos(a))*SS)],fill=(24,24,26),width=(7 if i%3 else 12)*SS)
fertig('zifferblatt',im)
im,d=tafel(192,192,(238,196,30));d.polygon([(96*SS,20*SS),(176*SS,164*SS),(16*SS,164*SS)],outline=(20,20,20),width=9*SS);d.rectangle([90*SS,66*SS,102*SS,122*SS],fill=(20,20,20));d.ellipse([88*SS,132*SS,104*SS,148*SS],fill=(20,20,20));fertig('warnung',im)
im,d=tafel(192,192,(28,78,150));f=F(BC,170);mitte(d,'P',f,-14,(245,245,245),192);fertig('parkplatz',im)
im,d=tafel(192,192,(236,236,232));d.ellipse([8*SS,8*SS,184*SS,184*SS],fill=(182,28,28));d.rectangle([36*SS,80*SS,156*SS,112*SS],fill=(244,244,244));fertig('einfahrt',im)
im,d=tafel(192,192,(28,78,150))
for i in range(4):d.rectangle([(40+i*30)*SS,120*SS,(56+i*30)*SS,168*SS],fill=(245,245,245))
d.ellipse([86*SS,26*SS,108*SS,48*SS],fill=(245,245,245));d.line([(97*SS,48*SS),(97*SS,84*SS),(80*SS,114*SS)],fill=(245,245,245),width=10*SS);d.line([(97*SS,84*SS),(116*SS,114*SS)],fill=(245,245,245),width=10*SS);d.line([(76*SS,70*SS),(118*SS,62*SS)],fill=(245,245,245),width=8*SS);fertig('zebra',im)
# packen
bilder.sort(key=lambda b:(-b[1].height,-b[1].width));BR=4096;x=y=zh=4;pos=[]
for k,im in bilder:
    if x+im.width+6>BR:x=4;y+=zh+6;zh=0
    pos.append((k,im,x,y));x+=im.width+6;zh=max(zh,im.height)
HO=1
while HO<y+zh+4:HO*=2
A=Image.new('RGBA',(BR,HO),(255,255,255,0))
for k,im,px,py in pos:
    voll=im.getextrema()[3][0]==255
    if voll:# Rand ausdehnen gegen Ausbluten
        A.paste(im.resize((im.width+4,im.height+4)),(px-2,py-2))
    A.paste(im,(px,py))
A.save(W+'/../../texturen/schilder.png',optimize=True)
with open(W+'/../stadtbau/bilder.txt','w') as o:
    for k,im,px,py in pos:o.write(f"{k.replace(' ','_')} {px/BR:.6f} {py/HO:.6f} {(px+im.width)/BR:.6f} {(py+im.height)/HO:.6f} {im.width/im.height:.4f} {int(im.getextrema()[3][0]==255)}\n")
print(len(pos),'Bilder',BR,HO,'belegt bis',y+zh)
