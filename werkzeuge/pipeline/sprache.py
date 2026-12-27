#!/usr/bin/env python3
"""Silben fuer die Sprechstimmen: 11 Vokale mal 5 Anlaute, je eine tiefe und eine hohe Stimme. Das Spiel setzt daraus passend zum Untertitel Saetze zusammen (skripte/sprache.gd)."""
import sys,os
sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from klang import *
from geraeusche import stimme
V={'a':(720,1220,2500,3450),'e':(430,2000,2600,3450),'i':(300,2200,2950,3600),'o':(440,860,2400,3300),'u':(330,800,2300,3250),'oe':(420,1480,2250,3300),'ue':(300,1700,2200,3300),'x':(490,1430,2450,3400)}
ZWEI={'ei':('a','i'),'au':('a','u'),'eu':('o','i')}
ANLAUT={'':None,'p':(260,1650,2500,3400),'s':(300,1700,2550,3400),'m':(260,1080,2200,3100),'l':(350,1250,2550,3350)}
def silbe(g,f0,fak,v,o,nr):
    saat(2000+nr);von,nach=ZWEI.get(v,(v,v));a=[x*fak for x in V[von]];b=[x*fak for x in V[nach]]
    d=.165 if v in ZWEI else (.115 if v=='x' else .145);w=0 if o=='' else .035;loc=[x*fak for x in (ANLAUT[o] or V[von])]
    k=stimme(d+w,[(0,f0*.98),((d+w)*.35,f0*1.03),(d+w,f0*.95)],[(0,loc),(w,[(p*.35+q*.65) for p,q in zip(loc,a)] if w else a),(w+.03,a),(w+d*.55,a),(d+w,b)],.13,.012,.045,.45);k=k/np.max(np.abs(k)+1e-9)
    vor={'':0,'p':.028,'s':.062,'m':.045,'l':.03}[o];y=np.zeros(n_(vor+d+w+.02));dazu(y,k,vor,1.0)
    if o=='p':dazu(y,bp(weiss(.03),900,5200)*ab(.03,.006,.0006),max(0,vor-.012),.16)
    if o=='s':dazu(y,bp(weiss(.085),3400,8200)*glocke(.085,.045,.020),0,.11)
    if o in 'ml' and o:
        n=stimme(vor+.03,[(0,f0*.97),(vor+.03,f0)],[(0,loc),(vor+.03,loc)],.06,.010,.018,.35);dazu(y,n/np.max(np.abs(n)+1e-9),0,.42)
    return tp(y,6800)
if __name__=='__main__':
    nr=0
    for g,f0,fak in (('m',112,1.0),('f',198,1.16)):
        for v in list(V)+list(ZWEI):
            for o in ANLAUT:nr+=1;schreibe(f'si_{g}_{v}_{o or "h"}',raus(silbe(g,f0,fak,v,o,nr),.002,.018),.62,.3)
