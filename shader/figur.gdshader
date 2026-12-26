shader_type spatial;
render_mode diffuse_lambert, specular_schlick_ggx;
#include "res://shader/gemeinsam.gdshaderinc"
uniform sampler2D farbe : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D normale : hint_normal, filter_linear_mipmap, repeat_enable;
uniform sampler2D glanz : filter_linear_mipmap, repeat_enable;
uniform float haut=0.0;
uniform float ausschnitt=0.0;
instance uniform float treffer=0.0;
instance uniform vec4 toenung : source_color=vec4(1.0);
varying vec3 wpos;varying float sonne_sicht;
void vertex(){wpos=(MODEL_MATRIX*vec4(VERTEX,1.0)).xyz;}
void fragment(){
	vec4 c=texture(farbe,UV);if(ausschnitt>.5&&c.a<.42)discard;vec3 nm=texture(normale,UV).rgb*2.0-1.0;nm.z=sqrt(max(1.0-dot(nm.xy,nm.xy),.05));
	vec3 N=normalize(NORMAL);if(!FRONT_FACING)N=-N;vec3 vn=normalize(normalize(TANGENT)*nm.x+normalize(BINORMAL)*nm.y+N*nm.z);NORMAL=vn;
	vec3 n=normalize((INV_VIEW_MATRIX*vec4(vn,0.0)).xyz),v=normalize(CAMERA_POSITION_WORLD-wpos);Ort o=ort_licht(wpos,n);
	float g=texture(glanz,UV).r;ALBEDO=min(c.rgb*toenung.rgb*1.06,vec3(.85));ROUGHNESS=clamp(.78-g*.42-tages.x*.12*(1.0-haut),.25,1.0);SPECULAR=.40;METALLIC=0.0;
	vec3 Eu=ort_diffus(o,n);float rand=pow(1.0-clamp(dot(n,v),0.0,1.0),3.0);Eu+=umgebung(n)*o.sicht*rand*.35;
	IRRADIANCE=vec4(Eu,1.0);RADIANCE=vec4(ort_spiegel(o,reflect(-v,n),ROUGHNESS)*.8,1.0);EMISSION=vec3(1.0,.12,.05)*treffer*.12*amb_oben.g*8.0;
	AO=mix(.78,1.0,clamp(o.y*.7+.35,0.0,1.0));sonne_sicht=mix(1.0,sonne_frei(o),smoothstep(nebel_wert.w*.72,nebel_wert.w*.95,length(VERTEX)));FOG=nebel(wpos,CAMERA_POSITION_WORLD);
}
#include "res://shader/licht.gdshaderinc"
