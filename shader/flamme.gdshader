shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, shadows_disabled, depth_draw_never;
// Kleines Feuer auf gekreuzten Flaechen: UV.y 0 oben, 1 unten
#include "res://shader/gemeinsam.gdshaderinc"
instance uniform float staerke : instance_index(0)=1.0;
void fragment(){
	vec2 u=UV;float h=1.0-u.y,z=wind_wert.z;vec2 q=vec2(u.x*.55,u.y*.42+z*.62);
	float r=texture(rauschen,q).r*.62+texture(rauschen,q*2.3+vec2(.37,z*.35)).r*.38;float x=abs(u.x-.5+(r-.5)*.42*h)*2.0;
	float f=smoothstep(.95-h*.30,.10,x+h*1.05-(r-.42)*1.5*(.3+h))*smoothstep(0.0,.05,h);vec3 c=mix(vec3(1.0,.16,.015),vec3(1.0,.62,.16),smoothstep(.25,.95,f));
	ALBEDO=c*f*f*staerke;VORBELICHTET_FLACH
}
