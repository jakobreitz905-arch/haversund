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
for k,t in {'s_mathilde':'MATHILDE','s_wellenreiter':'WELLENREITER','s_seeigel':'SEEIGEL','s_ms':'ALDEBARAN','s_hv27':'HV 27','s_hv12':'HV 12','s_havern':'HAVERSUND','c_rolv':'ROLVERING','c_nord':'NORDFRACHT','c_kai':'KAI & KREDE','taxi':'TAXI','wachewagen':'STADTWACHE','bahn':'1  STRAND – HAFEN','nichtbetreten':'BETRETEN VERBOTEN','parken':'NUR FÜR ANWOHNER','cafezu':'GEÖFFNET','notruf':'HAFENWACHT 110'}.items():text(k,t,BC,72,2)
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
# ---- Leben auf der Strasse: weitere Tafeln, Preisschilder, Zeitung, Fahnen, Gemaelde ----
kreide('t_eis','Eis',[('Kugel','1,20'),('Sanddorn','1,40'),('Salzkaramell','1,40'),('Rote Grütze','3,20'),('Möwen','verboten')])
kreide('t_rad','Räder',[('Leihen, Tag','6,-'),('Flicken','3,-'),('Klingel','2,50'),('Luft','umsonst'),('Rat','auch')])
kreide('t_buch','Bücher',[('Krimis','2,-'),('Liebe','1,-'),('Seekarten','5,-'),('Halbe Romane','0,50'),('Gedichte','geschenkt')])
kreide('t_musik','Musik',[('Heute am Kai',''),('ab 16 Uhr',''),('Akkordeon und',''),('schlechte Witze',''),('Hut geht rum','')])
def preis(k,a,b,bg=(34,38,36)):
    im,d=tafel(192,120,bg);d.rectangle([3*SS,3*SS,189*SS,117*SS],outline=(150,110,60),width=5*SS);mitte(d,a,F(CV,46),10,(236,232,220),192);mitte(d,b,F(CV,50),56,(240,206,130),192);fertig(k,im)
for a in(('pr_aepfel','Äpfel','Kilo 1,80'),('pr_birnen','Birnen','Kilo 2,10'),('pr_kohl','Kohl','Stück 1,-'),('pr_scholle','Scholle','6,40'),('pr_hering','Hering','2,10'),('pr_brot','Roggenbrot','2,60'),('pr_kaese','Deichkäse','100 g 1,90'),('pr_blumen','Strauß','3,50'),('pr_kram','Alles','2 Taler')):preis(*a)
for k,(t,f) in {'b_fisch':('FISCH',AS),'b_blumen':('BLUMEN & KRAUT',DM),'b_brot':('BROT & KÄSE',AB),'b_kram':('KRAM & KOSTBARES',LI),'b_obst':('OBST VOM DEICH',AS),'rettung':('RETTUNGSDIENST',BC),'feuerwehr':('FEUERWEHR',BC),'z_brett':('SCHWARZES BRETT',PF)}.items():text(k,t,f,96,2)
def seite(k,kopf,zeilen,bild):
    im,d=tafel(384,544,(226,221,206));s=SS
    if kopf:mitte(d,'HAVERSUNDER BOTE',F(PF,34),12,(22,22,24),384);d.line([(16*s,64*s),(368*s,64*s)],fill=(22,22,24),width=3*s);mitte(d,'Nr. 211 · Unabhängig, überparteilich, leicht salzig',F(BM,17),67,(60,60,62),384);y=92
    else:y=22
    for z in zeilen:mitte(d,z,F(AS,38),y,(22,22,24),384);y+=46
    y+=10;bild(d,s,y);y+=176;random.seed(k)
    while y<524:
        for x0 in(20,142,264):d.line([(x0*s,y*s),((x0+random.randint(76,102))*s,y*s)],fill=(120,118,112),width=4*s)
        y+=12
    fertig(k,im)
