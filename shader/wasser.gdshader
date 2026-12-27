shader_type spatial;
render_mode blend_mix, depth_draw_always, cull_disabled, diffuse_lambert, specular_schlick_ggx, shadows_disabled;
#include "res://shader/gemeinsam.gdshaderinc"
uniform sampler2D wellen : filter_linear_mipmap_anisotropic, repeat_enable;
uniform float seegang=1.0;
varying vec3 wpos;varying float sonne_sicht;
void vertex(){wpos=(MODEL_MATRIX*vec4(VERTEX,1.0)).xyz;}
void fragment(){
	float t=wind_wert.z;vec2 p=wpos.xz;float dist=length(VERTEX);
	vec4 a=texture(wellen,p*.0311+vec2(.012,.008)*t),b=texture(wellen,p.yx*.0893+vec2(-.021,.013)*t),c=texture(wellen,p*.271+vec2(.031,-.043)*t);
	float hafen=1.0-smoothstep(150.0,260.0,p.y);hafen*=step(-146.0,p.x)*step(p.x,470.0);float st=seegang*mix(1.0,.42,hafen);
	vec2 s=((a.rg-.5)*.62+(b.ba-.5)*.52+(c.rg-.5)*.34*exp(-dist*.02))*st*.62;vec3 n=normalize(vec3(-s.x,1.0,-s.y));
	vec3 v=normalize(CAMERA_POSITION_WORLD-wpos);if(v.y<0.0)n=-n;Ort o=ort_licht(wpos+vec3(0.0,.4,0.0),vec3(0.0,1.0,0.0));o.y=0.0;
	float grund=textureLod(boden_hoehe,welt_uv(p),0.0).r;vec2 rand=step(abs(p),vec2(511.0));float tiefe=mix(9.0,max(wpos.y-grund,0.0),rand.x*rand.y);
	float f=.02+.98*pow(1.0-clamp(dot(n,v),0.0,1.0),5.0);vec3 Eu=ort_diffus(o,vec3(0.0,1.0,0.0));
	vec3 tief=mix(vec3(.030,.085,.085),vec3(.006,.030,.040),smoothstep(.3,6.0,tiefe));
	// Schaum am Ufer und auf Kaemmen
	vec4 r=texture(rauschen,p*.11+vec2(.01,.006)*t),r2=texture(rauschen,p*.37-vec2(.013,.02)*t);
	float welle=.5+.5*sin(tiefe*5.5+t*1.15+r.r*5.0);float sch=smoothstep(.75,.0,tiefe)*(1.0-hafen)*smoothstep(.42,.75,r2.g*.55+welle*.5);sch=max(sch,smoothstep(.10,.0,tiefe)*(1.0-hafen)*.8);
	sch=max(sch,smoothstep(.80,.96,a.a*.5+r2.g*.5)*st*.5*smoothstep(3.0,8.0,tiefe)*(1.0-hafen));
	ALBEDO=mix(tief,vec3(.72,.76,.76),sch);ROUGHNESS=mix(clamp(.07+dist*.0011,.07,.32),.8,sch);SPECULAR=.35;METALLIC=0.0;
	NORMAL=normalize((VIEW_MATRIX*vec4(n,0.0)).xyz);vec3 rf=reflect(-v,n);rf.y=abs(rf.y);IRRADIANCE=vec4(Eu,1.0);RADIANCE=vec4(ort_spiegel(o,rf,ROUGHNESS),1.0);
	EMISSION=tages.z>.001?lampen_glanz(wpos,n,v,.17)*tages.z*(1.0-sch):vec3(0.0);
	ALPHA=clamp(max(1.0-exp(-tiefe*1.5),f)+sch,0.0,1.0)*smoothstep(0.0,.05,tiefe);
	if(v.y<0.0){   // von unten: heller Spiegel mit bewegtem Fenster zum Himmel
		vec3 h=himmel_farbe(normalize(vec3(-v.x+s.x*1.4,max(-v.y,.05),-v.z+s.y*1.4)));float l=dot(h,vec3(.33));float fe=smoothstep(.50,.78,-v.y+(s.x+s.y)*.9);
		ALBEDO=vec3(0.0);ROUGHNESS=1.0;SPECULAR=0.0;IRRADIANCE=vec4(0.0,0.0,0.0,1.0);RADIANCE=vec4(0.0,0.0,0.0,1.0);EMISSION=mix(vec3(.07,.50,.51)*l/(1.0+l*1.6),h/(1.0+l*1.2)*vec3(.62,.92,.92),fe);ALPHA=1.0;}
	sonne_sicht=mix(1.0,sonne_frei(o),smoothstep(nebel_wert.w*.72,nebel_wert.w*.95,dist));FOG=nebel(wpos,CAMERA_POSITION_WORLD);VORBELICHTET
}
#include "res://shader/licht.gdshaderinc"
