class_name Hud extends CanvasLayer
## Anzeigen im Spiel: Minikarte, Leben, Auftrag, Untertitel, Hinweise, Fahndung, Fadenkreuz
const DUNKEL:=Color(.043,.063,.078,.74);const HELL:=Color(.95,.93,.88);const SIGNAL:=Color(.95,.44,.24);const GOLD:=Color(.97,.78,.42);const ROT:=Color(.87,.25,.20);const BLAU:=Color(.42,.68,.78)
var f_text:Font;var f_fett:Font;var f_schmal:Font;var f_titel:Font
var bild:Control;var mini:ColorRect;var _schwarz:ColorRect;var _schmerz:ColorRect;var sm:ShaderMaterial
var angebot_:={};var _an:=0.0
var auftrag_name:="";var auftrag_text:="";var _auf:=0.0;var _auf_t:=0.0
var ut_name:="";var ut_text:="";var ut_bis:=0.0;var ut_t:=0.0;var ut_weiter:=false
var rufe:Array=[];var hinw:Array=[];var _titel:={};var _treffer:=0.0;var _kopf:=false;var _pfeile:Array=[];var _warn:Dictionary={}
var _fahnen:=0;var _fahne_t:=0.0;var _flucht:=0.0;var _fest:=0.0;var _sp:=0.0;var ziele:Array=[] # {ort/node, farbe, text, r}
var _ort:="";var _ort_t:=0.0;var _ort_n:=0.0;var sichtbar:=true;var _t:=0.0;var _zoom:=.085;var _kreuz:=0.0;var fps_text:="";var _ft:=0.0;var neben:Array=[];var zeit_bis:=-1.0;var fortschritt_:=-1.0;var fortschritt_name:=""
var leiste:=0.0 # Kinobalken im Gespraech
var messer:Array=[] # [[Knoten, Wert 0..1]]: Misstrauen beim Beschatten
var wahl_:={};var zettel_:={};var _abdunkeln:TextureRect;var _tafel:Label;var _foto:={};var f_hand:Font
func _ready()->void:
	layer=10;process_mode=Node.PROCESS_MODE_ALWAYS;f_text=load("res://schrift/Barlow-Medium.ttf");f_fett=load("res://schrift/Barlow-SemiBold.ttf");f_schmal=load("res://schrift/BarlowCondensed-SemiBold.ttf");var ft:=FontVariation.new();ft.base_font=load("res://schrift/PlayfairDisplaySC-Bold.ttf");ft.opentype_features={TextServerManager.get_primary_interface().name_to_tag("liga"):0};f_titel=ft
	_schmerz=ColorRect.new();_schmerz.set_anchors_preset(Control.PRESET_FULL_RECT);_schmerz.mouse_filter=Control.MOUSE_FILTER_IGNORE;var s:=Shader.new();s.code="shader_type canvas_item;uniform float m=0.0;uniform vec3 f:source_color=vec3(.6,.05,.03);void fragment(){vec2 p=UV*2.0-1.0;float r=dot(p*vec2(.80,.86),p*vec2(.80,.86));COLOR=vec4(f,smoothstep(.42,1.35,r)*m);}";var m:=ShaderMaterial.new();m.shader=s;_schmerz.material=m;add_child(_schmerz)
	_abdunkeln=TextureRect.new();_abdunkeln.set_anchors_preset(Control.PRESET_FULL_RECT);_abdunkeln.mouse_filter=Control.MOUSE_FILTER_IGNORE;_abdunkeln.stretch_mode=TextureRect.STRETCH_SCALE;_abdunkeln.expand_mode=TextureRect.EXPAND_IGNORE_SIZE;var vt:=GradientTexture2D.new();vt.width=256;vt.height=256;vt.fill=GradientTexture2D.FILL_RADIAL;vt.fill_from=Vector2(.5,.5);vt.fill_to=Vector2(1.0,1.0);var vg:=Gradient.new();vg.set_color(0,Color(0,0,0,0));vg.set_color(1,Color(.01,.015,.03,1));vg.set_offset(0,.42);vt.gradient=vg;_abdunkeln.texture=vt;_abdunkeln.modulate.a=.30;add_child(_abdunkeln);move_child(_abdunkeln,0)
	mini=ColorRect.new();mini.size=Vector2(248,248);mini.mouse_filter=Control.MOUSE_FILTER_IGNORE;sm=ShaderMaterial.new();sm.shader=load("res://shader/minikarte.gdshader");sm.set_shader_parameter("karte",load("res://texturen/karte.webp"));mini.material=sm;add_child(mini)
	bild=Control.new();bild.set_anchors_preset(Control.PRESET_FULL_RECT);bild.mouse_filter=Control.MOUSE_FILTER_IGNORE;bild.draw.connect(_malen);add_child(bild)
	_schwarz=ColorRect.new();_schwarz.set_anchors_preset(Control.PRESET_FULL_RECT);_schwarz.color=Color(.02,.03,.04,0);_schwarz.mouse_filter=Control.MOUSE_FILTER_IGNORE;add_child(_schwarz);f_hand=load("res://schrift/Caveat.ttf")
	_tafel=Label.new();_tafel.set_anchors_preset(Control.PRESET_FULL_RECT);_tafel.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER;_tafel.vertical_alignment=VERTICAL_ALIGNMENT_CENTER;_tafel.add_theme_font_override("font",f_titel);_tafel.add_theme_font_size_override("font_size",54);_tafel.add_theme_color_override("font_color",HELL);_tafel.modulate.a=0.0;_tafel.mouse_filter=Control.MOUSE_FILTER_IGNORE;add_child(_tafel)
