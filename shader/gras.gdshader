shader_type spatial;
// Rasen aus einzelnen Halmen. Jeder Halm holt sich Dichte, Hoehe und Farbe des Bodens an seinem Fusspunkt.
// CUSTOM0 = (Fuss x, Fuss z, Zufall 0..1, Hoehe im Halm 0..1); die Form steckt in VERTEX.
render_mode cull_disabled, diffuse_lambert, specular_disabled, world_vertex_coords;
#define DURCHSCHEIN .16
#include "res://shader/gemeinsam.gdshaderinc"
#include "res://shader/wind.gdshaderinc"
uniform sampler2D rasen : filter_linear, repeat_disable;
uniform vec3 spieler=vec3(0.0,-100.0,0.0);
uniform vec2 weite=vec2(14.0,20.0);   // ab hier duenner, hier zu Ende
varying vec3 v_licht;varying vec3 v_farbe;varying vec4 v_dunst;varying vec3 wnor;varying float sonne_sicht;varying float v_frei;
void vertex(){
	vec3 fuss=(MODEL_MATRIX*vec4(CUSTOM0.x,0.0,CUSTOM0.y,1.0)).xyz;vec3 f=VERTEX-fuss;float z=CUSTOM0.z,t=CUSTOM0.w;
	vec2 r=textureLod(rasen,welt_uv(fuss.xz),0.0).rg;float ab=distance(fuss.xz,CAMERA_POSITION_WORLD.xz);
	vec4 ra=textureLod(rauschen,fuss.xz*.37,0.0);float zz=fract(z*7.31+ra.b*3.0);
	float da=smoothstep(.30+.55*zz,.55+.55*zz,r.r*1.12)*(1.0-smoothstep(mix(weite.x,weite.y,zz)-1.5,mix(weite.x,weite.y,zz),ab));
	if(da<.03){VERTEX=vec3(0.0,-1000.0,0.0);v_licht=vec3(0.0);v_farbe=vec3(0.0);v_dunst=vec4(0.0);wnor=vec3(0.0,1.0,0.0);v_frei=1.0;}
	else{
		float h=da*(r.g*1.15+.10)*(.62+.76*z)*(.72+.6*ra.g);
		vec3 p=fuss;p.y=boden_y(fuss.xz)-.02;vec2 seit=f.xz*(1.0+ab*.045);   // in der Ferne etwas breitere Halme, damit nichts flimmert
		vec3 v=vec3(seit.x,f.y*h,seit.y);
		vec2 weg=fuss.xz-spieler.xz;float n=length(weg);float dr=(1.0-smoothstep(.10,.62,n))*step(abs(p.y-spieler.y),.6);
		v.xz+=normalize(weg+vec2(.001))*dr*t*.16;v.y*=1.0-.55*dr;
		v+=wind_versatz(p,vec4(0.0,t*t*h*.55,z,0.0))*vec3(1.0,.3,1.0);
		VERTEX=p+v;wnor=normalize(vec3(f.x*2.2,1.0,f.z*2.2));NORMAL=wnor;
		vec3 bf=textureLod(welt_a,vec3(fuss.xz/SM[36],36.0),4.0).rgb*vec3(.70,1.05,.47);vec4 r1=texture(rauschen,fuss.xz*.021);bf*=.86+.28*r1.r;
		bf*=mix(vec3(1.0),vec3(1.24,1.06,.80),smoothstep(.80,1.0,fract(z*13.7)))*(.86+.30*fract(z*5.3));
		v_farbe=bf*mix(.50,1.46,t);
		Ort q=ort_licht(p+vec3(0.0,.12,0.0),wnor);v_licht=ort_diffus(q,wnor)*mix(.55,1.0,t);v_frei=sonne_frei(q);v_dunst=nebel(VERTEX,CAMERA_POSITION_WORLD);
	}
}
void fragment(){
	ALBEDO=clamp(v_farbe*(1.0-.25*tages.x),vec3(0.0),vec3(.9));ROUGHNESS=.8;SPECULAR=.1;NORMAL=normalize((VIEW_MATRIX*vec4(wnor,0.0)).xyz);
	IRRADIANCE=vec4(v_licht,1.0);RADIANCE=vec4(0.0,0.0,0.0,1.0);sonne_sicht=mix(1.0,v_frei,smoothstep(nebel_wert.w*.72,nebel_wert.w*.95,length(VERTEX)));FOG=v_dunst;VORBELICHTET
}
#include "res://shader/licht.gdshaderinc"
