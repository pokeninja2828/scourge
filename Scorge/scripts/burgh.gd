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
		match i:
			0:smithy(k,lit)
			2:mill(k,lit)
			_:
				house(k,lit,i)
				fittings(k,lit,i)
	k.finish(self,key).material_override=K.masonry()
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
				var u:=Vector2.from_angle(a)
				var v:=u.orthogonal()
				m.box(u.x*1.37,u.y*1.37,0,2.78,.117,.14,WOOD,a)
				var mid:=u*1.77+v*.29
				m.box(mid.x,mid.y,.08,1.91,.54,.06,CREAM,a)
				for b in 6:
					var at:=mid+u*(b-2.5)*.372
					m.box(at.x,at.y,.14,.047,.67,.06,"ac6a39",a)
				m.box(u.x*1.78+v.x*.56,u.y*1.78+v.y*.56,.13,2,.064,.07,WOOD,a)
			m.box(0,0,.17,.48,.48,.31,INK,.785)
			m.box(0,0,.35,.26,.26,.12,GOLD)
			moving=m.finish(self,"mill19",Vector3(.86,4.06,1.92))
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
		if i==0:label.position=Vector3(.73,3.39,1.46)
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
	if i in [5,6]:
		var s:=1 if i==5 else -1
		k.box(s*1.98,2.,.15,1.43,4.1,1.73,plaster)
		for y0 in [.31,1.95,3.87]:k.box(s*1.98,y0,.15,1.56,.19,1.92,WOOD)
		roof(k,s*1.98,3.98,.15,.99,2.44,TILE[i])
	if i==6:k.box(1.96,2.89,1.63,.12,.13,1.12,INK)
	if i==3:
		for j in 13:k.box((j-6)*.36,2.26,2.01,.36,.15,1.24,dye if j%2 else CREAM,0,.34)
		for s in [-1,1]:k.box(s*2.13,1.,2.51,.09,2,.09,WOOD)

func mill(k,lit):
	var x:=.86
	k.spindle(x,0,[[0,1.55],[.53,1.54],[.56,1.42],[4.76,1.04]],"e5bd88",12)
	for h in [.5,2.39,4.69]:
		var r:float=1.6-.093*h
		k.spindle(x,0,[[h-.1,r],[h+.11,r]],WOOD)
	for j in 12:
		var a:=j*TAU/12
		k.sweep([Vector3(x+1.44*cos(a),.51,1.44*sin(a)),Vector3(x+1.06*cos(a),4.7,1.06*sin(a))],[.081,.07],WOOD,5)
	for j in 5:
		k.spindle(x,0,[[4.78+.34*j,1.5-.28*j],[5.15+.34*j,1.15-.28*j]],shade("385464",.04*j),12)
	k.spindle(x,0,[[6.44,.16],[6.99,.01]],GOLD)
	k.box(x,1,1.32,1.02,2,.23,INK)
	for j in 5:k.box(x+.17*(j-2),.94,1.46,.16,1.8,.09,"96543b")
	for h in [.38,1.41]:k.box(x,h,1.53,.91,.1,.09,WOOD)
	window(k,lit,x,3.15,1.14,"558057")
	k.box(x,4.06,1.23,.33,.33,1.28,INK)
	k.box(-1.62,.04,0,2.03,.11,2.99,"a37a46")
	for s in [-1,1]:
		for j in 3:
			k.box(-1.62+s,.51,(j-1)*1.48,.15,1.02,.15,WOOD)
			k.box(-1.62+s,1.,(j-1)*1.48,.18,.13,.18,"ddad63")
		for h in [.28,.69]:
			k.box(-1.62,h,s*1.48,2,.14,.12,"cf8d54")
			k.box(-1.62+s,h,0,.12,.14,2.91,"cf8d54")
	for j in 3:k.box(-2.22,.18+j*.28,-.86,.59,.27,.72,["d59139","ffd16a","efb852"][j])
	k.box(-1.21,.13,-.94,.83,.26,.51,WOOD)
	k.box(-1.21,.27,-.94,.74,.04,.42,"52bacc")