func blende(z:float,dauer:float)->void:
	var t:=create_tween().set_ignore_time_scale(true);t.tween_property(_schwarz,"color:a",z,dauer);await t.finished
func schwarz(z:float)->void:_schwarz.color.a=z
func tafel(t:String)->void:
	if t!="":_tafel.text=t
	create_tween().set_ignore_time_scale(true).tween_property(_tafel,"modulate:a",1.0 if t!="" else 0.0,.4)
## Blitzlicht und ein Abzug des Bildes
func foto()->void:
	var t:=get_viewport().get_texture();_foto={"z":0.0,"b":null}
	if t and DisplayServer.get_name()!="headless":var i:=t.get_image();if i:i.resize(480,270);_foto.b=ImageTexture.create_from_image(i)
func angebot(a:Dictionary)->void:
	if a.is_empty():angebot_={}
	else:angebot_=a
func auftrag(n:String,t:String)->void:
	if t!=auftrag_text and t!="":_auf_t=0.0;Ton.spiele("ziel",-9.0)
	auftrag_name=n;auftrag_text=t
func sage(n:String,t:String,dauer:float,weiter:=false)->void:ut_name=n;ut_text=t;ut_t=0.0;ut_bis=dauer;ut_weiter=weiter
func still()->void:ut_text="";ut_name=""
func ausruf(w:Node3D,n:String,t:String,dauer:float)->void:
	for i in range(rufe.size()-1,-1,-1):if rufe[i].w==w:rufe.remove_at(i)
	rufe.append({"w":w,"n":n,"t":t,"bis":dauer,"a":0.0});if rufe.size()>3:rufe.pop_front()
func hinweis(t:String,dauer:=4.0)->void:
	for h in hinw:if h.t==t:h.bis=dauer;return
	hinw.append({"t":t,"bis":dauer,"a":0.0});if hinw.size()>3:hinw.pop_front()
func titel(t:String,u:="",dauer:=4.0)->void:_titel={"t":t,"u":u,"z":0.0,"d":dauer}
func treffer(kopf:bool)->void:_treffer=1.0;_kopf=kopf
func schmerz(m:float,durch:Node3D)->void:
	_sp=clampf(_sp+m*.022,0.0,.85);if durch and is_instance_valid(durch):_pfeile.append({"p":durch.global_position,"t":1.2})
func warnung(g:Node3D)->void:_warn[g]=.5
func fahndung(n:int)->void:_fahnen=n;_fahne_t=1.0
func flucht(a:float)->void:_flucht=a
func festnahme(a:float)->void:_fest=a
func gespeichert()->void:hinweis("Spielstand gesichert",1.8)
func _process(dt:float)->void:
	_t+=dt;var an:=sichtbar and Spiel.spieler!=null and Spiel.laeuft and not (Spiel.menue and Spiel.menue.offen);var g:=get_viewport().get_visible_rect().size
	mini.visible=an and leiste<.5;bild.visible=true;mini.position=Vector2(64,g.y-64-mini.size.y);_an=move_toward(_an,1.0 if not angebot_.is_empty() else 0.0,dt*7.0);_auf=move_toward(_auf,1.0 if auftrag_text!="" and an and leiste<.5 else 0.0,dt*4.0);_auf_t+=dt;_fahne_t=maxf(0.0,_fahne_t-dt*.6);_treffer=maxf(0.0,_treffer-dt*4.5);_sp=maxf(0.0,_sp-dt*.75);_fest=maxf(0.0,_fest-dt*.8);ut_t+=dt
	if ut_bis>0.0 and not ut_weiter:ut_bis-=dt;if ut_bis<=0.0:still()
	for l in [rufe,hinw]:
		for i in range(l.size()-1,-1,-1):
			l[i].bis-=dt;l[i].a=move_toward(l[i].a,1.0 if l[i].bis>.25 else 0.0,dt*5.0)
			if l[i].bis<=0.0:l.remove_at(i)
	for i in range(_pfeile.size()-1,-1,-1):_pfeile[i].t-=dt;if _pfeile[i].t<=0.0:_pfeile.remove_at(i)
	for k in _warn.keys():_warn[k]-=dt;if _warn[k]<=0.0 or not is_instance_valid(k):_warn.erase(k)
	if not _titel.is_empty():
		_titel.z+=dt;if _titel.z>_titel.d:_titel={}
	if not _foto.is_empty():
		_foto.z+=dt;if _foto.z>4.0:_foto={}
	var s:=Spiel.spieler
	if s:
		var nied:=clampf(1.0-s.leben/40.0,0.0,1.0) if not s.ko else 1.0;(_schmerz.material as ShaderMaterial).set_shader_parameter("m",clampf(_sp+nied*(.28+.10*sin(_t*4.0)),0.0,.9) if an else 0.0)
		var p:=s.global_position;sm.set_shader_parameter("mitte",Vector2((p.x+512.0)/1024.0,(p.z+512.0)/1024.0));sm.set_shader_parameter("winkel",-Spiel.kamera.gier);var z:=.125 if s.z==Spieler.Z.AUTO else (.045 if not Welt.aktuell.raum_bei(p).is_empty() else .080);_zoom=lerpf(_zoom,z,1.0-exp(-dt*3.0));sm.set_shader_parameter("weite",_zoom);sm.set_shader_parameter("nacht",1.0 if Zeit.ist_nacht() else 0.0)
		_ort_t-=dt;_ort_n+=dt
		if _ort_t<=0.0:_ort_t=.7;var o:=Spiel.ort_name(p);if o!=_ort:_ort=o;_ort_n=0.0
	_ft-=dt;if _ft<=0.0:_ft=.5;fps_text=Einstellungen.text_kurz() if Einstellungen.fps_anzeige else ""
	bild.queue_redraw()
