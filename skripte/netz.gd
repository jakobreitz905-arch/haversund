class_name Netz extends RefCounted
## Fahrspuren und Gehwege aus dem Stadtplan
var kn:Array=[]                 # Knoten: Vector2
var spuren:Array=[]             # {a,b,p:PackedVector3Array,l:Laenge,s:Strasse,folge:[Index]}
var gehn:Array[Vector3]=[]      # Knoten des Gehwegnetzes
var gehk:Array=[]               # je Knoten: [[Ziel, PackedVector3Array, Laenge, Art]]
var w:Welt
func _init(welt:Welt)->void:
	w=welt
	for k in w.daten.knoten:kn.append(Vector2(k[0],k[1]))
	_spuren();_gehwege()
static func versetzt(p:Array,d:float)->PackedVector2Array:
	# verschiebt eine Linie nach rechts (in Laufrichtung)
	var o:PackedVector2Array=[]
	for i in p.size():
		var a:Vector2=((p[i] as Vector2)-(p[i-1] as Vector2)).normalized() if i>0 else ((p[1] as Vector2)-(p[0] as Vector2)).normalized();var b:Vector2=((p[i+1] as Vector2)-(p[i] as Vector2)).normalized() if i+1<p.size() else a
		var ra:=Vector2(-a.y,a.x);var rb:=Vector2(-b.y,b.x);var n:=(ra+rb).normalized();o.append((p[i] as Vector2)+n*(d/maxf(n.dot(ra),.5)))
	return o
static func laenge(p:PackedVector2Array)->float:
	var l:=0.0
	for i in range(1,p.size()):l+=p[i].distance_to(p[i-1])
	return l
static func kuerze(p:PackedVector2Array,von:float,bis:float)->PackedVector2Array:
	var o:PackedVector2Array=[];var s:=0.0;var L:=laenge(p);bis=L-bis
	for i in range(1,p.size()):
		var d:=p[i].distance_to(p[i-1]);var a:=s;var b:=s+d
		if b>von and a<bis:
			if o.is_empty():o.append(p[i-1].lerp(p[i],clampf((von-a)/d,0,1)))
			o.append(p[i-1].lerp(p[i],clampf((bis-a)/d,0,1)))
		s=b
	return o
func _dicht(p:PackedVector2Array,schritt:float,boden:bool)->PackedVector3Array:
	var o:PackedVector3Array=[]
	for i in p.size():
		if i>0:
			var n:=maxi(1,int(ceil(p[i].distance_to(p[i-1])/schritt)))
			for k in range(1,n+1):var q:=p[i-1].lerp(p[i],float(k)/n);o.append(Vector3(q.x,(w.boden_y(q.x,q.y) if boden else w.hoehe(q.x,q.y)),q.y))
		else:o.append(Vector3(p[0].x,(w.boden_y(p[0].x,p[0].y) if boden else w.hoehe(p[0].x,p[0].y)),p[0].y))
	return o
static func l3(p:PackedVector3Array)->float:
	var l:=0.0
	for i in range(1,p.size()):l+=p[i].distance_to(p[i-1])
	return l
func _linie(s:Dictionary)->Array:
	var o:=[]
	for q in s.p:o.append(Vector2(q[0],q[1]))
	return o
