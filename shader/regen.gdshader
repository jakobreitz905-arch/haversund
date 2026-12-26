shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, shadows_disabled, world_vertex_coords, fog_disabled;
// Regenstreifen: ein Wuerfel voller Tropfen wandert mit der Kamera; Licht kommt aus Himmel und Lampen
#include "res://shader/gemeinsam.gdshaderinc"
uniform float fall=0.0;uniform vec2 drift=vec2(0.0);uniform vec2 neigung=vec2(0.0);uniform float staerke=1.0;
varying vec3 farbe;varying vec2 q;
vec3 h3(float n){return fract(sin(vec3(n*12.9898,n*78.233+1.7,n*37.719+4.1))*43758.5453);}
void vertex(){
	vec3 r=h3(float(INSTANCE_ID)+1.0),box=vec3(17.0,10.0,17.0);float s=.85+.30*fract(r.x*7.0);
	vec3 cam=CAMERA_POSITION_WORLD,m=cam+vec3(0.0,1.2,0.0);vec3 p=r*box+vec3(drift.x,-fall*s,drift.y);p=m+mod(p-m,box)-box*.5;
	vec3 ax=normalize(vec3(neigung.x,-9.0*s,neigung.y)),zu=cam-p;float d=length(zu);vec3 sei=normalize(cross(ax,zu));
	Ort o=ort_licht(p,vec3(0.0,1.0,0.0));float da=smoothstep(.13,.21,o.sicht)*smoothstep(.35,1.6,d)*(1.0-smoothstep(6.2,8.3,d));
	farbe=(umgebung(vec3(0.0,1.0,0.0))*.32+umgebung(vec3(0.0,0.0,1.0))*.12+o.lampen*.52)*da*staerke;
	q=vec2(VERTEX.x*2.0,VERTEX.y);float br=da>.01?.0007+.0010*d:0.0;VERTEX=p+ax*(VERTEX.y*(.30+.24*r.z))+sei*(VERTEX.x*br*2.0);
}
void fragment(){
	ALBEDO=farbe;VORBELICHTET_FLACH ALPHA=(1.0-q.x*q.x)*smoothstep(0.0,.3,q.y)*smoothstep(1.0,.55,q.y)*.5;
}
