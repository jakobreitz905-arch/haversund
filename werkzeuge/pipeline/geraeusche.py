#!/usr/bin/env python3
"""Erzeugt alle Geraeusche und Umgebungsklaenge rechnerisch (eigene Arbeit). Ausnahmen, siehe kenney(): einzelne CC0-Klaenge von Kenney."""
import sys,os,glob
sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from klang import *
import klang
SP='/home/user/lager/spiegel/'
def R():return klang.rng
def u(a,b):return R().uniform(a,b)
# ---------------------------------------------------------------- Schritte
def schritte():
    for i in range(4):
        saat(100+i);d=.34;y=np.zeros(n_(d));f=u(88,120)
        dazu(y,np.sin(lauf(f*(1+.5*np.exp(-zeit(.09)/.012))))*ab(.09,.020),.004,.95)
        dazu(y,bp(weiss(.05),1300,4800)*ab(.05,.0055,.0006),.003,.34);dazu(y,bp(weiss(.05),350,1200)*ab(.05,.013),.003,.5)
        q=u(.085,.115);dazu(y,bp(weiss(.10),700,3000)*glocke(.10,.045,.020),q-.03,.10);dazu(y,bp(weiss(.05),500,2600)*ab(.05,.010),q,.24);dazu(y,np.sin(2*np.pi*f*1.25*zeit(.06))*ab(.06,.014),q,.35)
        schreibe(f'schritt_stein{i+1}',raus(tp(y,7500)),.8,.35)
    for i in range(4):
        saat(120+i);d=.40;y=np.zeros(n_(d));g=u(.92,1.10)
        m=[(96*g,.050,1.0),(172*g,.042,.75),(248*g,.034,.50),(395*g,.026,.34),(610*g,.017,.20),(980*g,.010,.12)]
        dazu(y,moden(.30,m),.003,.8);dazu(y,bp(weiss(.04),900,3400)*ab(.04,.006),.003,.20)
        q=u(.09,.12);dazu(y,moden(.25,[(a*1.12,b*.7,c*.5) for a,b,c in m]),q,.6);dazu(y,bp(weiss(.03),900,3000)*ab(.03,.007),q,.10)
        if i==2:dazu(y,np.sin(lauf(zug(.12,[(0,410),(.12,470)])))*glocke(.12,.06,.028)*(1+.8*np.sign(np.sin(2*np.pi*72*zeit(.12)))),.10,.05)
        schreibe(f'schritt_holz{i+1}',raus(tp(y,5200)),.8,.35)
    for i in range(4):
        saat(140+i);d=.36;y=np.zeros(n_(d))
        for _ in range(26):dazu(y,bp(weiss(.03),u(900,2200),u(3000,6500))*ab(.03,u(.003,.010)),abs(R().normal(.07,.055)),u(.05,.28))
        dazu(y,bp(weiss(.2),350,1800)*glocke(.2,.07,.035),.0,.20);dazu(y,np.sin(2*np.pi*u(70,88)*zeit(.08))*ab(.08,.020,.004),.01,.55)
        schreibe(f'schritt_gras{i+1}',raus(tp(y,6500)),.7,.35)
    for i in range(4):
        saat(160+i);d=.38;x=farbig(d,.6);y=bp(x,260,2400)*(glocke(d,.06,.030)+.55*glocke(d,.17,.045));y+=.25*bp(weiss(d),2400,5200)*glocke(d,.09,.05)
        dazu(y,np.sin(2*np.pi*62*zeit(.09))*ab(.09,.024,.008),.02,.9);schreibe(f'schritt_sand{i+1}',raus(y,.004),.7,.35)
    for i in range(4):
        saat(180+i);d=.36;y=bp(weiss(d),1600,7500)*(ab(d,.030,.004)+.35*glocke(d,.13,.03))*.5
        for _ in range(7):
            a=u(500,1300);dd=u(.02,.05);dazu(y,np.sin(lauf(np.linspace(a,a*u(1.3,1.9),n_(dd))))*ab(dd,dd*.35,.002),u(.01,.20),u(.10,.30))
        schreibe(f'schritt_nass{i+1}',raus(y),.7,.35)
