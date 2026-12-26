// Direktes Licht (Sonne/Mond, Scheinwerfer) mit GGX-Glanz; weit entfernte Schatten aus der Horizontkarte
void light(){
	float nl=dot(NORMAL,LIGHT);float at=ATTENUATION;if(LIGHT_IS_DIRECTIONAL)at*=sonne_sicht;
#ifdef DURCHSCHEIN
	float hinten=max(dot(-VIEW,LIGHT),0.0);DIFFUSE_LIGHT+=LIGHT_COLOR/PI*at*(max(nl*.72+.28,0.0)*.82+DURCHSCHEIN*(.35+.65*hinten*hinten));
#else
#ifdef HAUT
	{vec3 w=vec3(.30,.13,.09);vec3 k=clamp((vec3(nl)+w)/(1.0+w),0.0,1.0);DIFFUSE_LIGHT+=LIGHT_COLOR/PI*at*max(k*k-vec3(max(nl,0.0)),vec3(0.0));}
#endif
	if(nl>0.0&&at>0.0){
		vec3 h=normalize(VIEW+LIGHT);float nh=max(dot(NORMAL,h),0.0),nv=max(dot(NORMAL,VIEW),.03),vh=clamp(dot(VIEW,h),0.0,1.0);   // nie ueber 1: pow() mit negativer Basis ergibt ungueltige, grell leuchtende Bildpunkte

		float a=max(ROUGHNESS*ROUGHNESS,.012),a2=a*a;float q=nh*nh*(a2-1.0)+1.0;float D=a2/(PI*q*q);float V=.25/max(mix(2.0*nl*nv,nl+nv,a)*.5,1e-3);
		vec3 f0=mix(vec3(.04),ALBEDO,METALLIC);vec3 F=f0+(1.0-f0)*pow(1.0-vh,5.0);
		DIFFUSE_LIGHT+=LIGHT_COLOR/PI*at*nl;SPECULAR_LIGHT+=LIGHT_COLOR*at*nl*min(D*V,60.0)*F*SPECULAR_AMOUNT;
	}
#endif
}
