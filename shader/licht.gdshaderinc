// Direktes Licht (Sonne/Mond, Scheinwerfer) mit GGX-Glanz; weit entfernte Schatten aus der Horizontkarte
#if defined(HAAR) || defined(HAUT)
void haarlicht(vec3 n,vec3 v,vec3 l,vec3 farbe_,float nl,float at,out vec3 hd,out vec3 hs){
	vec3 T=normalize(straehne.xyz),H=normalize(v+l);float z=max(nl*.72+.28,0.0);hd=vec3(at*z*z*1.15/PI);
	float t1=dot(normalize(T+n*.10),H),t2=dot(normalize(T-n*.16),H);float s1=sqrt(max(1.0-t1*t1,0.0)),s2=sqrt(max(1.0-t2*t2,0.0));
	hs=at*smoothstep(-.1,.45,nl)*(vec3(pow(s1,120.0)*.040)+farbe_*pow(s2,26.0)*.17)*straehne.w;
}
#endif
void light(){
	float nl=dot(NORMAL,LIGHT);float at=ATTENUATION;if(LIGHT_IS_DIRECTIONAL)at*=sonne_sicht;
#ifdef HAAR
	{vec3 hd,hs;haarlicht(NORMAL,VIEW,LIGHT,ALBEDO,nl,at,hd,hs);DIFFUSE_LIGHT+=LIGHT_COLOR*hd;SPECULAR_LIGHT+=LIGHT_COLOR*hs;}   // zwei Glanzbaender quer zur Straehne
#elif defined(DURCHSCHEIN)
	float hinten=max(dot(-VIEW,LIGHT),0.0);DIFFUSE_LIGHT+=LIGHT_COLOR/PI*at*(max(nl*.72+.28,0.0)*.82+DURCHSCHEIN*(.35+.65*hinten*hinten));
#else
#ifdef HAUT
	// Licht dringt in die Haut ein: weicher, roter Uebergang am Schattenrand, auch im Schlagschatten. Augen und aufgemalte Haare nicht
	{float h=(1.0-stoffart.x)*(1.0-stoffart.y);vec3 w=vec3(.30,.16,.12)*h;vec3 k=clamp((vec3(nl)+w)/(1.0+w),0.0,1.0);vec3 a3=mix(vec3(at),pow(vec3(max(at,0.0)),vec3(.80,.96,1.02)),h);
	DIFFUSE_LIGHT+=LIGHT_COLOR/PI*(a3*k*k-vec3(at*max(nl,0.0)))*step(.0001,h);
	if(nl>0.0&&at>0.0&&h>.5){vec3 h2=normalize(VIEW+LIGHT);float n2=max(dot(NORMAL,h2),0.0);SPECULAR_LIGHT+=LIGHT_COLOR*at*nl*(pow(n2,12.0)*.012+pow(n2,60.0)*.035)*h;}}   // zwei Glanzschichten: Haut und Talg
#endif
#ifdef HAUT
	float haut_=1.0-stoffart.y;if(stoffart.y>.001){vec3 hd,hs;haarlicht(NORMAL,VIEW,LIGHT,ALBEDO,nl,at,hd,hs);DIFFUSE_LIGHT+=LIGHT_COLOR*hd*stoffart.y;SPECULAR_LIGHT+=LIGHT_COLOR*hs*stoffart.y;}
#else
	const float haut_=1.0;
#endif
	if(nl>0.0&&at>0.0){
		vec3 h=normalize(VIEW+LIGHT);float nh=max(dot(NORMAL,h),0.0),nv=max(dot(NORMAL,VIEW),.03),vh=clamp(dot(VIEW,h),0.0,1.0);   // nie ueber 1: pow() mit negativer Basis ergibt ungueltige, grell leuchtende Bildpunkte

		float a=max(ROUGHNESS*ROUGHNESS,.012),a2=a*a;float q=nh*nh*(a2-1.0)+1.0;float D=a2/(PI*q*q);float V=.25/max(mix(2.0*nl*nv,nl+nv,a)*.5,1e-3);
		vec3 f0=mix(vec3(.04),ALBEDO,METALLIC);vec3 F=f0+(1.0-f0)*pow(1.0-vh,5.0);
		DIFFUSE_LIGHT+=LIGHT_COLOR/PI*at*nl*haut_;SPECULAR_LIGHT+=LIGHT_COLOR*at*nl*min(D*V,60.0)*F*SPECULAR_AMOUNT*haut_;
	}
#endif
}
