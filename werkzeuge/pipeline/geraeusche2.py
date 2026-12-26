#!/usr/bin/env python3
"""Zweite Klangsammlung: Orte (Markt, Wald, Nacht, Cafe, Brandung), Gerede, Glocken, Alltag und wuchtigere Kaempfe."""
import sys,os
sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from klang import *
import klang
from geraeusche import stimme,blasen,u,R,rufe
def ein(y,q,a,s,p=.5):
    q=np.asarray(q);w=n_(a);e=min(len(y),w+len(q))
    if q.ndim==1:y[w:e,0]+=q[:e-w]*s*(1-p)*1.4;y[w:e,1]+=q[:e-w]*s*p*1.4
    else:y[w:e,0]+=q[:e-w,0]*s*(1-p)*1.4;y[w:e,1]+=q[:e-w,1]*s*p*1.4
VOK=[(690,1180,2450,3400),(420,960,2350,3300),(560,1420,2480,3450),(480,880,2400,3350),(330,2050,2700,3500),(610,1650,2500,3500)]
def satz(f0,silben,tempo=1.0,frage=False,fak=1.0):
    """Gemurmel ohne Worte: Silben mit wechselnden Vokalen, Satzmelodie faellt (oder steigt bei Fragen)"""
    y=np.zeros(n_(silben*.26/tempo+.4));a=.0;V=[tuple(x*fak for x in v) for v in VOK]
    for i in range(silben):
        d=u(.09,.19)/tempo*(1.5 if i==silben-1 else 1);t=i/max(silben-1,1);b=f0*(1.12-.26*t+(.42*max(0,t-.75)*4*.25 if frage else 0))*u(.94,1.08);v,w=V[int(u(0,6))],V[int(u(0,6))]
        q=stimme(d,[(0,b*.96),(d*.4,b*1.05),(d,b*.93)],[(0,v),(d*.55,v),(d,w)],.16,.018,.035,.4);dazu(y,q/np.max(np.abs(q)+1e-9),a,u(.55,1.0))
        if u(0,1)<.45:k=bp(weiss(.05),u(1200,3000),u(4500,8500))*glocke(.05,.022,.010);dazu(y,k,max(0,a-.03),.10)
        a+=d+u(-.015,.03)+(.12 if u(0,1)<.08 else 0)
    return y[:n_(a+.1)]
def gerede():
    for g,f0,fak in (('m',118,1.0),('f',205,1.17)):
        for i in range(6):saat(1000+i+(20 if g=='f' else 0));y=satz(f0*u(.9,1.15),int(u(5,11)),u(.95,1.2),i%3==2,fak);schreibe(f'st_rede_{g}{i+1}',tp(raus(y,0,.03),5200),.6,.35)
        for i in range(2):
            saat(1040+i+(20 if g=='f' else 0));y=np.zeros(n_(1.3));a=0
            for k in range(int(u(4,7))):q=stimme(.12,[(0,f0*1.5*(1-.05*k)),(.12,f0*1.25*(1-.05*k))],[(0,tuple(x*fak for x in VOK[0])),(.12,tuple(x*fak for x in VOK[2]))],.45,.012,.05,.4);dazu(y,q/np.max(np.abs(q)),a,.9-.1*k);a+=u(.14,.18)
            schreibe(f'st_lachen_{g}{i+1}',mono(hall(tp(y,5000),.06,.4,3500)),.65,.35)
        for i in range(3):
            saat(1060+i+(20 if g=='f' else 0));q=u(.95,1.08);y=stimme(u(.16,.24),[(0,f0*1.35*q),(.05,f0*1.6*q),(.24,f0*1.05*q)],[(0,tuple(x*fak for x in VOK[1])),(.10,tuple(x*fak for x in VOK[0])),(.24,tuple(x*fak for x in VOK[3]))],.35,.008,.06,.7);schreibe(f'st_hieb_{g}{i+1}',mono(hall(y,.06,.3,3500))[:n_(.4)],.75,.4)
        saat(1090+(20 if g=='f' else 0));y=np.zeros(n_(.8))
        for a in (.0,.28):q=bp(weiss(.2),500,3200)*glocke(.2,.05,.03)+.5*stimme(.2,[(0,f0*1.2),(.2,f0*.9)],[(0,VOK[0]),(.2,VOK[1])],.6,.01,.08,.3)/3;dazu(y,q,a,1)
        schreibe(f'st_husten_{g}',raus(y),.6,.35)
