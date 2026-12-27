// Figuren: Kleidung, Haut, Haare. Umgebungslicht aus dem gebackenen Lichtraum wie bei der Stadt
#include "res://shader/gemeinsam.gdshaderinc"
uniform sampler2D farbe : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D normale : filter_linear_mipmap, repeat_enable;   // RG Normale, B Glanz
instance uniform float treffer : instance_index(0)=0.0;
instance uniform vec4 toenung : source_color, instance_index(1)=vec4(1.0);
instance uniform vec4 raumlicht : instance_index(2)=vec4(0.0);   // rgb Licht im Innenraum, a = Anteil
varying vec3 wpos;varying float sonne_sicht;
#ifdef HAAR
uniform vec4 haarfarbe=vec4(0.0);   // a=1: Haare gefaerbt
#elif !defined(HAUT)
// Kleiderfarben der Spielfigur (kleidung.gd): rgb Farbe, a mittlere Helligkeit des Stoffs im Original, 0 = unveraendert
uniform vec4 kleid_o=vec4(0.0);uniform vec4 kleid_u=vec4(0.0);uniform vec4 kleid_s=vec4(0.0);uniform vec3 hautton=vec3(0.0);
varying vec3 teil;
vec3 stoff(vec3 c,vec4 k,float m){if(k.a<=0.0||m<=0.0)return c;float l=dot(c,vec3(.3,.59,.11));return mix(c,k.rgb*clamp(l/k.a,.12,2.4),m);}
#endif
void vertex(){wpos=(MODEL_MATRIX*vec4(VERTEX,1.0)).xyz;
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
	ALPHA=clamp((c.a-.08)*1.25,0.0,1.0);if(ALPHA<.02)discard;vec3 nm=vec3(0.0,0.0,1.0);float g=.22;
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
	vec3 N=normalize(NORMAL);
#ifdef HAAR
	if(!FRONT_FACING)N=-N;   // Godot dreht Rueckseiten schon selbst; hier zurueck zur weichen Kopfrundung aus figuren.gd
#endif
	vec3 vn=normalize(normalize(TANGENT)*nm.x+normalize(BINORMAL)*nm.y+N*nm.z);NORMAL=vn;
	vec3 n=normalize((INV_VIEW_MATRIX*vec4(vn,0.0)).xyz),v=normalize(CAMERA_POSITION_WORLD-wpos);Ort o=ort_licht(wpos,n);
#ifdef HAUT
	ROUGHNESS=clamp(.60-g*.30,.30,1.0);SPECULAR=.42;ALBEDO=min(c.rgb*1.04,vec3(.85));
#elif defined(HAAR)
	ROUGHNESS=mix(.62,.42,tages.x*(1.0-raumlicht.a));SPECULAR=.26;ALBEDO=min(c.rgb*toenung.rgb*1.05,vec3(.85));
#else
	ROUGHNESS=clamp(.84-g*.50-tages.x*.16*(1.0-raumlicht.a),.28,1.0);SPECULAR=.40;ALBEDO=min(c.rgb*toenung.rgb*1.05*mix(1.0,.86,tages.x*tages.y*(1.0-raumlicht.a)),vec3(.85));
#endif
	METALLIC=0.0;vec3 Eu=ort_diffus(o,n);float rand=pow(1.0-clamp(dot(n,v),0.0,1.0),3.0);Eu+=umgebung(n)*o.sicht*rand*.35;
	Eu=mix(Eu,raumlicht.rgb*(.62+.38*n.y)+Eu*.25,raumlicht.a);
	vec3 L=ort_spiegel(o,reflect(-v,n),ROUGHNESS)*.8;L=mix(L,raumlicht.rgb*.35,raumlicht.a);
	IRRADIANCE=vec4(Eu,1.0);RADIANCE=vec4(L,1.0);EMISSION=vec3(1.0,.12,.05)*treffer;
	AO=mix(.74,1.0,clamp(o.y*.7+.30,0.0,1.0));sonne_sicht=mix(1.0,sonne_frei(o),smoothstep(nebel_wert.w*.72,nebel_wert.w*.95,length(VERTEX)));FOG=nebel(wpos,CAMERA_POSITION_WORLD);VORBELICHTET
}
#include "res://shader/licht.gdshaderinc"