# ---- Zeichnen -------------------------------------------------------------
func _w(f:Font,t:String,g:int)->float:return f.get_string_size(t,HORIZONTAL_ALIGNMENT_LEFT,-1,g).x
func _s(f:Font,p:Vector2,t:String,g:int,c:Color,schatten:=true)->void:
	if schatten:bild.draw_string(f,p+Vector2(1.5,2.0),t,HORIZONTAL_ALIGNMENT_LEFT,-1,g,Color(0,0,0,.55*c.a))
	bild.draw_string(f,p,t,HORIZONTAL_ALIGNMENT_LEFT,-1,g,c)
func _kasten(r:Rect2,c:Color,radius:=10.0)->void:var b:=StyleBoxFlat.new();b.bg_color=c;b.set_corner_radius_all(int(radius));b.anti_aliasing=true;bild.draw_style_box(b,r)
func umbruch(f:Font,t:String,g:int,w:float)->PackedStringArray:
	var o:PackedStringArray=[];var z:=""
	for x in t.split(" "):
		var n:=x if z=="" else z+" "+x;if _w(f,n,g)>w and z!="":o.append(z);z=x
		else:z=n
	if z!="":o.append(z)
	return o
## Text mit Tasten in eckigen Klammern: [A] wird als Knopf gezeichnet; liefert die Breite
func tastentext(p:Vector2,t:String,g:int,c:Color,nur_messen:=false,f:Font=null)->float:
	if f==null:f=f_text
	var x:=p.x;var i:=0
	while i<t.length():
		var a:=t.find("[",i);var stueck:=t.substr(i,(a if a>=0 else t.length())-i)
		if stueck!="":if not nur_messen:_s(f,Vector2(x,p.y),stueck,g,c)
		x+=_w(f,stueck,g);if a<0:break
		var b:=t.find("]",a);if b<0:break
		var k:=t.substr(a+1,b-a-1);var kw:=maxf(_w(f_fett,k,int(g*.82))+g*.62,g*1.22)
		if not nur_messen:
			var r:=Rect2(x,p.y-g*.98,kw,g*1.24);_kasten(Rect2(r.position+Vector2(0,2),r.size),Color(0,0,0,.45*c.a),g*.62 if Eingabe.controller and k.length()<3 else g*.24);_kasten(r,Color(HELL,.94*c.a),g*.62 if Eingabe.controller and k.length()<3 else g*.24);bild.draw_string(f_fett,Vector2(x+(kw-_w(f_fett,k,int(g*.82)))*.5,p.y-g*.08),k,HORIZONTAL_ALIGNMENT_LEFT,-1,int(g*.82),Color(.06,.08,.10,c.a))
		x+=kw+g*.12;i=b+1
	return x-p.x
func _projekt(p:Vector3)->Array:
	var c:=get_viewport().get_camera_3d();if c==null:return [Vector2.ZERO,true]
	return [c.unproject_position(p),c.is_position_behind(p)]
