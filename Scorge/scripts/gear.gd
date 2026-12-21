extends RefCounted
# Coordinates are in model pixels. The front of the model points along positive Z.
const R=preload("res://scripts/record.gd")
const ITEMS=["Shortsword","Greatsword","Yew bow","Crossbow","Ash staff","Sun totem","Helm","Cuirass","Greaves","Life band","Warding ring","Focus band","Haste ring"]
const INK="211e32"
const GOLD="b47a38"
const EDGE="f4d393"
const IRON="434b54"
const PALE="98b0bf"
const WOOD="673d32"
const JEWELS=["eb575c","52deca","a58bfe","6bbcfa"]
var tool:=SurfaceTool.new()
static var material:ShaderMaterial
static func surface()->ShaderMaterial:
	if not material:
		material=ShaderMaterial.new()
		material.shader=preload("res://art/relic.gdshader")
	return material

static var stone:ShaderMaterial
static func masonry()->ShaderMaterial:
	if not stone:
		stone=surface().duplicate()
		stone.set_shader_parameter("masonry",true)
	return stone

static var cache:={}
func _init():
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)

# Model-space key and rim lights keep preview and world colors matched.
func finish_color(tint:Color,n:Vector3)->Color:
	var key:=maxf(0.,n.dot(Vector3(-.46,.71,.53)))
	var rim:=maxf(0.,n.dot(Vector3(.67,.43,-.61)))
	var gain:=.62+.17*n.y+.43*key+.29*rim
	var sheen:=.13*pow(key,11.)+.09*pow(rim,8.)
	return Color(tint.r*gain+sheen,tint.g*gain+sheen,tint.b*(gain+.055*(1.-key))+sheen).clamp()

func quad(a:Vector3,b:Vector3,c:Vector3,d:Vector3,tint:Color):
	var n:=(c-a).cross(b-a)
	if n.is_zero_approx():n=(d-a).cross(c-a)
	if n.is_zero_approx():return
	n=n.normalized()
	tool.set_color(finish_color(tint,n))
	tool.set_normal(n)
	if a!=b and b!=c:
		for v in [a,b,c]:tool.add_vertex(v)
	if c!=d and d!=a:
		for v in [a,c,d]:tool.add_vertex(v)

# Bevel only substantial pieces. Small stitching and distant masonry stay inexpensive.
func box(x:float,y:float,z:float,w:float,h:float,b:float,hex:String,turn:=0.,tilt:=0.):
	var axes:=Basis(Vector3.BACK,turn)*Basis(Vector3.RIGHT,tilt)
	var at:=Vector3(x,y,z)
	var half:=Vector3(w,h,b)*.5
	var color:=Color(hex)
	var edge:=minf(w,minf(h,b))
	if edge>=.74 and maxf(w,maxf(h,b))>1.4:
		chamfer(at,half,axes,hex,minf(.29,edge*.16))
		return
	for n in [Vector3.UP,Vector3.BACK,Vector3.RIGHT,Vector3.LEFT,Vector3.FORWARD,Vector3.DOWN]:
		var u:=Vector3.RIGHT if n.y else Vector3.UP
		var v:Vector3=u.cross(n)
		var mid:Vector3=at+axes*(n*half)
		var a:=axes*(u*half)
		var c:=axes*(v*half)
		quad(mid-a-c,mid+a-c,mid+a+c,mid-a+c,color)

func chamfer(at:Vector3,half:Vector3,axes:Basis,hex:String,r:float):
	var col:=Color(hex)
	var inner:=half-Vector3.ONE*r
	var prev:=PackedVector3Array()
	for j in 4:
		var y:float=[-half.y,-inner.y,inner.y,half.y][j]
		var bevel:float=r if j==1 or j==2 else .0
		var x:=inner.x+bevel
		var z:=inner.z+bevel
		var ring:=PackedVector3Array()
		for v in [Vector3(-inner.x,y,z),Vector3(inner.x,y,z),Vector3(x,y,inner.z),Vector3(x,y,-inner.z),Vector3(inner.x,y,-z),Vector3(-inner.x,y,-z),Vector3(-x,y,-inner.z),Vector3(-x,y,inner.z)]:
			ring.append(at+axes*v)
		if j==3:quad(ring[0],ring[5],ring[3],ring[1],col)
		if j==0:quad(ring[0],ring[1],ring[3],ring[5],col)
		if j:
			for i in 8:quad(prev[i-1],ring[i-1],ring[i],prev[i],col)
		prev=ring

