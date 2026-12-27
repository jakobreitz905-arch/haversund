#include "res://shader/gemeinsam.gdshaderinc"
varying vec3 wpos;varying vec3 wnor;varying flat float art;
#ifdef FAHRZEUG
instance uniform vec4 lichter : instance_index(2)=vec4(0.0); // Scheinwerfer, Bremse, Blinker, Blaulicht
#include "res://shader/beulen.gdshaderinc"
#endif
void vertex(){
#ifdef FAHRZEUG
	VERTEX=verbeult(VERTEX);
#endif
	art=floor(CUSTOM1.x*255.0+.5);wpos=(MODEL_MATRIX*vec4(VERTEX,1.0)).xyz;wnor=normalize((MODEL_MATRIX*vec4(NORMAL,0.0)).xyz);}
void fragment(){BLENDEN
	vec3 c=pow(COLOR.rgb,vec3(2.2)),n=normalize(wnor),v=normalize(CAMERA_POSITION_WORLD-wpos);Ort o=ort_licht(wpos,n);vec3 Eu=ort_diffus(o,n);
	vec3 aus=mix(vec3(dot(c,vec3(.33))),c,.6)*.55*Eu+ort_spiegel(o,reflect(-v,n),.1)*(.05+.6*pow(1.0-clamp(dot(n,v),0.0,1.0),5.0));float s=0.0;
#ifdef FAHRZEUG
	if(art>254.0)s=clamp(tages.z*10.0,0.0,1.0)*8.0;else if(art==200.0)s=lichter.x*26.0;else if(art==150.0)s=lichter.x*2.2+lichter.y*12.0;else if(art==220.0)s=clamp(tages.z*10.0,0.0,1.0)*3.0;else if(art==0.0)s=lichter.z*14.0;else if(art==100.0)s=lichter.w*40.0*step(.5,fract(wind_wert.z*1.9));else if(art==101.0)s=lichter.w*40.0*step(.5,fract(wind_wert.z*1.9+.5));
	vec3 e=c*s*max(tages.z,.012+.10*lichter.w);
#else
	vec3 e=c*30.0*tages.z*(art>254.0?1.0:(art==220.0?.12:0.0));
#endif
	vec4 f=nebel(wpos,CAMERA_POSITION_WORLD);ALBEDO=mix(aus+e,f.rgb,f.a);VORBELICHTET_FLACH
}