# ---- Fahrspuren ----------------------------------------------------------
func _spuren()->void:
	var S:Array=w.daten.strassen;var grad:={}
	for s in S:grad[int(s.a)]=int(grad.get(int(s.a),0))+1;grad[int(s.b)]=int(grad.get(int(s.b),0))+1
	for i in S.size():
		var s:Dictionary=S[i];var li:=_linie(s);var ru:=li.duplicate();ru.reverse();var r:=2.12 if s.name=="Am Kai" else float(s.fahr)*.5 # neben den Gleisen
		for x in [[li,int(s.a),int(s.b)],[ru,int(s.b),int(s.a)]]:
			var q:=versetzt(x[0],r);var ka:=8.0 if int(grad[x[1]])>1 else 1.0;var kb:=8.0 if int(grad[x[2]])>1 else 1.0;if laenge(q)<ka+kb+4.0:continue
			q=kuerze(q,ka,kb);var p:=_dicht(q,3.0,false);spuren.append({"a":x[1],"b":x[2],"p":p,"l":l3(p),"s":i,"typ":s.typ,"folge":[],"tempo":{"A":10.5,"B":7.0,"D":7.5}.get(s.typ,7.0)})
	for i in spuren.size():
		for j in spuren.size():
			if spuren[j].a==spuren[i].b and spuren[j].s!=spuren[i].s:spuren[i].folge.append(j)
		if spuren[i].folge.is_empty(): # Sackgasse: wenden
			for j in spuren.size():if spuren[j].a==spuren[i].b:spuren[i].folge.append(j)
## Bogen ueber die Kreuzung
func bogen(i:int,j:int)->PackedVector3Array:
	var a:PackedVector3Array=spuren[i].p;var b:PackedVector3Array=spuren[j].p;var p0:=a[a.size()-1];var p3:=b[0];var d0:=(p0-a[a.size()-2]).normalized();var d3:=(b[1]-p3).normalized();var k:=p0.distance_to(p3)*.42;var o:PackedVector3Array=[]
	for n in range(1,10):var t:=n/10.0;var q:=p0.bezier_interpolate(p0+d0*k,p3-d3*k,p3,t);q.y=w.hoehe(q.x,q.z);o.append(q)
	return o
func naechste_spur(p:Vector3,ri:=Vector3.ZERO)->Array:
	var best:=[-1,0.0];var bd:=1e9
	for i in spuren.size():
		var q:PackedVector3Array=spuren[i].p;var s:=0.0
		for k in range(1,q.size()):
			var c:=Geometry3D.get_closest_point_to_segment(p,q[k-1],q[k]);var e:=c.distance_squared_to(p);if ri!=Vector3.ZERO and (q[k]-q[k-1]).normalized().dot(ri)<.2:e+=60.0
			if e<bd:bd=e;best=[i,s+c.distance_to(q[k-1])]
			s+=q[k].distance_to(q[k-1])
	return best
## Kuerzester Weg zwischen Knoten (fuer Streifenwagen und Fluchtfahrt)
func route(von:int,nach:int)->Array[int]:
	var d:={von:0.0};var her:={};var offen:=[von]
	while offen.size()>0:
		offen.sort_custom(func(x,y):return d[x]<d[y]);var k:int=offen.pop_front();if k==nach:break
		for i in spuren.size():
			if spuren[i].a!=k:continue
			var n:int=spuren[i].b;var e:float=d[k]+spuren[i].l+12.0;if not d.has(n) or e<d[n]-.01:d[n]=e;her[n]=i;if not n in offen:offen.append(n)
	var o:Array[int]=[];var k:=nach
	while k!=von and her.has(k):o.push_front(her[k]);k=spuren[her[k]].a
	return o
func naechster_knoten(p:Vector3)->int:
	var b:=0
	for i in kn.size():if kn[i].distance_squared_to(Vector2(p.x,p.z))<kn[b].distance_squared_to(Vector2(p.x,p.z)):b=i
	return b
# ---- Gehwege -------------------------------------------------------------
func _gk(p:Vector2)->int:
	for i in gehn.size():if Vector2(gehn[i].x,gehn[i].z).distance_squared_to(p)<2.2:return i
	gehn.append(Vector3(p.x,w.boden_y(p.x,p.y),p.y));gehk.append([]);return gehn.size()-1