func _malen()->void:
	var g:=bild.size;var s:=Spiel.spieler
	if leiste>.01:var h:=g.y*.075*leiste;bild.draw_rect(Rect2(0,0,g.x,h),Color.BLACK);bild.draw_rect(Rect2(0,g.y-h,g.x,h),Color.BLACK)
	var an:=sichtbar and s!=null and not (Spiel.menue and Spiel.menue.offen)
	if an and Spiel.laeuft and leiste<.5:
		_marken(g,s);_minikarte(g,s);_waffe(g,s);_auftrag(g);_fahnen_malen(g);_gegner(g,s)
		if s.zielt:_fadenkreuz(g,s)
		if _an>.01 and not angebot_.is_empty():
			var t:="["+Eingabe.taste("aktion")+"] "+String(angebot_.text);var w:=tastentext(Vector2.ZERO,t,32,HELL,true);var x:=(g.x-w)*.5;var y:=g.y-150.0;_kasten(Rect2(x-26,y-42,w+52,62),Color(DUNKEL,DUNKEL.a*_an),14);tastentext(Vector2(x,y),t,32,Color(HELL,_an))
		if _fest>.02:var m:=Vector2(g.x*.5,g.y*.40);bild.draw_arc(m,44,-PI*.5,-PI*.5+TAU,48,Color(0,0,0,.5),10.0,true);bild.draw_arc(m,44,-PI*.5,-PI*.5+TAU*minf(_fest,1.0),48,BLAU,8.0,true);_s(f_fett,m+Vector2(-_w(f_fett,"Festnahme",26)*.5,84),"Festnahme",26,HELL)
		for q in _pfeile:
			var d:Vector3=q.p-s.global_position;var w:=atan2(d.x,-d.z)+Spiel.kamera.gier;var m:=g*.5;bild.draw_arc(m,190,w-PI*.5-.28,w-PI*.5+.28,16,Color(ROT,clampf(q.t,0,1)*.85),9.0,true)
		if zeit_bis>=0.0:var t2:="%d:%02d"%[int(zeit_bis)/60,int(zeit_bis)%60];_s(f_schmal,Vector2(g.x*.5-_w(f_schmal,t2,64)*.5,110),t2,64,HELL if zeit_bis>15.0 else SIGNAL)
		if fortschritt_>=0.0:
			var b:=420.0;var x:=(g.x-b)*.5;_s(f_fett,Vector2(x,132),fortschritt_name,24,HELL);_kasten(Rect2(x,142,b,12),Color(0,0,0,.55),6);_kasten(Rect2(x,142,maxf(b*clampf(fortschritt_,0,1),12),12),GOLD if fortschritt_>.35 else SIGNAL,6)
	if an or leiste>.5:_untertitel(g)
	if an:
		var y:=92.0
		for h in hinw:
			var t:=Eingabe.text(h.t);var zl:=umbruch(f_text,t,28,760);var bw:=0.0
			for z in zl:bw=maxf(bw,tastentext(Vector2.ZERO,z,28,HELL,true))
			var hh:=zl.size()*40.0+26.0;var x:=g.x-64-bw-52;var yy:=y+(64.0+_fahne_hoehe());_kasten(Rect2(x,yy,bw+52,hh),Color(DUNKEL,DUNKEL.a*h.a),12);bild.draw_rect(Rect2(x,yy+12,4,hh-24),Color(GOLD,h.a))
			for i in zl.size():tastentext(Vector2(x+26,yy+40+i*40),zl[i],28,Color(HELL,h.a))
			y+=hh+12
	if not _titel.is_empty():
		var z:float=_titel.z;var a:=clampf(z*2.2,0,1)*clampf((_titel.d-z)*1.6,0,1);var gr:=96;var t:String=_titel.t;var w:=_w(f_titel,t,gr);bild.draw_rect(Rect2(0,g.y*.5-104,g.x,190),Color(0,0,0,.34*a));_s(f_titel,Vector2((g.x-w)*.5,g.y*.5+8),t,gr,Color(HELL,a));if _titel.u!="":var u:String=_titel.u;_s(f_text,Vector2((g.x-_w(f_text,u,34))*.5,g.y*.5+62),u,34,Color(GOLD,a))
	if not _foto.is_empty():_foto_malen(g)
	if not wahl_.is_empty() and not (Spiel.menue and Spiel.menue.offen):_wahl_malen(g)
	if not zettel_.is_empty():_zettel_malen(g)
	if fps_text!="":_s(f_schmal,Vector2(26,34),fps_text,22,Color(HELL,.75))