# ---------------------------------------------------------------- Kampf
def kampf():
    for i in range(3):
        saat(200+i);d=.30;x=weiss(d);h=glocke(d,.13,.045);y=np.zeros(n_(d))
        for lo,hi,m,b in ((250,600,.15,.055),(600,1300,.13,.040),(1300,2600,.115,.028),(2600,5200,.105,.020)):y+=bp(x,lo,hi)*glocke(d,m+u(-.01,.01),b)
        schreibe(f'wusch{i+1}',raus(y*h**.3,.01),.7,.35)
    for i in range(4):
        saat(210+i);d=.34;y=np.zeros(n_(d));f=u(115,150)
        dazu(y,np.sin(lauf(48+(f-48)*np.exp(-zeit(.20)/.028)))*ab(.20,.050,.001),0,1.0);dazu(y,bp(weiss(.09),500,2300)*ab(.09,.016,.0008),0,.75);dazu(y,bp(weiss(.05),2300,6000)*ab(.05,.005,.0005),0,.30)
        dazu(y,tp(weiss(.16),420)*ab(.16,.035,.003),.004,.8);schreibe(f'schlag{i+1}',raus(weich(y,2.2)),.92,.4)
    for i in range(3):
        saat(220+i);g=u(.9,1.15);m=[(438,.10,.5),(823,.22,.8),(1376,.30,.7),(2114,.24,.55),(2967,.17,.42),(3890,.11,.30),(5120,.06,.20)];y=moden(.95,[(f*g*u(.985,1.015),t*u(.8,1.1),a) for f,t,a in m])
        dazu(y,bp(weiss(.05),1500,8000)*ab(.05,.005,.0004),0,1.1);dazu(y,moden(.12,[(130,.03,1.0)]),0,1.0);schreibe(f'eisen{i+1}',raus(y),.85,.4)
    for i in range(3):
        saat(230+i);d=1.25;y=np.zeros(n_(d));k=weiss(.012)*np.exp(-zeit(.012)/.0022);dazu(y,hp(k,500),0,2.6)
        dazu(y,bp(weiss(.25),450,5200)*ab(.25,.030,.0003),.0006,2.1);dazu(y,np.sin(lauf(52+150*np.exp(-zeit(.32)/.030)))*ab(.32,.075,.0006),.0004,2.4);dazu(y,tp(weiss(.4),700)*ab(.4,.070,.001),.001,1.5)
        y=weich(y,1.4);r=hall(y,.55,1.15,2600,.018)[:n_(1.9)];dazu(r[:,0],tp(weiss(1.2),900)*ab(1.2,.24,.02),.05,.055);dazu(r[:,1],tp(weiss(1.2),900)*ab(1.2,.24,.02),.06,.055)
        dazu(r[:,0],moden(.10,[(2400,.012,.4),(3700,.009,.3)]),.055,.10);schreibe(f'schuss{i+1}',raus(mono(r),0,.3),.97,.45)
    for i in range(3):
        saat(240+i);d=.5;y=np.zeros(n_(d));dazu(y,bp(weiss(.06),900,7500)*ab(.06,.008,.0004),0,1.2);dazu(y,moden(.12,[(u(210,320),.018,.8),(u(620,880),.010,.5)]),0,.8)
        for _ in range(11):dazu(y,bp(weiss(.02),u(1500,3000),u(4000,8000))*ab(.02,.003),u(.03,.34),u(.04,.20))
        if i==1:
            dd=.42;f=zug(dd,[(0,3300),(.1,2700),(dd,1500)])*(1+.02*np.sin(2*np.pi*38*zeit(dd)));dazu(y,np.sin(lauf(f))*ab(dd,.12,.004)*(.7+.3*np.sin(2*np.pi*55*zeit(dd))),.01,.28)
        schreibe(f'einschlag{i+1}',raus(y),.8,.35)
    saat(250);d=.7;y=np.zeros(n_(d));dazu(y,np.sin(lauf(42+110*np.exp(-zeit(.4)/.035)))*ab(.4,.10,.001),.02,1.5);dazu(y,bp(weiss(.12),450,3600)*ab(.12,.018,.0006),.02,1.2);dazu(y,moden(.5,[(690,.09,.4),(1240,.07,.3),(2010,.05,.2)]),.02,.25);dazu(y,bp(weiss(.12),900,3500)*np.linspace(0,1,n_(.12))**2,0,.25)
    schreibe('konter',mono(hall(weich(y,1.8),.22,.5,3000))[:n_(1.0)],.95,.4)
    saat(251);y=np.zeros(n_(1.3))
    def klack(a,s=1.0,g=1.0):dazu(y,moden(.10,[(1850*g,.012,.5),(3120*g,.009,.5),(4600*g,.006,.35),(620*g,.010,.35)]),a,s);dazu(y,bp(weiss(.02),1800,8000)*ab(.02,.0028,.0003),a,s*.8)
    klack(.04,.6,.92);dazu(y,bp(weiss(.14),1500,5200)*glocke(.14,.08,.03),.10,.14);dazu(y,bp(weiss(.18),1200,4200)*glocke(.18,.11,.035),.45,.16);klack(.62,1.0,.8);dazu(y,moden(.1,[(230,.020,.8)]),.62,.5);klack(.94,.7,1.1);klack(1.02,.9,.95);schreibe('laden',raus(y),.75,.4)
    saat(252);y=np.zeros(n_(.16));klack(.004,1.0,1.05);schreibe('leer',raus(y),.6,.35)
# ---------------------------------------------------------------- Wasser und Alltag
def blasen(y,n,a0,a1,f0,f1,s):
    for _ in range(n):
        f=np.exp(u(np.log(f0),np.log(f1)));d=u(.03,.09);dazu(y,np.sin(lauf(np.linspace(f,f*u(1.15,1.7),n_(d))))*ab(d,d*.33,.003),u(a0,a1),u(.2,1.0)*s)
