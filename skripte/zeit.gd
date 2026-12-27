extends Node
## Tageszeit, Sonne, Mond, Wetter. Versorgt alle Shader mit Licht- und Nebelwerten.
signal stunde_neu(h:int)
const BREITE:=deg_to_rad(54.0)
const DEKL:=deg_to_rad(3.0)
const DREH:=deg_to_rad(70.0) # Stadtplan ist gegen Norden gedreht: Abendsonne faellt schraeg in die Ankergasse
var stunde:=17.6
var tag:=1
var tempo:=0.5            # Spielminuten je Sekunde
var laeuft:=true
var nass:=0.85
var regen:=0.0
var wolken:=0.46
var ziel_regen:=0.0
var ziel_wolken:=0.46
var sturm:=0.0
var nebel:=0.0              # Seenebel, 0 bis 1; kommt nur in den Morgenstunden
var ziel_nebel:=0.0
var vor:=1.0                # Vorbelichtung, nur im Mobile-Renderer ungleich 1
var _mobil:=false
var blitz:=0.0              # 0..1, hellt fuer einen Augenblick alles auf
var wind:=Vector2(.75,.35)
var lampen:=0.0
var belichtung:=1.0
var anpassung:=1.0          # Augenanpassung der Kamera
var sonne_hoehe:=0.0
var sonne_ri:=Vector3.UP
var licht:DirectionalLight3D
var umgebung:Environment
var schattenweite:=90.0
var _tab:Array=[]
var _t:=0.0
var _wetter_t:=300.0
var _alt_h:=-1
var rng:=RandomNumberGenerator.new()
func _ready()->void:
	process_mode=Node.PROCESS_MODE_PAUSABLE;_mobil=RenderingServer.get_current_rendering_method()=="mobile"
	var j:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://daten/himmel.json"));_tab=j.tab
	for t in _tab:
		for k in ["sonne","wolke","oben","hin","weg","seite"]:t[k]=Vector3(t[k][0],t[k][1],t[k][2])
	rng.randomize()
func ist_nacht()->bool:return sonne_hoehe<deg_to_rad(-2.0)
func uhr()->String:return "%02d:%02d"%[int(stunde),int(fposmod(stunde,1.0)*60.0)]
func setze(h:float,n:=-1.0,w:=-1.0,r:=-1.0)->void:
	stunde=fposmod(h,24.0);nebel=0.0;ziel_nebel=0.0
	if n>=0.0:nass=n
	if w>=0.0:wolken=w;ziel_wolken=w
	if r>=0.0:regen=r;ziel_regen=r
	aktualisiere()
func vorstellen(std:float)->void:
	stunde+=std
	while stunde>=24.0:stunde-=24.0;tag+=1
	aktualisiere()
func _process(dt:float)->void:
	_t+=dt
	if laeuft:
		stunde+=tempo*dt/60.0
		if stunde>=24.0:stunde-=24.0;tag+=1
		_wetter_t-=dt
		if _wetter_t<=0.0:
			_wetter_t=rng.randf_range(240,520);var z:=rng.randf()
			if z<.30:ziel_wolken=.80;ziel_regen=rng.randf_range(.5,1.0)
			elif z<.62:ziel_wolken=rng.randf_range(.40,.60);ziel_regen=0.0
			else:ziel_wolken=rng.randf_range(.25,.45);ziel_regen=0.0
			ziel_nebel=rng.randf_range(.45,1.0) if stunde>3.5 and stunde<8.0 and ziel_regen==0.0 and rng.randf()<.45 else 0.0
	if stunde>9.5 or stunde<3.0:ziel_nebel=0.0
	nebel=move_toward(nebel,ziel_nebel,dt*.012)
	wolken=move_toward(wolken,ziel_wolken,dt*.012);regen=move_toward(regen,ziel_regen if wolken>.66 or ziel_regen<regen else 0.0,dt*.03)
	nass=move_toward(nass,1.0,dt*.02*regen) if regen>.05 else move_toward(nass,.0,dt*.0012)
	var h:=int(stunde)
	if h!=_alt_h:_alt_h=h;stunde_neu.emit(h)
	aktualisiere()
func _bei(el:float,k:String)->Vector3:
	var i:=0
	while i<_tab.size()-2 and _tab[i+1].el<el:i+=1
	var f:=clampf((el-_tab[i].el)/(_tab[i+1].el-_tab[i].el),0.0,1.0);return (_tab[i][k] as Vector3).lerp(_tab[i+1][k],f)
func _ebene(el:float)->float:
	var i:=0
	while i<_tab.size()-2 and _tab[i+1].el<el:i+=1
	return (i+clampf((el-_tab[i].el)/(_tab[i+1].el-_tab[i].el),0.0,1.0)+.5)/_tab.size()