def grille(d,f):t=zeit(d);p=(t*u(14,17))%1;return np.sin(2*np.pi*f*t)*np.where(p<.42,np.sin(np.pi*p/.42)**2,0)*(.6+.4*np.sin(2*np.pi*u(.3,.7)*t+u(0,6)))
def orte():
    L=26.0;F=1.2;D=L+F
    # Markt: viele Stimmen, Rufe, Kisten, Schritte
    saat(1100);y=np.zeros((n_(D),2))
    for c in range(2):y[:,c]=tp(farbig(D,1.6),300)*.16+bp(farbig(D,1.0),300,1400)*.04
    m=np.zeros((n_(D),2))
    for i in range(70):w=u(0,1)<.5;q=satz((205 if w else 118)*u(.85,1.2),int(u(4,12)),u(.95,1.25),u(0,1)<.3,1.17 if w else 1.0);ein(m,tp(q,u(1500,3200)),u(0,D-3.5),u(.05,.26),u(.05,.95))
    for i in range(5):w=u(0,1)<.5;q=satz((290 if w else 175)*u(.95,1.1),int(u(3,6)),.8,False,1.17 if w else 1.0);ein(m,bp(q,350,3000),u(0,D-3),.34,u(.1,.9))
    y+=hall(m,.55,1.3,2600,.02)[:n_(D)]*.55
    for i in range(16):q=moden(.25,[(u(180,420),.03,.8),(u(600,1100),.02,.5)])+.3*bp(weiss(.25),700,3500)*ab(.25,.01);ein(y,tp(q,2600),u(0,D-1),u(.03,.09),u(.1,.9))
    schreibe('umg_markt',schleife(y,F),.7,.4)
    # Cafe und Kneipe: Murmeln, Geschirr
    saat(1110);y=np.zeros((n_(D),2));m=np.zeros((n_(D),2))
    for c in range(2):y[:,c]=tp(farbig(D,1.7),240)*.08
    for i in range(44):w=u(0,1)<.5;q=satz((200 if w else 115)*u(.85,1.15),int(u(5,13)),u(.95,1.2),u(0,1)<.3,1.17 if w else 1.0);ein(m,tp(q,u(1300,2600)),u(0,D-3.5),u(.07,.26),u(.1,.9))
    y+=hall(m,.35,.7,2400,.01)[:n_(D)]*.6
    for i in range(26):g=u(.85,1.25);q=moden(.5,[(2350*g,.07,.5),(3920*g,.05,.4),(6100*g,.03,.2),(1240*g,.03,.2)]);ein(y,hall(q,.2,.5,5000)[:n_(.8)],u(0,D-1.2),u(.02,.08),u(.1,.9))
    for i in range(7):q=moden(.3,[(160,.03,1),(310,.03,.6),(520,.02,.3)]);ein(y,q,u(0,D-1),u(.05,.12),u(.1,.9))
    schreibe('umg_gastraum',schleife(y,F),.7,.4)
    # Nacht: Grillen, ferner Wind, selten ein Kauz
    saat(1120);y=np.zeros((n_(D),2))
    for c in range(2):y[:,c]=tp(farbig(D,1.5),220)*.10
    for i in range(6):ein(y,grille(D,u(3900,5000)),0,u(.012,.045),u(.05,.95))
    for i in range(18):d=u(.8,2.5);ein(y,grille(d,u(5200,6400))*glocke(d,d/2,d/4),u(0,D-3),u(.01,.04),u(.05,.95))
    schreibe('umg_nacht',schleife(y,F),.55,.4)
    # Wald: Blaetterrauschen, Specht, Kuckuck in der Ferne
    saat(1130);y=np.zeros((n_(D),2));t=zeit(D)
    for c in range(2):
        b=.55+.45*np.sin(2*np.pi*(2/L)*t+c*.8)*np.sin(2*np.pi*(5/L)*t+1);y[:,c]=bp(farbig(D,.9),500,5200)*.10*b+tp(farbig(D,1.6),300)*.10
    for w in (4.0,17.5):
        q=np.zeros(n_(.9))
        for k in range(12):dazu(q,moden(.05,[(980,.008,1),(1720,.006,.5)]),k*.055,.5+.5*np.sin(np.pi*k/11))
        ein(y,hall(q,.8,1.8,2600,.03),w,.16,.2)
    for w in (9.0,10.4,11.8):
        q=np.concatenate([np.sin(lauf(np.full(n_(.22),690)))*glocke(.22,.11,.05),np.zeros(n_(.10)),np.sin(lauf(np.full(n_(.32),545)))*glocke(.32,.15,.07)]);ein(y,hall(q,.9,2.0,1800,.05),w,.12,.8)
    schreibe('umg_wald',schleife(y,F),.65,.4)
    # Brandung am Strand: einzelne Wellen rollen an und laufen aus
    saat(1140);y=np.zeros((n_(D),2))
    for i in range(6):
        d=u(6.5,8.5);t=zeit(d);h=np.interp(t,[0,d*.35,d*.42,d*.6,d],[0,.35,1,.45,0])**1.4;p=u(.25,.75)
        for lo,hi,s in ((60,300,.8),(300,1400,.5),(1400,6500,.30)):q=bp(farbig(d,.9),lo,hi)*h**(1.0 if lo<300 else 1.5);ein(y,q,(i*L/6+u(-.4,.4))%max(L-d,1) if i else 0,s*.5,p)
    schreibe('umg_brandung',schleife(y,F),.8,.4)
    # Regen auf dem Dach
    saat(1150);y=np.zeros((n_(D),2))
    for c in range(2):y[:,c]=bp(farbig(D,.7),180,2400)*.12
    for i in range(900):q=moden(.05,[(u(300,900),.008,1),(u(900,1800),.005,.5)]);ein(y,q,u(0,D-.1),u(.01,.05),u(0,1))
    schreibe('umg_dach',schleife(y,F),.55,.35)
    # Werft: Haemmern, Schleifen
    saat(1160);y=np.zeros((n_(D),2))
    for c in range(2):y[:,c]=tp(farbig(D,1.7),200)*.14
    for w in (1.5,9.0,16.0,21.0):
        g=u(.8,1.2);p=u(.1,.9)
        for k in range(int(u(4,8))):q=moden(.5,[(720*g,.09,.7),(1390*g,.07,.6),(2480*g,.05,.4),(3900*g,.03,.2)])+.4*bp(weiss(.5),900,5000)*ab(.5,.005);ein(y,hall(q,.5,1.2,3200)[:n_(1.4)],w+k*u(.46,.52),u(.10,.18),p)
    for w in (5.0,13.0):d=2.4;q=bp(weiss(d),1800,6000)*glocke(d,1.2,.5)*(.7+.3*np.sin(2*np.pi*37*zeit(d)));ein(y,hall(q,.5,1.2,3200)[:n_(d+.8)],w,.05,u(.2,.8))
    schreibe('umg_werft',schleife(y,F),.65,.4)