def b1(d,s,y):d.rectangle([24*s,y*s,360*s,(y+160)*s],fill=(150,150,146));d.ellipse([150*s,(y+30)*s,250*s,(y+100)*s],fill=(236,236,232));d.polygon([(240*s,(y+56)*s),(282*s,(y+66)*s),(240*s,(y+74)*s)],fill=(70,70,70));d.polygon([(110*s,(y+110)*s),(170*s,(y+60)*s),(200*s,(y+96)*s)],fill=(206,206,202));d.rounded_rectangle([262*s,(y+62)*s,318*s,(y+86)*s],8*s,fill=(96,92,86))
def b2(d,s,y):
    for x0,h in((24,70),(92,110),(160,86),(228,126),(296,64)):d.rectangle([x0*s,(y+160-h)*s,(x0+60)*s,(y+160)*s],fill=(96+x0//5,)*3);d.polygon([(x0*s,(y+160-h)*s),((x0+30)*s,(y+132-h)*s),((x0+60)*s,(y+160-h)*s)],fill=(66,66,66))
seite('z_titel',True,['MÖWE STIEHLT','FISCHBRÖTCHEN'],b1);seite('z_innen',False,['Wohin mit','dem Nebel?'],b2)
def gemaelde(k,f):
    im,d=tafel(320,240,(200,190,170));f(d,SS);random.seed(k);im2=im.copy();px=im.load()
    d2=ImageDraw.Draw(im2)
    for _ in range(2600):# Pinselstriche: Farbe des Bildes, leicht versetzt
        x=random.randint(2,317)*SS;y=random.randint(2,237)*SS;c=px[x,y];v=random.randint(-14,14);c=tuple(max(0,min(255,q+v)) for q in c[:3]);l=random.randint(5,15)*SS;a=random.uniform(-.5,.5);d2.line([(x,y),(x+l*math.cos(a),y+l*math.sin(a))],fill=c+(255,),width=random.randint(2,5)*SS)
    fertig(k,im2)
def g1(d,s):d.rectangle([0,0,320*s,130*s],fill=(232,170,110));d.rectangle([0,60*s,320*s,130*s],fill=(240,200,140));d.ellipse([206*s,84*s,256*s,134*s],fill=(252,232,180));d.rectangle([0,130*s,320*s,240*s],fill=(52,92,116));d.polygon([(86*s,128*s),(96*s,40*s),(112*s,40*s),(122*s,128*s)],fill=(236,228,214));d.rectangle([90*s,74*s,118*s,96*s],fill=(170,50,40));d.rectangle([94*s,28*s,114*s,42*s],fill=(40,40,46));d.polygon([(20*s,170*s),(70*s,126*s),(150*s,126*s),(200*s,176*s)],fill=(60,56,54))
def g2(d,s):
    d.rectangle([0,0,320*s,110*s],fill=(150,186,204))
    for x0,h,c in((0,60,(170,80,60)),(52,84,(206,176,120)),(104,66,(120,60,50)),(156,92,(214,206,188)),(208,70,(160,90,66)),(260,80,(90,70,64))):d.rectangle([x0*s,(150-h)*s,(x0+52)*s,150*s],fill=c);d.polygon([(x0*s,(150-h)*s),((x0+26)*s,(122-h)*s),((x0+52)*s,(150-h)*s)],fill=(70,40,34))
    d.rectangle([0,150*s,320*s,240*s],fill=(60,104,120));d.polygon([(110*s,176*s),(230*s,176*s),(212*s,200*s),(126*s,200*s)],fill=(40,60,130));d.polygon([(166*s,172*s),(166*s,90*s),(216*s,172*s)],fill=(240,234,220))
def g3(d,s):d.rectangle([0,0,320*s,240*s],fill=(120,160,190));d.ellipse([90*s,80*s,230*s,170*s],fill=(240,240,236));d.ellipse([196*s,58*s,250*s,110*s],fill=(244,244,240));d.polygon([(246*s,78*s),(286*s,88*s),(246*s,96*s)],fill=(226,160,50));d.ellipse([226*s,72*s,236*s,82*s],fill=(20,20,20));d.polygon([(70*s,120*s),(180*s,96*s),(150*s,156*s)],fill=(130,136,142));d.rectangle([0,200*s,320*s,240*s],fill=(110,90,70))
gemaelde('g_leuchtturm',g1);gemaelde('g_hafen',g2);gemaelde('g_moewe',g3)
# Ansichtskarten: 5 x 4 kleine Bilder fuer den Drehstaender
im,d=tafel(320,256,(250,248,240));random.seed(12)
for r in range(4):
    for c in range(5):
        x0=c*64+3;y0=r*64+4;h=random.choice(((236,180,120),(140,190,214),(90,130,170),(244,214,150)));d.rectangle([x0*SS,y0*SS,(x0+58)*SS,(y0+56)*SS],fill=(250,250,246));d.rectangle([(x0+3)*SS,(y0+3)*SS,(x0+55)*SS,(y0+34)*SS],fill=h);d.rectangle([(x0+3)*SS,(y0+34)*SS,(x0+55)*SS,(y0+53)*SS],fill=random.choice(((40,80,110),(70,110,80),(210,190,140))))
        a=random.randint(0,3);X=(x0+28)*SS;Y=(y0+36)*SS
        if a==0:d.polygon([(X-4*SS,Y),(X-2*SS,Y-24*SS),(X+3*SS,Y-24*SS),(X+5*SS,Y)],fill=(240,236,228))
        elif a==1:d.polygon([(X-14*SS,Y+4*SS),(X+14*SS,Y+4*SS),(X+9*SS,Y+10*SS),(X-9*SS,Y+10*SS)],fill=(150,40,34));d.polygon([(X,Y+2*SS),(X,Y-20*SS),(X+13*SS,Y+2*SS)],fill=(246,240,226))
        elif a==2:d.rectangle([X-16*SS,Y-10*SS,X-4*SS,Y],fill=(170,80,60));d.rectangle([X-4*SS,Y-15*SS,X+8*SS,Y],fill=(220,190,130));d.rectangle([X+8*SS,Y-8*SS,X+18*SS,Y],fill=(120,60,50))
        else:d.ellipse([X-8*SS,Y-22*SS,X+8*SS,Y-6*SS],fill=(252,236,190))
fertig('karten',im)
# Bunte Buchruecken
im,d=tafel(512,96,(40,28,20));random.seed(5);x=2
while x<508:w=random.randint(9,20);h=random.randint(66,92);c=random.choice(((120,34,30),(30,60,96),(40,86,64),(170,130,60),(196,186,160),(70,50,84),(28,30,34),(150,80,40)));d.rectangle([x*SS,(96-h)*SS,(x+w-1)*SS,96*SS],fill=c);d.rectangle([(x+2)*SS,(104-h)*SS,(x+w-3)*SS,(108-h)*SS],fill=(226,206,150));x+=w
fertig('buecher',im)
im,d=tafel(128,128,(214,190,150))
for r in range(8):
    for c in range(8):
        if (r+c)%2:d.rectangle([c*16*SS,r*16*SS,(c+1)*16*SS-1,(r+1)*16*SS-1],fill=(70,42,28))
fertig('schach',im)
# Schwarzes Brett: Zettel auf Kork
im,d=tafel(512,320,(150,110,70));random.seed(9)
for _ in range(2600):x=random.random()*512*SS;y=random.random()*320*SS;v=random.randint(-22,22);d.ellipse([x,y,x+3*SS,y+3*SS],fill=(150+v,110+v,70+v))
for i,(a,b) in enumerate((('GESUCHT','Beagle Admiral, frisst alles'),('ZIMMER FREI','Blick auf Blick aufs Meer'),('WER HILFT?','Klavier, dritter Stock'),('VERKAUFE','Ruderboot, fast dicht'),('CHOR','Dienstags, laut'),('GEFUNDEN','Ein linker Stiefel'),('SKATRUNDE','Dritter Mann gesucht'),('KATZENBABYS','abzugeben, sofort!'))):
    x0=14+(i%4)*124+random.randint(-5,5);y0=20+(i//4)*148+random.randint(-6,6);z=Image.new('RGBA',(112*SS,126*SS),random.choice(((244,240,226),(250,238,170),(214,230,236),(246,214,206)))+(255,));q=ImageDraw.Draw(z);mitte(q,a,F(AS,20),16,(150,34,28) if i%3==0 else (30,34,40),112);t=F(CV,24);w1=b.split(' ');zl='';y=46
    for w2 in w1:
        if q.textlength(zl+' '+w2,font=t)>98*SS:q.text((8*SS,y*SS),zl,font=t,fill=(40,40,46));y+=22;zl=w2
        else:zl=(zl+' '+w2).strip()
    q.text((8*SS,y*SS),zl,font=t,fill=(40,40,46));q.ellipse([50*SS,3*SS,62*SS,15*SS],fill=(200,40,34));z=z.rotate(random.uniform(-5,5),expand=True,resample=Image.BICUBIC);im.paste(z,(x0*SS,y0*SS),z)
fertig('brett',im)
# Fahnen: Stadtfahne quer, Festfahne hoch, Banner ueber die Strasse
im,d=tafel(384,240,(24,62,110));s=SS;d.rectangle([0,150*s,384*s,240*s],fill=(234,230,218));d.polygon([(0,150*s)]+[(x*s,(150+9*math.sin(x/22))*s) for x in range(0,385,6)]+[(384*s,150*s)],fill=(24,62,110))
t=Image.new('RGBA',(256*SS,256*SS),(0,0,0,0));anker(ImageDraw.Draw(t),(236,196,92,255),SS);t=t.resize((150*SS,150*SS),Image.LANCZOS);im.paste(t,(117*SS,4*SS),t);fertig('f_stadt',im)
im,d=tafel(160,512,(166,44,36));d.rectangle([0,0,160*s,30*s],fill=(238,226,196));d.rectangle([0,482*s,160*s,512*s],fill=(238,226,196));t=Image.new('RGBA',(400*SS,150*SS),(0,0,0,0));q=ImageDraw.Draw(t);mitte(q,'HAFENFEST',F(AS,72),20,(250,240,214),400);t=t.rotate(90,expand=True);im.paste(t,(4*SS,56*SS),t);fertig('f_fest',im)
im,d=tafel(960,120,(238,230,208));d.rectangle([0,0,960*s,10*s],fill=(166,44,36));d.rectangle([0,110*s,960*s,120*s],fill=(166,44,36));mitte(d,'HAFENFEST HAVERSUND · MUSIK · FISCH · FEUERWERK',F(AS,46),26,(24,62,110),960);fertig('banner',im)
# Plakate zu Geschichten in der Stadt
def p9(d,s,im):
    mitte(d,'ENTLAUFEN',F(AS,54),14,(150,30,24),384);d.rectangle([60*s,96*s,324*s,330*s],fill=(196,206,196));d.ellipse([130*s,140*s,254*s,290*s],fill=(238,232,222));d.ellipse([104*s,150*s,150*s,270*s],fill=(156,86,40));d.ellipse([234*s,150*s,280*s,270*s],fill=(156,86,40));d.pieslice([130*s,136*s,254*s,250*s],180,360,fill=(170,96,46));d.polygon([(182*s,136*s),(202*s,136*s),(206*s,230*s),(178*s,230*s)],fill=(240,234,224))
    for x in(158,210):d.ellipse([x*s,196*s,(x+18)*s,214*s],fill=(30,22,18))
    d.ellipse([174*s,236*s,212*s,262*s],fill=(26,22,22));mitte(d,'„Admiral“',F(DM,46),336,(40,36,34),384);mitte(d,'Beagle. Hört auf gar nichts,',F(CV,33),398,(40,36,34),384);mitte(d,'außer auf Fischbrötchen.',F(CV,33),434,(40,36,34),384);mitte(d,'Bitte melden: Frau Petersen, Markt',F(BC,24),490,(40,36,34),384)
plakat('p_hund',(240,232,210),p9)
def p10(d,s,im):
    for i in range(5):d.rectangle([0,(300+i*26)*s,384*s,(313+i*26)*s],fill=(244,232,206))
    for x in(120,264):d.ellipse([(x-56)*s,190*s,(x+56)*s,302*s],outline=(24,30,40),width=9*s)
    d.line([(120*s,246*s),(170*s,160*s),(244*s,160*s),(264*s,246*s)],fill=(200,50,40),width=10*s);d.line([(170*s,160*s),(194*s,246*s),(244*s,160*s)],fill=(200,50,40),width=10*s);d.line([(120*s,246*s),(194*s,246*s)],fill=(200,50,40),width=10*s);mitte(d,'RUND UM DEN WALL',F(AS,36),22,(24,30,40),384);mitte(d,'Das kleine Radrennen',F(CV,46),74,(24,30,40),384);mitte(d,'Startgeld 10 Taler',F(BC,34),446,(24,30,40),384);mitte(d,'Fahrradladen Böttchergasse',F(BM,27),490,(24,30,40),384)
plakat('p_rennen',(236,186,70),p10)
def p11(d,s,im):
    d.ellipse([92*s,120*s,292*s,320*s],fill=(246,246,242));
    for a in range(5):w=a*2*math.pi/5-math.pi/2;x=192+66*math.cos(w);y=220+66*math.sin(w);d.polygon([((x+20*math.cos(w+q*2*math.pi/5))*s,(y+20*math.sin(w+q*2*math.pi/5))*s) for q in range(5)],fill=(24,28,34))
    d.polygon([((192+24*math.cos(q*2*math.pi/5-math.pi/2))*s,(220+24*math.sin(q*2*math.pi/5-math.pi/2))*s) for q in range(5)],fill=(24,28,34));mitte(d,'SV HAVERSUND',F(AS,46),24,(246,240,220),384);mitte(d,'gegen',F(CV,38),336,(246,240,220),384);mitte(d,'TuS Schlick 09',F(AS,40),376,(246,240,220),384);mitte(d,'Sonntag, wenn das Wasser weg ist',F(BC,26),460,(240,206,120),384)
plakat('p_ball',(22,96,70),p11)
def p12(d,s,im):
    mitte(d,'WER SAH DAS LICHT?',F(PF,34),24,(236,226,200),384);d.ellipse([112*s,110*s,272*s,270*s],fill=(120,190,170));d.ellipse([142*s,140*s,242*s,240*s],fill=(200,240,220));welle(d,s,280,(18,48,60),12,3);mitte(d,'Grünes Leuchten vor der Mole',F(CV,40),330,(236,226,200),384);mitte(d,'Hinweise an Dr. Alke Wieck',F(BC,30),400,(236,206,140),384);mitte(d,'Heimatmuseum',F(BM,28),440,(236,206,140),384)
plakat('p_licht',(20,28,44),p12)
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
