shader_type canvas_item;
// Runder Kartenausschnitt, gedreht in Blickrichtung
uniform sampler2D karte : source_color, filter_linear_mipmap, repeat_disable;
uniform vec2 mitte=vec2(.5);uniform float winkel=0.0;uniform float weite=.10;uniform float nacht=0.0;
void fragment(){
	vec2 p=UV*2.0-1.0;float r=length(p);float a=1.0-smoothstep(.985,1.0,r);
	float c=cos(winkel),s=sin(winkel);vec2 q=vec2(p.x*c-p.y*s,p.x*s+p.y*c)*weite+mitte;
	vec3 f=texture(karte,q).rgb;if(q.x<0.0||q.y<0.0||q.x>1.0||q.y>1.0)f=q.y>.55?vec3(.16,.27,.32):vec3(.24,.36,.26);
	f=mix(f,f*vec3(.42,.50,.66),nacht*.75);f*=mix(1.0,.72,smoothstep(.72,1.0,r));
	COLOR=vec4(f,a*.95);
}