def glocken_():
    for i,(f,n) in enumerate(((196,'kirche'),(311,'kirche_klein'))):
        saat(1200+i);y=moden(6.5,[(f*.5,3.2,.7),(f,2.4,1),(f*1.19,1.6,.55),(f*1.5,1.2,.4),(f*2.0,1.4,.6),(f*2.52,.8,.3),(f*3.01,.6,.25),(f*4.1,.35,.18),(f*5.4,.2,.1)])+.25*bp(weiss(6.5),600,3000)*ab(6.5,.02);schreibe('glocke_'+n,raus(mono(hall(y,.35,2.6,3000,.04))[:n_(7.5)],0,1.5),.85,.35)
    saat(1210);y=np.zeros(n_(1.4))
    for a,g in ((0,1.0),(.16,1.26)):dazu(y,moden(1.2,[(2093*g,.35,.6),(4210*g,.2,.35),(6630*g,.1,.2)]),a,1)
    schreibe('ladenglocke',raus(y,0,.4),.55,.35)
    for i in range(3):
        saat(1220+i);y=np.zeros(n_(1.6));a=0
        for k in range(int(u(3,7))):dazu(y,moden(.35,[(u(1900,2300),.05,.6),(u(3500,4300),.035,.5),(u(5600,6900),.02,.25)]),a,u(.4,1));a+=u(.10,.30)
        schreibe(f'takel{i+1}',raus(tp(y,7000),0,.3),.5,.35)
    saat(1230);d=3.2;t=zeit(d);f=zug(d,[(0,150),(.3,156),(2.6,155),(3.2,140)]);y=sum(np.sin(k*lauf(f)+k)/k**.8 for k in range(1,14))*np.minimum(t/.2,1)*np.minimum((d-t)/.4,1);schreibe('schiffshorn',mono(hall(tp(y,1500),.5,2.8,1600,.06)),.8,.35)
    for i in range(2):
        saat(1240+i);y=np.zeros(n_(2.6));g=u(.92,1.08)
        for a,d,f in ((0,.5,430),(.95,.16,440),(1.15,1.1,425)):t=zeit(d);dazu(y,np.sin(lauf(f*g*(1+.02*np.sin(2*np.pi*(9 if d>1 else 3)*t))))*glocke(d,d*.45,d*.22),a,1)
        schreibe(f't_eule{i+1}',mono(hall(y,.6,2.0,1500,.05)),.55,.35)