def alltag():
    for i in range(2):
        saat(300+i);d=1.5;y=np.zeros(n_(d));x=weiss(d)
        for lo,hi,tau,s in ((80,350,.16,1.2),(350,1200,.22,.9),(1200,3500,.30,.55),(3500,8500,.22,.30)):y+=bp(x,lo,hi)*(ab(d,tau,.010)+.35*glocke(d,.30,.10))*s
        dazu(y,np.sin(lauf(45+60*np.exp(-zeit(.3)/.05)))*ab(.3,.09,.004),.0,1.3);blasen(y,46,.10,1.15,300,1500,.16);schreibe(f'platsch{i+1}',raus(y,0,.2),.92,.4)
    for i in range(3):
        saat(310+i);d=.75;y=bp(farbig(d,.8),220,2300)*(glocke(d,.16,.07)+.5*glocke(d,.40,.10))*.55;blasen(y,16,.05,.55,350,1300,.13);schreibe(f'plaetschern{i+1}',raus(y,.01,.1),.7,.35)
    saat(320);y=np.zeros(n_(1.25))
    for a in (.05,.52):
        dazu(y,bp(weiss(.30),500,2600)*glocke(.30,.15,.06),a,.16);dd=.12;f=zug(dd,[(0,330),(.05,210),(dd,150)]);dazu(y,np.sin(lauf(f))*glocke(dd,.055,.022),a+.30,.75);dazu(y,bp(weiss(.05),700,1900)*ab(.05,.010),a+.30,.12)
    dazu(y,bp(weiss(.35),500,3000)*glocke(.35,.15,.07),.93,.07);schreibe('trinken',raus(tp(y,3500)),.6,.35)
    for i in range(2):
        saat(330+i);y=np.zeros(n_(.55));dazu(y,moden(.35,[(74,.055,1.3),(118,.045,.9),(196,.030,.6),(330,.020,.35)]),.045,1.1);dazu(y,bp(weiss(.10),250,1700)*ab(.10,.018),.045,.7);dazu(y,moden(.12,[(1450,.014,.5),(2380,.010,.4),(3300,.007,.3)]),.012,.5);dazu(y,moden(.12,[(1700,.012,.4),(2700,.009,.3)]),.066,.5);dazu(y,bp(weiss(.2),500,1500)*ab(.2,.045),.05,.12);schreibe(f'autotuer{i+1}',raus(y),.85,.4)
    for i in range(3):
        saat(340+i);y=np.zeros(n_(.62));dazu(y,moden(.10,[(1200,.012,.5),(2050,.009,.4),(3300,.006,.2)]),.01,.55);dazu(y,moden(.08,[(1500,.010,.4),(2500,.007,.3)]),.07,.45)
        dd=.40;f=zug(dd,[(0,u(190,240)),(.2,u(240,300)),(dd,u(200,250))]);s=sg.sawtooth(lauf(f)*(1+.0*zeit(dd)));q=np.zeros(n_(dd))
        for fr,b in ((620,90),(1130,140),(1820,190)):q+=bp(s,fr-b,fr+b)
        dazu(y,q*glocke(dd,.20,.085)*(.6+.4*np.abs(farbig(dd,1.6)))*(1 if i else .4),.13,.10);dazu(y,bp(weiss(.35),200,900)*glocke(.35,.15,.07),.10,.10);schreibe(f'tuer_auf{i+1}',raus(y),.7,.35)
        saat(350+i);y=np.zeros(n_(.55));dazu(y,moden(.35,[(88*u(.95,1.05),.060,1.2),(147,.050,.9),(231,.036,.6),(405,.024,.35),(690,.014,.2)]),.02,1.0);dazu(y,bp(weiss(.08),300,2200)*ab(.08,.014),.02,.55);dazu(y,moden(.10,[(1350,.012,.5),(2250,.009,.35)]),.075,.45);schreibe(f'tuer_zu{i+1}',raus(y),.85,.4)
    saat(360);y=np.zeros(n_(.62))
    for a,s in ((.0,.6),(.05,.9),(.12,.7)):dazu(y,moden(.08,[(2100,.008,.5),(3600,.006,.5),(5200,.004,.3)]),a+.005,s*.6);dazu(y,bp(weiss(.02),2200,8000)*ab(.02,.003,.0003),a+.005,s)
    dd=.26;dazu(y,(bp(weiss(dd),900,4200)*.5+np.sin(2*np.pi*310*zeit(dd))*.15)*glocke(dd,.12,.07)*(.6+.4*np.sign(np.sin(2*np.pi*46*zeit(dd)))),.20,.30);dazu(y,moden(.08,[(1500,.009,.5),(2700,.006,.4)]),.45,.5);schreibe('foto',raus(y),.7,.35)
    saat(361);y=np.zeros(n_(1.1))
    for k in range(7):dazu(y,moden(.07,[(1050+k*22,.010,.5),(1980,.007,.4),(3100,.005,.25)]),.04+k*.062,.45);dazu(y,bp(weiss(.02),1200,5000)*ab(.02,.003),.04+k*.062,.35)
    dazu(y,moden(.55,[(66,.10,1.4),(121,.08,1.0),(212,.06,.6),(540,.05,.3),(1130,.05,.18)]),.52,1.25);dazu(y,bp(weiss(.09),300,2500)*ab(.09,.016),.52,.8);schreibe('hebel',mono(hall(y,.25,.6,3000))[:n_(1.3)],.9,.4)
    for i in range(2):
        saat(370+i);d=.55;y=np.zeros(n_(d));
        for _ in range(60):dazu(y,bp(weiss(.03),u(1200,2600),u(4500,9000))*ab(.03,u(.002,.008)),abs(R().normal(.20,.11)),u(.03,.30))
        y+=bp(weiss(d),1500,6000)*(glocke(d,.15,.05)+.8*glocke(d,.32,.05))*.16;schreibe(f'papier{i+1}',raus(y,.01,.05),.6,.35)
    saat(380);y=np.zeros(n_(1.7));dazu(y,moden(.10,[(900,.010,.5),(1700,.008,.4)]),.01,.6);dazu(y,moden(.10,[(1100,.010,.5),(2100,.008,.4)]),.09,.6);dazu(y,moden(1.4,[(2093,.42,.6),(4210,.24,.35),(5650,.16,.22),(7900,.09,.12)]),.17,.55)
    for k in range(6):dazu(y,moden(.05,[(u(3500,6500),.012,.4),(u(5000,8500),.008,.3)]),.24+k*u(.035,.06),.16)
    schreibe('kasse',raus(y),.65,.4)
