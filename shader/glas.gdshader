shader_type spatial;
render_mode blend_mix, depth_draw_never, cull_back, unshaded, shadows_disabled;
#include "res://shader/gemeinsam.gdshaderinc"
varying vec3 wpos;varying vec3 wnor;
void vertex(){wpos=(MODEL_MATRIX*vec4(VERTEX,1.0)).xyz;wnor=normalize((MODEL_MATRIX*vec4(NORMAL,0.0)).xyz);}
void fragment(){BLENDEN
	vec3 n=normalize(wnor),v=normalize(CAMERA_POSITION_WORLD-wpos);float f=.05+.95*pow(1.0-clamp(dot(n,v),0.0,1.0),5.0);Ort o=ort_licht(wpos,n);
	vec4 r=texture(rauschen,wpos.xz*.3+wpos.y*.41);n=normalize(n+vec3(r.r-.5,(r.g-.5),r.b-.5)*.012);vec3 l=ort_spiegel(o,reflect(-v,n),.03);
	float schmutz=.035*r.g;vec4 nb=nebel(wpos,CAMERA_POSITION_WORLD);float a=clamp(f+schmutz+.02,0.0,1.0);
	ALBEDO=mix((l*f+ort_diffus(o,n)*.5*schmutz)/a,nb.rgb,nb.a);ALPHA=a;VORBELICHTET_FLACH
}
