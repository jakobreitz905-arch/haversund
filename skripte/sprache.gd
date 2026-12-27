class_name Sprache extends RefCounted
## Zerlegt einen Untertitel in Silben, damit die Stimme klingt, als spraeche sie genau diesen Satz.
## Ergebnis je Silbe: {t Beginn in s, v Vokal, o Anlaut, h Tonhoehe, l Lautstaerke in dB}
const TAKT:=.152
const DOPPEL:={"ei":"ei","ai":"ei","ey":"ei","au":"au","eu":"eu","äu":"eu","ie":"i","aa":"a","ee":"e","oo":"o"}
const EINZEL:={"a":"a","e":"e","i":"i","o":"o","u":"u","ä":"e","ö":"oe","ü":"ue","y":"ue","é":"e"}
const PAUSE:={",":.13,";":.18,":":.2,"–":.16,".":.27,"!":.27,"?":.27,"…":.38}
static func silben(text:String,tempo:=1.0)->Array[Dictionary]:
	var aus:Array[Dictionary]=[];var t:=0.0;var satz:=0;var kl:=text.to_lower();var i:=0;var laut:="";var wort:=0;var gross:=false
	while i<kl.length():
		var c:=kl[i]
		if EINZEL.has(c):
			var zwei:=kl.substr(i,2);var v:String=DOPPEL.get(zwei,EINZEL[c]);var n:=2 if DOPPEL.has(zwei) else 1
			# Unbetontes e am Wortende: "Hafen", "Leute"
			if v=="e" and wort>0 and _endung(kl,i+1):v="x"
			aus.append({"t":t,"v":v,"o":_anlaut(laut),"h":1.0+(.07 if wort==0 and gross else 0.0),"l":0.0 if v!="x" else -4.0});t+=TAKT*(1.25 if v in ["ei","au","eu"] else (.8 if v=="x" else 1.0))/tempo;laut="";wort+=1;i+=n;continue
		if PAUSE.has(c):
			if c in ".!?…":_melodie(aus,satz,c);satz=aus.size()
			if not aus.is_empty():t+=float(PAUSE[c])/tempo
			laut="";wort=0
		elif c==" " or c=="-":
			if wort>0:t+=.022/tempo
			wort=0;laut="";gross=i+1<text.length() and text[i+1]!=kl[i+1]
		elif c.is_valid_int():aus.append({"t":t,"v":"ei","o":"s","h":1.03,"l":0.0});t+=TAKT*1.3/tempo;wort+=1
		elif c.to_upper()!=c:
			if wort==0 and laut=="" and i==0:gross=text[0]!=kl[0]
			laut=c
		i+=1
	_melodie(aus,satz,".");return aus
static func dauer(l:Array[Dictionary])->float:return 0.0 if l.is_empty() else float(l[-1].t)+.24
static func _endung(kl:String,i:int)->bool:
	var rest:=0
	while i<kl.length() and kl[i].to_upper()!=kl[i]:
		if EINZEL.has(kl[i]):return false
		rest+=1;i+=1
	return rest<=2
static func _anlaut(c:String)->String:
	if c=="":return "h"
	if c in "bpdtgkq":return "p"
	if c in "sßzfvcx":return "s"
	if c in "mn":return "m"
	return "l" if c in "lrjw" else "h"
## Satzmelodie: faellt zum Ende, Fragen steigen, Ausrufe setzen hoeher und lauter an
static func _melodie(l:Array[Dictionary],ab:int,ende:String)->void:
	var n:=l.size()-ab
	for i in n:
		var u:=float(i)/maxf(n-1,1.0);var h:=lerpf(1.07,.91,u)
		if ende=="?":h=lerpf(1.02,.98,u) if n-i>2 else 1.10+.12*(2-(n-i))
		elif ende=="!":h=lerpf(1.18,.96,u);l[ab+i].l+=1.5
		elif ende=="…":h=lerpf(1.02,.93,u)
		l[ab+i].h*=h