# ---------------------------------------------------------------- Fahrzeuge
def fahrzeuge():
    # Motor: Zuendimpulse eines alten Vierzylinders, 40 Zuendungen je Sekunde
    saat(400);f0=40.0;ns=n_(1/f0);nz=4*28;y=np.zeros(nz*ns+n_(.2));st=[1.0,.82,.93,.88]
    for i in range(nz):
        a=i*ns/SR+u(-.00035,.00035);s=st[i%4]*u(.93,1.07)
        p=moden(.11,[(62*u(.98,1.02),.020,1.2),(118,.013,.9),(205*u(.97,1.03),.009,.62),(344,.0062,.42),(560,.0042,.26),(980,.0026,.15)]);dazu(y,p,max(a,0),s);dazu(y,bp(weiss(.02),900,3800)*ab(.02,.0026,.0006),max(a,0),s*.13)
        if i%2==0:dazu(y,moden(.02,[(2350,.0022,.3),(3900,.0014,.2)]),max(a+.0061,0),.10)
    n=nz*ns;y[:len(y)-n]+=y[n:];y=y[:n];t=np.arange(n)/SR;L=n/SR
    for k,s in ((1,.10),(2,.12),(3,.06),(5,.03)):y+=s*np.sin(2*np.pi*round(f0*k*L)/L*t+k)
    schreibe('motor',weich(tp(y,4200)/np.max(np.abs(y)),1.6),.85,.45)
    saat(410);d=1.1;t=zeit(d);h=np.minimum(t/.012,1)*np.minimum((d-t)/.05,1);y=np.zeros(len(t))
    for f in (392.0,494.0):
        for k in range(1,14):y+=np.sin(2*np.pi*f*k*t+k*k*.7)*(1/k**.75)*np.exp(-((k*f-2300)/2600)**2)
    y=weich(y/np.max(np.abs(y)),1.8)*h;schreibe('hupe',mono(hall(y[:n_(.62)]*np.minimum((.62-t[:n_(.62)])/.03,1),.14,.8,3000))[:n_(1.1)],.85,.4)
    # Zweiklang der Stadtwache, nahtlos
    saat(420);T=.62;f=np.concatenate([np.full(n_(T),466.0),np.full(n_(T),622.0)]);f=np.convolve(np.concatenate([f[-400:],f,f[:400]]),np.hanning(601)/np.sum(np.hanning(601)),'same')[400:-400];n=len(f);f*=round(np.sum(f)/SR)/(np.sum(f)/SR);ph=lauf(f);y=np.zeros(n)
    for k in range(1,12):y+=np.sin(k*ph)*(1/k**.6)*np.exp(-((k*540-1900)/1800)**2)
    y*=.93+.07*np.sin(2*np.pi*(np.arange(n)/n)*8);y=weich(y/np.max(np.abs(y)),1.6);v=np.concatenate([y,y,y]);w=mono(hall(v,.18,.6,3000))[n:2*n];schreibe('sirene',w,.8,.45)
    for i in range(2):
        saat(430+i);d=1.1;y=np.zeros(n_(d));dazu(y,np.sin(lauf(38+70*np.exp(-zeit(.35)/.04)))*ab(.35,.09,.001),0,1.6);dazu(y,bp(weiss(.4),250,3500)*ab(.4,.055,.0006),0,1.5);dazu(y,tp(weiss(.3),500)*ab(.3,.06),0,1.2)
        for _ in range(7):dazu(y,moden(.35,[(u(260,900),u(.03,.09),1.0),(u(900,2200),u(.03,.07),.7),(u(2200,4200),.03,.4)]),u(0,.10),u(.15,.40))
        for _ in range(26):f=u(3200,9000);dazu(y,moden(.12,[(f,u(.008,.030),1.0),(f*1.41,.008,.5)]),.05+abs(R().normal(0,.26)),u(.03,.13))
        schreibe(f'krach{i+1}',raus(weich(y,1.5),0,.2),.95,.45)
        saat(440+i);y=np.zeros(n_(.55));m=[(182,.040,1.0),(311,.050,.8),(498,.045,.7),(772,.035,.5),(1240,.028,.36),(2080,.018,.22)];dazu(y,moden(.45,[(f*u(.93,1.08),t,a) for f,t,a in m]),0,.8);dazu(y,bp(weiss(.06),600,4500)*ab(.06,.009),0,.8);dazu(y,moden(.2,[(f*1.3,t*.6,a) for f,t,a in m]),u(.05,.09),.25);schreibe(f'blech{i+1}',raus(y),.85,.4)
    saat(450);y=np.zeros(n_(2.2));m=[(1046,.55,.8),(2092,.42,.55),(2510,.34,.42),(3140,.25,.36),(4180,.17,.24),(5480,.10,.14)]
    for a,s in ((.0,1.0),(.23,.9)):dazu(y,moden(1.9,m),a+.004,s);dazu(y,bp(weiss(.02),2500,9000)*ab(.02,.002,.0003),a+.004,s*.5)
    schreibe('bahnglocke',raus(y,0,.3),.8,.4)
    saat(451);L=6.0;d=L+1.0;y=bp(farbig(d,1.6),40,260)*.9+bp(farbig(d,1.0),260,900)*.18;t=zeit(d);y*=1+.18*np.sin(2*np.pi*1.0*t);
    for f,s in ((212,.045),(424,.030),(848,.012)):y+=s*np.sin(2*np.pi*f*t+2.0*np.sin(2*np.pi*.5*t))
    y=schleife(y,1.0);z=np.zeros(len(y)+n_(.5))
    for k in range(4):
        for e in (0,.16):dazu(z,moden(.22,[(92,.030,1.0),(158,.024,.7),(420,.012,.35),(1500,.006,.14)]),k*1.5+.2+e,.95-.25*(e>0))
    z[:n_(.5)]+=z[len(y):];schreibe('bahnfahrt',y+z[:len(y)],.8,.45)
# ---------------------------------------------------------------- Tiere, Horn
def moewenruf(d,f0,f1,f2,rau=.35):
    t=zeit(d);f=zug(d,[(0,f0),(d*.28,f1),(d,f2)]);f=tp(np.concatenate([np.full(400,f[0]),f]),60)[400:];f*=1+.012*np.sin(2*np.pi*31*t);ph=lauf(f);y=np.zeros(len(t))
    for k in range(1,9):y+=np.sin(k*ph+k)*(np.exp(-((k*f-2900)/900)**2)+.55*np.exp(-((k*f-1250)/480)**2)+.10)
    m=1-rau*np.clip((t/d-.45)*2,0,1)*(.5+.5*np.sign(np.sin(2*np.pi*74*t+2*np.sin(2*np.pi*9*t))));h=np.minimum(t/.022,1)*np.minimum((d-t)/.07,1)**1.2;y=y*tp(m,900)*h;return y+.06*bp(weiss(d),1500,5000)*h*np.std(y)*3
