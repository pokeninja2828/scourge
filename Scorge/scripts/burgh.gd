extends Node3D
const K=preload("res://scripts/gear.gd")
const F=preload("res://scripts/form.gd")
const INK="39232b"
const WOOD="593637"
const GOLD="efab4d"
const CREAM="ffedb5"
const TILE=["803439","334964","b17d43","863938","485671","34585b","832c38","785141"]
const DYE=["ac3721","216b79","739133","bb3c42","525a95","33695f","a53949","4d807e"]
const STONE=["75646a","928083","b39785","99847b","806e6d"]
var index:int
var closed:MeshInstance3D
var lamp:MeshInstance3D
var moving:MeshInstance3D
var rng:=RandomNumberGenerator.new()
var enabled:=true
var label:Label3D

func build(i:int):
	index=i
	rng.seed=501+i
	var k:=K.new()
	var lit:=K.new()
	var key:="burgh15-"+str(i)
	if not K.cache.has(key):
		house(k,lit,i)
	k.finish(self,key)
	lamp=lit.finish(self,key+"lit")
	for s in [-1,1]:
		preload("res://scripts/art.gd").halo(lamp,Vector3(s*1.36,1.4,1.68),2.49,Color("ff802e"))
	preload("res://scripts/art.gd").halo(lamp,Vector3(0,4.71 if i in [1,4,5,6] else 3.54,1.69),2.25,Color("ff913a"))
	var board:=K.new()
	for s in [-1,1]:board.box(0,.86,1.57,1.38,.15,.09,"ae7951",s*.66)
	closed=board.finish(self,"barred15")
	var m:=K.new()
	match i:
		0:
			for j in 5:m.box((j-2)*.106,.2,0,.1,.68-abs(j-2)*.16,.24,"ffce44" if j%2 else "ff7932")
			moving=m.finish(self,"forge15",Vector3(-1.3,.47,1.92))
		1:
			m.box(.54,0,0,1.06,.64,.05,"a1293c")
			m.box(.52,0,.04,.33,.33,.05,GOLD,.785)
			moving=m.finish(self,"flag15",Vector3(0,8.43,.7))
		2:
			for j in 4:
				var a:=j*PI*.5
				m.box(.91*cos(a),.91*sin(a),0,1.66,.13,.12,INK,a)
				m.box(1.06*cos(a),1.06*sin(a),.08,1.29,.36,.08,CREAM,a)
			moving=m.finish(self,"mill15",Vector3(0,3.89,1.78))
		6:
			m.box(0,-.48,0,.78,.74,.11,INK)
			m.box(0,-.48,.07,.38,.44,.09,GOLD)
			m.box(0,-.28,.09,.49,.14,.1,CREAM)
			moving=m.finish(self,"inn15",Vector3(1.96,2.86,2.02))
	if i!=2:
		label=Label3D.new()
		add_child(label)
		label.text=["FORGE","HALL","","MARKET","BANK","ARCHIVE","TAVERN","DEPOT"][i]
		label.font_size=38
		label.pixel_size=.008
		label.modulate=Color(CREAM)
		label.outline_size=4
		label.position=Vector3(0,2.31,1.64)
		label.rotation.x=-.32

func restore(open:bool):
	enabled=open
	lamp.visible=open
	closed.visible=not open

func tick(t:float):
	if not moving:return
	match index:
		0:moving.scale.y=1.+.26*sin(t*10)+.1*cos(t*19)
		1:moving.rotation.y=.32*sin(t*3.)
		2:moving.rotation.z=t*.67
		6:moving.rotation.x=.22*sin(t*2.)

func shade(base:String,amount:float)->String:
	return Color(base).lerp(Color.WHITE if amount>0 else Color.BLACK,absf(amount)).to_html(false)