func _fahne_hoehe()->float:return 62.0 if _fahnen>0 or _fahne_t>0.0 else 0.0
func _minikarte(g:Vector2,s:Spieler)->void:
	var m:=mini.position+mini.size*.5;var r:=mini.size.x*.5;bild.draw_arc(m,r+3,0,TAU,72,Color(.04,.06,.075,.9),9.0,true)
	var h:=clampf(s.leben/s.leben_max,0.0,1.0);var c:=HELL.lerp(SIGNAL,clampf((.5-h)*2.4,0,1));bild.draw_arc(m,r+3,PI*.72,PI*.72+PI*.93,48,Color(1,1,1,.13),5.0,true);if h>.0:bild.draw_arc(m,r+3,PI*.72,PI*.72+PI*.93*h,48,c,5.0,true)
	if s.ruestung>0.5:bild.draw_arc(m,r+11,PI*.72,PI*.72+PI*.93*clampf(s.ruestung/100.0,0,1),48,Color(.55,.78,.92,.95),4.0,true)   # Weste
	var gier:=Spiel.kamera.gier;var mpp:=r/(_zoom*1024.0);var zu:=func(p:Vector3)->Vector2:var d:=Vector2(p.x-s.global_position.x,p.z-s.global_position.z).rotated(gier);return d*mpp
	# Norden
	var n:=Vector2(0,-1).rotated(gier)*(r+3);bild.draw_circle(m+n,12,Color(.04,.06,.075,1));_s(f_fett,m+n+Vector2(-6,7),"N",19,HELL,false)
	if Spiel.fahndung>0 and _flucht>.02:var q:Vector2=zu.call(Spiel.letzter_ort);if q.length()<r:bild.draw_arc(m+q,minf(30.0*mpp,r-q.length()),0,TAU,40,Color(BLAU,.8),2.5,true)
	for x in Spiel.geheim.kartenpunkte() if Spiel.geheim else []:var q:Vector2=zu.call(x[0]);if q.length()<r-8:bild.draw_circle(m+q,5,x[1])
	for l in get_tree().get_nodes_in_group("gegner"):
		if l.ko:continue
		var q:Vector2=zu.call(l.global_position);if q.length()<r-6 and (l.is_in_group("wache") and Spiel.fahndung>0 or l.a!=Gegner.A.RUHE or l.has_meta("markiert")):bild.draw_circle(m+q,5.5,BLAU if l.is_in_group("wache") else ROT)
	for z in ziele+neben:
		var o:=_zp(z);if o==Vector3.INF:continue
		var q:Vector2=zu.call(o);var am:=q.length()>r-14;if am:q=q.normalized()*(r-2)
		var f:Color=z.get("farbe",GOLD)
		if z.has("r") and not am:bild.draw_circle(m+q,maxf(float(z.r)*mpp,6),Color(f,.28))
		if z.get("klein",false) and am:continue
		var kl:=.72 if z.get("klein",false) else 1.0;bild.draw_circle(m+q,10*kl,Color(.04,.06,.075,.95));bild.draw_circle(m+q,7*kl,f)
	# Spielerpfeil
	var w:=-(s.rotation.y if s.z!=Spieler.Z.AUTO else s.auto.rotation.y)+gier;var pf:=PackedVector2Array([Vector2(0,-13),Vector2(9,10),Vector2(0,5),Vector2(-9,10)]);var pp:PackedVector2Array=[];for v in pf:pp.append(m+v.rotated(w)*1.25)
	bild.draw_colored_polygon(pp,Color(.04,.06,.075));pp.clear();for v in pf:pp.append(m+v.rotated(w))
	bild.draw_colored_polygon(pp,HELL)
	_s(f_fett,m+Vector2(r+26,r-40),_ort,28,Color(HELL,.95));_s(f_schmal,m+Vector2(r+26,r-8),Zeit.uhr()+"   "+str(s.geld)+" Taler",26,Color(HELL,.72))
	if s.z in [Spieler.Z.AUTO,Spieler.Z.RAD]:var k:=str(int(s.auto.tacho() if s.auto else s.rad_v*3.6));_s(f_schmal,Vector2(g.x-64-_w(f_schmal,k,84)-62,g.y-74),k,84,HELL);_s(f_schmal,Vector2(g.x-64-54,g.y-74),"km/h",28,Color(HELL,.7))
func _zp(z:Dictionary)->Vector3:
	if z.has("node"):return (z.node as Node3D).global_position if is_instance_valid(z.node) else Vector3.INF
	return z.get("ort",Vector3.INF)
func _marken(g:Vector2,s:Spieler)->void:
	for z in ziele+neben:
		var o:=_zp(z);if o==Vector3.INF or z.get("nur_karte",false):continue
		var d:=o.distance_to(s.global_position);if d<float(z.get("nah",3.0)):continue
		var q:=_projekt(o+Vector3.UP*float(z.get("hoch",2.15)));var p:Vector2=q[0];if q[1]:p=g-p;p.y=g.y-90.0
		p.x=clampf(p.x,90,g.x-90);p.y=clampf(p.y,96,g.y-96);if p.x<390.0 and p.y>g.y-370.0:p.x=390.0
		if p.x>g.x-330.0 and p.y>g.y-170.0:p.y=g.y-170.0
		var c:Color=z.get("farbe",GOLD);var a:=.92;var r:=11.0;bild.draw_colored_polygon(PackedVector2Array([p+Vector2(0,-r-3),p+Vector2(r+3,0),p+Vector2(0,r+3),p+Vector2(-r-3,0)]),Color(.04,.06,.075,.85));bild.draw_colored_polygon(PackedVector2Array([p+Vector2(0,-r+1),p+Vector2(r-1,0),p+Vector2(0,r-1),p+Vector2(-r+1,0)]),Color(c,a));var t:="%d m"%int(d);_s(f_schmal,p+Vector2(-_w(f_schmal,t,22)*.5,36),t,22,Color(HELL,.9))