def tiere():
    for i in range(5):
        saat(500+i);y=np.zeros(n_(4.2));a=.05;g=u(.92,1.08)
        if i==0:
            for k in range(5):d=.36-.03*k;dazu(y,moewenruf(d,900*g,1360*g,780*g),a,1-.09*k);a+=d+.07
        elif i==1:dazu(y,moewenruf(.72,760*g,1080*g,640*g,.2),a,1);a+=.95;dazu(y,moewenruf(.58,740*g,1010*g,620*g,.2),a,.7)
        elif i==2:
            for k in range(8):d=.17;dazu(y,moewenruf(d,980*g,1180*g,820*g,.5),a,.75+.25*np.sin(k));a+=d+.055
        elif i==3:
            dazu(y,moewenruf(.62,820*g,1420*g,900*g,.25),a,1);a+=.72
            for k in range(3):dazu(y,moewenruf(.27,930*g,1290*g,800*g),a,.8-.15*k);a+=.34
        else:dazu(y,moewenruf(.40,880*g,1250*g,760*g),a,1);a+=.5
        z=hall(tp(y[:n_(min(a+.1,4.2))],6200),.30,1.6,3000,.03);schreibe(f'moewe{i+1}',raus(mono(z),0,.4),.8,.4)
    saat(520);d=4.4;t=zeit(d);h=np.minimum(t/.35,1)**1.5*np.minimum((d-t)/.5,1);y=np.zeros(len(t))
    for f,s in ((87.3,1.0),(130.8,.5)):
        for k in range(1,16):y+=s*np.sin(2*np.pi*f*k*t*(1+.0004*np.sin(2*np.pi*.7*t))+k*1.3)/k**1.05*np.exp(-(k*f/1100)**2)
    y=(weich(y/np.max(np.abs(y)),1.5)+.02*bp(weiss(d),150,700))*h;schreibe('nebelhorn',raus(mono(hall(y,.7,3.4,1500,.06)),0,1.2)[:n_(7.5)],.85,.45)
# ---------------------------------------------------------------- Stimmen (Formantsynthese, nur kurze Laute)
def stimme(d,f0,formanten,hauch=.12,an=.02,aus=.08,press=.35):
    """f0: [(t,Hz)], formanten: [(t,(F1,F2,F3,F4))]"""
    t=zeit(d);f=zug(d,f0)*(1+.012*tp(weiss(d),22)*6);ph=np.cumsum(f)/SR;p=ph%1.0;oq=.62-.2*press
    g=np.where(p<oq*.7,.5*(1-np.cos(np.pi*p/(oq*.7))),np.where(p<oq,np.cos(np.pi*.5*(p-oq*.7)/(oq*.3)),0.0));schim=1+.07*np.interp(ph,np.arange(int(ph[-1])+2),R().standard_normal(int(ph[-1])+2));q=np.gradient(g*schim)*SR/2500.0
    q+=hauch*hp(weiss(d),900)*(.35+.65*g);bw=(85,110,170,250);n=len(t);blk=256;y=np.zeros(n);zi=[np.zeros(2) for _ in range(4)];ft=np.array([a for a,_ in formanten]);fw=np.array([b for _,b in formanten],float)
    for i in range(0,n,blk):
        x=q[i:i+blk];tt=min(i/SR,d)
        for k in range(4):
            fr=np.interp(tt,ft,fw[:,k]);r=np.exp(-np.pi*bw[k]/SR);w=2*np.pi*fr/SR;a=[1,-2*r*np.cos(w),r*r];b=[1-2*r*np.cos(w)+r*r]
            x,zi[k]=sg.lfilter(b,a,x,zi=zi[k])
        y[i:i+blk]=x
    h=np.minimum(t/an,1)*np.minimum((d-t)/aus,1)**1.3;return y*h
def stimmen():
    A={'m':(690,1180,2450,3400),'f':(840,1380,2820,3950)};U={'m':(420,960,2350,3300),'f':(500,1120,2700,3850)};E={'m':(560,1420,2480,3450),'f':(650,1680,2850,4000)};O={'m':(480,880,2400,3350),'f':(570,1000,2750,3900)}
    for g,b in (('m',1.0),('f',1.72)):
        for i in range(3):
            saat(600+i+(50 if g=='f' else 0));q=b*u(.94,1.07)
            y=stimme(u(.20,.27),[(0,150*q),(.05,172*q),(.27,108*q)],[(0,A[g]),(.12,E[g]),(.27,U[g])],.20,.010,.09,.6);schreibe(f'st_schmerz_{g}{i+1}',mono(hall(y,.07,.35,3500))[:n_(.42)],.75,.4)
            y=stimme(u(.13,.17),[(0,128*q),(.09,152*q),(.17,132*q)],[(0,U[g]),(.17,O[g])],.30,.012,.05,.45);z=np.concatenate([bp(weiss(.05),600,2600)*np.linspace(0,1,n_(.05))**2*.05,y]);schreibe(f'st_sprung_{g}{i+1}',mono(hall(z,.06,.3,3500))[:n_(.32)],.6,.4)
        for i in range(2):
            saat(640+i+(50 if g=='f' else 0));q=b*u(.95,1.05)
            y=stimme(.62,[(0,142*q),(.08,150*q),(.62,74*q)],[(0,A[g]),(.25,E[g]),(.62,U[g])],.30,.015,.30,.4);z=np.concatenate([y,bp(weiss(.35),400,2200)*glocke(.35,.10,.09)*.06*np.max(np.abs(y))]);schreibe(f'st_ko_{g}{i+1}',mono(hall(z,.08,.4,3500))[:n_(1.1)],.75,.4)
            y=stimme(.40,[(0,205*q),(.07,272*q),(.28,255*q),(.40,180*q)],[(0,E[g]),(.10,A[g]),(.40,A[g])],.22,.012,.12,.75);schreibe(f'st_schreck_{g}{i+1}',mono(hall(y,.10,.5,3800))[:n_(.7)],.8,.4)
