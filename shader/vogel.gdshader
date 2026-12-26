shader_type spatial;
render_mode diffuse_lambert, specular_schlick_ggx, cull_disabled;
// Moewen und Tauben: INSTANCE_CUSTOM = (Fluegel ausgebreitet 0..1, Schlagphase, Art 0 Moewe / 1 Taube, Schlagweite)
// COLOR.r Lage auf dem Fluegel 0..1, COLOR.g Farbteil/8, COLOR.b 1 = Fluegel, COLOR.a 1 = Bein
#include "res://shader/gemeinsam.gdshaderinc"
varying vec3 wpos;varying float sonne_sicht;varying flat float teil;varying flat float vart;
void vertex(){
	float sp=INSTANCE_CUSTOM.x,w=COLOR.r,s=sign(VERTEX.x);vart=INSTANCE_CUSTOM.z;teil=floor(COLOR.g*8.0+.5);
	if(COLOR.b>.5){
		float a=sin(INSTANCE_CUSTOM.y)*INSTANCE_CUSTOM.w,b=sin(INSTANCE_CUSTOM.y-.9)*INSTANCE_CUSTOM.w;vec3 o=VERTEX;float m=min(abs(o.x),.28),r=max(abs(o.x)-.28,0.0);
		o.y+=sin(a)*m+sin(a*.6+b*.8)*r+.05*w;o.x=s*(cos(a)*m+cos(a*.6+b*.8)*r);
		vec3 f=vec3(s*(.052+.012*(1.0-abs(w-.4))),.055-.045*w*step(.1,VERTEX.z+.02),VERTEX.z*.8+.02+w*.17);VERTEX=mix(f,o,sp);NORMAL=normalize(mix(vec3(s*.9,.4,0.0),vec3(-s*sin(a),cos(a),0.0),sp));
	}
	if(COLOR.a>.5)VERTEX.y=mix(VERTEX.y,-.03,clamp(sp*1.6,0.0,1.0));
	wpos=(MODEL_MATRIX*vec4(VERTEX,1.0)).xyz;
}
void fragment(){
	vec3 c=vec3(.78,.78,.76);
	if(vart<.5){if(teil==1.0)c=vec3(.40,.43,.47);else if(teil==2.0)c=vec3(.72,.42,.05);else if(teil==3.0)c=vec3(.05,.05,.055);else if(teil==4.0)c=vec3(.62,.40,.28);}
	else{c=vec3(.20,.215,.25);if(teil==1.0)c=vec3(.27,.29,.33);else if(teil==2.0)c=vec3(.16,.15,.15);else if(teil==3.0)c=vec3(.10,.10,.12);else if(teil==4.0)c=vec3(.45,.12,.10);else if(teil==5.0)c=vec3(.10,.17,.15);}
	ALBEDO=c;ROUGHNESS=.75;SPECULAR=.25;METALLIC=0.0;vec3 vn=normalize(NORMAL);if(!FRONT_FACING)vn=vn;NORMAL=vn;vec3 n=normalize((INV_VIEW_MATRIX*vec4(vn,0.0)).xyz);
	Ort o=ort_licht(wpos,n);vec3 Eu=ort_diffus(o,n);IRRADIANCE=vec4(Eu,1.0);RADIANCE=vec4(Eu*.3,1.0);AO=1.0;EMISSION=vec3(0.0);
	sonne_sicht=mix(1.0,sonne_frei(o),smoothstep(nebel_wert.w*.72,nebel_wert.w*.95,length(VERTEX)));FOG=nebel(wpos,CAMERA_POSITION_WORLD);VORBELICHTET
}
#include "res://shader/licht.gdshaderinc"
