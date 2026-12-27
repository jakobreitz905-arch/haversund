shader_type sky;
#include "res://shader/gemeinsam.gdshaderinc"
global uniform vec4 wolke_farbe; // rgb Sonnenlicht in Wolkenhoehe, w Bedeckung
global uniform vec4 mond_wert;   // xyz Richtung, w Helligkeit
float dichte(vec2 p,float cov){vec4 a=texture(rauschen,p),b=texture(rauschen,p*3.7+.31);float n=a.r*.66+b.r*.22+b.g*.12;return smoothstep(1.0-cov,1.0-cov+.34,n);}
void sky(){
	vec3 d=normalize(EYEDIR);vec3 c=himmel_farbe(normalize(vec3(d.x,max(d.y,.004),d.z)));c=c/(1.0+dot(c,vec3(.33))*1.2);vec3 s=sonne_ri.xyz;float cs=dot(d,s);
	float tag=step(.0005,wolke_farbe.r+wolke_farbe.g);
	// Sterne
	if(nacht_himmel.w>.01&&d.y>0.0){vec3 q=d*170.0;vec3 z=floor(q);float h=fract(sin(dot(z,vec3(12.99,78.23,37.72)))*43758.5);if(h>.9935){float r=length(fract(q)-.5);c+=vec3(.9,.95,1.0)*smoothstep(.22,.0,r)*nacht_himmel.w*(h-.9935)*150.0*smoothstep(.02,.25,d.y)*.12;}}
	float mo=dot(d,mond_wert.xyz);if(mond_wert.w>.001)c+=vec3(.95,.93,.85)*(smoothstep(.99985,.99990,mo)*.9+pow(max(mo,0.0),900.0)*.05+pow(max(mo,0.0),40.0)*.004)*mond_wert.w;
	vec3 sonne=wolke_farbe.rgb;c+=sonne*(smoothstep(.99990,.99996,cs)*60.0+pow(max(cs,0.0),1400.0)*1.6+pow(max(cs,0.0),90.0)*.05)*step(-.004,d.y);
	if(d.y>.004){
		float w=1.0/(d.y+.10);vec2 p=d.xz*w*.060+wind_wert.xy*wind_wert.z*.00016;float cov=wolke_farbe.w;float n=dichte(p,cov);
		if(n>.002){
			vec2 ls=s.xz*w*.0;ls=normalize(s.xz+1e-4)*.0085*(1.0+1.5*(1.0-abs(s.y)));float n1=dichte(p+ls,cov),n2=dichte(p+ls*2.6,cov),n3=dichte(p+ls*5.0,cov);
			float tr=exp(-(n1*1.0+n2*1.1+n3*.7+n*.45)*1.55);float g=clamp(cs*.5+.5,0.0,1.0);float ph=.55+1.9*pow(g,9.0)+3.4*pow(g,70.0);
			vec3 amb=umgebung(vec3(0.0,1.0,0.0))*1.05+amb_hin.rgb*.25+nacht_himmel.rgb*2.0+amb_haus.rgb*.02;
			vec3 wc=sonne*(tr*ph*.62)+amb*(.62+.45*(1.0-n))+mond_wert.w*vec3(.010,.012,.016)*pow(max(mo*.5+.5,0.0),6.0);
			float al=1.0-exp(-n*4.2);al*=smoothstep(.0,.09,d.y);c=mix(c,wc,al);
		}
		// hohe Schleierwolken
		vec2 p2=d.xz*w*.021+vec2(.3,.1)+wind_wert.xy*wind_wert.z*.00005;float z=texture(rauschen,p2*vec2(1.0,3.1)).r*.6+texture(rauschen,p2*vec2(2.3,7.0)).g*.4;z=smoothstep(.55,.95,z)*.42*smoothstep(.02,.25,d.y);c=mix(c,sonne*(.42+.9*pow(max(cs,0.0),6.0))+umgebung(vec3(0.0,1.0,0.0))*.8,z*(1.0-.6*cov));
	}
	float hz=exp(-max(d.y,0.0)*22.0)*clamp(nebel_wert.x*160.0,0.0,1.0);vec3 hf=himmel_farbe(normalize(vec3(d.x,max(d.y,.02)+.05,d.z)));hf=hf/(1.0+dot(hf,vec3(.33))*2.2)*.92;c=mix(c,hf,hz);if(d.y<0.0)c=hf*mix(1.0,.10,smoothstep(.045,.10,-d.y)); // weit unter dem Horizont dunkel: Haarrisse im Boden blitzen sonst hell auf

#if CURRENT_RENDERER == RENDERER_MOBILE
	c*=vorbelichtung;
#endif
	COLOR=c;if(POSITION.y<0.0)COLOR=unter_wasser(d,POSITION.y);
}
