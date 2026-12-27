shader_type spatial;
render_mode diffuse_lambert, specular_disabled;
// Meeresgrund: ein Netz, das der Kamera unter Wasser folgt und seine Hoehe aus der Bodenkarte nimmt (siehe Welt._grund_takt)
#include "res://shader/gemeinsam.gdshaderinc"
varying vec3 wpos;varying float sonne_sicht;
float grund_y(vec2 p){return textureLod(boden_hoehe,welt_uv(p),0.0).r+.05+(textureLod(rauschen,p*.017,0.0).r-.5)*.5;}
void vertex(){
	wpos=(MODEL_MATRIX*vec4(VERTEX,1.0)).xyz;wpos.y=grund_y(wpos.xz);float e=1.0;
	vec3 n=normalize(vec3(grund_y(wpos.xz-vec2(e,0.0))-grund_y(wpos.xz+vec2(e,0.0)),2.0*e,grund_y(wpos.xz-vec2(0.0,e))-grund_y(wpos.xz+vec2(0.0,e))));
	VERTEX=(inverse(MODEL_MATRIX)*vec4(wpos,1.0)).xyz;NORMAL=n;
}
void fragment(){
	vec2 q=wpos.xz;float t=wind_wert.z;vec4 sa=texture(rauschen,q*.21),sb=texture(rauschen,q*.043),sc=texture(rauschen,q*1.3);
	float welle=sin((q.x*.8+q.y*.35+sb.g*3.0)*7.0);
	vec3 sand=mix(vec3(.40,.35,.25),vec3(.15,.19,.10),smoothstep(.46,.70,sb.r))*(.62+.35*sa.r+.35*sc.r)*(.88+.12*welle);
	float n1=texture(rauschen,q*.19+vec2(.020,.013)*t).r,n2=texture(rauschen,q*.23-vec2(.017,.021)*t+.37).r;float netz=pow(1.0-clamp(abs(n1-n2)*5.5,0.0,1.0),3.0)*exp(wpos.y*.10);
	ALBEDO=sand;ROUGHNESS=1.0;SPECULAR=0.0;METALLIC=0.0;sonne_sicht=.35;
	IRRADIANCE=vec4(umgebung(vec3(0.0,1.0,0.0))*vec3(.42,.95,.92)*(.85+2.2*netz),1.0);RADIANCE=vec4(0.0,0.0,0.0,1.0);
	FOG=nebel(wpos,CAMERA_POSITION_WORLD);VORBELICHTET
}
#include "res://shader/licht.gdshaderinc"