## Kleine Boegen um Hindernisse auf den Gehwegen, berechnet von werkzeuge/umwege.gd
static var _umwege:=JSON.parse_string(FileAccess.get_file_as_string("res://stadt/umwege.json")) as Dictionary if FileAccess.file_exists("res://stadt/umwege.json") else {}
static func kennung(a:Vector3,b:Vector3)->String:return "%d,%d|%d,%d"%[roundi(a.x*10.0),roundi(a.z*10.0),roundi(b.x*10.0),roundi(b.z*10.0)]
func _umweg(p:PackedVector3Array)->PackedVector3Array:
	if p.size()<2:return p
	var k:=kennung(p[0],p[p.size()-1]);var rueck:=false
	if not _umwege.has(k):k=kennung(p[p.size()-1],p[0]);rueck=true
	if not _umwege.has(k):return p
	var o:PackedVector3Array=[];for q in _umwege[k]:o.append(Vector3(q[0],w.boden_y(q[0],q[1]),q[1]))
	if rueck:o.reverse()
	return o
func _gverb(a:int,b:int,p:PackedVector3Array,art:String)->void:
	p=_umweg(p)
	if a==b:return
	var l:=l3(p);var r:=p.duplicate();r.reverse();gehk[a].append([b,p,l,art]);gehk[b].append([a,r,l,art])
func _gerade(a:int,b:int,art:String)->void:_gverb(a,b,_dicht(PackedVector2Array([Vector2(gehn[a].x,gehn[a].z),Vector2(gehn[b].x,gehn[b].z)]),2.0,true),art)
func _gehwege()->void:
	var S:Array=w.daten.strassen;var ecken:={} # Knoten -> [[Winkel, Gehwegknoten, Strasse, Seite]]
	for i in S.size():
		var s:Dictionary=S[i];var li:=_linie(s);var g:=float(s.fahr)+float(s.geh)*(.62 if float(s.geh)>3.0 else (.45 if float(s.geh)>2.0 else .5));var ends:={}
		for se in [1.0,-1.0]:
			var q:=versetzt(li,g*se);var L:=laenge(q);if L<26.0:continue
			var ka:=_eck_abstand(int(s.a),i);var kb:=_eck_abstand(int(s.b),i);q=kuerze(q,ka,kb);if q.size()<2:continue
			# lange Strassen in Abschnitte teilen, damit Wege unterwegs abzweigen koennen
			var teile:=maxi(1,int(L/45.0));var LL:=laenge(q);var vor:=_gk(q[0]);ends[[int(s.a),se]]=vor
			for t in teile:
				var st:=kuerze(q,LL*t/teile,LL*(teile-t-1)/teile);if st.size()<2:continue
				var n:=_gk(st[st.size()-1]);_gverb(vor,n,_dicht(st,2.0,true),"geh");vor=n
			ends[[int(s.b),se]]=vor
		for k in ends:
			var kno:Vector2=kn[k[0]];var p:=gehn[ends[k]];if not ecken.has(k[0]):ecken[k[0]]=[]
			ecken[k[0]].append([atan2(p.z-kno.y,p.x-kno.x),ends[k],i])
	for k in ecken:
		var e:Array=ecken[k];e.sort_custom(func(x,y):return x[0]<y[0])
		for i in e.size():
			var a:Array=e[i];var b:Array=e[(i+1)%e.size()];if a[1]==b[1] or e.size()<2:continue
			_gerade(a[1],b[1],"quer" if a[2]==b[2] else "ecke")
	for g in w.daten.wege:
		var li:=[];for q in g.p:li.append(Vector2(q[0],q[1]))
		if li.is_empty() or absf((li[0] as Vector2).x)>500.0:continue
		var q:PackedVector2Array=PackedVector2Array(li);var L:=laenge(q);var gasse:=String(g.name).ends_with("gang")
		if gasse:q=kuerze(q,7.0,7.0)
		var teile:=maxi(1,int(L/45.0));var LL:=laenge(q);var vor:=_gk(q[0]);var erst:=vor
		for t in teile:
			var st:=kuerze(q,LL*t/teile,LL*(teile-t-1)/teile);if st.size()<2:continue
			var n:=_gk(st[st.size()-1]);_gverb(vor,n,_dicht(st,2.0,true),"gasse" if gasse else "weg");vor=n
		for x in [erst,vor]:_anbinden(x,32.0)
	# Markt, Promenade, Hafen
	_ring([Vector2(-22,-8),Vector2(0,-6),Vector2(22,-8),Vector2(26,-29),Vector2(22,-50),Vector2(0,-56),Vector2(-22,-50),Vector2(-26,-29)],"markt",40.0)
	_kette([Vector2(-232,203),Vector2(-262,207),Vector2(-300,209),Vector2(-331,211),Vector2(-372,209),Vector2(-420,206),Vector2(-460,204)],"promenade",18.0)
	_kette([Vector2(-331,216),Vector2(-331,260),Vector2(-331,300),Vector2(-331,338)],"pier",12.0)
	_kette([Vector2(-112,188.5),Vector2(-60,188.5),Vector2(-2,188),Vector2(56,188.5),Vector2(112,189)],"kai",16.0)
	_kette([Vector2(160,196.5),Vector2(200,197),Vector2(250,197),Vector2(300,197),Vector2(350,197),Vector2(410,197)],"hafen",16.0)
	_kette([Vector2(164,236),Vector2(210,237),Vector2(250,237),Vector2(300,238),Vector2(330,238)],"hafen",45.0)
	_kette([Vector2(-146,196),Vector2(-146,236),Vector2(-146,276),Vector2(-118,330),Vector2(-74,366),Vector2(-34,388)],"mole",16.0)
