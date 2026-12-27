// Haversund - gemeinsames Licht: Himmel, Lichtraum, Horizont, Naesse, Nebel
#include "res://shader/schichten.gdshaderinc"
global uniform sampler2DArray welt_a : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
global uniform sampler2DArray welt_b : filter_linear_mipmap_anisotropic, repeat_enable;
global uniform sampler2D rauschen : filter_linear_mipmap, repeat_enable;
global uniform sampler3D himmel_lut : filter_linear, repeat_disable;
global uniform sampler3D licht_a : filter_linear, repeat_disable;
global uniform sampler3D licht_b : filter_linear, repeat_disable;
global uniform sampler2D boden_hoehe : filter_linear, repeat_disable;
global uniform sampler2D horizont_a : filter_linear, repeat_disable;
global uniform sampler2D horizont_b : filter_linear, repeat_disable;
global uniform vec4 sonne_ri;      // xyz Richtung zur Sonne/zum Mond, w = Horizontindex 0..8
global uniform vec4 himmel_wert;   // x Ebene in der Himmelstabelle, y Wolkendichte, z Helligkeit, w tan(Sonnenhoehe)
global uniform vec4 tages;         // x Naesse, y Pfuetzen, z Lampenstaerke, w Tagesstunde
global uniform vec4 amb_oben;
global uniform vec4 amb_hin;
global uniform vec4 amb_weg;
global uniform vec4 amb_seite;
global uniform vec4 amb_unten;
global uniform vec4 amb_haus;      // rgb Abglanz verdeckter Bereiche
global uniform vec4 nacht_himmel;  // rgb Grundhelligkeit nachts, w Sterne
global uniform vec4 nebel_wert;    // x Dichte, y Hoehe, z Sonnenschein, w Schattenweite
global uniform float nah_weg;      // Entfernung, unter der sich Figuren vor der Kamera aufloesen
global uniform float vorbelichtung; // Mobile-Renderer: sein Farbspeicher fasst nur 0 bis 2, darum wird das Licht vorher umgerechnet
#if CURRENT_RENDERER == RENDERER_MOBILE
#define VORBELICHTET IRRADIANCE.rgb*=vorbelichtung;RADIANCE.rgb*=vorbelichtung;EMISSION*=vorbelichtung;FOG.rgb*=vorbelichtung;
#define VORBELICHTET_FLACH ALBEDO*=vorbelichtung;
#else
#define VORBELICHTET
#define VORBELICHTET_FLACH
#endif
global uniform vec4 wind_wert;     // xy Richtung*Staerke, z Zeit, w Boeen
// Festes Muster: Ein mit jedem Bild wechselndes flimmert, sobald die Bildrate schwankt oder das Bild hochgerechnet wird
float rausch(vec2 p,float t){return fract(52.9829189*fract(dot(p,vec2(.06711056,.00583715))));}
// Weiches Ein- und Ausblenden (uebergang.gd): positiv = erscheint, negativ = verschwindet; beide Muster ergaenzen sich
#ifdef BLENDE
instance uniform float blende : instance_index(5)=1.0;
// blende=2: ganz da, loest sich aber wie die Figuren dicht vor der Kamera auf (Rucksack, Waffe der Spielfigur)
#define BLENDEN {float bn=rausch(FRAGCOORD.xy,TIME);if(blende>=0.0?bn>=blende:bn<-blende)discard;if(blende>1.5&&length(VERTEX)<nah_weg&&bn>smoothstep(nah_weg*.55,nah_weg,length(VERTEX)))discard;}
#else
#define BLENDEN
#endif