# ---------------------------------------------------------------- Umgebung (Stereoschleifen)
def donner():
    for i in range(3):
        saat(300+i);d=7.0;t=zeit(d);r=np.random.default_rng(40+i);e=np.zeros(len(t))
        for k in range(11):
            m=r.uniform(0,3.4)*(k/10)**.8;e+=r.uniform(.35,1.0)*np.where(t>m,np.minimum((t-m)/.03,1)*np.exp(-(t-m)/r.uniform(.35,1.1)),0)
        x=(tp(farbig(d,1.7),170)*1.0+bp(farbig(d,1.0),90,420)*.30)*e
        kn=bp(weiss(.9),500,5200)*ab(.9,.10+.05*i)*(.55,.30,.12)[i];x=dazu(x,kn,0.02)
        schreibe('donner%d'%(i+1),raus(hall(weich(norm(x,.9),1.6),.30,3.2,1800),0,.8),.85,.35)
def umgebung():
    saat(700);L=26.0;F=3.0;D=L+F;t=zeit(D);b=[];y=np.zeros((n_(D),2))
    baender=((70,260,1.0,.9),(260,800,1.25,.8),(800,2200,1.7,.55),(2200,6500,2.4,.32));R_=[[bp(farbig(D,.9),lo,hi) for lo,hi,_,_ in baender] for _ in range(2)];h=np.zeros((len(t),2))
    m=.8
    while m<D:
        s=u(.55,1.0);an=u(1.4,2.4);ab_=u(2.2,3.6);pan=u(.25,.75);e=np.where(t<m,np.exp(-.5*((t-m)/an*1.7)**2),np.exp(-np.maximum(t-m,0)/ab_*1.5))*s;h[:,0]+=e*(1.2-pan);h[:,1]+=e*(.2+pan);m+=u(3.0,5.6)
    for c in range(2):
        e=.10+h[:,c]
        for k,(lo,hi,ex,st) in enumerate(baender):y[:,c]+=R_[c][k]*st*np.minimum(e,1.4)**ex
    schreibe('umg_meer',schleife(y,F),.8,.4)
    saat(710);L=22.0;D=L+F;y=np.zeros((n_(D),2));t=zeit(D);boe=np.clip(1+.55*farbig(D,2.4),.15,2.2);boe=tp(boe,.8)
    for c in range(2):
        y[:,c]=bp(farbig(D,1.1),90,420)*boe*.9+bp(farbig(D,.8),420,1300)*boe**1.8*.30
        for f0,s in ((430,.55),(690,.30)):
            fr=f0*(1+.18*np.interp(t,np.linspace(0,D,14),R().standard_normal(14)));tr=tp(weiss(D),14)*8;y[:,c]+=np.sin(lauf(fr)+c)*tr*boe**2.2*s*.16
    schreibe('umg_wind',schleife(y,F),.75,.4)
    saat(720);L=9.0;F=1.0;D=L+F;y=np.zeros((n_(D),2))
    for c in range(2):
        y[:,c]=bp(farbig(D,.7),500,9500)*.20+tp(farbig(D,1.4),300)*.05
        for f,tau,za,s in ((900,.0045,70,.55),(1700,.0030,160,.40),(3000,.0020,320,.30),(5200,.0013,520,.22)):
            p=np.zeros(n_(D));k=R().integers(0,len(p),int(za*D));p[k]=R().uniform(.2,1,len(k))**3;tt=zeit(.03);y[:,c]+=sg.fftconvolve(p,np.sin(2*np.pi*f*tt)*np.exp(-tt/tau),'full')[:len(p)]*s
    schreibe('umg_regen',schleife(y,F),.7,.4)
    saat(730);L=26.0;F=3.0;D=L+F;t=zeit(D);y=np.zeros((n_(D),2))
    for c in range(2):y[:,c]=tp(farbig(D,1.7),260)*.50+bp(farbig(D,1.0),260,900)*.05
    for _ in range(4):
        m=u(2,D-2);b=u(1.3,2.4);x=bp(farbig(D,1.0),130,1000)*glocke(D,m,b);p=u(.2,.8);w=np.clip((t-m)/(b*2)*(1 if u(0,1)<.5 else -1)*.5+.5,.05,.95);y[:,0]+=x*w*.30;y[:,1]+=x*(1-w)*.30
    mu=np.zeros(n_(D))
    for _ in range(95):
        d=u(.09,.24);f=u(105,235);x=sg.sawtooth(lauf(np.linspace(f,f*u(.85,1.15),n_(d))));z=np.zeros(n_(d));f1=u(380,700)
        for fr,bw in ((f1,90),(u(900,1900),140),(2500,250)):z+=bp(x,fr-bw,fr+bw)
        dazu(mu,z*glocke(d,d/2,d/5),u(0,D-.3),u(.3,1))
    mu=hall(tp(mu,1700),1.2,1.1,1800,.03)[:n_(D)];y+=mu*.030
    for _ in range(5):q=moden(.25,[(u(2200,3400),.05,.5),(u(3600,5600),.03,.3)]);q=hall(q,.8,.9,4000);a=n_(u(.5,D-2));e=min(len(y),a+len(q));y[a:e]+=q[:e-a]*.030
    schreibe('umg_stadt',schleife(y,F),.7,.4)
    saat(740);D=L+F;t=zeit(D);y=np.zeros((n_(D),2))
    for c in range(2):y[:,c]=tp(farbig(D,1.8),180)*.35+bp(farbig(D,1.1),180,700)*.06;y[:,c]+=.05*np.sin(2*np.pi*55*t+c)*(1+.3*np.sin(2*np.pi*.21*t))+.03*np.sin(2*np.pi*82.5*t)
    for _ in range(34):
        q=np.zeros(n_(.7));x=bp(farbig(.7,.9),200,1500)*glocke(.7,.25,.10)*.20;q+=x;blasen(q,int(u(5,12)),.08,.5,260,900,.10);p=u(.15,.85);a=u(0,D-1);dazu(y[:,0],q,a,.55*p);dazu(y[:,1],q,a,.55*(1-p))
    for _ in range(4):
        g=u(.6,1.0);q=moden(1.2,[(310*g,.25,.6),(742*g,.32,.6),(1210*g,.22,.4),(1930*g,.13,.25)]);dazu(q,bp(weiss(.03),900,4000)*ab(.03,.004),0,.6);q=hall(tp(q,2600),1.0,1.9,2200,.05);a=n_(u(1,D-4));e=min(len(y),a+len(q));y[a:e]+=q[:e-a]*u(.04,.08)
    for _ in range(5):
        d=u(.6,1.3);f=zug(d,[(0,u(26,38)),(d,u(40,58))]);x=sg.sawtooth(lauf(f*(1+.05*farbig(d,1.5))));z=sum(bp(x,fr-60,fr+60) for fr in (480,830,1290));p=u(.2,.8);a=u(0,D-2);z=z*glocke(d,d/2,d/5);dazu(y[:,0],z,a,.10*p);dazu(y[:,1],z,a,.10*(1-p))
    schreibe('umg_hafen',schleife(y,F),.7,.4)
    saat(750);L=30.0;F=1.0;D=L+F;y=np.zeros((n_(D),2))
    def zwi(teile):
        q=np.zeros(n_(sum(p[0]+p[3] for p in teile)+.1));a=0.0
        for d,f0,f1,pa in teile:
            f=np.linspace(f0,f1,n_(d));f=f*(1+.01*np.sin(2*np.pi*42*zeit(d)));dazu(q,(np.sin(lauf(f))+.12*np.sin(2*lauf(f)))*glocke(d,d*.45,d*.20),a,1);a+=d+pa
        return q
    lieder=[lambda:zwi([(.09,4300,5200,.05),(.16,3700,3500,.07)]*int(u(3,6))),lambda:zwi([(.05,u(3000,3400),u(3600,4200),.04)]*int(u(8,14))+[(.28,4200,2900,.0)]),lambda:zwi([(u(.06,.16),u(2300,3300),u(2200,3500),u(.03,.12)) for _ in range(int(u(5,9)))]),lambda:zwi([(.035,5600,6400,.030)]*int(u(10,20)))]
    for _ in range(22):q=hall(lieder[int(u(0,4))](),.35,1.0,6000,.02);p=u(.1,.9);a=n_(u(0,D-3));e=min(len(y),a+len(q));s=u(.08,.45);y[a:e,0]+=q[:e-a,0]*s*p;y[a:e,1]+=q[:e-a,1]*s*(1-p)
    for c in range(2):y[:,c]+=bp(farbig(D,.8),700,5000)*.006
    schreibe('umg_voegel',schleife(y,F),.7,.4)
