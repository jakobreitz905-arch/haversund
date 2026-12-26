shader_type spatial;
render_mode cull_disabled, diffuse_lambert, specular_disabled, depth_prepass_alpha;
#define DURCHSCHEIN .55
#include "res://shader/gemeinsam.gdshaderinc"
uniform sampler2D atlas : source_color, filter_linear_mipmap, repeat_disable;
varying vec3 wpos;varying vec3 wnor;varying float sonne_sicht;varying flat float zelle;
void vertex(){
	zelle=floor(CUSTOM0.x*255.0+.5);vec3 p=(MODEL_MATRIX*vec4(VERTEX,1.0)).xyz;float ph=CUSTOM0.z*6.283,w=CUSTOM0.y;
	float t=wind_wert.z;float b=sin(t*1.1+p.x*.09+p.z*.07)*.6+sin(t*2.3+p.x*.21+ph)*.4;vec2 r=wind_wert.xy;
	vec3 o=vec3(r.x,0.0,r.y)*(b*.5+.5*wind_wert.w)*w*.42+vec3(sin(t*5.1+ph),sin(t*6.3+ph*2.0),cos(t*4.7+ph))*w*.030*(1.0+length(r));
	VERTEX+=(inverse(MODEL_MATRIX)*vec4(o,0.0)).xyz;wpos=p+o;wnor=normalize((MODEL_MATRIX*vec4(NORMAL,0.0)).xyz);
}
void fragment(){
	vec2 z=vec2(mod(zelle,4.0),floor(zelle*.25));vec2 uv=(z+clamp(UV,vec2(.004),vec2(.996)))*.25;
	vec2 g=fwidth(UV)*512.0;float lod=clamp(log2(max(max(g.x,g.y),1.0))-.75,0.0,5.0);vec4 c=textureLod(atlas,uv,lod);
	float a=c.a*(1.0+lod*.12);if(a<.46)discard;
	vec3 n=normalize(wnor);Ort o=ort_licht(wpos,n);vec3 v=normalize(CAMERA_POSITION_WORLD-wpos);
	vec3 alb=c.rgb*pow(COLOR.rgb,vec3(2.2))*2.0;alb*=mix(1.0,.72,tages.x*.6);
	ALBEDO=clamp(alb,vec3(0.0),vec3(.9));ROUGHNESS=.7;SPECULAR=.2;vec3 Eu=ort_diffus(o,n)*.85+umgebung(-n)*o.sicht*.22;
	NORMAL=normalize((VIEW_MATRIX*vec4(n,0.0)).xyz);IRRADIANCE=vec4(Eu,1.0);RADIANCE=vec4(ort_spiegel(o,reflect(-v,n),.6)*.6,1.0);
	sonne_sicht=mix(1.0,sonne_frei(o),smoothstep(nebel_wert.w*.72,nebel_wert.w*.95,length(VERTEX)));FOG=nebel(wpos,CAMERA_POSITION_WORLD);VORBELICHTET
}
#include "res://shader/licht.gdshaderinc"
