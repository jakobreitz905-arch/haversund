// Bewegung von Laub im Wind, gemeinsam fuer sichtbare Blaetter und ihre Schattenform. k = CUSTOM0 (y Staerke, z Takt)
vec3 wind_versatz(vec3 p,vec4 k){
	float ph=k.z*6.283,w=k.y,t=wind_wert.z;float b=sin(t*1.1+p.x*.09+p.z*.07)*.6+sin(t*2.3+p.x*.21+ph)*.4;vec2 r=wind_wert.xy;
	return vec3(r.x,0.0,r.y)*(b*.5+.5*wind_wert.w)*w*.42+vec3(sin(t*5.1+ph),sin(t*6.3+ph*2.0),cos(t*4.7+ph))*w*.030*(1.0+length(r));
}