# Connected, tapered sections form a single blade, shaft, limb or setting.
func sweep(points:Array,radii:Array,hex:String,sides:=8,flat:=1.):
	var prev:=PackedVector3Array()
	var col:=Color(hex)
	var u:=Vector3.ZERO
	for j in points.size():
		var tangent:Vector3=points[maxi(0,j-1)].direction_to(points[mini(j+1,points.size()-1)])
		if j==0:u=Vector3.RIGHT if absf(tangent.x)<.88 else Vector3.BACK
		u=(u-tangent*u.dot(tangent)).normalized()
		var v:=u.cross(tangent)
		var ring:=PackedVector3Array()
		for i in sides:
			var a:=TAU*i/sides
			ring.append(points[j]+radii[j]*(u*sin(a)+v*cos(a)*flat))
		for i in sides:
			if j:quad(prev[i-1],ring[i-1],ring[i],prev[i],col)
			if j==0:quad(points[j],ring[i-1],ring[i],points[j],col)
			if j==points.size()-1:quad(points[j],ring[i],ring[i-1],points[j],col)
		prev=ring

func spindle(x:float,z:float,rows:Array,hex:String,sides:=12):
	var points:=[]
	var radii:=[]
	for row in rows:
		points.append(Vector3(x,row[0],z))
		radii.append(row[1])
	sweep(points,radii,hex,sides,rows[0][2] if rows[0].size()>2 else 1.)