def alltag2():
    for i in range(3):
        saat(1300+i);d=u(2.6,3.4);t=zeit(d);b=np.exp(-.5*((t-d*.5)/(d*.14))**2);f=80*(1-.10*np.tanh((t-d*.5)*4));y=(bp(farbig(d,.7),160,2600)*.7+sum(np.sin(k*lauf(f))/k for k in range(1,9))*.35)*b;schreibe(f'vorbei{i+1}',raus(tp(y,3200),.1,.2),.6,.35)
    saat(1310);y=np.zeros(n_(1.7))
    for k in range(5):dazu(y,(sg.sawtooth(lauf(np.full(n_(.16),68+4*k)))*.4+bp(weiss(.16),300,1500)*.4)*glocke(.16,.08,.04),k*.15,.8)
    d=.85;f=zug(d,[(0,60),(.2,105),(d,52)]);dazu(y,weich(sum(np.sin(k*lauf(f))/k for k in range(1,16))*ab(d,.5,.05),1.5)*.5,.78,1);schreibe('anlasser',raus(tp(y,3000),0,.15),.75,.35)
    saat(1320);d=.7;y=bp(weiss(d),400,6000)*.5*(.5+.5*np.sin(2*np.pi*zug(d,[(0,5),(d,24)])*zeit(d)))+np.sin(lauf(zug(d,[(0,2600),(.3,700),(d,1800)])))*.15;schreibe('radiosuche',raus(y*np.minimum((d-zeit(d))/.1,1),.02,.05),.4,.35)
    saat(1330);y=np.zeros(n_(.9))
    for k in range(9):dazu(y,moden(.12,[(u(3200,5200),.02,.5),(u(6000,8500),.012,.4)]),k*.07+u(0,.03),u(.4,1))
    schreibe('schluessel',raus(y),.5,.35)
    saat(1340);y=np.zeros(n_(1.0));dazu(y,bp(weiss(.4),900,5500)*glocke(.4,.2,.09),0,.35);dazu(y,moden(.3,[(210,.05,1),(430,.04,.5)]),.45,.6);dazu(y,bp(weiss(.3),1200,6000)*glocke(.3,.1,.05),.55,.25);schreibe('rucksack',raus(y),.6,.35)
    for i in range(2):
        saat(1350+i);y=np.zeros(n_(1.3))
        for k in range(4):dazu(y,bp(weiss(.16),700,4500)*glocke(.16,.06,.03)*(1+.5*np.sin(2*np.pi*55*zeit(.16))),k*.27,.7)
        schreibe(f'essen{i+1}',raus(tp(y,4200)),.5,.35)
    saat(1360);d=2.6;y=np.zeros(n_(d+1));
    for k in range(60):dazu(y,bp(weiss(.05),900,5500)*ab(.05,.012,.001),u(.05,d),u(.15,.6)*np.exp(-.5*((k%60)/40)**2))
    schreibe('applaus',mono(hall(y*zug(d+1,[(0,0),(.5,1),(2.2,.8),(3.2,0),(3.6,0)]),.3,.9,4500))[:n_(3.6)],.6,.35)
    saat(1370);y=np.zeros(n_(2.0))
    for k,f in enumerate((523,659,784,1047)):dazu(y,moden(1.5,[(f,.6,1),(f*2,.35,.35),(f*3,.2,.12)]),k*.11,.6)
    schreibe('stufe',mono(hall(y,.35,1.6,5000)),.6,.4)
    saat(1380);y=np.zeros(n_(.5));dazu(y,moden(.4,[(1318,.12,1),(2637,.08,.4)]),0,.7);dazu(y,moden(.4,[(1760,.14,1),(3520,.08,.4)]),.09,.7);schreibe('geld',raus(y,0,.1),.5,.35)
    saat(1390);d=4.0;t=zeit(d);y=bp(farbig(d,.6),900,6500)*.5+bp(farbig(d,1.2),120,600)*.12;schreibe('dusche',raus(y*np.minimum(t/.3,1),0,.6),.45,.35)
    saat(1395);y=np.zeros(n_(.5));dazu(y,bp(weiss(.06),1500,7000)*ab(.06,.008,.001),0,.6);dazu(y,moden(.2,[(900,.02,.5),(1700,.012,.4)]),.02,.6);schreibe('schalter',raus(y[:n_(.2)]),.5,.35)