func _waffe(g:Vector2,s:Spieler)->void:
	if s.z==Spieler.Z.AUTO and not s.zielt:return
	var x:=g.x-64.0;var y:=g.y-74.0-(110.0 if s.z==Spieler.Z.AUTO else 0.0)
	if s.schusswaffe():
		if s.besitz.size()>2:var n:String=Mensch.WAFFEN[s.waffe].name;_s(f_schmal,Vector2(x-_w(f_schmal,n,22),y+28),n,22,Color(HELL,.6))
		var t:=str(s.mag());var u:="/ "+str(s.vorrat());x-=_w(f_schmal,u,32);_s(f_schmal,Vector2(x,y),u,32,Color(HELL,.65));x-=_w(f_schmal,t,64)+12;_s(f_schmal,Vector2(x,y),t,64,HELL if s.mag()*4>s.mag_max() else SIGNAL)
		if s.lade_t>0.0:_s(f_fett,Vector2(x-6,y-62),"Lädt nach",22,GOLD)
	elif s.waffe!="faust" or s.besitz.size()>1:var t:String=Mensch.WAFFEN[s.waffe].name;_s(f_fett,Vector2(x-_w(f_fett,t,28),y),t,28,Color(HELL,.85))
	var st:=s.rucksack.schnell()
	if s.leben<s.leben_max*.65 and st!="":var t:="[%s] %s ×%d"%[Eingabe.taste("kaffee"),Rucksack.DINGE[st].name,s.rucksack.zahl(st)];var w:=tastentext(Vector2.ZERO,t,26,HELL,true);tastentext(Vector2(g.x-64-w,y-92),t,26,HELL)
func _auftrag(_g:Vector2)->void:
	if _auf<=.01 or auftrag_text=="":return
	var t:=Eingabe.text(auftrag_text);var zl:=umbruch(f_fett,t,30,620);var bw:=_w(f_schmal,auftrag_name.to_upper(),22);for z in zl:bw=maxf(bw,tastentext(Vector2.ZERO,z,30,HELL,true,f_fett))
	var h:=zl.size()*40.0+58.0;var x:=64.0-(1.0-_auf)*40.0;var y:=62.0;_kasten(Rect2(x,y,bw+54,h),Color(DUNKEL,DUNKEL.a*_auf),12);bild.draw_rect(Rect2(x,y+14,4,h-28),Color(SIGNAL.lerp(HELL,maxf(0.0,1.0-_auf_t*1.6)),_auf));_s(f_schmal,Vector2(x+26,y+34),auftrag_name.to_upper(),22,Color(GOLD,_auf))
	for i in zl.size():tastentext(Vector2(x+26,y+72+i*40),zl[i],30,Color(HELL,_auf),false,f_fett)
## Fahndungsstufen als Signalflaggen
func _fahnen_malen(g:Vector2)->void:
	if _fahnen<=0 and _fahne_t<=0.0:return
	var b:=46.0;var y:=66.0;var x0:=g.x-64.0-5*(b+10)+10;bild.draw_line(Vector2(x0-14,y-7),Vector2(g.x-56,y-7),Color(HELL,.5),2.0,true)
	for i in 5:
		var an:=i<_fahnen;var x:=x0+i*(b+10);var blink:=1.0 if not (_flucht>.02 and an) else .45+.55*absf(sin(_t*4.0));var hop:=sin(_t*3.0+i*.7)*1.5+(_fahne_t*8.0*absf(sin(_t*9.0+i)) if an else 0.0);var r:=Rect2(x,y+hop,b,b*.82)
		if not an:bild.draw_rect(r,Color(.04,.06,.075,.42));bild.draw_rect(r,Color(HELL,.25),false,1.5);continue
		var rot:=Color(.80,.14,.12,blink);var weiss:=Color(.95,.94,.90,blink);var blau:=Color(.10,.26,.52,blink);var gelb:=Color(.95,.75,.16,blink);var schw:=Color(.07,.07,.08,blink)
		match i:
			0:bild.draw_rect(r,gelb);bild.draw_rect(Rect2(r.position+r.size*Vector2(0,.5),r.size*Vector2(1,.5)),blau)
			1:bild.draw_rect(r,weiss);bild.draw_rect(Rect2(r.position+r.size*Vector2(.36,0),r.size*Vector2(.28,1)),blau);bild.draw_rect(Rect2(r.position+r.size*Vector2(0,.34),r.size*Vector2(1,.32)),blau)
			2:bild.draw_rect(r,rot);bild.draw_colored_polygon(PackedVector2Array([r.position+r.size*Vector2(.5,.12),r.position+r.size*Vector2(.88,.5),r.position+r.size*Vector2(.5,.88),r.position+r.size*Vector2(.12,.5)]),weiss)
			3:bild.draw_rect(r,weiss);bild.draw_colored_polygon(PackedVector2Array([r.position,r.position+r.size*Vector2(.24,0),r.position+r.size,r.position+r.size*Vector2(.76,1)]),rot);bild.draw_colored_polygon(PackedVector2Array([r.position+r.size*Vector2(1,0),r.position+r.size*Vector2(.76,0),r.position+r.size*Vector2(0,1),r.position+r.size*Vector2(.24,1)]),rot)
			4:bild.draw_rect(r,schw);bild.draw_rect(Rect2(r.position,r.size*.5),gelb);bild.draw_rect(Rect2(r.position+r.size*.5,r.size*.5),gelb)
		bild.draw_rect(r,Color(0,0,0,.35*blink),false,1.5)
	if _flucht>.02:var w:=5*(b+10)-10;_kasten(Rect2(x0,y+b*.82+10,w,6),Color(0,0,0,.5),3);_kasten(Rect2(x0,y+b*.82+10,maxf(w*_flucht,6),6),BLAU,3)