func smithy(k,lit):
	k.box(0,.12,0,4.64,.24,3.37,"4f4854")
	k.box(0,1.48,-1.17,4.43,2.94,.27,"51424a")
	roof(k,.69,2.94,0,1.94,3.44,"80323a")
	for x in [-.88,2.19]:
		k.box(x,1.57,1.28,.25,3.14,.25,WOOD)
		for y in [.38,2.78]:k.box(x,y,1.28,.36,.29,.34,INK)
	k.box(.73,2.86,1.39,3.25,.28,.27,WOOD)
	k.box(.73,3.39,1.34,1.97,.61,.17,INK)
	for j in 12:
		var width:float=2.04-.14*maxi(0,j-3)
		k.box(-1.42,1.77+.32*j,-.46,width,.315,width,STONE[j%5])
	for y in [3.87,5.56]:k.box(-1.42,y,-.46,1.06,.24,1.06,INK)
	k.box(-1.35,1.,.13,2,2,1.97,INK)
	for s in [-1,1]:
		for j in 7:k.box(-1.35+s*.81,.154+.31*j,1.24,.44,.295,.71,STONE[(j+1)%5])
		k.box(-1.35+s*.33,1.81,1.27,.95,.39,.68,"99847b",-s*.55)
	k.box(-1.35,.31,1.53,1.32,.62,1.34,"53444c")
	lit.box(-1.35,.72,1.55,1.21,.21,1.15,"ff6324")
	for j in 8:lit.box(-1.85+j*.145,.96,1.17,.155,.76+.46*sin(j*.48),.25,"ffae36" if j%2 else "f34119")
	k.spindle(1.53,.72,[[.22,.47],[.82,.37]],WOOD)
	k.box(1.53,.89,.72,.63,.22,.53,"5b606c")
	k.box(1.53,1.09,.72,.96,.24,.52,"9597a4")
	k.sweep([Vector3(1.09,1.09,.72),Vector3(.62,1.18,.72)],[.18,.01],"aaaaba")
	for j in 4:
		k.box(.26+j*.42,1.65,-.95,.1,1.49,.14,"ccced2")
		k.box(.26+j*.42,2.01,-.87,.38,.08,.14,GOLD)

func fittings(k,lit,i):
	match i:
		1:
			for s in [-1,1]:
				k.spindle(s*2.17,.76,[[0,.54],[4.31,.49],[4.5,.65]],"837886",8)
				k.spindle(s*2.17,.76,[[4.5,.74],[6.53,.03]],"365274",8)
				k.box(s*2.17,6.47,.76,.16,.25,.16,GOLD)
		3:
			for s in [-1,1]:
				k.box(s*1.48,.41,2.04,1.4,.82,.76,WOOD)
				for j in 6:
					k.box(s*1.48+(j-2.5)*.22,.46,2.44,.2,.69,.09,"ae673c")
					for row in 3:k.spindle(s*1.48+(j-2.5)*.21,1.84+.21*row,[[.8,.08],[.93,.12],[1.03,.06]],["e74634","ffc653","8fb74a","9166a6"][int(j/3)+int(s+1)],6)
		4:
			for x in [-2.,-1.,1.,2.]:
				k.spindle(x,1.66,[[0,.3],[.37,.3],[.43,.19],[2.6,.16],[2.72,.3],[2.91,.3]],"e0c7a0",8)
				for h in [.36,2.67]:k.box(x,h,1.66,.51,.1,.51,GOLD)
			k.box(0,2.94,1.65,4.91,.28,.86,"a78c72")
			for j in 16:k.box(.54*cos(j*PI/8),3.81+.54*sin(j*PI/8),1.7,.23,.13,.18,GOLD,j*PI/8)
			k.box(0,3.81,1.74,.44,.44,.19,GOLD,.785)
		5:
			k.spindle(-1.92,.41,[[0,.84],[4.64,.78],[4.8,.96]],"766679",8)
			k.spindle(-1.92,.41,[[4.8,1.05],[7.11,.04]],"394e69",8)
			window(k,lit,-1.92,3.44,1.2,"3d6763")
			for s in [-1,1]:
				k.box(s*.38,3.42,1.64,.84,1.05,.14,INK,s*.21)
				k.box(s*.37,3.45,1.75,.71,.91,.1,CREAM,s*.21)
				for j in 4:k.box(s*.37,3.23+j*.14,1.82,.51,.036,.05,WOOD,s*.21)
		6:
			for j in 3:
				var x:=1.08+.66*(j%2)
				var z:=1.85-.66*int(j/2)
				k.spindle(x,z,[[0,.28],[.53,.36],[1,.28]],"98532f")
				for h in [.16,.82]:k.spindle(x,z,[[h,.33],[h+.091,.33]],INK)
			roof(k,0,2.57,1.91,1.06,1.1,"973337")
		7:
			k.box(-1.86,2.,1.57,.26,4,.26,WOOD)
			k.box(-1.86,3.95,1.96,.23,.23,2.71,WOOD)
			k.box(-1.86,3.36,2.45,.16,.16,1.44,WOOD,0,-.76)
			k.box(-1.86,3.12,3.14,.051,1.67,.051,INK)
			for j in 3:
				var x:float=-1.86 if j==0 else .45+j*.68
				var y:=1.96 if j==0 else .44
				var z:=3.14 if j==0 else 2.03
				k.box(x,y,z,.76,.8,.76,"a66943")
				for s in [-1,1]:
					k.box(x+s*.31,y,z,.094,.86,.81,WOOD)
					k.box(x,y,z+.39,.94,.085,.07,"df985a",s*.79)
