extends RefCounted
const Form=preload("res://scripts/form.gd")
const STONE="77758a"
const TRIM="b6afab"

static func castle(parent:Node3D):
	var k:=Form.new()
	for side in [-1,1]:
		var z:=15.8 if side>0 else -12.8
		var h:=1.2 if side>0 else 3.7
		for bank in [-1,1]:
			var w:=22.3 if side>0 else 24.
			k.box(bank*(24.-w*.5),h*.5,z,w,h,.85,STONE)
			k.box(bank*(24.-w*.5),h,z,w,.26,1.,TRIM)
		for x in range(-23,24):
			if side<0 or abs(x)>1:k.box(x,h+.38,z,.6,.64,.82,STONE)
		if side>0:
			for s in [-1,1]:
				k.box(s*2.22,1.45,z,1.18,2.9,1.44,STONE)
				k.loft(Vector3(s*2.22,2.9,z),[[0,1.,1.],[1.65,.03,.03]],"394c68",4)
				for j in 7:k.box(1.67*s,.38,16.+j*.71,.13,.83,.13,"653b2f")
				k.box(1.67*s,.77,18.13,.13,.14,4.54,"a5683f")
		k.box(side*23.5,1.4,1.5,.9,2.8,29.,STONE)
		k.box(side*23.5,2.8,1.5,1,.25,29.,TRIM)
		for i in range(-12,16):k.box(side*23.5,3.15,i,.84,.64,.61,STONE)
		for x in [5,13,22]:
			var top:=9. if x==5 else 5.3
			var p:=Vector3(side*x,0,-14)
			k.loft(p,[[0,2.,2.],[top-.8,1.5,1.5],[top,1.88,1.88]],STONE,12)
			k.loft(p,[[top,2.1,2.1],[top+3.6,.05,.05]],"374969",12)
			k.box(p.x,top+4,p.z,.09,1.8,.09,"daaf5b")
			k.box(p.x+.7,top+4.45,p.z,1.35,.67,.09,"b1314a")
			for y in range(2,int(top),2):
				k.box(p.x,y,-12.34,.31,.92,.22,"342c42")
	# Bonded masonry, portcullis and bronze lamps on the north curtain.
	for course in 7:
		for i in range(-16,17):
			var x:=1.45*i+.72*(course%2)
			if absf(x)>23.6:continue
			var tint:String=["716c80","797587","68677d","827c8b"][(i*i+course*3+i+60)%4]
			k.box(x,.27+course*.51,-12.35,1.405,.464,.08,tint)
	for n in 15:
		var angle:=PI*n/14.
		k.box(cos(angle)*1.43,1.66+sin(angle)*1.43,-12.15,.38,.27,.33,TRIM,angle)
	k.box(0,.84,-12.13,2.62,1.72,.27,"2a2030")
	k.oval(Vector3(0,1.64,-12.13),Vector3(1.31,1.31,.16),"2a2030")
	for n in range(-4,5):
		var x:=n*.285
		var h:=1.6+sqrt(1.68-x*x)
		k.box(x,h*.5,-11.94,.22,h,.12,"633e35")
	for h in [.46,1.42,2.09]:k.box(0,h,-11.82,2.4,.13,.11,"343146")
	for side in [-1,1]:
		k.box(side*1.44,.82,-12.15,.36,1.65,.32,TRIM)
		k.box(side*2.24,1.58,-12.,.14,1.23,.22,"4a3141")
		k.oval(Vector3(side*2.24,2.28,-12.),Vector3(.19,.35,.19),"ffc365")
	k.box(0,4,-16,10,8,5,STONE)
	k.box(0,8.06,-16,10.44,.28,5.39,"525166")
	for row in 8:
		for col in range(-6,7):
			k.box(col*.74+.15*(row%2),4.18+row*.47,-13.43,.719,.45,.1,["68687a","797587","87818a"][(col+row*2+9)%3])
	for x in range(-4,5):
		for z in [-18.38,-13.62]:k.box(x,8.46,z,.63,.74,.65,TRIM)
		k.box(x,6.31,-13.34,.44,1.54,.12,"2e2538")
		k.box(x,6.3,-13.25,.19,1.15,.16,"ffc863")
	for x in [-2,2]:
		k.box(x,5,-12.2,1.16,3.5,.1,"952e4c")
		k.box(x,5,-12.09,.59,.59,.09,"fdd576",PI*.25)
	k.finish(parent,"citadel15").material_override=Form.masonry()