func _gegner(g:Vector2,_s2:Spieler)->void:
	for x in messer:
		if not is_instance_valid(x[0]):continue
		var q:=_projekt((x[0] as Node3D).global_position+Vector3.UP*2.1);if q[1]:continue
		bild.draw_arc(q[0],16,0,TAU,30,Color(0,0,0,.55),7.0,true);bild.draw_arc(q[0],16,-PI*.5,-PI*.5+TAU*clampf(x[1],0,1),30,GOLD.lerp(ROT,x[1]),5.0,true)
	for e in get_tree().get_nodes_in_group("gegner"):
		if e.ko or e.a==Gegner.A.FEST:continue
		var gw:float=e.gewahr;var ka:bool=e.a==Gegner.A.KAMPF
		if gw<.04 and not _warn.has(e):continue
		var d:float=e.global_position.distance_to(Spiel.spieler.global_position);if d>42.0:continue
		var q:=_projekt(e.global_position+Vector3.UP*2.08);if q[1]:continue
		var p:Vector2=q[0];if p.x<0 or p.y<0 or p.x>g.x or p.y>g.y:continue
		if _warn.has(e):bild.draw_circle(p,17,Color(ROT,.95));_s(f_fett,p+Vector2(-5,12),"!",34,HELL,false);continue
		if ka:
			if e.sicht_t<4.0 and d<30.0:bild.draw_circle(p,5,Color(ROT,.8))
		else:
			bild.draw_arc(p,14,0,TAU,28,Color(0,0,0,.55),6.0,true);bild.draw_arc(p,14,-PI*.5,-PI*.5+TAU*clampf(gw,0,1),28,GOLD.lerp(SIGNAL,gw),4.5,true)
			if e.a!=Gegner.A.RUHE:_s(f_fett,p+Vector2(-6,8),"?",23,HELL)
func _foto_malen(g:Vector2)->void:
	var z:float=_foto.z;if z<.25:bild.draw_rect(Rect2(Vector2.ZERO,g),Color(1,1,1,1.0-z*4.0))
	if _foto.b==null:return
	var a:=clampf(z*3.0,0,1)*clampf((4.0-z)*2.0,0,1);var b:=Vector2(500,330);bild.draw_set_transform(Vector2(g.x*.5,g.y*.44+(1.0-clampf(z*3.0,0,1))*60.0),-.045);bild.draw_rect(Rect2(-b*.5+Vector2(6,8),b),Color(0,0,0,.4*a));bild.draw_rect(Rect2(-b*.5,b),Color(.96,.95,.91,a));bild.draw_texture_rect(_foto.b,Rect2(-b.x*.5+10,-b.y*.5+10,480,270),false,Color(1,1,1,a));bild.draw_set_transform(Vector2.ZERO)
func _wahl_malen(g:Vector2)->void:
	var l:Array=wahl_.l;var gr:=30;var zl:=umbruch(f_fett,wahl_.t,gr,860);var b:=0.0
	for z in zl:b=maxf(b,_w(f_fett,z,gr))
	for z in l:b=maxf(b,_w(f_text,z,gr)+36)
	var h:=zl.size()*40.0+l.size()*52.0+56.0;var x:=(g.x-b)*.5;var y:=g.y-120.0-h;_kasten(Rect2(x-40,y,b+80,h),Color(.035,.055,.07,.90),16);var yy:=y+46
	for z in zl:_s(f_fett,Vector2(x,yy),z,gr,GOLD);yy+=40
	yy+=10
	for i in l.size():
		var an:bool=i==int(wahl_.i);if an:_kasten(Rect2(x-18,yy-34,b+36,46),Color(SIGNAL,.22),8);bild.draw_rect(Rect2(x-18,yy-28,4,34),SIGNAL)
		_s(f_fett if an else f_text,Vector2(x,yy),l[i],gr,HELL if an else Color(HELL,.72));yy+=52
	var t:="["+Eingabe.taste("weiter")+"] Wählen";tastentext(Vector2(x-40,y+h+38),t,24,Color(HELL,.8))
