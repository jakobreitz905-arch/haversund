shader_type spatial;
render_mode diffuse_lambert, specular_schlick_ggx, depth_prepass_alpha;
#include "res://shader/gemeinsam.gdshaderinc"
uniform sampler2D atlas : source_color, filter_linear_mipmap_anisotropic, repeat_disable;
varying vec3 wpos;varying vec3 wnor;varying float sonne_sicht;varying float gl;
void vertex(){gl=CUSTOM0.x;VERTEX+=NORMAL*.0015;wpos=(MODEL_MATRIX*vec4(VERTEX,1.0)).xyz;wnor=normalize((MODEL_MATRIX*vec4(NORMAL,0.0)).xyz);if(CUSTOM1.w>.28){float h=tuch(CUSTOM1.w,wpos,wnor);VERTEX+=NORMAL*h;wpos+=wnor*h;}}
void fragment(){BLENDEN
	vec4 c=texture(atlas,vec2(UV.x,1.0-UV.y));if(c.a<.45)discard;vec3 n=normalize(wnor),v=normalize(CAMERA_POSITION_WORLD-wpos);Ort o=ort_licht(wpos,n);
	ALBEDO=min(c.rgb*pow(COLOR.rgb,vec3(2.2)),vec3(.9));ROUGHNESS=.5;SPECULAR=.4;IRRADIANCE=vec4(ort_diffus(o,n),1.0);RADIANCE=vec4(ort_spiegel(o,reflect(-v,n),.5),1.0);
	EMISSION=ALBEDO*gl*tages.z*2.2;sonne_sicht=mix(1.0,sonne_frei(o),smoothstep(nebel_wert.w*.72,nebel_wert.w*.95,length(VERTEX)));FOG=nebel(wpos,CAMERA_POSITION_WORLD);VORBELICHTET
}
#include "res://shader/licht.gdshaderinc"