// Tuch im Wind: k = CUSTOM1.w (72..120 geteilt durch 255) gibt den Ausschlag je Ecke an; Rueckgabe: Versatz entlang der Weltnormalen
float tuch(float k,vec3 p,vec3 n){
	float a=(k*255.0-72.0)/48.0;if(a<-.01||a>1.01)return 0.0;
	float s=dot(n,vec3(.61,.23,.76))>=0.0?1.0:-1.0,w=min(.30+.5*length(wind_wert.xy)+.4*wind_wert.w,1.5);
	float ph=wind_wert.z*(2.4+1.5*w)-p.y*1.3-(abs(n.x)>abs(n.z)?p.z:p.x)*2.6;return s*a*w*(.17*sin(ph)+.07*sin(ph*2.3+1.7)+.06);
}
const float HPI=1.5707963;
float acos_s(float x){float a=abs(x);float r=(1.5707288+a*(-.2121144+a*(.0742610-.0187293*a)))*sqrt(max(1.0-a,0.0));return x<0.0?PI-r:r;}
vec3 himmel_farbe(vec3 d){
	float e=clamp(d.y,0.0,1.0);
	float v=sqrt(clamp(1.0-acos_s(e)/HPI,0.0,1.0));
	vec2 h=d.xz;float l=max(length(h),1e-4);vec2 s=sonne_ri.xz/max(length(sonne_ri.xz),1e-4);
	float u=pow(clamp(acos_s(clamp(dot(h/l,s),-1.0,1.0))/PI,0.0,1.0),.6667);
	vec3 c=textureLod(himmel_lut,vec3(u*.97917+.01042,v*.97917+.01042,himmel_wert.x),0.0).rgb;
	c=mix(c,vec3(dot(c,vec3(.3,.5,.2)))*vec3(1.04,1.0,.97),himmel_wert.y*.55);
	return c*himmel_wert.z+nacht_himmel.rgb*(.55+.45*(1.0-e));
}
vec2 welt_uv(vec2 xz){return (xz+512.0)/1024.0;}
float boden_y(vec2 xz){return max(textureLod(boden_hoehe,welt_uv(xz),0.0).r,0.0);}
vec3 entpackt(vec3 e){vec3 q=e*e;return q/max(vec3(1.0)-q,vec3(.004));}
// Umgebungslicht aus sechs Richtungen (an der Sonne ausgerichtet), Strahlungseinheit E/pi
vec3 umgebung(vec3 n){
	vec2 s=sonne_ri.xz/max(length(sonne_ri.xz),1e-4);float a=dot(n.xz,s),b=dot(n.xz,vec2(-s.y,s.x));vec3 q=vec3(a*a,n.y*n.y,b*b);
	return (a>0.0?amb_hin.rgb:amb_weg.rgb)*q.x+(n.y>0.0?amb_oben.rgb:amb_unten.rgb)*q.y+amb_seite.rgb*q.z;
}
// Horizont: Tangens der Sichtgrenze in Richtung r (von Haeusern verdeckt)
float horizont_tan(vec4 a,vec4 b,float w,float y){
	int i=int(w);float f=w-float(i);i=i&7;int j=(i+1)&7;
	float p=i<4?a[i]:b[i-4],q=j<4?a[j]:b[j-4];float t=mix(p,q,f)*HPI;
	return tan(min(t,1.5))-y*.09;
}
struct Ort{vec3 lampen;float sicht;vec3 lri;float lfokus;float y;vec4 ha;vec4 hb;};
Ort ort_licht(vec3 p,vec3 n){
	Ort o;vec3 q=p+n*.55;vec2 uv=welt_uv(q.xz);o.y=q.y-boden_y(q.xz);
	float h=log(max(o.y-.35,0.0)/1.21+1.0)*2.38095;vec3 w=vec3(uv,(h+.5)*.125);
	vec4 a=textureLod(licht_a,w,0.0);vec3 la=entpackt(a.rgb);o.lampen=la/(1.0+.7*max(la.r,max(la.g,la.b)))*tages.z;   // Spitzen neben Schaufenstern sanft stauchen
	o.sicht=a.a*a.a;o.sicht=a.a;
	vec4 b=textureLod(licht_b,w,0.0);o.lri=normalize(b.rgb*2.0-1.0+vec3(0.0,.0001,0.0));o.lfokus=b.a;
	o.ha=textureLod(horizont_a,uv,0.0);o.hb=textureLod(horizont_b,uv,0.0);
	vec2 rand=smoothstep(vec2(505.0),vec2(511.0),abs(q.xz));float r=max(rand.x,rand.y);o.lampen*=1.0-r;o.sicht=mix(o.sicht,1.0,r);o.ha*=1.0-r;o.hb*=1.0-r;
	return o;
}
float sonne_frei(Ort o){return smoothstep(-.05,.05,himmel_wert.w-horizont_tan(o.ha,o.hb,sonne_ri.w,o.y));}
vec3 ort_diffus(Ort o,vec3 n){
	vec3 h=umgebung(n)*o.sicht+(amb_haus.rgb*(.75+.25*n.y)+nacht_himmel.rgb*.6)*(1.0-o.sicht);   // nachts bleibt auch in engen Gassen ein Rest Helligkeit
	float r=max(dot(n,o.lri),0.0);return h+o.lampen*mix(1.0,r*1.75+.12,o.lfokus*.85);
}
vec3 ort_spiegel(Ort o,vec3 r,float rauh){
	float w=atan(r.z,r.x+1e-5)*1.2732395;w=w<0.0?w+8.0:w;float t=r.y/max(length(r.xz),1e-3);
	float b=.05+rauh*.9;float s=smoothstep(-b,b,t-horizont_tan(o.ha,o.hb,w,o.y));
	vec3 hd=normalize(vec3(r.x,max(r.y,.015)+rauh*.25,r.z));vec3 him=himmel_farbe(hd);
	vec3 haus=amb_haus.rgb*(.55+.45*o.sicht)+o.lampen*.10+vec3(1.0,.62,.30)*tages.z*.10*(1.0-s);
	return mix(haus,him,s*mix(1.0,o.sicht,rauh));
}
// Farbe des Wassers rundum, wenn die Kamera untergetaucht ist: oben heller, in der Tiefe dunkler
vec3 unter_wasser(vec3 r,float y){vec3 h=himmel_farbe(vec3(.2,.95,.2));float l=dot(h,vec3(.33));l=l/(1.0+l*1.6);return vec3(.07,.55,.56)*l*(.40+.60*smoothstep(-.4,.95,r.y))*exp(y*.13);}
// Dunst mit Sonnenschein
vec4 nebel(vec3 p,vec3 cam){
	vec3 d=p-cam;float l=length(d);vec3 r=d/max(l,1e-3);
	if(cam.y<0.0)return vec4(unter_wasser(r,cam.y),1.0-exp(-l*(.085+.012*clamp(-p.y,0.0,6.0))));
	float hm=max((p.y+cam.y)*.5,0.0);float t=nebel_wert.x*l*exp(-hm/nebel_wert.y);
	float a=1.0-exp(-t);vec3 c=himmel_farbe(normalize(vec3(r.x,max(r.y,.02)+.05,r.z)));c=c/(1.0+dot(c,vec3(.33))*2.2);
	return vec4(c*.92,clamp(a,0.0,.985));
}
// Reflexion naher Lampen auf nassem Boden (Positionen kommen vom Spiel)
uniform vec4 lampen_ort[16];
uniform vec4 lampen_farbe[16];
uniform int lampen_zahl=0;
vec3 lampen_glanz(vec3 p,vec3 n,vec3 v,float rauh){
	float a0=max(rauh*rauh,.004);vec3 s=vec3(0.0);float nv=max(dot(n,v),.03);
	for(int i=0;i<lampen_zahl;i++){
		vec3 l=lampen_ort[i].xyz-p;float d2=dot(l,l);if(d2>lampen_ort[i].w)continue;
		float ab=1.0-d2/lampen_ort[i].w;float di=sqrt(d2);l/=di;float nl=dot(n,l);if(nl<=0.0)continue;
		// Lampe als kleine Kugel: verbreitert den Glanz mit der Naehe, verhindert Ueberstrahlen
		float a=min(a0+.09/di,1.0),a2=a*a;float norm=(a0/a)*(a0/a);
		vec3 h=normalize(l+v);float nh=min(max(dot(n,h),0.0),1.0),vh=clamp(dot(v,h),0.0,1.0);
		float q=nh*nh*(a2-1.0)+1.0;float D=a2/(PI*q*q);float V=.25/max(mix(2.0*nl*nv,nl+nv,a)*.5,1e-2);
		float F=.03+.97*pow(1.0-vh,5.0);s+=lampen_farbe[i].rgb*(D*max(norm,.12)*V*F*nl*PI*ab*ab/(d2+1.1));
	}
	return min(s,vec3(40.0));
}
float tropfen(vec2 p,float t){vec2 c=floor(p);vec2 f=fract(p)-.5;float r=fract(sin(dot(c,vec2(127.1,311.7)))*43758.5);float z=fract(t*1.3+r*7.0);float d=length(f+vec2(r-.5,fract(r*17.0)-.5)*.5);return sin(clamp((d-z*.42)*46.0,-3.14,3.14))*(1.0-z)*smoothstep(.45,.2,d);}
