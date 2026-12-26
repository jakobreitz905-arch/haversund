shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, shadows_disabled, world_vertex_coords, fog_disabled;
// Ringe, wo Tropfen auf Pflaster und Wasser treffen
#include "res://shader/gemeinsam.gdshaderinc"
uniform float uhr=0.0;uniform float staerke=1.0;
varying vec3 farbe;varying vec2 q;varying float alter;
vec3 h3(float n){return fract(sin(vec3(n*12.9898,n*78.233+1.7,n*37.719+4.1))*43758.5453);}
void vertex(){
	float id=float(INSTANCE_ID);vec3 r0=h3(id+3.0);float k=uhr/.40+r0.x;float n=mod(floor(k),89.0);alter=fract(k);vec3 r=h3(id*1.71+n*7.31);
	vec3 cam=CAMERA_POSITION_WORLD;vec2 box=vec2(15.0);vec2 p=cam.xz+mod(r.xy*box-cam.xz,box)-box*.5;
	float y=boden_y(p)+.014;Ort o=ort_licht(vec3(p.x,y,p.y),vec3(0.0,1.0,0.0));float d=distance(cam,vec3(p.x,y,p.y));float da=smoothstep(.13,.21,o.sicht)*(1.0-smoothstep(5.0,7.4,d));
	float ra=da>.01?(.020+.062*alter)*(.7+.6*r.z):0.0;q=VERTEX.xz*2.0;farbe=(umgebung(vec3(0.0,1.0,0.0))*.42+o.lampen*1.1)*da*staerke;
	VERTEX=vec3(p.x+VERTEX.x*ra*2.0,y,p.y+VERTEX.z*ra*2.0);
}
void fragment(){
	float l=length(q);float ring=smoothstep(.62,.84,l)*smoothstep(1.0,.90,l);float kern=smoothstep(.45,.0,l)*smoothstep(.22,.0,alter)*1.6;
	ALBEDO=farbe;VORBELICHTET_FLACH ALPHA=clamp((ring*(1.0-alter)+kern)*.55,0.0,1.0);
}
