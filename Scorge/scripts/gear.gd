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

func equip(it:Dictionary):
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
		"Shortsword","Greatsword":
			var big:=name_of=="Greatsword"
			var size:=13 if big else 9
			var w:=3.4 if big else 2.2
			box(0,0,0,1.2,5,1.2,WOOD)
			box(0,-2.6,0,1.6,1.1,1.6,trim)
			box(0,2.4,0,w+3.5,1.15,1.7,trim)
			box(0,3+size*.5,0,w,size,1,steel)
			box(-w*.32,3+size*.5,0,w*.38,size,1.15,blade)
			box(w*.42,3+size*.5,0,w*.17,size,1.1,"f7ffff")
			box(0,size+3.55,0,w*.65,1.2,.85,blade)
			box(0,size+4.4,0,w*.28,.7,.75,blade)
			box(0,2.6,0,1.5,1.5,1.95,jewel,.785)
			if big:
				for s in [-1,1]:box(s*3.1,2.88,0,1,2.25,1.2,trim,-s*.4)
		"Yew bow","Crossbow":
			var cross:=name_of=="Crossbow"
			var length:=5 if cross else 7
			box(0,0,0,1.28,3.3,1.4,trim)
			for s in [-1,1]:
				box(0,2.9*s,-.46,1.05,3.7,1.16,WOOD,0,-.27*s)
				box(0,(length+4)*.5*s,-1.95,.85,length-2.7,1.06,trim,0,-.75*s)
				box(0,length*s,-3.3,1.15,1.05,1.32,jewel)
			box(0,0,-3.38,.19,2*length,.19,"faedce")
			box(0,0,1,.28,.28,9,PALE)
			box(0,0,5.7,.68,.68,1.4,jewel)
			if cross:
				box(0,0,-1,1.4,1.8,10,WOOD)
				box(0,0,-4,1.7,2.1,2.1,steel)
		"Ash staff","Sun totem":
			box(0,1.2,0,1.15,17,1.15,WOOD)
			box(0,-6.9,0,1.5,1.6,1.5,trim)
			box(0,8.5,0,2.2,2,2.2,trim)
			if name_of=="Sun totem":
				for i in 8:
					var a:=TAU*i/8
					box(sin(a)*2.6,11+cos(a)*2.6,0,1.25,2,1.2,EDGE,-a)
				box(0,11,0,3,3,2.6,"ff823e",.785)
			else:
				for s in [-1,1]:box(2*s,10,0,1.05,4.2,1.6,trim,-.48*s)
			box(0,11.3,0,2.3,2.3,2.8,jewel,.785)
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