def wucht():
    for i in range(4):
        saat(1400+i);y=np.zeros(n_(.6));dazu(y,np.sin(lauf(u(48,58)+120*np.exp(-zeit(.4)/.02)))*ab(.4,.085,.0008),0,1.4);dazu(y,bp(weiss(.2),250,1900)*ab(.2,.022,.0006),0,1.1);dazu(y,bp(weiss(.1),1800,7000)*ab(.1,.006,.0004),.001,.7);dazu(y,tp(weiss(.3),260)*ab(.3,.07,.002),.012,.7);schreibe(f'wucht{i+1}',raus(mono(hall(weich(y,2.6),.10,.35,2600))[:n_(.6)]),.95,.4)
    for i in range(3):
        saat(1420+i);y=np.zeros(n_(.35));dazu(y,moden(.2,[(u(260,330),.022,1),(u(480,640),.018,.6)]),0,.8);dazu(y,bp(weiss(.12),600,3200)*ab(.12,.012,.0005),0,.8);schreibe(f'block{i+1}',raus(weich(y,1.8)),.8,.35)
    for i in range(3):
        saat(1430+i);y=np.zeros(n_(1.0));dazu(y,np.sin(lauf(52+60*np.exp(-zeit(.35)/.03)))*ab(.35,.09,.002),0,1.2);dazu(y,tp(weiss(.4),700)*ab(.4,.06,.003),0,.9);dazu(y,tp(weiss(.4),500)*ab(.4,.05,.004),u(.13,.20),.7);dazu(y,bp(farbig(.5,.8),500,3200)*glocke(.5,.22,.09),.05,.10);schreibe(f'koerperfall{i+1}',raus(y),.85,.4)
    for i in range(2):
        saat(1440+i);y=np.zeros(n_(1.3))
        for k in range(9):dazu(y,moden(.3,[(u(170,520),.035,1),(u(600,1500),.02,.6)])+.6*bp(weiss(.3),500,4500)*ab(.3,.012),.0 if k<2 else u(.03,.6),u(.3,1)*(1 if k<2 else .5))
        schreibe(f'holzbruch{i+1}',raus(weich(y,1.6),0,.2),.9,.4)
        saat(1450+i);y=np.zeros(n_(1.4));dazu(y,hp(weiss(.2),2500)*ab(.2,.02,.0004),0,.8)
        for k in range(38):f=u(2400,7800);dazu(y,moden(.4,[(f,u(.02,.09),1),(f*1.47,.03,.4)]),abs(R().normal(.05,.20)),u(.05,.35))
        schreibe(f'glasbruch{i+1}',raus(y,0,.2),.8,.4)
    saat(1460);y=np.zeros(n_(1.6));dazu(y,np.sin(lauf(zug(1.6,[(0,140),(.3,52),(1.6,38)])))*ab(1.6,.5,.004),0,1.2);dazu(y,bp(weiss(1.0),120,900)*glocke(1.0,.10,.09),0,.6);schreibe('zeitlupe',raus(tp(y,900),0,.4),.8,.35)
    saat(1470);y=np.zeros(n_(1.2))
    for a in (.0,.34):dazu(y,np.sin(lauf(46+30*np.exp(-zeit(.3)/.03)))*ab(.3,.06,.004),a,1 if a==0 else .7)
    schreibe('herz',raus(tp(y,300)),.9,.35)
if __name__=='__main__':
    for w in sys.argv[1:] or ['gerede','orte','glocken_','alltag2','wucht']:globals()[w]()
