// Figuren: Kleidung, Haut, Haare. Umgebungslicht aus dem gebackenen Lichtraum wie bei der Stadt
#include "res://shader/gemeinsam.gdshaderinc"
uniform sampler2D farbe : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D normale : filter_linear_mipmap, repeat_enable;   // RG Normale, B Glanz
instance uniform float treffer : instance_index(0)=0.0;
instance uniform vec4 toenung : source_color, instance_index(1)=vec4(1.0);
instance uniform vec4 raumlicht : instance_index(2)=vec4(0.0);   // rgb Licht im Innenraum, a = Anteil
varying vec3 wpos;varying float sonne_sicht;
varying vec4 ecke;       // vorgerechnet in werkzeuge/figuren_schatten.gd: a = wie frei der Punkt liegt; Kopf r Auge, g Lippe, b Mundraum; Haar r Abstand zur Kopfhaut
varying vec4 stoffart;   // Haut: x Auge, y gemaltes Haar
varying vec4 straehne;   // Richtung der Haarstraehnen (Sicht), w Glanz: fuer Haarkarten und aufgemaltes Haar gleich, sonst sieht man den Uebergang
vec4 straehnen(vec3 n,float glanz,mat4 sicht){vec3 t=vec3(0.0,-1.0,0.0)-n*(-n.y);t=length(t)>.15?normalize(t):normalize(cross(n,vec3(1.0,0.0,0.0)));return vec4(normalize((sicht*vec4(t,0.0)).xyz),glanz);}
#ifdef HAUT
uniform float haarhell=.06;   // mittlere Helligkeit des gemalten Haars
uniform float haarfeld=0.0;   // 1: auf der Kopfhaut ist Haar gemalt (bei Glatze, Kopftuch und Muetze 0)
uniform vec4 haarton=vec4(0.0);   // gefaerbtes Haar, auch am Ansatz; a = Helligkeit des Haars im Original
uniform float grau=0.0;   // ergrautes Haar (Figur.ergraue)
#endif
#ifndef HAAR
uniform vec3 kopfhaut=vec3(0.0);   // mittlerer Hautton des Gesichts: trennt Haut von Haar, Bart und Stoff
#endif
#if !defined(HAAR)
// Gesicht, Hals und Arme muessen gleich gerechnet werden, sonst sieht man die Naht am Hals
vec3 hautfarbe(vec3 c){return min(c*.95/(1.0+max(dot(c,vec3(.3,.59,.11))-.22,0.0)*1.5),vec3(.70));}
#endif
#ifdef HAUT
// Wo auf der Kopftextur Haar liegt: Alle Koepfe der Bibliothek teilen dieselbe Abwicklung
float haarflaeche(vec2 u){float a=abs(u.x-.5);float oben=smoothstep(.02,-.02,u.y-mix(.120,.266,smoothstep(.05,.20,a)));float hinten=smoothstep(.285,.31,a)*smoothstep(.45,.40,u.y);float zopf=step(.64,u.y)*step(0.0,1.8*(u.x-.79)+u.y-.66);return max(max(oben,hinten),zopf);}
#endif
// Feine Unebenheiten (Poren, Gewebe), nur aus der Naehe
vec2 feinheit(vec2 u,float e){float a=texture(rauschen,u).g;return vec2(texture(rauschen,u+vec2(e,0.0)).g-a,texture(rauschen,u+vec2(0.0,e)).g-a);}
#ifdef HAAR
uniform float hell=.08;   // mittlere Helligkeit, fuer das Faerben am Ansatz (kleidung.gd)
uniform float dunkel=0.0;   // 1: fast schwarzes Haar, dann ist Schwarz kein Rest der Vorlage
uniform vec4 haarfarbe=vec4(0.0);   // a=1: Haare gefaerbt
#elif !defined(HAUT)
// Kleiderfarben der Spielfigur (kleidung.gd): rgb Farbe, a mittlere Helligkeit des Stoffs im Original, 0 = unveraendert
uniform vec4 kleid_o=vec4(0.0);uniform vec4 kleid_u=vec4(0.0);uniform vec4 kleid_s=vec4(0.0);uniform vec3 hautton=vec3(0.0);
varying vec3 teil;
vec3 stoff(vec3 c,vec4 k,float m){if(k.a<=0.0||m<=0.0)return c;float l=dot(c,vec3(.3,.59,.11));return mix(c,k.rgb*clamp(l/k.a,.12,2.4),m);}
#endif
void vertex(){wpos=(MODEL_MATRIX*vec4(VERTEX,1.0)).xyz;ecke=COLOR;
#if !defined(HAAR) && !defined(HAUT)
	teil=COLOR.rgb;
#endif
#ifdef HAAR
	if(IN_SHADOW_PASS)VERTEX=vec3(0.0);   // feine Straehnen wuerden sonst volle, eckige Schatten auf den Kopf werfen
#endif
}
void fragment(){
	// Wer der Kamera zu nahe kommt, loest sich gerastert auf, statt die Sicht zu versperren
	float nah=distance(wpos,CAMERA_POSITION_WORLD);if(nah<nah_weg&&rausch(FRAGCOORD.xy,TIME)>smoothstep(nah_weg*.55,nah_weg,nah))discard;
	if(toenung.a<.995&&rausch(FRAGCOORD.xy,TIME)>=toenung.a)discard;   // Erscheinen und Verschwinden an Haustueren
	vec4 c=texture(farbe,UV);
#ifdef HAAR
	ALPHA=clamp((c.a-.08)*1.25,0.0,1.0)*max(smoothstep(.0009,.0022,max(c.r,max(c.g,c.b))),dunkel);if(ALPHA<.02)discard;   // ganz schwarze Flaechen sind Reste der Vorlage, kein Haar
	vec3 nm=vec3(0.0,0.0,1.0);float g=.22;
#else
	vec3 q=texture(normale,UV).rgb;float g=q.b;vec3 nm=vec3(q.rg*2.0-1.0,0.0);nm.z=sqrt(max(1.0-dot(nm.xy,nm.xy),.05));
#endif
#ifdef HAAR
	if(haarfarbe.a>0.0)c.rgb=haarfarbe.rgb*clamp(dot(c.rgb,vec3(.3,.59,.11))/.16,.25,2.2);
#elif !defined(HAUT)
	if(kleid_o.a+kleid_u.a+kleid_s.a>0.0){
		float lc=dot(c.rgb,vec3(.3,.59,.11))+.004,lh=dot(hautton,vec3(.3,.59,.11))+.004;float frei=smoothstep(.10,.24,length(c.rgb/lc-hautton/lh)*.34+abs(log(lc/lh))*.13);
		vec3 k=stoff(c.rgb,kleid_o,smoothstep(.35,.65,teil.r));k=stoff(k,kleid_u,smoothstep(.35,.65,teil.g));k=stoff(k,kleid_s,smoothstep(.35,.65,teil.b));c.rgb=mix(c.rgb,k,frei);
	}
#endif
	float detail=smoothstep(4.5,1.2,length(VERTEX)*1.8/max(abs(PROJECTION_MATRIX[1][1]),.2));vec3 N=normalize(NORMAL);
#ifdef HAUT
	float auge=smoothstep(.45,.9,ecke.r),lippe=ecke.g*(1.0-auge),mund=ecke.b;
	float lc0=dot(c.rgb,vec3(.3,.59,.11))+.004,lh0=dot(kopfhaut,vec3(.3,.59,.11))+.004;float gemalt=dot(kopfhaut,vec3(1.0))>.01?smoothstep(.14,.30,length(c.rgb/lc0-kopfhaut/lh0)*.42+max(log(lh0/lc0),0.0)*.16)*(1.0-auge)*(1.0-lippe)*(1.0-mund):0.0;gemalt=max(gemalt,haarfeld*haarflaeche(UV)*mix(gemalt,1.0,smoothstep(.09,.17,haarhell)));
	if(haarton.a>0.0){float ge=smoothstep(.17,.11,abs(UV.x-.5))*smoothstep(.17,.23,UV.y);float gl=dot(c.rgb,vec3(.3,.59,.11));c.rgb=mix(c.rgb,haarton.rgb*clamp(gl/haarton.a,.25,2.2),gemalt*(1.0-ge));}
	if(grau>0.0){float gesicht=smoothstep(.17,.11,abs(UV.x-.5))*smoothstep(.15,.21,UV.y);gemalt*=1.0-gesicht;float gl=dot(c.rgb,vec3(.3,.59,.11));c.rgb=mix(c.rgb,vec3(.40,.39,.38)*(.35+clamp(gl/.10,0.0,1.9)*.75),grau*gemalt);}
	if(detail>.0){vec2 po=feinheit(UV*21.0,.004)*2.1+feinheit(UV*47.0,.006)*1.5;nm.xy+=po*detail*(1.0-auge)*mix(.21,.12,max(lippe,gemalt));nm=normalize(nm);}
	nm=normalize(mix(nm,vec3(0.0,0.0,1.0),auge));   // der Augapfel ist glatt
#elif !defined(HAAR)
	if(detail>.0){nm.xy+=(feinheit(UV*33.0,.005)*1.3+feinheit(UV*71.0,.006))*detail*.13;nm=normalize(nm);}
#endif
#ifdef HAAR
	if(!FRONT_FACING)N=-N;   // Godot dreht Rueckseiten schon selbst; hier zurueck zur weichen Kopfrundung aus figuren.gd
#endif
	vec3 vn=normalize(normalize(TANGENT)*nm.x+normalize(BINORMAL)*nm.y+N*nm.z);NORMAL=vn;
	vec3 n=normalize((INV_VIEW_MATRIX*vec4(vn,0.0)).xyz),v=normalize(CAMERA_POSITION_WORLD-wpos);Ort o=ort_licht(wpos,n);
#ifdef HAUT
	float fl=texture(rauschen,UV*3.1).r-.5;vec3 hc=c.rgb*(1.0+vec3(.05,-.03,-.03)*fl);   // Durchblutung: nie ganz gleichmaessig
	hc=mix(hc,hc*vec3(1.05,.88,.86),lippe*.6);ROUGHNESS=mix(mix(clamp(.66-g*.26+fl*.10,.30,1.0),.36,lippe),.72,gemalt);SPECULAR=mix(.46,.25,gemalt);
	// Augen: Lederhaut nicht reinweiss, oben im Schatten des Lids, vorn feuchter Glanz
	float weiss=smoothstep(.16,.42,dot(c.rgb,vec3(.3,.59,.11)));vec3 ac=c.rgb*mix(vec3(1.25),vec3(.66,.62,.60),weiss);float lid=mix(.42,1.0,smoothstep(.62,.02,n.y));
	hc=mix(hc,ac*lid,auge);ROUGHNESS=mix(ROUGHNESS,.055,auge);SPECULAR=mix(SPECULAR,.62,auge);ALBEDO=hautfarbe(hc);stoffart=vec4(auge,gemalt,0.0,0.0);
	ALBEDO*=mix(1.0,.80,gemalt);straehne=straehnen(n,clamp(dot(c.rgb,vec3(.3,.59,.11))*2.4,.22,.9)*.55,VIEW_MATRIX);
#elif defined(HAAR)
	ROUGHNESS=mix(.70,.45,tages.x*(1.0-raumlicht.a));SPECULAR=.12;float sl=dot(c.rgb,vec3(.3,.59,.11));
	// Straehnen: feine Streifen von der Kopfmitte nach unten, bei dunklem Haar staerker, weil die Vorlage dort kaum Zeichnung hat
	float st=texture(rauschen,vec2(ecke.g*13.0,ecke.b*.35)).g*.6+texture(rauschen,vec2(ecke.g*41.0,ecke.b*.6+.3)).r*.4;st=mix(1.0,clamp((st-.30)*2.6,.25,1.9),detail*mix(.35,1.0,dunkel));c.rgb=(c.rgb+vec3(.017,.014,.012)*dunkel)*st;
	ALBEDO=min(c.rgb*toenung.rgb*mix(.72,1.10,ecke.r),vec3(.70));
	straehne=straehnen(n,clamp(sl*2.4,.22,.9)*mix(.35,1.0,ecke.r)*st,VIEW_MATRIX);
#else
	ROUGHNESS=clamp(.84-g*.50-tages.x*.16*(1.0-raumlicht.a),.28,1.0);SPECULAR=.40;ALBEDO=min(max(c.rgb,vec3(.014,.014,.016))*toenung.rgb*1.05*mix(1.0,.86,tages.x*tages.y*(1.0-raumlicht.a)),vec3(.85));
	if(dot(kopfhaut,vec3(1.0))>.01){
		float ls=dot(c.rgb,vec3(.3,.59,.11))+.004,lk=dot(kopfhaut,vec3(.3,.59,.11))+.004;float ha=smoothstep(.17,.08,length(c.rgb/ls-kopfhaut/lk)*.42+abs(log(ls/lk))*.045)*toenung.a;
		ALBEDO=mix(ALBEDO,hautfarbe(c.rgb)*toenung.rgb,ha);ROUGHNESS=mix(ROUGHNESS,clamp(.66-g*.26,.30,1.0),ha);SPECULAR=mix(SPECULAR,.46,ha);
	}
#endif
	// Schatten ein Stueck ausserhalb der Oberflaeche nachschlagen: Kopf und Kragen werfen sonst Flecken und Raster auf sich selbst
#ifdef HAAR
	LIGHT_VERTEX=VERTEX+N*.055;
#else
	LIGHT_VERTEX=VERTEX+N*.024;
#endif
	METALLIC=0.0;vec3 Eu=ort_diffus(o,n);float rand=pow(1.0-clamp(dot(n,v),0.0,1.0),3.0);
	float frei=ecke.a;frei=mix(frei,1.0,.12);
#ifdef HAUT
	frei=mix(frei,max(frei,.55),auge);vec3 ab=pow(vec3(frei),vec3(.88,1.0,1.03));Eu*=ab;Eu+=umgebung(n)*o.sicht*rand*.30*frei*(1.0-auge)*(1.0-gemalt);Eu*=mix(1.0,.72,gemalt);Eu+=(umgebung(n)*o.sicht+o.lampen*.6)*rand*1.3*frei*gemalt;   // verdeckte Haut wird waermer, nicht grau
#elif defined(HAAR)
	Eu*=frei*mix(.62,1.0,ecke.r);Eu+=(umgebung(n)*o.sicht+o.lampen*.6)*rand*1.3*frei;   // Kante gegen den Himmel und die Laternen, sonst wird dunkles Haar nachts zum Scherenschnitt
#else
	Eu*=frei;Eu+=umgebung(n)*o.sicht*rand*.50*frei;   // Flaum des Stoffs am Rand
#endif
	Eu=mix(Eu,raumlicht.rgb*(.62+.38*n.y)+Eu*.25,raumlicht.a);
	vec3 L=ort_spiegel(o,reflect(-v,n),ROUGHNESS)*.8*frei*frei;
#ifdef HAUT
	L*=1.0-.93*gemalt;
#endif
	L=mix(L,raumlicht.rgb*.35,raumlicht.a);
	IRRADIANCE=vec4(Eu,1.0);RADIANCE=vec4(L,1.0);EMISSION=vec3(1.0,.12,.05)*treffer;
	AO=mix(.74,1.0,clamp(o.y*.7+.30,0.0,1.0));sonne_sicht=mix(1.0,sonne_frei(o),smoothstep(nebel_wert.w*.72,nebel_wert.w*.95,length(VERTEX)));FOG=nebel(wpos,CAMERA_POSITION_WORLD);VORBELICHTET
}
#include "res://shader/licht.gdshaderinc"