func _eck_abstand(k:int,s:int)->float:
	# Abstand der Gehwegecke vom Knoten: halbe Breite der breitesten kreuzenden Strasse plus Gehweg
	var S:Array=w.daten.strassen;var m:=3.0
	for i in S.size():
		if i==s:continue
		if int(S[i].a)==k or int(S[i].b)==k:m=maxf(m,float(S[i].fahr)+float(S[i].geh)*.6)
	return m+.4
func _anbinden(i:int,weit:float)->void:
	var kand:=[]
	for j in gehn.size():
		if j==i:continue
		var d:=gehn[j].distance_to(gehn[i]);if d<weit:kand.append([d,j])
	kand.sort_custom(func(a,b):return a[0]<b[0]);for x in mini(2,kand.size()):
		var da:=false
		for e in gehk[i]:if e[0]==kand[x][1]:da=true
		if not da:_gerade(i,kand[x][1],"quer")
func _kette(p:Array,art:String,an:float)->void:
	var v:=-1;var alle:=[]
	for q in p:
		var n:=_gk(q);alle.append(n);if v>=0:_gerade(v,n,art)
		v=n
	_anbinden(alle[0],an);_anbinden(v,an)
func _ring(p:Array,art:String,an:float)->void:
	_kette(p,art,an);_gerade(_gk(p[0]),_gk(p[p.size()-1]),art)
	for q in p:_anbinden(_gk(q),an)
func gehknoten(p:Vector3)->int:
	var b:=0;var bd:=1e9
	for i in gehn.size():var d:=gehn[i].distance_squared_to(p);if d<bd:bd=d;b=i
	return b
## Fussweg zwischen zwei Gehwegknoten
func fussweg(von:int,nach:int)->Array[int]:
	var d:={von:0.0};var her:={};var offen:=[[0.0,von]];var fertig:={}
	while offen.size()>0:
		var m:=0
		for i in offen.size():if offen[i][0]<offen[m][0]:m=i
		var k:int=offen[m][1];offen.remove_at(m)
		if fertig.has(k):continue
		fertig[k]=true
		if k==nach:break
		for e in gehk[k]:
			var n:float=d[k]+e[2]*(1.25 if e[3]=="quer" else 1.0)
			if not d.has(e[0]) or n<d[e[0]]:d[e[0]]=n;her[e[0]]=k;offen.append([n+gehn[e[0]].distance_to(gehn[nach])*.9,e[0]])
	var o:Array[int]=[];if not d.has(nach):return o
	var k:=nach
	while k!=von:o.push_front(k);k=her[k]
	o.push_front(von);return o
