shader_type spatial;
render_mode cull_disabled, diffuse_lambert, specular_disabled, depth_prepass_alpha;
#define DURCHSCHEIN .55
#include "res://shader/gemeinsam.gdshaderinc"
#include "res://shader/wind.gdshaderinc"
uniform sampler2D atlas : source_color, filter_linear_mipmap, repeat_disable;
// Umgebungslicht, Himmel und Dunst werden je Ecke berechnet, nicht je Bildpunkt: Im Wald liegen bis zu zwanzig Lagen
// Nadeln hintereinander, und die Blattflaechen sind klein genug, dass man keinen Unterschied sieht.
varying vec3 wpos;varying vec3 wnor;varying float sonne_sicht;varying flat vec2 zelle;
varying vec3 v_licht;varying vec3 v_glanz;varying vec4 v_dunst;varying vec3 v_ton;varying float v_frei;
void vertex(){
	float zn=floor(CUSTOM0.x*255.0+.5);zelle=vec2(mod(zn,4.0),floor(zn*.25));vec3 p=(MODEL_MATRIX*vec4(VERTEX,1.0)).xyz;vec3 o=wind_versatz(p,CUSTOM0);
	VERTEX+=(inverse(MODEL_MATRIX)*vec4(o,0.0)).xyz;wpos=p+o;wnor=normalize((MODEL_MATRIX*vec4(NORMAL,0.0)).xyz);
	if(IN_SHADOW_PASS)VERTEX=vec3(0.0); // den Schatten wirft eine eigene, schlichte Form (schatten.gdshader)
	else{
		vec3 n=wnor;Ort q=ort_licht(wpos,n);vec3 v=normalize(CAMERA_POSITION_WORLD-wpos);
		v_licht=ort_diffus(q,n)*.85+umgebung(-n)*q.sicht*.22;v_glanz=ort_spiegel(q,reflect(-v,n),.6)*.6;v_frei=sonne_frei(q);v_dunst=nebel(wpos,CAMERA_POSITION_WORLD);
		v_ton=pow(COLOR.rgb,vec3(2.2))*2.0*mix(1.0,.72,tages.x*.6);
	}
}
void fragment(){BLENDEN
	vec2 uv=(zelle+clamp(UV,vec2(.004),vec2(.996)))*.25;
	vec2 g=fwidth(UV)*512.0;float lod=clamp(log2(max(max(g.x,g.y),1.0))-.75,0.0,5.0);vec4 c=textureLod(atlas,uv,lod);
	float a=c.a*(1.0+lod*.12);if(a<.46)discard;
	ALBEDO=clamp(c.rgb*v_ton,vec3(0.0),vec3(.9));ROUGHNESS=.7;SPECULAR=.2;
	NORMAL=normalize((VIEW_MATRIX*vec4(wnor,0.0)).xyz);IRRADIANCE=vec4(v_licht,1.0);RADIANCE=vec4(v_glanz,1.0);
	sonne_sicht=mix(1.0,v_frei,smoothstep(nebel_wert.w*.72,nebel_wert.w*.95,length(VERTEX)));FOG=v_dunst;VORBELICHTET
}
#include "res://shader/licht.gdshaderinc"
