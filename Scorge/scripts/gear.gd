extends RefCounted
# Coordinates are in model pixels. The front of the model points along positive Z.
const R=preload("res://scripts/record.gd")
const ITEMS=["Shortsword","Greatsword","Yew bow","Crossbow","Ash staff","Sun totem","Helm","Cuirass","Greaves","Life band","Warding ring","Focus band","Haste ring"]
const INK="211e32"
const GOLD="efae4b"
const EDGE="ffdf87"
const IRON="607696"
const PALE="c5e1ee"
const WOOD="884d35"
const JEWELS=["eb575c","52deca","a58bfe","6bbcfa"]
var tool:=SurfaceTool.new()
static var material:StandardMaterial3D
static var cache:={}
func _init():
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)

func box(x:float,y:float,z:float,w:float,h:float,b:float,hex:String,turn:=0.0,tilt:=0.0):
	var basis:=Basis(Vector3.BACK,turn)*Basis(Vector3.RIGHT,tilt)
	var color:=Color(hex)
	for n in [Vector3.UP,Vector3.BACK,Vector3.RIGHT,Vector3.LEFT,Vector3.FORWARD,Vector3.DOWN]:
		var u:=Vector3.RIGHT if n.y else Vector3.UP
		var v:Vector3=u.cross(n)
		var bright:float=1.05 if n.y>0 else .68 if n.y<0 else .84 if n.x else 1.0
		tool.set_color(Color(color.r*bright,color.g*bright,color.b*bright))
		tool.set_normal(basis*n)
		for a in [n-u-v,n+u-v,n+u+v,n-u-v,n+u+v,n-u+v]:
			tool.add_vertex(Vector3(x,y,z)+basis*(a*Vector3(w,h,b)*.5))

func finish(parent:Node3D,key:="",where:=Vector3.ZERO)->MeshInstance3D:
	if not material:
		material=StandardMaterial3D.new()
		material.vertex_color_use_as_albedo=true
		material.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	var model:=MeshInstance3D.new()
	if key and cache.has(key):model.mesh=cache[key]
	else:
		model.mesh=tool.commit()
		if key:cache[key]=model.mesh
	model.material_override=material
	model.position=where
	parent.add_child(model)
	return model

static func gem(it:Dictionary)->String:
	if it.get("elem",""):return R.COLORS[it.elem]
	if it.get("title","")=="Cursed":return "f44566"
	if it.get("unique",0):return "f5a54d"
	var i:=ITEMS.find(it.name)
	return JEWELS[i-9] if i>=9 else "5ce7da"

