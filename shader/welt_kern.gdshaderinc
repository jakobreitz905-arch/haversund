// Oberflaechen der Stadt: zwei Materialschichten, Naesse, Pfuetzen, Schmutz
#include "res://shader/gemeinsam.gdshaderinc"
varying flat vec4 lagen;   // Schicht A, Schicht B, Rauheit, Muster
varying vec4 werte;        // Mischung, Regen, Metall, Lack
varying vec3 wpos;
varying vec3 wnor;
varying float sonne_sicht;
varying float duenn;      // 0 = normales Teil, sonst wie stark ein Draht verbreitert wurde
#ifdef FAHRZEUG
instance uniform vec4 lack : source_color, instance_index(0)=vec4(.5,.5,.5,1.0);
instance uniform float schmutz : instance_index(1)=0.0;
#include "res://shader/beulen.gdshaderinc"
varying vec3 blech; // Ort am unverbeulten Netz
#endif
#ifdef RAUM
uniform vec4 raum_lampe[14];
uniform vec4 raum_farbe[14];
uniform int raum_zahl=0;
uniform vec4 raum_grund=vec4(.5,.42,.32,1.0);
uniform vec4 raum_lo=vec4(0.0);
uniform vec4 raum_hi=vec4(0.0);
#endif
void vertex(){
	lagen=vec4(CUSTOM0.x*255.0+.5,CUSTOM0.y*255.0+.5,CUSTOM0.w*255.0/128.0,CUSTOM1.y*255.0+.5);
	werte=vec4(CUSTOM0.z,CUSTOM1.x,CUSTOM1.z,CUSTOM1.w);
#ifdef FAHRZEUG
	blech=VERTEX;VERTEX=verbeult(VERTEX);
#endif
	wpos=(MODEL_MATRIX*vec4(VERTEX,1.0)).xyz;wnor=normalize((MODEL_MATRIX*vec4(NORMAL,0.0)).xyz);duenn=0.0;
	// Draehte und Seile (Halbmesser steckt in CUSTOM1.w) bleiben in der Ferne gut einen Bildpunkt breit statt in Punkte zu zerfallen; dafuer werden sie blasser
	float dr=CUSTOM1.w*255.0;
	if(dr>19.5&&dr<70.0&&!IN_SHADOW_PASS){
		float px=2.0*distance(wpos,CAMERA_POSITION_WORLD)/(abs(PROJECTION_MATRIX[1][1])*VIEWPORT_SIZE.y);float r=max((dr-20.0)*.0005,.002),mehr=max(px*.62-r,0.0);
		VERTEX+=NORMAL*(mehr/length(MODEL_MATRIX[0].xyz));wpos+=wnor*mehr;duenn=mehr/(r+mehr);
	}
	else if(dr>71.5&&dr<121.0){float h=tuch(CUSTOM1.w,wpos,wnor);VERTEX+=NORMAL*h;wpos+=wnor*h;}
}
void fragment(){BLENDEN
	int A=int(lagen.x),B=int(lagen.y);vec2 uv=UV;vec2 dx=dFdx(uv),dy=dFdy(uv);
	vec4 c=textureGrad(welt_a,vec3(uv,float(A)),dx,dy);vec4 n=textureGrad(welt_b,vec3(uv,float(A)),dx,dy);
	float met=max(werte.z,MET[A]);vec3 farb=pow(COLOR.rgb,vec3(2.2))*2.0;
	vec2 gross=wpos.xz*.021+wpos.y*vec2(.017,.031);vec4 r1=texture(rauschen,gross);
	vec3 alb=c.rgb*farb;float rau=c.a;float hoehe=n.b;float ao=n.a;
	int mu=int(lagen.w);float hell=1.0;
	if(mu>=8){float s=fract(uv.x*SM[A]/.44);float k=smoothstep(.0,.02,s)-smoothstep(.5,.52,s);vec3 h=vec3(.60,.54,.42),d=mu==8?vec3(.022,.085,.055):(mu==9?vec3(.03,.075,.16):(mu==10?vec3(.30,.035,.028):vec3(.62,.40,.07)));alb=mix(d,h,k)*(.82+.36*r1.g);rau=.9;}
	else if(werte.x>.004){
		float k=SM[A]/SM[B];vec4 rm=texture(rauschen,uv*SM[A]*.11+.37);float maske=rm.r*.62+rm.g*.38;maske=clamp((maske-.5)*1.45+.5,0.0,1.0);
		float m=smoothstep(1.0-werte.x-.035,1.0-werte.x+.035,mix(maske,hoehe,.12)+(werte.x-.5)*.09);
		if(m>.003){vec4 c2=textureGrad(welt_a,vec3(uv*k,float(B)),dx*k,dy*k);vec4 n2=textureGrad(welt_b,vec3(uv*k,float(B)),dx*k,dy*k);
			if(B==8)c2.rgb*=mix(vec3(.85),farb,.80);else if(B==36)c2.rgb*=vec3(.74,1.04,.58);
			float kante=m*(1.0-m)*4.0;alb=mix(alb,c2.rgb,m)*(1.0-.32*kante);rau=mix(rau,c2.a,m);n=mix(n,n2,m);n.a*=1.0-.25*kante;ao=n.a;hoehe=n.b;met*=1.0-m*step(.5,met);}
	}
	rau=clamp(rau*lagen.z,.04,1.0);
	vec3 geo=normalize(wnor);
#ifdef FAHRZEUG
	float sr=schramme(blech),kratz=0.0;if(sr>.01){vec4 q1=texture(rauschen,blech.zy*.55+blech.x*.3),q2=texture(rauschen,vec2(blech.z*.25,blech.y*2.6)+blech.x);geo=normalize(geo+(q1.rgb-.5)*sr*1.5);kratz=smoothstep(.62-sr*.30,.70-sr*.25,q2.r*.6+q1.g*.4);}
#endif
	if(!FRONT_FACING)geo=-geo;float oben=geo.y;
#ifndef RAUM
	alb*=.86+.28*r1.r;
#endif
	Ort o=ort_licht(wpos,geo);
	float staub=0.0;
#ifndef RAUM
	// Spritzwasser und Schmutz am Sockel der Waende
	staub=(1.0-smoothstep(0.0,1.15,o.y+geo.y*3.0))*(1.0-abs(oben))*(.35+.65*r1.g);alb*=1.0-.42*staub;
#endif
#ifdef FAHRZEUG
	float lk=step(.5,werte.w);alb=mix(alb,lack.rgb,lk);rau=mix(rau,.22+.25*schmutz,lk);alb=mix(alb,vec3(.10,.095,.09),kratz*lk*.85);rau=mix(rau,.62,max(kratz,sr*.35)*lk);
#endif
	vec2 nn=n.rg*2.0-1.0;float tief=1.0;float nass=tages.x*werte.y;float pf=0.0;
	if(nass>.01){
		float poren=1.0-met;float fl=smoothstep(.75,.97,oben);
		vec4 rp=texture(rauschen,wpos.xz*.043+.61);pf=fl*nass*smoothstep(.62-tages.y*.36,.74-tages.y*.30,rp.r*.75+(1.0-hoehe)*.42*(.4+.6*rp.g));
		float w=nass*mix(.45,1.0,fl);alb*=mix(1.0,mix(1.0,.50,poren),w*(1.0-pf*.2));
		rau=mix(rau,mix(rau*.55,.16+.22*hoehe*0.0+.10*rp.g,fl),w*.92);rau=mix(rau,.035,pf);tief=mix(1.0,.02,pf)*mix(1.0,.85,w);ao=mix(ao,1.0,pf);
		if(pf>.05&&tages.y>.6){float t=wind_wert.z;vec2 q=wpos.xz*5.0;float h0=tropfen(q,t)+tropfen(q*1.7+3.3,t+.37);nn+=vec2(dFdx(h0),dFdy(h0))*1.6*pf*nebel_wert.z;}
	}
	vec3 nt=vec3(nn*tief,sqrt(max(1.0-dot(nn,nn),.05)));
	vec3 T=normalize(TANGENT),Bi=normalize(BINORMAL),No=normalize(NORMAL);
	vec3 vn=normalize(T*nt.x+Bi*nt.y+No*nt.z);NORMAL=vn;
	vec3 wn=normalize((INV_VIEW_MATRIX*vec4(vn,0.0)).xyz),wv=normalize((INV_VIEW_MATRIX*vec4(VIEW,0.0)).xyz);
	ao*=COLOR.a;
	vec3 Eu;vec3 L;vec3 rf=reflect(-wv,wn);
#ifdef RAUM
	Eu=raum_grund.rgb*(.55+.45*wn.y*.5+.2)*.55*tages.z+umgebung(wn)*o.sicht*.55+amb_haus.rgb*.45;L=raum_grund.rgb*.30*tages.z+amb_haus.rgb*.6;vec3 sp=vec3(0.0);
	for(int i=0;i<raum_zahl;i++){vec3 l=raum_lampe[i].xyz-wpos;float d2=dot(l,l);float R=raum_lampe[i].w;l/=sqrt(d2);float ab=max(1.0-d2/(R*R*2.2),0.0);float nl=max(dot(wn,l)*.82+.18,0.0);vec3 e=raum_farbe[i].rgb*(ab*ab/(d2+.45));Eu+=e*nl;vec3 h=normalize(l+wv);float a=max(rau*rau,.03);sp+=e*pow(max(dot(wn,h),0.0),2.0/(a*a)-1.0)*(.05/(a*a))*nl;}
	EMISSION=sp*.35*ao;
#else
	Eu=ort_diffus(o,wn);L=ort_spiegel(o,rf,rau);
#if CURRENT_RENDERER == RENDERER_MOBILE
	L*=1.0-.42*nass*smoothstep(.5,.9,oben);   // dessen Naeherungsformel spiegelt flach gesehenen, leicht rauen Boden zu hell
#endif
	if(nass>.05&&oben>.5&&tages.z>.001)EMISSION=lampen_glanz(wpos,wn,wv,max(rau,.09))*tages.z*mix(.5,1.0,pf);
	else if(met>.5||werte.w>.5)EMISSION=lampen_glanz(wpos,wn,wv,max(rau,.16))*tages.z;
#endif
#ifndef RAUM
	if(wpos.y<-.35&&CAMERA_POSITION_WORLD.y<0.0){   // Alles Versunkene: Algen und wandernde Lichtnetze
		vec2 q=wpos.xz;float t=wind_wert.z;vec4 sa=texture(rauschen,q*.21);
		alb=mix(alb,vec3(.12,.17,.10),smoothstep(.35,.75,sa.g*.6+oben*.4)*.65);rau=.95;
		float n1=texture(rauschen,q*.19+vec2(.020,.013)*t).r,n2=texture(rauschen,q*.23-vec2(.017,.021)*t+.37).r;float netz=pow(1.0-clamp(abs(n1-n2)*5.5,0.0,1.0),3.0)*exp(wpos.y*.10);
		vec3 h=umgebung(vec3(0.0,1.0,0.0));Eu=h*vec3(.42,.95,.92)*(.50+.35*wn.y+2.2*netz*max(wn.y,0.0));L=vec3(0.0);EMISSION=vec3(0.0);
	}
#endif
	alb/=1.0+max(max(alb.r,max(alb.g,alb.b))-.42,0.0)*.62;ALBEDO=clamp(alb,vec3(0.0),vec3(.92));ROUGHNESS=rau;METALLIC=met;SPECULAR=.5;AO=ao;AO_LIGHT_AFFECT=.35;
	IRRADIANCE=vec4(Eu,1.0);RADIANCE=vec4(L*mix(1.0,ao,.7),1.0);
	float dist=length(VERTEX);sonne_sicht=mix(1.0,sonne_frei(o),smoothstep(nebel_wert.w*.72,nebel_wert.w*.95,dist));
#ifdef RAUM
	sonne_sicht=1.0;
#else
	vec4 f=nebel(wpos,CAMERA_POSITION_WORLD);f.a=mix(f.a,1.0,duenn*.5);FOG=f;VORBELICHTET
#endif
}
#include "res://shader/licht.gdshaderinc"