func _v(n:String,a:Vector3,w:float)->void:RenderingServer.global_shader_parameter_set(n,Vector4(a.x,a.y,a.z,w))
func aktualisiere()->void:
	var hw:=(stunde-12.6)/24.0*TAU;var se:=sin(BREITE)*sin(DEKL)+cos(BREITE)*cos(DEKL)*cos(hw);var el:=asin(clampf(se,-1,1));sonne_hoehe=el
	var az:=atan2(sin(hw),cos(hw)*sin(BREITE)-tan(DEKL)*cos(BREITE))-DREH
	var s:=Vector3(-sin(az)*cos(el),sin(el),cos(az)*cos(el));sonne_ri=s;var eg:=rad_to_deg(el)
	var nacht:=smoothstep(-2.0,-9.0,eg);var mond:=Vector3(sin(az*.5+.6)*.62,.60,cos(az*.5+.6)*.62).normalized()
	var wk:=clampf((wolken-.62)/.25,0.0,1.0)
	var so:=_bei(eg,"sonne")*(1.0-.93*wk);var hell:=1.0-.42*wk;var ob:=_bei(eg,"oben")*hell;var hi:=_bei(eg,"hin")*hell;var we:=_bei(eg,"weg")*hell;var se2:=_bei(eg,"seite")*hell
	if wk>0.0:
		var m:=(ob+hi+we)*.333;var g:=(m.x+m.y+m.z)/3.0;var gr:=Vector3(g,g*1.0,g*1.03);ob=ob.lerp(gr*1.25,wk*.8);hi=hi.lerp(gr*.8,wk*.8);we=we.lerp(gr*.75,wk*.8);se2=se2.lerp(gr*.75,wk*.8)
	var mh:=nacht*.0065*(1.0-.6*wk);var nb:=Vector3(.0020,.0032,.0062)*nacht*(1.0-.3*wk)
	ob+=nb*1.1;hi+=nb;we+=nb;se2+=nb
	var ns:=maxf(s.y,0.0);var sl:=so*maxf(ns,.04);var unten:=(ob*.9+sl)*.17
	# Abglanz in Gassen: mittlere Hauswand im Umgebungslicht
	var haus:=(ob*.42+hi*.2+we*.2+so*(.09+.30*ns))*.60*Vector3(1.10,.97,.84)
	var bo:=unten*.38;hi+=bo;we+=bo;se2+=bo   # senkrechte Flaechen sehen zur Haelfte den Boden: sonniges Pflaster und Gras hellen Schattenseiten auf
	lampen=smoothstep(8.5,3.0,eg)*.115;lampen=maxf(lampen,.05*wk*smoothstep(25.0,8.0,eg))
	var hor:=s if nacht<.5 else mond
	var ri:=atan2(hor.z,hor.x)/(PI/4.0);if ri<0.0:ri+=8.0
	_v("sonne_ri",hor,clampf(ri,0.0,7.999));_v("himmel_wert",Vector3(_ebene(eg),clampf(wolken*.35+wk*.9,0,1),hell),tan(asin(clampf(hor.y,-.99,.99))))
	_v("tages",Vector3(nass,clampf(nass*1.05-.25+regen*.4,0,1),lampen),stunde)
	var E:=(ob.x*.3+ob.y*.5+ob.z*.2)+.45*(so.x*.3+so.y*.5+so.z*.2)*maxf(ns*.86+.14*sqrt(maxf(1.0-ns*ns,0.0)),.10)+lampen*.12
	belichtung=clampf(.98*pow(E,-.78)*(1.0-.26*exp(-pow((eg-4.5)/6.0,2.0))),1.4,60.0)
	vor=belichtung*anpassung*.5 if _mobil else 1.0;RenderingServer.global_shader_parameter_set("vorbelichtung",vor)
	if blitz>.001:
		var bl:=Vector3(.62,.74,1.0)*blitz*1.5/belichtung;ob+=bl;hi+=bl*.75;we+=bl*.75;se2+=bl*.55;haus+=bl*.30;nb+=bl*.7
	_v("amb_oben",ob,0);_v("amb_hin",hi,0);_v("amb_weg",we,0);_v("amb_seite",se2,0);_v("amb_unten",unten,0);_v("amb_haus",haus,0);_v("nacht_himmel",nb,nacht*(1.0-wk))
	var dunst:=.00055+.0011*smoothstep(8.0,.0,absf(eg))+.0022*wk+.0024*regen+.0075*nebel
	_v("nebel_wert",Vector3(dunst,lerpf(70.0,26.0,nebel),maxf(regen,.0)),schattenweite)
	_v("wolke_farbe",_bei(eg,"wolke")*(1.0-.75*wk)*(1.0-nacht),clampf(wolken,0,1));_v("mond_wert",mond,nacht)
	_v("wind_wert",Vector3(wind.x,wind.y,fmod(_t,3600.0)),.35+.3*sin(_t*.23)+.2*sin(_t*.71)+sturm)
	if licht:
		var d:=hor;licht.basis=Basis.looking_at(-d,Vector3.UP if absf(d.y)<.99 else Vector3.RIGHT)
		if nacht<.5 and so.x>.0002:
			var mx:=maxf(so.x,maxf(so.y,so.z));licht.light_color=Color(so.x/mx,so.y/mx,so.z/mx).linear_to_srgb();licht.light_energy=mx*1.05*vor;licht.visible=true
		else:licht.light_color=Color(.62,.74,1.0);licht.light_energy=mh*vor;licht.visible=nacht>.02
	if umgebung:
		umgebung.tonemap_exposure=belichtung*anpassung/vor
		# Farbstimmung: abends satt und kontrastreich, bei Regen und Nebel gedaempft; nachts leuchten Lampen in feuchter Luft weiter
		var gold:=exp(-pow((eg-3.5)/6.5,2.0))*(1.0-wk);umgebung.adjustment_contrast=1.06+.05*gold+.04*nacht-.05*nebel;umgebung.adjustment_saturation=1.14+.12*gold-.18*wk-.12*nebel-.05*nacht
		umgebung.glow_intensity=.55+.30*nacht*maxf(regen,nebel)+.12*gold