# ---------------------------------------------------------------- Stimmen der Tiere, Klingel, Fluegel
def rufe(d,f,h,formanten,rau=.0,zug_=1.0):
    """Tierstimme: gepulster Ton (Saegezahn) durch wandernde Formanten"""
    t=zeit(d);f=np.asarray(f)*(1+rau*bp(weiss(d),8,60)*.6);x=sg.sawtooth(lauf(f))+rau*2.0*weiss(d);y=np.zeros(len(t))
    for fr,b,a in formanten:y+=a*bp(x,max(fr-b,60),fr+b)
    return weich(y*h*zug_,1.6)
def tierrufe():
    for i in range(3):
        saat(800+i);g=u(.92,1.12);d=.20;f=zug(d,[(0,330*g),(.03,560*g),(.09,430*g),(d,210*g)]);y=np.zeros(n_(.75 if i==1 else .32));e=rufe(d,f,ab(d,.075,.006),[(650*g,260,1.0),(1250*g,380,.8),(2600,700,.35)],.35);dazu(y,e,0)
        if i==1:dazu(y,e,.36,.9)
        dazu(y,bp(weiss(.03),900,5000)*ab(.03,.008),0,.15);schreibe(f't_hund{i+1}',raus(mono(hall(y,.12,.5,4000))),.85,.35)
    for i in range(3):
        saat(810+i);g=u(.9,1.12);d=u(.7,1.05);t=zeit(d);f=zug(d,[(0,250*g),(.12,300*g),(d*.8,275*g),(d,230*g)])*(1+.05*np.sin(2*np.pi*7.5*t));h=np.minimum(t/.07,1)*np.clip((d-t)/.16,0,1)*(.62+.38*np.sin(2*np.pi*7.5*t+.8));schreibe(f't_schaf{i+1}',raus(rufe(d,f,h,[(720*g,160,1.0),(1650*g,260,.55),(2700,400,.2)],.10)),.75,.35)
    for i in range(2):
        saat(820+i);g=u(1.2,1.4);d=u(.55,.8);t=zeit(d);f=zug(d,[(0,300*g),(.10,370*g),(d,300*g)])*(1+.07*np.sin(2*np.pi*9.5*t));h=np.minimum(t/.05,1)*np.clip((d-t)/.12,0,1)*(.55+.45*np.sin(2*np.pi*9.5*t));schreibe(f't_ziege{i+1}',raus(rufe(d,f,h,[(900*g,220,1.0),(2000,330,.5)],.10)),.75,.35)
    for i in range(2):
        saat(830+i);g=u(.92,1.08);d=u(1.7,2.3);t=zeit(d);f=zug(d,[(0,95*g),(.35,128*g),(d*.55,142*g),(d,104*g)]);h=np.minimum(t/.30,1)**1.4*np.clip((d-t)/.5,0,1);x=rufe(d,f,h,[(330,120,1.0),(620,140,.6),(1500,260,.15)],.06);schreibe(f't_kuh{i+1}',raus(tp(x,2200)),.85,.35)
    for i in range(2):
        saat(840+i);d=1.15;t=zeit(d);h=(.35+.65*np.abs(np.sin(2*np.pi*11*t)))*glocke(d,.42,.24);y=bp(weiss(d),250,2600)*h+.7*np.sin(lauf(zug(d,[(0,120),(d,80)])))*h*np.abs(np.sin(2*np.pi*22*t));schreibe(f't_pferd{i+1}',raus(y,.02),.75,.35)
    for i in range(3):
        saat(850+i);y=np.zeros(n_(1.1));a=.0
        for k in range(int(u(2,5))):
            g=u(.92,1.08);d=.13;f=zug(d,[(0,420*g),(.03,520*g),(d,390*g)]);dazu(y,rufe(d,f,ab(d,.07,.010),[(1150*g,300,1.0),(2300,420,.7),(3300,500,.2)],.30),a,u(.7,1));a+=u(.18,.27)
        schreibe(f't_ente{i+1}',raus(y),.8,.35)
    for i in range(3):
        saat(860+i);y=np.zeros(n_(1.3));a=0.0
        for k in range(int(u(3,6))):
            g=u(.9,1.1);l=k==2 and i==1;d=.34 if l else u(.06,.10);f=zug(d,[(0,520*g),(d*.3,(900 if l else 640)*g),(d,(620 if l else 470)*g)]);dazu(y,rufe(d,f,glocke(d,d*.4,d*.25),[(900*g,250,1.0),(2100,400,.6)],.22),a,u(.5,1));a+=d+u(.07,.18)
        schreibe(f't_huhn{i+1}',raus(y),.7,.35)
    saat(870);y=np.zeros(n_(2.0));a=0.0
    for d,f0,f1 in ((.16,500,640),(.13,720,760),(.30,830,900),(.75,980,560)):f=zug(d,[(0,f0),(d*.4,f1),(d,f1*.86)]);dazu(y,rufe(d,f,np.minimum(zeit(d)/.02,1)*np.clip((d-zeit(d))/.05,0,1),[(1050,300,1.0),(2200,420,.7),(3400,600,.3)],.12),a);a+=d+.025
    schreibe('t_hahn',raus(mono(hall(y,.18,.8,4500))),.8,.35)
    for i in range(2):
        saat(880+i);y=np.zeros(n_(1.4));a=.02
        for d,f0,f1 in ((.28,330,360),(.42,390,350),(.30,350,320)):f=zug(d,[(0,f0),(d*.4,f1),(d,f0*.95)])*(1+.02*np.sin(2*np.pi*26*zeit(d)));dazu(y,np.sin(lauf(f))*glocke(d,d*.45,d*.22)*(.7+.3*np.sin(2*np.pi*26*zeit(d))),a);a+=d+.07
        schreibe(f't_taube{i+1}',raus(tp(y,1200)),.6,.35)
    for i in range(2):
        saat(890+i);d=1.5;y=np.zeros(n_(d));
        for v in range(7):
            a=u(0,.25);p=u(.055,.080)
            for k in range(int(u(9,16))):dazu(y,bp(weiss(.05),300,2600)*glocke(.05,.02,.010),a,u(.4,1)*np.exp(-a*1.7));a+=p*(1+.02*k)
        schreibe(f'flattern{i+1}',raus(y,.01,.2),.75,.35)
    saat(895);y=np.zeros(n_(1.0))
    for a in (0,.115):dazu(y,moden(.8,[(2480,.22,1.0),(2496,.20,.7),(5210,.10,.45),(6920,.06,.3),(9100,.03,.15)]),a,1 if a==0 else .8)
    schreibe('klingel',raus(y),.7,.35)
