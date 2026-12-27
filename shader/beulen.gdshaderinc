// Unfallschaeden am Auto: Ort (Raum des Netzes) und Tiefe von bis zu vier Beulen, gesetzt in skripte/fahrzeug.gd
instance uniform vec4 beule_a : instance_index(3)=vec4(0.0);
instance uniform vec4 beule_b : instance_index(4)=vec4(0.0);
instance uniform vec4 beule_c : instance_index(6)=vec4(0.0);
instance uniform vec4 beule_d : instance_index(7)=vec4(0.0);
float beul_nah(vec3 p,vec4 b){return b.w<=0.0?0.0:smoothstep(1.0,0.0,distance(p,b.xyz)/(.42+b.w*1.9));}
vec3 beul_zug(vec3 p,vec4 b){float k=beul_nah(p,b);if(k<=0.0)return vec3(0.0);float z=sin(p.x*23.0+p.z*17.0)*sin(p.y*29.0+p.z*11.0);return -normalize(vec3(b.x,(b.y-.7)*.35,b.z*.6)+vec3(1e-4))*b.w*k*(.85+.5*z);}
vec3 verbeult(vec3 p){return p+beul_zug(p,beule_a)+beul_zug(p,beule_b)+beul_zug(p,beule_c)+beul_zug(p,beule_d);}
float schramme(vec3 p){return clamp(max(max(beul_nah(p,beule_a)*beule_a.w,beul_nah(p,beule_b)*beule_b.w),max(beul_nah(p,beule_c)*beule_c.w,beul_nah(p,beule_d)*beule_d.w))*7.0,0.0,1.0);}
