shader_type spatial;
render_mode blend_mix, depth_draw_never, cull_back, unshaded, shadows_disabled;
#include "res://shader/gemeinsam.gdshaderinc"
varying vec3 wpos;varying vec3 wnor;varying vec3 lok;
instance uniform float bruch : instance_index(8)=0.0; // 0 heil, ab .3 Spruenge, 1 herausgefallen
void vertex(){lok=VERTEX;wpos=(MODEL_MATRIX*vec4(VERTEX,1.0)).xyz;wnor=normalize((MODEL_MATRIX*vec4(NORMAL,0.0)).xyz);}
void fragment(){BLENDEN
	vec3 n=normalize(wnor),v=normalize(CAMERA_POSITION_WORLD-wpos);float f=.05+.95*pow(1.0-clamp(dot(n,v),0.0,1.0),5.0);Ort o=ort_licht(wpos,n);
	vec4 r=texture(rauschen,wpos.xz*.3+wpos.y*.41);n=normalize(n+vec3(r.r-.5,(r.g-.5),r.b-.5)*.012);vec3 l=ort_spiegel(o,reflect(-v,n),.03);
	float schmutz=.035*r.g;vec4 nb=nebel(wpos,CAMERA_POSITION_WORLD);float a=clamp(f+schmutz+.02,0.0,1.0);
	if(bruch>.05){ // Spinnennetz aus Zellkanten
		vec2 g=vec2(lok.z+lok.x*.7,lok.y*1.3+lok.x*.2)*9.0,z=floor(g),r2=fract(g);float d1=9.0,d2=9.0;
		for(int i=-1;i<=1;i++)for(int j=-1;j<=1;j++){vec2 c=vec2(float(i),float(j)),h=fract(sin(vec2(dot(z+c,vec2(127.1,311.7)),dot(z+c,vec2(269.5,183.3))))*43758.5);float e=length(c+h-r2);if(e<d1){d2=d1;d1=e;}else d2=min(d2,e);}
		float zelle=fract(sin(dot(z,vec2(41.3,289.1)))*951.1);if(bruch>.9&&zelle<.86)discard;
		float riss=smoothstep(.09,.02,d2-d1)*step(zelle,bruch*1.5);l+=vec3(.25)*riss*(o.sicht+.2);f=max(f,riss*.8);a=max(a,riss*.75);
	}
	ALBEDO=mix((l*f+ort_diffus(o,n)*.5*schmutz)/a,nb.rgb,nb.a);ALPHA=a;VORBELICHTET_FLACH
}