func finish(parent:Node3D,key:="",where:=Vector3.ZERO)->MeshInstance3D:
	var model:=MeshInstance3D.new()
	if key and cache.has(key):model.mesh=cache[key]
	else:
		tool.index()
		model.mesh=tool.commit()
		if key:cache[key]=model.mesh
	model.material_override=surface()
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
	if name_of in R.RELICS:
		relic(name_of)
		return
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
				spindle(x,z,[[0,1.1],[.6,.82],[tall+.51,.04]],EDGE,5)
				if j%2==0:box(x,tall,z,1.36,1.36,1.36,"ff9157",PI/4)
			box(0,.27,6.66,1.64,1.64,.67,"70ffed",PI/4)
		"Moonwing mantle":
			for side in [-1,1]:
				for j in 5:
					var x:float=side*(4.1+j*.97)
					sweep([Vector3(side*3.6,-1,0),Vector3(x,1.+j*.78,-j*.52),Vector3(x+side*1.6,3.9+j*.68,-j*.62)],[.8,1.23,.04],"53408f",6,.6)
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
			sweep([Vector3(-.4,-2.4,0),Vector3(-2,-1.65,0),Vector3(-2.85,.36,0),Vector3(-2.75,2.62,0),Vector3(0,2.12,0),Vector3(2.22,2.43,0),Vector3(3.4,3.4,0)],[.23,.36,.34,.53,.69,.51,.05],trim)
			spindle(0,0,[[2.24,1.22,.42],[4,1.08],[8.35,1.6],[13,1.32],[16.7,.01]],blade,4)
			spindle(0,0,[[2.5,.74,1.02],[4,.42],[8,.57],[11,.01]],steel,4)
			for j in 3:box(0,4.4+j*1.35,0,.35,.35,1.19,jewel,.785)
			box(0,2.5,0,1.94,1.94,2,trim,.785)
			box(0,2.5,0,1.32,1.32,2.12,jewel,.785)
		"Greatsword":
			# A long two-hand grip and notched, single-edge slab.
			box(0,-.3,0,1.47,8,1.47,INK)
			for j in 7:box(0,j-3.6,0,1.53,.42,1.53,WOOD,.16)
			box(0,-4.4,0,2,1.3,2,trim)
			spindle(0,0,[[3.4,1.87,.36],[5.6,2.89],[7,2.32],[14.7,2.32],[18.7,.01]],blade,4)
			spindle(0,0,[[3.4,1.55,.68],[5.6,2.15],[7,1.68],[14.2,1.68],[17,.01]],steel,4)
			for s in [-1,1]:
				sweep([Vector3(0,3.62,0),Vector3(s*2.9,3.04,0),Vector3(s*4,3.58,0),Vector3(s*4.7,5.68,0)],[1.32,.85,.69,.02],trim,6)
				box(s*3.35,3.4,0,.86,.86,1.86,steel,.785)
			for j in 5:
				box(0,5.65+j*1.94,0,.93-.08*j,.93-.08*j,3.02 if j==0 else 2.36,jewel,.785)
			for s in [-1,1]:
				for j in 4:box(s*.41,6.45+j*1.94,0,.21,1.16,1.96,trim,s*.76)
			box(0,3.4,0,2.84,2.84,2.28,trim,.785)
			box(0,3.4,0,1.74,1.74,2.36,jewel,.785)
		"Yew bow":
			box(0,0,0,1.22,4,1.39,WOOD)
			for s in [-1,1]:
				box(0,s*2,0,1.52,1.1,1.62,trim)
				sweep([Vector3(0,2*s,0),Vector3(0,4*s,.52),Vector3(0,5.6*s,.31),Vector3(0,7.3*s,-1.21),Vector3(0,8.5*s,-2),Vector3(0,9.6*s,-1.9)],[.68,.71,.59,.49,.38,.26],"ab6339")
				sweep([Vector3(0,2*s,.46),Vector3(0,4*s,1.12),Vector3(0,5.6*s,.82),Vector3(0,7.3*s,-.83)],[.29,.3,.21,.02],trim)
				spindle(0,-1.9,[[9.6*s-.8,.1],[9.6*s,.74],[9.6*s+.8,.1]],jewel,6)
		"Crossbow":
			# Horizontal prod and metal bolt rail. Local +Z is downrange.
			box(0,0,0,2.4,1.9,13,WOOD)
			box(0,-.56,-5.5,2.91,2.5,4.28,"663744",0,-.18)
			box(0,-1.6,0,1.46,2.6,1.5,INK,0,.23)
			box(0,.98,1,1.13,.47,10,steel)
			for s in [-1,1]:
				sweep([Vector3(0,0,4),Vector3(3.5*s,0,4.25),Vector3(5.25*s,.13,3.75),Vector3(7.6*s,.4,.9)],[1.,.87,.72,.39],steel)
				box(7.53*s,.4,.96,1.,1.,1.,trim,.785)
				box(s*1.25,.86,-2,.45,1,2.3,trim)
				box(s*1.13,0,6.7,.45,.65,2.9,IRON)
			box(0,0,8,2.6,.64,.6,IRON)
			box(0,1.2,4,1.5,1.5,1.5,jewel,.785)
		"Ash staff":
			box(0,.3,0,1.19,17.4,1.25,"6f4942")
			box(0,-8.1,0,1.7,1.9,1.8,steel)
			for j in 5:box(0,j-2,0,1.42,.54,1.41,trim,.19)
			for s in [-1,1]:
				sweep([Vector3(0,6,0),Vector3(s*2.65,8.7,0),Vector3(s*3.05,11,0),Vector3(s*2.44,12.94,0),Vector3(s*.96,14,0)],[1.,.94,.72,.46,.02],trim)
				sweep([Vector3(0,5,0),Vector3(s*1.58,7.4,.55),Vector3(s*3.23,9.37,.52)],[.57,.64,.04],WOOD)
			spindle(0,0,[[8.7,.01],[10.8,2.07],[12.3,1.75],[14,.01]],jewel,6)
			box(-.52,11.68,1.8,.52,.83,.26,"fcfffa",.61)
		"Sun totem":
			box(0,0,0,1.65,12,1.63,INK)
			for j in 4:box(0,j*2.45-5,0,2.16,.84,2.16,GOLD)
			for i in 12:
				var a:=TAU*i/12
				box(sin(a)*3.25,8+cos(a)*3.25,0,1.91,1.12,1.6,trim,-a)
				var ray:=Vector3(sin(a),cos(a),0)
				var p:=Vector3(0,8,0)
				sweep([p+ray*3.,p+ray*4.,p+ray*(6.35 if i%2==0 else 5.)],[.46,.85,.01],EDGE if i%2==0 else "ec7732",5)
			box(0,8,0,3.33,3.33,2.71,"ff823e",.785)
			box(0,8,0,2.27,2.27,2.87,jewel,.785)
		"Helm":
			spindle(0,0,[[.94,5.71,.93],[3.68,5.62],[5.25,4.87],[6.33,2.55],[6.54,.65]],steel,16)
			spindle(0,0,[[.83,5.68,.94],[1.29,6.01],[1.79,5.96],[2,5.68]],trim,16)
			sweep([Vector3(0,.01,5.66),Vector3(0,3.68,5.25),Vector3(0,5.45,4.48),Vector3(0,6.49,2.15),Vector3(0,6.58,-2.1)],[.04,.68,.66,.58,.49],trim)
			for s in [-1,1]:
				for j in 3:
					var x:float=(j+1)*1.37*s
					spindle(x,sqrt(31.-x*x)*.95,[[1.08,.13],[1.43,.235],[1.72,.1]],EDGE,6)
				sweep([Vector3(s*4.53,-2.68,2.6),Vector3(s*4.12,-1.,3.43),Vector3(s*3.72,.85,3.88)],[.21,.63,.72],INK,6,.45)
			box(0,1.95,5.63,1.53,1.53,.8,jewel,.785)
			spindle(0,0,[[-4.63,3.86,1.32],[-2.,5.14],[-.42,5.19]],"384053",12)
			box(0,.14,4.94,8.58,1.38,1.81,"0d0b16")
			box(0,-1.84,6.37,.62,5.32,1.02,trim)
			for s in [-1,1]:
				for j in 3:box(s*(1.22+.89*j),-2.38,6.48-.37*j,.34,1.67,.74,INK,s*.17)
			# Swept temple guards, articulated visor hinges and a fluted ridge.
			for s in [-1,1]:
				spindle(5.27*s,.38,[[-1.83,.54],[.46,1.04],[1.51,.59]],trim)
				box(s*5.82,.41,.7,.89,1.48,1.52,PALE,.78)
				for j in 3:
					sweep([Vector3(s*5.18,.79,-.56-j),Vector3(s*(5.92+j*.12),2.42+j*.74,-1.52-j),Vector3(s*(6.52-j*.4),4.47+j*.92,-3.67-j)],[.52,.74,.03],PALE if j%2 else trim,6,.41)
				sweep([Vector3(s*.44,-4.04,5.87),Vector3(s*3.32,-3.63,4.33),Vector3(s*5.21,-1.24,1.1)],[.15,.32,.14],trim)
				sweep([Vector3(s*1.51,1.88,5.27),Vector3(s*2.02,4.11,4.61),Vector3(s*.48,6.36,1.41)],[.21,.23,.08],PALE)
		"Cuirass":
			spindle(0,0,[[-3.3,4.62,.74],[-1.5,4.34],[1.57,5.22],[2.82,4.71],[3.5,3.11]],steel)
			spindle(0,0,[[-3.5,4.81,.74],[-3.28,4.96],[-2.56,4.66]],trim)
			for s in [-1,1]:
				sweep([Vector3(0,-1,3.53),Vector3(2.66*s,.33,3.25),Vector3(4.55*s,2.23,1.96)],[.26,.47,.12],trim)
			for j in 3:
				for s in [-1,1]:
					sweep([Vector3(0,-2.6+j*.72,3.36),Vector3(2.69*s,-1.83+j*.72,2.74),Vector3(4.34*s,-1+j*.72,1.46)],[.17,.22,.1],PALE)
			box(0,.62,3.86,2.35,2.35,.62,trim,.785)
			box(0,.62,4.22,1.55,1.55,.52,jewel,.785)
			for s in [-1,1]:
				for j in 3:
					sweep([Vector3(.81*s,.64+j*.37,3.88),Vector3(2.1*s,1.18+j*.46,3.56),Vector3((4.24-j*.48)*s,1.96+j*.42,2.39)],[.15,.35,.04],EDGE if j==2 else PALE,6,.51)
				for j in 4:box(s*(2.94-j*.08),-2.81+j*.66,2.74,.36,.36,.33,EDGE,.78)
				sweep([Vector3(0,-1.8,-3.14),Vector3(3*s,.79,-3.17),Vector3(4.22*s,2.56,-2.01)],[.12,.43,.21],trim)
		"Greaves":
			spindle(0,0,[[-3,2.04,1.16],[-1.83,1.93],[.84,2.28]],steel)
			spindle(0,0,[[.41,2.32,1.14],[1.1,2.45]],trim)
			spindle(0,2.28,[[-1.78,.12,.51],[-.18,1.71],[.83,1.5],[1.63,.12]],PALE,6)
			spindle(0,.72,[[-3.35,2.22,1.46],[-2.49,2.21],[-1.78,1.75]],steel)
			spindle(0,.72,[[-3.52,2.25,1.46],[-3.12,2.25]],trim)
			box(0,.08,3.27,1.18,1.24,.39,trim,.785)
			box(0,.08,3.51,.7,.7,.22,jewel,.785)
			for j in 3:
				spindle(0,1+j*.42,[[-3.2+j*.29,2.31-j*.14,1.38],[-3+j*.29,2.27-j*.14]],PALE if j%2 else steel)
			for s in [-1,1]:
				sweep([Vector3(s*1.72,.8,1.62),Vector3(s*1.18,-.82,2.35),Vector3(s*.3,-2.27,2.21)],[.26,.2,.04],trim)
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
	sweep([Vector3(x,y,6.3),Vector3(x,y,6.75),Vector3(x,y,8.1)],[.27,.83,.01],jewel,4,.55)
	for s in [-1,1]:box(x+s*.41,y,-2,.48,1.08,2.17,GOLD)

