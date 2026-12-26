// Fenster mit gezeichnetem Rahmen, Vorhaengen und raeumlich wirkendem Zimmer dahinter
shader_type spatial;
render_mode diffuse_lambert, specular_schlick_ggx;
#include "res://shader/gemeinsam.gdshaderinc"
varying flat vec4 fa;  // Breite, Hoehe, Stil, Zufall 1
varying flat vec4 fb;  // Zufall 2, Licht, Vorhang, -
varying vec3 wpos;
varying float sonne_sicht;
float h1(float x){return fract(sin(x*127.1+3.7)*43758.547);}
float balken(float x,float p,float b){return abs(x-p)-b;}
// Regal mit Waren oder Buechern; fern = 1 zeigt nur noch die Mittelfarbe (sonst flimmert es)
vec3 regal(vec2 a,float s,vec3 wand,float fern){
	if(a.y<.35||a.y>2.25)return wand;
	float f=fract(a.y/.40),c=floor(a.y/.40);float g=floor(a.x/(.09+.08*h1(c+s*9.0)));float hh=h1(g*3.1+c*17.0+s*77.0);vec3 r=wand*.30;
	if(f<.07)r=vec3(.22,.12,.06);
	else if(f<.30+.55*hh)r=mix(mix(vec3(.45,.10,.07),vec3(.08,.18,.28),step(.4,fract(hh*7.0))),mix(vec3(.60,.50,.30),vec3(.12,.24,.14),step(.5,fract(hh*23.0))),step(.5,fract(hh*3.0)));
	return mix(r,vec3(.25,.19,.13),fern);
}
void vertex(){fa=vec4(CUSTOM0.x*5.1,CUSTOM0.y*5.1,floor(CUSTOM0.z*255.0+.5),CUSTOM0.w);fb=vec4(CUSTOM1.x,floor(CUSTOM1.y*255.0+.5),CUSTOM1.z,CUSTOM1.w);wpos=(MODEL_MATRIX*vec4(VERTEX,1.0)).xyz;}
void fragment(){BLENDEN
	float w=max(fa.x,.2),h=max(fa.y,.2);vec2 p=vec2(UV.x,1.0-UV.y);int st=int(fa.z);float s1=fa.w,s2=fb.x;
	// Rahmen und Sprossen
	float R=st==5?.03:(st==4?.09:(st==3?.05:.058));float d=min(min(p.x,w-p.x),min(p.y,h-p.y))-R;vec2 feld=vec2(0.0);
	if(st==0){d=min(d,balken(p.x,w*.5,.034));d=min(d,balken(p.y,h*.66,.034));feld=vec2(step(w*.5,p.x),step(h*.66,p.y));}
	else if(st==1){float n=max(floor(h/.44+.5),2.0);d=min(d,balken(p.x,w*.5,.040));float y=p.y/h*n;float k=floor(y+.5);if(k>.5&&k<n-.5)d=min(d,balken(p.y,k*h/n,.013));feld=vec2(step(w*.5,p.x),floor(y));}
	else if(st==3){float n=max(floor(w/1.25+.5),1.0);float x=p.x/w*n;float k=floor(x+.5);if(k>.5&&k<n-.5)d=min(d,balken(p.x,k*w/n,.028));if(h>1.7){d=min(d,balken(p.y,h-.52,.026));}feld=vec2(floor(x),step(h-.52,p.y));}
	else if(st==5){vec2 n=max(floor(vec2(w/.44,h/.52)+.5),vec2(1.0));vec2 q=p/vec2(w,h)*n;vec2 k=floor(q+.5);if(k.x>.5&&k.x<n.x-.5)d=min(d,balken(p.x,k.x*w/n.x,.012));if(k.y>.5&&k.y<n.y-.5)d=min(d,balken(p.y,k.y*h/n.y,.012));feld=floor(q);}
	else if(st==6){d=min(d,balken(p.x,w*.5,.018));d=min(d,balken(p.y,h*.5,.016));feld=step(vec2(w,h)*.5,p);}
	else if(st==7){d=min(d,balken(p.x,w*.5,.045));feld=vec2(step(w*.5,p.x),0.0);}
	float fw=max(fwidth(d),.0008);float glas=smoothstep(-fw*.7,fw*.7,d);
	vec3 T=normalize(TANGENT),N=normalize(NORMAL);vec3 B=normalize(cross(N,T));if(dot(B,normalize(BINORMAL))<0.0)B=B;
	vec3 wT=normalize((INV_VIEW_MATRIX*vec4(T,0.0)).xyz),wN=normalize((INV_VIEW_MATRIX*vec4(N,0.0)).xyz);vec3 wB=vec3(0.0,1.0,0.0);
	vec3 wv=normalize((INV_VIEW_MATRIX*vec4(VIEW,0.0)).xyz);Ort o=ort_licht(wpos,wN);
	vec3 Eu=ort_diffus(o,wN);vec3 rahmen=pow(COLOR.rgb,vec3(2.2));
	// Kantenlicht der Profile
	float fase=smoothstep(-.016,-.003,d);vec2 gr=vec2(dFdx(d),dFdy(d));
	float z=h1(s1*91.0+feld.x*7.0+feld.y*3.0);vec3 gn=normalize(wN+wT*(z-.5)*.022+wB*(fract(z*13.0)-.5)*.016);
	vec3 rf=reflect(-wv,gn);float fres=.045+.955*pow(1.0-clamp(dot(gn,wv),0.0,1.0),5.0);
	vec3 innen=vec3(0.0);float an=0.0;
	if(glas>.01){
		vec3 rd=normalize(vec3(-dot(wv,wT),-wv.y,-max(dot(wv,wN),.05)));
		if(fb.y>1.5){innen=himmel_farbe(normalize(vec3(-wv.x,abs(wv.y)*.5+.12,-wv.z)))*1.4+umgebung(vec3(0.0,1.0,0.0))*.35;}
		else{
			float laden=fb.y>.5?1.0:0.0;float stunde=tages.w;float anteil=stunde>4.0&&stunde<9.0?.32:(stunde>=9.0&&stunde<16.0?.0:(stunde<23.0&&stunde>=16.0?.56:.10));
			an=max(laden,step(h1(s1*13.0+s2*57.0),anteil))*clamp(tages.z*9.0,0.0,1.0);
			float x0=-.3-s1*1.2,x1=w+.3+s2*1.2,y0=st==3||st==4?-.25:-.85,y1=h+(st==3?.15:.42),D=st==3?2.6+s1*1.2:2.4+s2*1.8;
			// Ladenraum: alle Scheiben eines Geschaefts schauen in denselben Raum (Breite und Lage kommen vom Haus)
			bool ladenraum=st==3&&laden>.5&&fb.w<.985;float off=fb.w*12.75,fern=smoothstep(14.0,34.0,length(VERTEX));
			if(ladenraum){x0=.04-off;x1=max(fb.z*12.75-.04-off,w);D=3.0+s1*1.4;y0=h<.7?-2.04:(h<1.6?-.60:-.25);}
			vec3 ro=vec3(p,0.0);float tx=((rd.x>0.0?x1:x0)-ro.x)/(abs(rd.x)<1e-4?(rd.x>0.0?1e-4:-1e-4):rd.x),ty=((rd.y>0.0?y1:y0)-ro.y)/(abs(rd.y)<1e-4?(rd.y>0.0?1e-4:-1e-4):rd.y),tz=-D/rd.z;
			float t=min(tx,min(ty,tz));
			// Auslage auf dem Brett hinter der Scheibe
			float brett=0.0;if(ladenraum&&h>1.6){float ta=-.40/rd.z,tb=rd.y<-1e-4?(.02-ro.y)/rd.y:1e9;vec3 qa=ro+rd*ta;float gx=floor((qa.x+off)/.31),hh=h1(gx*5.3+s2*41.0),fx=abs(fract((qa.x+off)/.31)-.5);
				if(tb<t&&-rd.z*tb<.62){t=tb;brett=1.0;}
				if(ta<t&&hh>.22&&qa.x>x0&&qa.x<x1&&qa.y>0.0&&qa.y<(.09+.40*h1(hh*57.0))*(1.0-fx*fx*(hh>.6?2.6:.2))&&fx<.20+.22*hh){t=ta;brett=2.0+hh;}}
			vec3 q=ro+rd*t;vec3 alb;float pal=h1(s1*31.0+s2*17.0);
			vec3 wand=pal<.25?vec3(.62,.55,.42):(pal<.45?vec3(.36,.45,.42):(pal<.6?vec3(.55,.30,.20):(pal<.8?vec3(.70,.68,.62):vec3(.30,.36,.46))));vec3 nq;
			if(brett>1.5){float hh=brett-2.0;alb=mix(hh<.5?vec3(.50,.12,.07):vec3(.10,.24,.30),hh<.75?vec3(.62,.50,.28):vec3(.58,.55,.48),step(.45,fract(hh*9.0)));nq=vec3(0.0,.35,.94);}
			else if(brett>.5){alb=vec3(.30,.19,.11);nq=vec3(0.0,1.0,0.0);}
			else if(t==ty){alb=rd.y>0.0?vec3(.72):mix(vec3(.26,.15,.08),vec3(.34,.22,.13),step(.5,fract(q.x*5.0)));nq=vec3(0.0,rd.y>0.0?-1.0:1.0,0.0);}
			else if(t==tx){alb=ladenraum?regal(vec2(-q.z,q.y-y0),s1+.37,wand*.8,fern):wand;nq=vec3(rd.x>0.0?-1.0:1.0,0.0,0.0);}
			else{alb=wand;nq=vec3(0.0,0.0,1.0);
				vec2 a=vec2(q.x-x0,q.y-y0);
				if(laden>.5&&st==3||s2>.62)alb=regal(a,s1,wand,fern);
				else{vec2 b=(a-vec2((x1-x0)*.5+(s1-.5)*1.4,1.65))/vec2(.36+.3*s2,.28);float m=max(abs(b.x),abs(b.y));if(m<1.0)alb=m>.86?vec3(.12,.07,.04):mix(vec3(.16,.25,.32),vec3(.52,.42,.25),fract(b.y*.5+s2+.2*sin(b.x*3.0)));if(a.y<.95&&abs(a.x-1.1-s2)<.75)alb=vec3(.20,.12,.07)*(a.y>.88?1.5:1.0);}
			}
			float ls=(x1-x0)/(ladenraum?max(1.0,floor((x1-x0)/2.4+.5)):1.0);   // im Laden haengt etwa alle 2,4 m eine Lampe
			vec3 lp=vec3(x0+(floor(clamp((q.x-x0)/ls,0.0,(x1-x0)/ls-.01))+.5)*ls,y1-(ladenraum&&h>=.7?.12:.45),-D*.5);vec3 l=lp-q;float d2=dot(l,l);float el=max(dot(normalize(l),nq)*.75+.25,0.0)/(d2+.5);
			vec3 warm=mix(vec3(1.0,.56,.24),vec3(1.0,.74,.46),s2);vec3 lamp=warm*an*tages.z*(laden>.5?1.9:1.15)*(el*1.7+.16);
			vec3 tag=Eu*(.30*exp(min(q.z,0.0)*.55)+.05);innen=alb*(lamp+tag);
			// Lampenschirm
			vec3 pl=ro+rd*((lp.z)/rd.z);if(ladenraum)lp.x=x0+(floor(clamp((pl.x-x0)/ls,0.0,(x1-x0)/ls-.01))+.5)*ls;float sd=length((pl.xy-lp.xy)*vec2(1.0,1.6))-.15;if(sd<0.0&&lp.z/rd.z<t)innen=mix(vec3(.30,.26,.20)*tag,warm*tages.z*7.0,an);
			// Vorhaenge
			vec2 c=p+rd.xy*(.09/-rd.z);float v=fb.z;float ab=v<.22?0.0:(v>.90?.52:.10+.20*h1(v*37.0));float k=min(c.x,w-c.x)/w;
			if(st!=3&&st!=4&&st!=5&&k<ab){float falt=.62+.38*sin(c.x*52.0+sin(c.y*3.0+s1*9.0)*1.3);vec3 st2=h1(v*11.0)<.62?vec3(.70,.67,.60):(h1(v*19.0)<.5?vec3(.42,.12,.09):vec3(.16,.27,.30));float dicht=.86;innen=mix(innen,st2*falt*(Eu*.42+lamp*.62+warm*an*tages.z*.35),dicht);}
			else if(st!=3&&st!=4&&st!=5&&v>.45&&v<.72&&c.y<h*.46){float g=.55+.45*step(.35,fract(c.x*46.0))*step(.35,fract(c.y*46.0));innen=mix(innen,vec3(.72,.70,.65)*(Eu*.45+lamp*.45),.42*g);}
			innen*=smoothstep(-.01,.05,d)*.45+.55;
		}
	}
	ALBEDO=mix(rahmen*(.72+.28*fase),vec3(0.0),glas);ROUGHNESS=mix(.42,.05,glas);METALLIC=0.0;SPECULAR=mix(.5,.62,glas);
	AO=mix(1.0,.9,glas);vec3 L=ort_spiegel(o,rf,mix(.4,.03,glas));EMISSION=innen*glas*(1.0-fres);
	NORMAL=normalize(mix(N,(VIEW_MATRIX*vec4(gn,0.0)).xyz,glas));IRRADIANCE=vec4(Eu,1.0);RADIANCE=vec4(L,1.0);
	sonne_sicht=mix(1.0,sonne_frei(o),smoothstep(nebel_wert.w*.72,nebel_wert.w*.95,length(VERTEX)));FOG=nebel(wpos,CAMERA_POSITION_WORLD);VORBELICHTET
}
#include "res://shader/licht.gdshaderinc"