func roof(k,x:float,y:float,z:float,r:float,depth:float,dye:String):
	var slope:=.72
	var rise:=tan(slope)
	var rows:=ceili(r/.27)
	for s in [-1,1]:
		var a:float=-s*slope
		k.box(x+s*r*.5,y+rise*r*.5,z,r/cos(slope)+.11,.23,depth+.1,INK,a)
		for j in rows:
			var u:=r*(j+.5)/rows
			var base:=shade(dye,.11*(1.-u/r)-.11*int(s<0))
			k.box(x+s*u,y+(r-u)*rise+.14,z,r/rows/cos(slope)+.012,.12,depth,base,a)
			for l in floori(depth/.39):
				var at:float=-depth*.5+.22+l*.39+(j%2)*.14
				k.box(x+s*u,y+(r-u)*rise+.211,at+z,r/rows/cos(slope)-.022,.046,.366,shade(base,rng.randf_range(-.18,.13)),a)
		k.box(x+s*r*.5,y+rise*r*.5+.09,z+depth*.5+.09,r/cos(slope)+.18,.21,.2,WOOD,a)
		k.box(x+s*r*.5,y+rise*r*.5+.2,z+depth*.5+.12,r/cos(slope)+.13,.055,.22,shade(dye,.24),a)
	k.box(x,y+rise*r+.22,z,.29,.25,depth+.43,shade(dye,.13))

func window(k,lit,x:float,y:float,z:float,dye:String):
	k.box(x,y,z,.84,1.03,.16,INK)
	lit.box(x,y,z+.089,.66,.82,.05,"ffc16b")
	for s in [-1,1]:
		k.box(x+s*.51,y,z,.17,.84,.13,dye)
		for h in [-.26,.26]:k.box(x+s*.51,y+h,z+.09,.2,.065,.07,WOOD)
	k.box(x,y,z+.15,.067,.94,.08,WOOD)
	k.box(x,y+.06,z+.16,.73,.066,.08,WOOD)
	k.box(x,y-.53,z,.99,.12,.4,WOOD)
	for s in [-1,1]:
		k.box(x+s*.19,y+.49,z+.12,.53,.088,.14,INK,-s*.68)
		k.box(x+s*.16,y+.26,z+.14,.055,.49,.065,WOOD,-s*.57)