func _zettel_malen(g:Vector2)->void:
	bild.draw_rect(Rect2(Vector2.ZERO,g),Color(.02,.03,.04,.55));var zl:PackedStringArray=[]
	for ab in (zettel_.x as String).split("\n"):zl.append_array(umbruch(f_hand,ab,42,720) if ab!="" else PackedStringArray([""]))
	var h:=zl.size()*50.0+170.0;var b:=860.0;var m:=Vector2(g.x*.5,g.y*.47);bild.draw_set_transform(m,-.012);bild.draw_rect(Rect2(-b*.5+10,-h*.5+14,b,h),Color(0,0,0,.45));bild.draw_rect(Rect2(-b*.5,-h*.5,b,h),Color(.93,.89,.79));bild.draw_rect(Rect2(-b*.5,-h*.5,b,h),Color(.55,.46,.33,.35),false,3.0)
	for i in int(h/50.0):bild.draw_line(Vector2(-b*.5+40,-h*.5+118+i*50.0),Vector2(b*.5-40,-h*.5+118+i*50.0),Color(.35,.45,.55,.13),1.5)
	bild.draw_string(f_titel,Vector2(-b*.5+64,-h*.5+70),zettel_.t,HORIZONTAL_ALIGNMENT_LEFT,-1,34,Color(.35,.17,.12));var y:=-h*.5+112
	for z in zl:bild.draw_string(f_hand,Vector2(-b*.5+66,y+14),z,HORIZONTAL_ALIGNMENT_LEFT,-1,42,Color(.13,.15,.25));y+=50
	bild.draw_set_transform(Vector2.ZERO);var t:="["+Eingabe.taste("weiter")+"] Weglegen";tastentext(Vector2(m.x-tastentext(Vector2.ZERO,t,26,HELL,true)*.5,m.y+h*.5+60),t,26,HELL)
func _fadenkreuz(g:Vector2,s:Spieler)->void:
	var m:=g*.5;var w:=9.0+s.streuung*620.0;_kreuz=lerpf(_kreuz,w,.35);var c:=HELL;if s.ziel_objekt is Gegner or (s.ziel_objekt is Fahrzeug and (s.ziel_objekt as Fahrzeug).art=="wache"):c=SIGNAL
	elif s.ziel_objekt is Passant:c=BLAU
	for i in 4:var r:=Vector2.RIGHT.rotated(i*PI*.5);bild.draw_line(m+r*_kreuz,m+r*(_kreuz+11),Color(0,0,0,.5),4.5,true);bild.draw_line(m+r*_kreuz,m+r*(_kreuz+11),Color(c,.95),2.4,true)
	bild.draw_circle(m,1.8,c)
	if _treffer>.0:
		for i in 4:var r:=Vector2.RIGHT.rotated(PI*.25+i*PI*.5);bild.draw_line(m+r*(11+7*(1-_treffer)),m+r*(23+7*(1-_treffer)),Color(GOLD if _kopf else HELL,_treffer),3.0,true)
func _untertitel(g:Vector2)->void:
	var gr:=36 if Einstellungen.untertitel_gross else 28;var y:=g.y-(g.y*.075*leiste)-86.0;if leiste<.5:y=g.y-216.0
	if ut_text!="":
		var zeigen:=ut_text.substr(0,int(ut_t*62.0)) if ut_weiter else ut_text;var zl:=umbruch(f_text,ut_text,gr,1180);var y0:=y-(zl.size()-1)*gr*1.28;var b:=0.0;for z in zl:b=maxf(b,_w(f_text,z,gr))
		var h:=zl.size()*gr*1.28+(gr*1.3 if ut_name!="" else 0.0)+22;_kasten(Rect2((g.x-b)*.5-34,y0-gr-(gr*1.2 if ut_name!="" else 0.0)-10,b+68,h+14),Color(.03,.045,.06,.58),14)
		if ut_name!="":var nf:=GOLD if ut_name!=Auftraege.ICH else BLAU;_s(f_fett,Vector2((g.x-_w(f_fett,ut_name,int(gr*.8)))*.5,y0-gr*1.22),ut_name,int(gr*.8),nf)
		var n:=0
		for i in zl.size():var x:=(g.x-_w(f_text,zl[i],gr))*.5;var teil:=zl[i].substr(0,maxi(0,zeigen.length()-n));n+=zl[i].length()+1;if teil!="":_s(f_text,Vector2(x,y0+i*gr*1.28),teil,gr,HELL)
		if ut_weiter and zeigen.length()>=ut_text.length():var t:="["+Eingabe.taste("weiter")+"]";var w:=tastentext(Vector2.ZERO,t,24,HELL,true);tastentext(Vector2((g.x+b)*.5+34-w*.6,y+20),t,24,Color(HELL,.6+.4*sin(_t*5.0)))
		return
	for i in rufe.size():
		var r:Dictionary=rufe[rufe.size()-1-i];var t:String=(r.n+": " if r.n!="" else "")+r.t;var gk:=int(gr*.86);var w:=_w(f_text,t,gk);var yy:=y-i*gk*1.5;_kasten(Rect2((g.x-w)*.5-20,yy-gk*1.02,w+40,gk*1.42),Color(.03,.045,.06,.5*r.a),10)
		if r.n!="":var nw:=_w(f_text,r.n+": ",gk);_s(f_text,Vector2((g.x-w)*.5,yy),r.n+":",gk,Color(GOLD,r.a));_s(f_text,Vector2((g.x-w)*.5+nw,yy),r.t,gk,Color(HELL,r.a))
		else:_s(f_text,Vector2((g.x-w)*.5,yy),t,gk,Color(HELL,r.a))