def spielzeug():
    # Klopfen an einer Holztuer, Wuerfel im Lederbecher, ein Klavier, das einen Stoss bekommt
    saat(910);y=np.zeros(n_(.9))
    for a,s in ((.02,.85),(.20,1.0),(.39,.9)):dazu(y,moden(.22,[(172,.045,1.0),(318,.035,.75),(545,.022,.5),(910,.014,.3),(1650,.007,.2)]),a,s);dazu(y,bp(weiss(.05),500,3200)*ab(.05,.008,.001),a,.35*s)
    schreibe('klopfen',raus(y),.8,.4)
    saat(911);y=np.zeros(n_(1.3))
    for i in range(26):a=.03+i*.030+u(0,.018);dazu(y,moden(.05,[(u(1500,2600),.007,1.0),(u(3300,4700),.005,.6),(420,.012,.5)]),a,u(.35,1.0)*(1-.3*i/26))
    for a in (.93,.99,1.03):dazu(y,moden(.08,[(u(700,1000),.012,1.0),(u(1900,2600),.007,.6)]),a,1.0)
    schreibe('wuerfel',raus(y),.75,.4)
    for i,akk in enumerate(((98.0,138.6,146.8,233.1,277.2),(82.4,116.5,123.5,174.6,247.0,370.0))):
        saat(912+i);d=2.6;y=np.zeros(n_(d));y+=0
        for f in akk:
            f*=2**(u(-28,28)/1200);dazu(y,moden(d-.05,[(f*k*np.sqrt(1+.0006*k*k),1.5/(1+.35*k),1.0/k**1.25) for k in range(1,9)]),u(0,.02),.35)
        dazu(y,bp(weiss(.12),90,900)*ab(.12,.03,.001),0,.7);schreibe(f'klavier{i+1}',raus(y,.001,.4),.8,.45)
# ---------------------------------------------------------------- CC0-Klaenge von Kenney (kenney.nl)
def kenney():
    k=SP+'kinterface/addons/kenney_interface_sounds/';liste={'m_wahl':'select_006.wav','m_ok':'confirmation_001.wav','m_zurueck':'back_001.wav','m_auf':'open_001.wav','klick':'switch_002.wav','nehmen1':'drop_002.wav','nehmen2':'drop_003.wav'}
    for z,q in liste.items():
        x,r=sf.read(k+q);x=mono(x);x=sg.resample_poly(x,SR,r) if r!=SR else x;schreibe(z,raus(x),.7,.4)
    x,r=sf.read(SP+'kracing/audio/skid.ogg');x=mono(x);x=sg.resample_poly(x,SR,r);schreibe('reifen',schleife(x,.35),.8,.45)
if __name__=='__main__':
    was=sys.argv[1:] or ['schritte','kampf','alltag','fahrzeuge','tiere','stimmen','umgebung','donner','tierrufe','kenney']
    for w in was:globals()[w]()