# Small independent meshes also used by the Pack and ground drops.
func relic(key:String):
	match key:
		"Hermes Boots":
			spindle(0,0,[[-3.6,1.84,1.25],[-1.6,1.47],[2.1,1.97]],"7b3831")
			spindle(0,0,[[1.5,2.07],[2.26,2.22]],GOLD)
			spindle(0,1.14,[[-3.69,2,1.69],[-2.91,2],[-1.55,1.26]],GOLD)
			for s in [-1,1]:pinion(s)
		"Skeleton Head":
			spindle(0,0,[[-2.1,1.74,.87],[-.48,3.21],[1.6,3.25],[3.1,2.34],[3.71,.83]],"e7d7b1")
			for s in [-1,1]:
				box(s*1.34,.2,2.29,1.84,1.62,1.22,INK,-s*.24)
				box(s*1.34,.11,2.93,.66,.46,.21,"68efda")
				box(s*2.26,-1.13,1.61,1.25,.78,1.24,"ba986d",s*.19)
			box(0,-1.09,2.38,.76,.91,.46,INK,.78)
			for i in 5:box((i-2)*.71,-2.31,1.36,.63,1.68,.96,"f4e9c8")
		"Star Cloak":
			spindle(0,0,[[-3.74,4.41,.4],[-.8,3.11],[2.1,2.7],[3.01,1.17]],"433878")
			spindle(0,0,[[-3.95,4.49,.41],[-3.49,4.4]],EDGE)
			star(Vector3(0,0,1.51),1.97)
		"Briar Heart":
			for s in [-1,1]:
				sweep([Vector3(0,-3,0),Vector3(1.52*s,.91,0),Vector3(1.23*s,2.81,0)],[.21,2.1,.86],"be2947")
				sweep([Vector3(0,-3.3,1),Vector3(3.44*s,-.47,1.24),Vector3(3.95*s,3.47,0)],[.36,.66,.03],"99ae66")
		"Gale Feather":
			for s in [-1,1]:
				for j in 5:
					sweep([Vector3(0,j-3,0),Vector3(1.47*s,j-2,0),Vector3((2.44-j*.33)*s,j+.29,0)],[.25,.74,.01],"88d7cb" if s>0 else "38718f",6,.4)
			sweep([Vector3(0,-4.21,.41),Vector3(0,4.21,.41)],[.31,.08],EDGE)
		"Delver’s Seal":
			for j in 8:
				var a:=TAU*j/8.
				box(sin(a)*3,cos(a)*3,0,2.59,1.5,1.16,GOLD,-a)
			box(0,0,0,4.22,4.22,1.72,IRON,.785)
			box(0,0,1,2.55,2.55,.63,EDGE,.785)
			box(0,0,1.4,1.4,1.4,.32,"41908b",.785)

func star(p:Vector3,size:float):
	for axis in [Vector3.UP,Vector3.RIGHT*.69]:
		sweep([p-axis*size,p,p+axis*size],[.01,.27*size,.01],"fff4be",5)

func pinion(s:int):
	for j in 3:
		sweep([Vector3(s*1.69,-.61,0),Vector3(s*2.65,.13+j*.46,-1),Vector3(s*(4.-.48*j),.68+1.21*j,-2.4)],[.38,.58,.015],EDGE if j==0 else "fff1cf",6,.64)
	box(s*2,0,0,1.12,1.43,1.43,GOLD,.78)