func house(k,lit,i:int):
	var high:bool=i in [1,4,5,6]
	var y:=3.92 if high else 2.72
	var dye:String=DYE[i]
	var plaster:String=["b58359","bdafa1","987344","c29b72","999594","cca579","d0a071","a77e59"][i]
	k.box(0,y*.5,0,4.4,y,2.58,plaster)
	for j in range(1,13):
		k.box(0,y+j*.16-.085,0,4.4-j*.343,.18,2.58,plaster)
	for j in (7 if i==4 else 3):
		for b in 8:
			k.box(-1.98+.55*b+.12*(j%2),j*.21+.105,1.31,.53,.2,.13,STONE[rng.randi()%5])
	for s in [-1,1]:
		for u in [.67,2.14]:
			k.box(s*u,y*.5,1.335,.15,y,.17,WOOD)
		k.box(s*2.18,y*.5,-1.25,.14,y,.16,INK)
		k.box(s*2.22,y*.49,0,.12,y,.13,WOOD)
		k.box(s*2.22,y*.5,0,.15,.16,2.72,WOOD)
		k.box(s*2.23,y*.5,0,.14,y*.7,.15,WOOD,0,.76*s)
		k.box(s*1.06,y+.77,1.34,2.82,.16,.18,WOOD,-s*.69)
		window(k,lit,s*1.36,1.3,1.38,dye)
		if high:
			window(k,lit,s*1.4,3.15,1.38,dye)
			k.box(s*.36,3.22,1.35,.13,1.43,.17,WOOD,s*.42)
		for j in 3:
			k.box(s*1.37+j*.22-.22,.94,1.62,.23,.24,.26,["467146","698344","35593d"][j])
			k.box(s*1.37+j*.22-.22,1.08,1.65,.105,.13,.12,["ffe49d","d65348","ffa85b"][j])
	k.box(0,y,1.36,4.61,.21,.22,INK)
	k.box(0,y+.79,1.34,.17,1.67,.19,WOOD)
	window(k,lit,0,y+.66,1.39,dye)
	roof(k,0,y-.18,0,2.56,3.24,TILE[i])
	# Iron ridge finials and paired house pennants frame the doors.
	for z in [-1.36,1.36]:
		k.spindle(0,z,[[y+2.14,.17],[y+2.62,.115],[y+2.78,.185],[y+3.32,.008]],INK,5)
		k.box(0,y+2.71,z,.23,.19,.25,GOLD)
	for s in [-1,1]:
		k.box(s*2.07,y-.12,1.52,.66,.075,.16,GOLD)
		for j in 5:
			var h:float=1.09+.13*(2-abs(j-2))
			k.box(s*2.07+(j-2)*.109,y-.15-h*.5,1.51,.11,h,.057,dye)
			k.box(s*2.07+(j-2)*.109,y-.15-h,1.52,.11,.072,.061,GOLD)
		k.box(s*2.07,y-.69,1.57,.29,.29,.056,GOLD,.785)
		k.box(s*2.07,y-.69,1.609,.15,.15,.04,INK,.785)
	k.box(0,1.,1.36,1.19,2,.16,INK)
	for j in 5:k.box((j-2)*.19,.94,1.46,.177,1.84,.12,shade(WOOD,.035*j))
	for h in [.34,1.45]:k.box(0,h,1.52,1,.11,.07,INK)
	k.box(.33,.88,1.54,.13,.13,.09,GOLD)
	k.box(0,.09,1.56,1.6,.18,.55,"aa9480")
	k.box(0,2.3,1.43,4.61,.17,.21,INK)
	if i!=2:
		k.box(0,2.31,1.51,2.12,.59,.15,INK)
		k.box(0,2.31,1.59,2.01,.48,.06,"874b32")
	if i in [0,6,7]:
		for j in 10:k.box(-1.42,3.1+j*.24,-.46,.64,.23,.7,STONE[j%5])
		k.box(-1.42,5.55,-.46,.81,.2,.85,"50414a")
	if i==1:
		k.box(0,7.95,.7,.091,1.61,.091,GOLD)
		k.box(0,6.24,.7,1.45,2.47,1.59,INK)
		k.box(0,6.3,.7,1.26,2.13,1.7,"deb88e")
		roof(k,0,7.27,.7,.87,1.89,"20556a")
		for j in 16:
			k.box(.53*cos(j*PI/8),6.73+.53*sin(j*PI/8),1.6,.16,.13,.15,INK,j*PI/8)
		k.box(0,6.77,1.58,.83,.83,.14,CREAM)
		k.box(0,6.92,1.68,.065,.41,.066,INK)
		k.box(.12,6.65,1.68,.38,.061,.065,INK,-.64)
		for s in [-1,1]:
			k.box(s*2.13,2.41,1.51,.39,2.5,.16,dye)
			k.box(s*2.13,2.39,1.61,.25,.25,.06,GOLD,.785)
	if i==0:
		k.box(-1.3,.26,1.96,1.03,.53,.71,"524250")
		k.box(-1.3,.52,1.96,1.15,.12,.8,"c3562d")
	if i in [5,6]:
		var s:=1 if i==5 else -1
		k.box(s*1.98,2.,.15,1.43,4.1,1.73,plaster)
		for y0 in [.31,1.95,3.87]:k.box(s*1.98,y0,.15,1.56,.19,1.92,WOOD)
		roof(k,s*1.98,3.98,.15,.99,2.44,TILE[i])
	if i==6:k.box(1.96,2.89,1.63,.12,.13,1.12,INK)
	if i in [3,7]:
		for j in 13:k.box((j-6)*.36,2.26,2.01,.36,.15,1.24,dye if j%2 else CREAM,0,.34)
		for s in [-1,1]:k.box(s*2.13,1.,2.51,.09,2,.09,WOOD)