func equip(it:Dictionary,animated:=false):
	var name_of:String=it.name
	var jewel:=gem(it)
	var trim:=EDGE if it.get("rank",0)>0 or it.get("unique",0)>0 else GOLD
	var steel:=IRON
	if it.get("unique",0):steel="563d82"
	elif it.get("title","")=="Cursed":steel="692844"
	elif it.get("title","")=="Rugged":steel="805747"
	elif it.get("title","")=="Shoddy":steel="625a56"
	var blade:=PALE if not it.get("elem","") else jewel
	match name_of:
		"Sunspire crown":
			for j in 16:
				var angle:=TAU*j/16.
				var x:=5.45*sin(angle)
				var z:=5.45*cos(angle)
				var tall:=3.3 if j==0 else 2.12 if j%2==0 else .8
				box(x,0,z,2.2,1.02,2.2,GOLD)
				box(x,tall*.5,z,.88,tall,.88,EDGE)
				if j%2==0:box(x,tall,z,1.36,1.36,1.36,"ff9157",PI/4)
			box(0,.27,6.66,1.64,1.64,.67,"70ffed",PI/4)
		"Moonwing mantle":
			for side in [-1,1]:
				for j in 5:
					var x:float=side*(4.1+j*.97)
					box(x,1.+j*.78,-j*.52,1.35,5.7-j*.35,1.3,"53408f",-.61*side)
					box(x+side*.31,2.52+j*.65,-j*.52,1.,1.72,1.4,"95bfff",-.61*side)
				box(3.65*side,0,3.81,3.35,1.8,.91,"8262cf",.43*side)
			box(0,-.44,4.26,2.5,2.5,.86,EDGE,PI/4)
			box(0,-.44,4.88,1.6,1.6,.44,"7ef4ff",PI/4)
		"Ember sash":
			box(0,0,0,10.36,1.7,7.95,"b62043",.12)
			box(0,.7,0,10.43,.32,8.01,EDGE,.12)
			for side in [-1,1]:
				box(-4+side,-2.41,3.72,1.58,5.28,.62,"ef443a",side*.33)
				box(-4+side*1.63,-4.37,3.72,1.65,.6,.71,GOLD,side*.33)
			box(-4,-.3,4.2,2.19,2.19,.82,EDGE,PI/4)
		"Shortsword":
			# Narrow leaf blade with a swept brass knuckle guard.
			box(0,0,0,1.15,5,1.18,"5c3540")
			for j in 4:box(0,j-1.6,0,1.27,.26,1.29,trim)
			box(0,-2.56,0,1.65,1.65,1.47,jewel,.785)
			box(0,2.25,0,6.2,.96,1.7,trim,-.14)
			box(-2.34,.08,0,.77,4.8,.86,trim,-.29)
			box(-1.31,-1.99,0,2.42,.71,.9,trim,-.41)
			for j in 10:
				var w:=1.05+.39*sin(j*.36)-maxf(0,j-7)*.37
				box(0,3+j,0,2*w,1.06,.85,blade)
				box(0,3+j,.46,.48,1.06,.22,steel)
				box(w-.12,3+j,0,.28,1.06,.97,"f7ffff")
			box(0,2.5,0,1.52,1.52,2,jewel,.785)
		"Greatsword":
			# A long two-hand grip and notched, single-edge slab.
			box(0,-.3,0,1.47,8,1.47,INK)
			for j in 7:box(0,j-3.6,0,1.53,.42,1.53,WOOD,.16)
			box(0,-4.4,0,2,1.3,2,trim)
			box(0,3.4,0,8.1,1.36,2.1,steel)
			for s in [-1,1]:
				box(3.9*s,4.1,0,1.23,3.05,1.44,trim,-s*.54)
			box(0,10,0,4.8,12,1.5,steel)
			box(-2.32,10,0,.85,12,1.56,blade)
			box(.45,10,0,1.3,12,1.58,INK)
			for j in 5:
				box(.45,5.7+j*2.1,0,.85,.85,1.68,jewel,.785)
				box(2.39,5+j*2.27,0,.86,1.35,1.53,trim if not j else steel,-.36)
				box(-.5*j,16+j*.62,0,4.95-j,.7,1.42,blade)
			box(0,3.4,0,2.84,2.84,2.28,trim,.785)
			box(0,3.4,0,1.74,1.74,2.36,jewel,.785)
		"Yew bow":
			box(0,0,0,1.22,4,1.39,WOOD)
			for s in [-1,1]:
				box(0,s*2,0,1.52,1.1,1.62,trim)
				box(0,s*3.9,.26,1.19,3.5,1.26,"ab6339",0,.14*s)
				box(0,s*6.8,-.72,1.07,4.2,1.08,WOOD,0,-.72*s)
				box(0,s*8.7,-2.06,.94,1.84,1,trim,0,.24*s)
				box(0,s*9.6,-1.9,1.15,1,1.23,jewel)
				for i in 2:box(0,s*(3.5+1.5*i),1.29,.74,2.6,.74,"95bd79",0,s*.61)
		"Crossbow":
			# Horizontal prod and metal bolt rail. Local +Z is downrange.
			box(0,0,0,2.4,1.9,13,WOOD)
			box(0,-.56,-5.5,2.91,2.5,4.28,"663744",0,-.18)
			box(0,-1.6,0,1.46,2.6,1.5,INK,0,.23)
			box(0,.98,1,1.13,.47,10,steel)
			for s in [-1,1]:
				box(s*3,0,4,6.2,1.38,1.62,steel)
				for j in 4:box(s*(5.4+j*.73),0,3.54-j*.88,1,1.31,1.45,trim if j==3 else steel)
				box(s*1.25,.86,-2,.45,1,2.3,trim)
				box(s*1.13,0,6.7,.45,.65,2.9,IRON)
			box(0,0,8,2.6,.64,.6,IRON)
			box(0,1.2,4,1.5,1.5,1.5,jewel,.785)
		"Ash staff":
			box(0,.3,0,1.19,17.4,1.25,"6f4942")
			box(0,-8.1,0,1.7,1.9,1.8,steel)
			for j in 5:box(0,j-2,0,1.42,.54,1.41,trim,.19)
			for s in [-1,1]:
				box(1.61*s,8,0,1.36,5.23,1.51,WOOD,-s*.68)
				box(3.1*s,11.1,0,1.12,4.1,1.4,trim,s*.18)
				box(2.44*s,13.2,0,.84,2.2,1,blade,s*.53)
			box(0,11.46,0,3.24,3.24,3.24,jewel,.785,.42)
			box(-.52,12.25,1.62,.92,1.3,.5,"fcfffa",.61)
		"Sun totem":
			box(0,0,0,1.65,12,1.63,INK)
			for j in 4:box(0,j*2.45-5,0,2.16,.84,2.16,GOLD)
			for i in 12:
				var a:=TAU*i/12
				box(sin(a)*3.25,8+cos(a)*3.25,0,1.91,1.12,1.6,trim,-a)
				box(sin(a)*4.67,8+cos(a)*4.67,0,1.04,2.72 if i%2==0 else 1.18,1.17,EDGE if i%2==0 else "ec7732",-a)
			box(0,8,0,3.33,3.33,2.71,"ff823e",.785)
			box(0,8,0,2.27,2.27,2.87,jewel,.785)
		"Helm":
			box(0,3.1,0,11,4.5,9.9,steel)
			box(0,5.6,0,8.8,1.1,8.2,PALE)
			box(0,1.52,0,11.4,1.2,10.3,trim)
			box(0,2.85,0,1.38,7.3,10.5,trim)
			box(0,1.95,5.45,1.75,1.75,.8,jewel,.785)
			for s in [-1,1]:
				box(s*4.9,-.55,0,1.6,4.7,9,steel)
				box(s*5.65,2.6,-1,1.4,4.6,3,PALE,-s*.36)
			box(0,6.8,-1,1.8,2.6,6,"b33748")
			box(0,6.35,-4.9,1.8,1.8,2.7,"782846")
		"Cuirass":
			box(0,0,0,9.25,6.75,6,steel)
			box(0,-2.82,0,9.46,1.2,6.32,trim)
			for s in [-1,1]:
				box(2.35*s,1,3.09,4.2,3.36,.69,PALE,.17*s)
				box(1.65*s,-.6,3.35,3.95,.66,.7,trim,.43*s)
			box(0,.62,3.86,2.35,2.35,.62,trim,.785)
			box(0,.62,4.22,1.55,1.55,.52,jewel,.785)
		"Greaves":
			box(0,-.8,0,3.9,4.6,4.5,steel)
			box(0,.85,0,4.1,1,4.8,trim)
			box(0,-.45,2.29,2.6,2.6,.8,PALE,.785)
			box(0,-2.7,.62,4.05,1.35,5.7,steel)
			box(0,-3.22,1.8,4.1,.53,3.4,trim)
		_:
			var index:=ITEMS.find(name_of)-9
			for i in 12:
				var a:=i*TAU/12
				box(2.6*sin(a),2.6*cos(a),0,1.58,.92,1.4,trim if index%2==0 else PALE,-a)
			box(0,2.68,0,2.65,2.23,1.6,INK)
			box(0,2.78,0,2.13,2.13,1.98,jewel,.785 if index<2 else 0.0)
			for s in [-1,1]:
				if index>0:box(s*1.98,1.96,0,.89,1+index*.55,1.65,trim,-s*.58)

	if not animated and name_of in ["Yew bow","Crossbow"]:
		if name_of=="Yew bow":box(0,0,-1.9,.22,19.2,.22,"faedce")
		else:box(0,.41,.9,15.4,.24,.22,"faedce")
		missile(name_of,jewel)

func missile(style:String,jewel:String):
	var y:=1.54 if style=="Crossbow" else 0.
	var x:=0. if y else .85
	box(x,y,2.25,.4,.4,10,PALE)
	box(x,y,7.19,.89,.87,1.74,jewel)
	for s in [-1,1]:box(x+s*.41,y,-2,.48,1.08,2.17,GOLD)