static func crest(parent:Node3D,i:int):
	var k:=Form.new()
	var hue:String=["cd5538","384e9a","70924d","cc8935","9869a5","507b97","ad405f","398276","469dd8"][i]
	k.box(0,2.22,1.17,2.74,.15,1.2,hue,0,.27)
	for x in range(-3,4):k.box(.39*x,2.02,1.78,.38,.24,.15,hue if x%2 else "f6db9d")
	k.box(0,2.85,1.15,.83,.83,.17,"453249",PI*.25)
	k.box(0,2.85,1.26,.64,.64,.12,hue,PI*.25)
	if i in [0,6]:
		k.box(1.05,3.16,-.2,.57,2.,.57,"89594d")
		k.box(1.05,4.16,-.2,.75,.24,.75,TRIM)
	elif i in [1,4,5]:
		k.loft(Vector3(0,3.,0),[[0,.85,.85],[1.,.75,.75],[1.1,.95,.95],[2.5,0,0]],hue)
	else:
		for side in [-1,1]:
			k.box(side*1.42,1.57,.1,.09,3.14,.09,"725442")
			k.box(side*1.42,2.72,.1,.6,.81,.1,hue)
	k.finish(parent).scale=Vector3.ONE/parent.scale.x

static func prop(parent:Node3D,at:Vector3,kind:int)->MeshInstance3D:
	var k:=Form.new()
	match kind:
		0:
			k.spindle(0,0,[[0,.74],[.16,.74],[.25,.56],[.57,.42],[.73,.53]],STONE,8)
			k.spindle(0,0,[[.18,.74],[.26,.61]],TRIM,8)
			k.spindle(0,0,[[.67,.51],[.77,.54]],"ffcf65",8)
			for s in [-1,1]:
				k.sweep([Vector3(s*.38,.4,0),Vector3(s*.64,.91,0),Vector3(s*.55,1.57,0)],[.14,.12,.07],"504b68",6)
				k.box(s*.55,1.57,0,.22,.21,.24,"ffcf65")
			k.loft(Vector3.ZERO,[[.76,0,0],[1.25,.36,.36],[1.83,0,0]],"51f9d4",6)
		1:
			for s in [-1,1]:
				k.box(s*.42,.6,0,.09,1.5,1.4,"d09053" if s>0 else "a75037",s*.61)
				k.box(s*.35,.23,.87,.27,.41,.24,"76482e")
			k.box(0,1.23,0,.13,.15,1.78,"704537")
			k.sweep([Vector3(0,.07,1.),Vector3(0,.26,1.),Vector3(.09,.71,1.)],[.12,.21,.01],"ff913e",7)
			k.bone(Vector3(0,.1,1.12),Vector3(-.06,.45,1.13),.115,.003,"ffdb79",5)
			for j in 7:
				k.oval(Vector3(.32*cos(j*.9),.074,1.+.29*sin(j*.9)),Vector3(.13,.1,.12),STONE)
			for s in [-1,1]:
				k.bone(Vector3(0,1.29,.74),Vector3(s*.92,.04,.74),.05,.04,"76482e")
		2:
			for j in 4:k.box(j*.2-.3,.39,0,.193,.78,.8,"915130" if j%2 else "ad6336")
			k.box(0,.44,.46,.18,.21,.07,"403242")
			k.box(0,.47,.51,.08,.09,.04,"ffcf67",.785)
			for s in [-1,1]:
				k.box(0,.39+s*.32,0,.91,.1,.91,"d59852")
				k.box(s*.34,.4,0,.11,.78,.88,"efb66b")
				k.box(0,.39,s*.416,.09,.86,.07,"d59852",.74)
	return k.finish(parent,"landmark"+str(kind),at)
