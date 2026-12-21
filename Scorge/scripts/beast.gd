extends Node3D
const Kit=preload("res://scripts/gear.gd")
const Form=preload("res://scripts/form.gd")
const Plan=preload("res://scripts/body_plan.gd")
var flag:MeshInstance3D
var hurt_pose:=0.
var plan:Plan
var build_name:=""
var frame_scale:=1.
const Art=preload("res://scripts/art.gd")
const NAMES=["Glimmerbat","Sunspitter","Rimewing","Sporecap","Grave wisp","Bronze scarab","Thorn archer","Cinder witch","Razorback","Shard brute","Dune stalker","Rime wolf","Briar elder","Crypt knight","Hollow Sentinel","Sand Colossus","Pale Behemoth","Ancient Briar","Forgotten King","Minotaur","Centaur","Vault spider","Dune serpent","Lamia","Scythe mantis"]
const COATS=["8351ba","d87832","599cca","b94743","51509c","b96c27","488552","812e52","884637","5c657f","c78e4b","95bdcf","765032","516080","514281","b27239","c1d4e8","4b6738","5e4368","99472d","995537","624487","438c79","296e85","579c3e"]
const TRIM=["ff83c5","ffe66e","aefcff","ffe6a4","52ffd3","55eacd","c4ef64","ff8431","f9c991","9f80ff","ffbf43","64edff","90d64f","72edc0","de84ff","57efcf","55dcff","f7a040","ff6369","ffb53a","a7f4ae","ff525e","ffd04e","70ffe5","e1ff77"]
const MARKS=["Brow stripe","Brass hoop","War paint","Split horn","Silver iris","Twin tusks","Red wrap","Crest"]
const PATHS=["Spines","Pinions","Tendrils"]
const INK="181424"
const BONE="e3cfad"
const GOLD="c58c4c"
var mandible:Node3D
var feelers:=[]
var torso:Node3D
var head:Node3D
var limbs:=[]
var wings:=[]
var tails:=[]
var tint:ShaderMaterial
var modulate:=Color.WHITE:
	set(value):
		if modulate!=value:
			modulate=value
			tint.set_shader_parameter("dye",Vector3(value.r,value.g,value.b))
var kind:int
var time:=0.
var stride:=0.
var pace:=0.
var air:=false
var height:=0.
var last:Vector2
var coat:String
var mid:String
var dark:String
var trim:String
var size_y:float
var mask:int
var side:int
var rng:=RandomNumberGenerator.new()

# Only immutable appearance inputs are saved. No shared world RNG is consumed.
static func identity(data:Dictionary,zone:int,token:int,guardian:=false)->Dictionary:
	if not data.has("look"):
		var species:int=data.get("skin",-1)
		if species<0:species=9+zone
		if guardian:species=14+zone
		if data.get("role","") and not guardian:species=[zone,9+zone,5+token%4][token%3]
		data.look={"kind":species,"seed":token,"path":-1,"stage":0}
	var look:Dictionary=data.look
	if data.get("stage",0)>look.stage:
		grow(look,look.seed%3,data.stage-look.stage)
	return look

static func grow(look:Dictionary,branch:int,amount:=1):
	if look.path<0:look.path=branch
	look.stage=mini(4,look.stage+amount)

static func describe(data:Dictionary)->String:
	if not data.has("look"):return ""
	var l:Dictionary=data.look
	return NAMES[l.kind]+" · "+MARKS[l.seed%8]+(" · "+PATHS[l.path]+" "+str(l.stage) if l.stage else "")

func piece(k:RefCounted,parent:Node3D,at:=Vector3.ZERO)->MeshInstance3D:
	var m=k.finish(parent,"",at)
	m.material_override=tint
	return m

func build(l:Dictionary,role:="",ally:=false,sigil:=-1):
	kind=l.kind
	rng.seed=l.seed
	time=rng.randf_range(0,6)
	mask=l.seed%8
	side=1 if l.seed%16<8 else -1
	tint=Kit.surface().duplicate()
	var base:=Color(COATS[kind])
	coat=Color.from_hsv(fposmod(base.h+rng.randf_range(-.043,.043),1),base.s*.85,clampf(.87*base.v*rng.randf_range(.83,1.12),0,1)).to_html(false)
	dark=Color(coat).lerp(Color(INK),.53).to_html(false)
	mid=Color(coat).lerp(Color("c7ac9a"),.31).to_html(false)
	trim=TRIM[kind]
	if kind==21:
		trim="62edff"
		coat="322530"
		dark="1f1d2a"
		mid="84462f"
	air=kind in [0,2,4]
	var rig:=Node3D.new()
	add_child(rig)
	var frame:int=(l.seed/31)%4
	build_name=["Lean","Heavy","Tall","Compact"][frame]
	frame_scale=rng.randf_range(.88,1.13)
	var unit:float=(.069 if kind>=19 else .076)*frame_scale
	size_y=unit*[1.,1.,1.14,.86][frame]
	rig.scale=Vector3(unit*[.86,1.18,.98,1.06][frame],size_y,unit*[.94,1.15,1.,.9][frame])
	if kind>=19:
		plan=Plan.new()
		plan.variance=rng.randf_range(.72,1.31)
		plan.build(self,rig,role,ally)
	else:classic(rig,role,ally)
	# Give grounded creatures longer silhouettes without changing combat radii.
	if kind==21:
		rig.scale*=Vector3(1.16,1.13,1.12)
	elif kind in [1,8,11,16]:
		rig.scale.z*=1.14
		head.scale*=.9
	elif not air and kind not in [3,5,10,22,24]:
		rig.scale.y*=1.11
		head.scale*=.83
	decorate(l)
	if role in ["Hunter","Guard","Overlord"]:preload("res://scripts/standard.gd").dress(self,l,role,sigil if sigil>=0 else l.seed%4)
	if plan:plan.step(self,0.,Vector2.ZERO,0.,0.)

func classic(rig:Node3D,role:String,ally:bool):
	var quad:=kind in [1,5,8,10,11]
	var bulk:=kind in [9,14,15,16,17]
	height=12 if air else 6 if quad else 7 if kind==3 else 10
	var w:=12 if bulk else 9 if quad else 7
	var depth:=13 if quad else 6
	var k:=Form.new()
	k.oval(Vector3.ZERO,Vector3(w*.57,4.42,depth*.59),coat)
	k.oval(Vector3(0,1,0),Vector3(w*.61,3.17,depth*.55),mid if quad else coat)
	k.oval(Vector3(0,-2.51,0),Vector3(w*.47,1.62,depth*.46),dark)
	for j in rng.randi_range(2,5):
		k.box(rng.randf_range(-w*.36,w*.36),3.55,rng.randf_range(-depth*.35,depth*.35),1.6,.25,1.5,mid if j%2 else dark)
	if kind in [6,7,13,18]:
		k.box(0,-3,0,9,3,7,dark)
		k.box(0,-1,0,8,1.6,6.6,"704136")
		k.box(0,-1,3.5,2,2,.6,GOLD)
		k.box(0,0,-4,10,12,1.3,"a82e41" if kind!=6 else dark,0,.18)
	if kind==5:
		for s in [-1,1]:
			k.box(s*2.7,3,0,5.1,3,12,coat,s*-.23)
			k.box(s*2.7,4.59,0,1,.4,8,GOLD,s*-.23)
		k.box(0,4,0,.7,1.5,12,INK)
	if kind in [8,11,16]:
		for j in 5:k.box(0,4,-j*2+4 if quad else -j*.9,3,4-j*.45,2,dark if kind==8 else BONE,0,-.45)
	if kind==10:
		for j in 4:k.box(0,3,j*3-5,10,2.4,2.6,dark if j%2 else mid)
	if kind==4:
		for j in 4:k.box(0,-4-j*1.4,-j,6-j,2,5-j,trim if j==3 else coat)
	if bulk:
		k.box(0,0,3.3,4,4,1,dark,.785)
		k.box(0,0,4,2.7,2.7,1,trim,.785)
	if role or ally:
		k.box(0,2,0,w+1.5,2,depth+1,"259e91" if ally else "ab263f")
		k.box(0,2,depth*.5+1,2.5,2.5,1,GOLD,.785)
	mantle(k)
	torso=piece(k,rig,Vector3.UP*height)
	var top:=3 if quad or air else 5
	head=face(Vector3(0,top,7 if quad else 3 if air else 1.6),role)
	for s in [-1,1]:
		if not air:
			for j in (3 if kind in [5,10] else 2 if quad else 1):
				var leg:=Form.new()
				var length:=height-2
				leg.sweep([Vector3.ZERO,Vector3(0,-length*.45,-.59),Vector3(0,-length+.85,.25)],[1.84,1.52,1.28],dark)
				leg.oval(Vector3(0,-length+1,.65),Vector3(2.08,1.28,2.33),coat)
				for x in [-1,0,1]:
					leg.bone(Vector3(x,-length+.94,2.16),Vector3(x*1.28,-length+.14,3.59-abs(x)*.42),.54,.04,BONE)
				var foot:=piece(leg,torso,Vector3(s*(w*.5 if quad else w*.29),-2,(j-1)*4 if kind in [5,10] else -4+j*8 if quad else 0))
				limbs.append([foot,s*(-1 if j%2 else 1),false])
		if not quad and kind not in [0,2,4]:arm(s,w,bulk,role)
		if kind in [0,2]:wing(s,0)
	if quad and kind!=5:tail()
	anatomy(rng.seed)

func decorate(l:Dictionary):
	for s in [-1,1]:
		if l.stage and l.path==1:wing(s,l.stage)
		if l.stage and l.path==2:
			for j in ceili(l.stage*.5):tendril(s,j,l.stage)
	if l.stage and l.path==0:
		var spines:=Form.new()
		for j in l.stage:
			for s in [-1,1]:
				var x:float=s*(4.7+j*1.35)
				spines.box(x,7,-2-j,2.3,9+j,2,dark,-s*.41)
				spines.box(x+s*2.15,12+j*.8,-2-j,1.85,4+j,1.55,trim,-s*.41)
		piece(spines,torso)
	if l.has("scar"):scar(l.scar)
	var shade:=Art.shadow(self)
	shade.position.y=.035
	shade.scale*=frame_scale
	if kind in [20,22,23]:shade.scale.z*=1.75

func face(at:Vector3,role:String)->Node3D:
	var k:=Form.new()
	var skull:=kind in [4,13,18]
	var fur:=BONE if skull else coat
	k.oval(Vector3.ZERO,Vector3(5.02,4.37,4.01),fur)
	k.box(0,-2.6,1,7,2.5,6,dark if skull else mid)
	k.oval(Vector3(0,3,0),Vector3(4.23,1.58,3.35),mid if not skull else BONE)
	if kind in [1,8,11,16]:
		k.oval(Vector3(0,-1.66,4.4),Vector3(2.82,1.69,2.24),mid)
		k.oval(Vector3(0,-1.1,6.5),Vector3(1.78,.91,.57),INK)
		for s in [-1,1]:
			k.box(s,-.95,7,.65,.6,.3,dark)
			if kind!=11 or mask==5:k.box(s*3,-1,5.6,1.2,5 if mask==5 else 3,1,BONE,-s*.28)
			if kind==11:
				k.box(s*4,-1,2,2.4,5,4,BONE,-s*.47)
				k.box(s*4,4.4,-1,2,2,2,INK,-s*.48)
	if kind==2:k.sweep([Vector3(0,-.7,3.31),Vector3(0,-.96,5.11),Vector3(0,-2.43,6.69)],[1.56,1.48,.08],GOLD,7,.73)
	if kind==3:
		k.spindle(0,0,[[2.31,4.16,.85],[3.61,7.94],[4.34,8.13]],"ffdfa3",16)
		k.spindle(0,0,[[4,8.22,.86],[5.61,7.72],[7.49,5.86],[8.86,3.3],[9.21,.31]],coat,16)
		for j in 7:
			var x:=rng.randf_range(-5,5)
			var z:=rng.randf_range(-4,4)
			k.oval(Vector3(x,9.05-.051*(x*x+z*z),z),Vector3(1.24,.52,1.1),BONE)
	if kind in [6,7]:
		k.spindle(0,0,[[1.98,5.33,.88],[3.69,5.74]],dark)
		k.sweep([Vector3(0,3,0),Vector3(.32,5.3,-.5),Vector3(1.64,7.4,-1.52),Vector3(4.54,8.05,-2.65)],[5.3,4.43,2.51,.06],coat,10,.87)
		if kind==7:k.spindle(0,0,[[2.61,7.63,.81],[3.3,7.87],[3.69,5.84]],INK)
	if kind in [13,14,15,18]:
		k.spindle(0,0,[[1.95,5.49,.88],[4,5.26],[5,3.4]],dark)
		k.box(0,2,4,10,1,1,GOLD)
		k.box(0,0,4,1,5,1,GOLD)
		for s in [-1,1]:k.box(s*4,0,1,2,7,7,coat)
	if kind==17:
		for s in [-1,1]:
			for j in 3:k.box(s*(5+j*2),5+j,-2,5,4,5,mid if j%2 else coat,-s*.67)
	if kind in [12,17]:
		for j in 5:k.box(j*1.7-3.4,-3,3.5,1.8,rng.randf_range(4,8),2,dark if j%2 else coat)
	if kind==5:
		k.box(0,5,3,1.7,7,2,GOLD,0,-.42)
		for s in [-1,1]:k.box(s*1.25,8,2,1.4,3,2,GOLD,-s*.55)
	if kind==1:
		for s in [-1,1]:
			for j in 4:k.box(s*(5.5+.8*sin(j)),j*2-2,-1,4,3,2,trim if j%2 else coat,s*j*.3)
	if kind==15:
		for j in 3:k.box(0,4+j,0,13-j*2,1.6,9-j,GOLD if j!=1 else dark)
	if kind==16:
		for s in [-1,1]:k.box(s*4,-3,4,1.8,7,2,BONE,-s*.18)
	if kind==14:k.box(0,6,0,4,4,3,trim,.785)
	for s in [-1,1]:
		if kind in [0,8,11]:
			k.sweep([Vector3(3.14*s,2,-1),Vector3(4.63*s,4,-.77),Vector3(6*s,7.56,-1.58)],[1.8,1.77,.06],dark,7,.74)
			k.bone(Vector3(4.29*s,3.41,.31),Vector3(5.7*s,6.81,-.98),.93,.02,trim)
		if kind in [1,2,4]:
			for j in 3:k.box(s*(5+j*.5),1+j,-j*1.8,2,2,5,trim if j==2 else mid,-s*.4,-.6)
		if kind in [9,10,12,14,15,16,17] or mask==3:
			var forked:bool=mask==3 and s==side
			var root:=Vector3(s*3.34,2,-1)
			var bend:=Vector3(s*5.88,4.81,-1.75)
			k.sweep([root,Vector3(s*5.23,3.36,-1.43),bend],[1.68,1.58,1.17],dark)
			k.bone(bend+Vector3.DOWN*.59,bend,1.36,1.32,mid)
			var horn:=trim if kind in [9,14] else BONE
			k.sweep([bend,Vector3(s*6.18,6.32,-1.22),Vector3(s*5.56,8.85,.2)],[1.18,.94,.04],horn)
			if forked or kind in [12,17]:k.bone(bend,Vector3(s*8.47,7.32,-1.38),1.06,.03,trim if not forked else BONE)
		k.oval(Vector3(s*2.27,.13,3.59),Vector3(1.77,1.59,.77),INK)
		k.oval(Vector3(s*2.19,.16,4.16),Vector3(1.12,.68,.42),"eef8ff" if mask==4 and side==s else trim)
		if mask!=4 or side!=s:
			k.oval(Vector3(s*2,.14,4.52),Vector3(.29 if kind in [1,5,8,10,11] else .48,.71,.2),INK)
			k.oval(Vector3(s*2-.26,.6,4.71),Vector3.ONE*.17,"fffaca",Basis.IDENTITY,5)
		k.sweep([Vector3(s*.39,.25,4.44),Vector3(s*2.31,1.,4.59),Vector3(s*4.7,2.22,2.86)],[.31,.58,.04],INK,6)
		if kind in [0,3,4,5,9,10,12,14,17]:
			k.bone(Vector3(s*.26,-1.94,4.13),Vector3(s*2.73,-1.46,4.06),.21,.32,INK)
			k.bone(Vector3(s*.91,-1.86,4.26),Vector3(s*.79,-2.64,4.37),.32,.015,BONE)
		if mask==5 or kind==0:k.bone(Vector3(s*2,-1.48,4.21),Vector3(s*1.49,-4.18,4.84),.72,.03,BONE)
		if mask==2:
			for j in 2:k.box(s*(2+j*1.3),-1.8,4.1,.68,2,.45,trim,-s*.3)
	match mask:
		0,4:
			for j in (2 if mask==0 else 1):k.box(side*(2+j),.35,4.39,.71,5.5,.32,trim,side*.37)
		1:
			for s in [-1,1]:
				k.box(side*5.6+s*.88,-1,4.2,.54,2.4,1,GOLD)
				k.box(side*5.6,-1+s,4.2,2,.55,1,GOLD)
		6:k.box(0,2.25,0,10,1.5,9,"c4373e")
		7:
			for j in 4:k.box(0,4,-j*1.7+2,2,5-j*.75,1.8,trim,0,-.32)
	if role=="Overlord" or kind==18:
		var y:=10 if kind==3 else 5
		k.spindle(0,0,[[y-.81,5.23,.9],[y+.66,5.66]],GOLD)
		for j in 10:
			var a:=TAU*j/10.
			var p:=Vector3(5.11*sin(a),y,4.62*cos(a))
			k.sweep([p,p+Vector3.UP,p+Vector3(sin(a),4 if j%2==0 else 2.51,cos(a))],[1.68,1.18,.02],GOLD,5)
		for s in [-1,1]:
			k.bone(Vector3(s*4.52,y,1),Vector3(s*7.12,y+4.75,-.81),1.04,.03,INK)
			k.bone(Vector3(s*3.34,y,3.4),Vector3(s*2.98,y+2.67,3.84),.82,.01,"963345")
		k.box(0,y,4.8,1.8,1.8,.5,"ff394d",.785)
	elif role:
		k.box(0,2,4.7,1.7,1.7,.6,"b9edff" if role=="Guard" else "ff542b",.785)
	silhouette(k)
	return piece(k,torso,at)

func arm(s:int,w:int,bulk:bool,role:String):
	var k:=Form.new()
	var width:=4.8 if bulk else 3.
	k.loft(Vector3.ZERO,[[-5.4,1.1,1.3],[-3,width*.49,width*.47],[-1,width*.61,width*.54],[.5,width*.51,width*.52]],coat)
	k.bone(Vector3(0,-3,.28),Vector3(0,-5.41,1),width*.55,width*.58,dark)
	for j in 3:k.oval(Vector3((j-1)*width*.31,-5.66,1.81),Vector3(width*.19,1.16,1.24),mid)
	k.oval(Vector3(0,.3,0),Vector3(width*.77,2.38,width*.69),mid if not role else GOLD)
	for j in 2:k.spindle(0,.62,[[-4.28+j*.76,width*.61],[-3.91+j*.76,width*.63]],GOLD if role or kind in [13,18] else mid)
	if bulk or kind==12:
		for j in 3:k.bone(Vector3(j-1,-4.7,2.4),Vector3((j-1)*1.27,-7.58,3.54),.59,.04,BONE)
		k.box(0,2,0,2,5,2,trim,-s*.5)
	if s==1:
		match kind:
			6:
				for sign_y in [-1,1]:k.box(0,-4+sign_y*3,4,1.1,7,1,"ba7940",0,-sign_y*.55)
				k.box(0,-4,2.25,.24,12,.24,BONE)
			7,12,17:
				k.box(0,-2,4,1.1,15,1.1,"5a362e")
				k.box(0,6,4,3,3,3,trim,.785)
			13,18:
				k.box(0,-2,4,5,1,1,GOLD)
				k.box(0,3,4,2.5,9,1,"b6c6df")
				k.box(0,3,4.6,.7,8,.3,trim)
	elif kind in [13,15,18]:
		k.box(0,-3,4,6,9,1.8,GOLD)
		k.box(0,-3,5,5,8,1,dark)
		k.box(0,-3,5.7,3,3,1,trim,.785)
	var joint:=piece(k,torso,Vector3(s*(w*.5+1.5),2,0))
	limbs.append([joint,-s,true])

func wing(s:int,stage:int):
	var k:=Form.new()
	var n:=4+stage
	for j in n:
		var x:=s*(j*2+1)
		var y:=j*(.66+stage*.14)
		var tip:=Vector3(x+s*(.84+j*.43),y-.66,-8.3-j*.45+1.62*(j%2))
		var elbow:=Vector3(x+s*.21,y,.14)
		k.sweep([elbow,elbow.lerp(tip,.49)+Vector3.UP*.47,tip],[1.21,1.54,.07],coat if not stage else dark,6,.32)
		k.bone(elbow,tip,.46,.02,trim if kind==2 or stage else mid)
		k.bone(elbow-Vector3(s*1.3,.43,0),elbow+Vector3(s*1.3,.43,0),.91,.72,mid if not stage else trim)
	wings.append([piece(k,torso,Vector3(s*3,2+stage,-3 if stage else 2)),s])

func tendril(s:int,j:int,stage:int):
	var parent:=torso
	for i in 3+stage:
		var k:=Form.new()
		k.box(0,1,0,1.7,2.6,1.7,trim if i==2+stage else dark if i%2 else mid)
		parent=piece(k,parent,Vector3(s*(5+j*2),4,-2) if not i else Vector3.UP*2)
		tails.append([parent,s,i,j])

func tail():
	var k:=Form.new()
	for j in 5:
		k.box(0,j*.9,-j*1.6,3 if kind==11 else 1.8,2.3,2.5,BONE if j==4 else coat,0,.4)
	if kind==10:
		k.box(0,6,-6,3,4,3,dark)
		k.box(0,8,-4,1.5,1.5,5,trim,0,-.35)
	tails.append([piece(k,torso,Vector3(0,1,-6)),0,0,0])

func animate(dt:float,at:Vector2,direction:Vector2,wind:=0.,rest:=0.,flash:=0.):
	var velocity:=(at-last)/maxf(dt,.001)
	if velocity.length()>10.:velocity=Vector2.ZERO
	var speed:=velocity.length()
	position=Vector3(at.x,0,at.y)
	last=at
	if not visible:return
	time+=dt
	pace=move_toward(pace,clampf(speed/.74,0,1),dt*8)
	stride=fposmod(stride+minf(5.,speed)*dt*TAU/maxf(.36,size_y*scale.y*13.),TAU)
	if direction.length_squared()>.001:
		rotation.y=lerp_angle(rotation.y,atan2(direction.x,direction.y),1-exp(-dt*(9 if kind in [19,20,22,23] else 14)))
	# Peak extension coincides with the melee damage tick at wind == 0.
	var drive:=1.-smoothstep(0.,.135,wind) if wind>0. else smoothstep(.69,.99,rest)
	var strike:=drive if rest<=1.05 else 0.
	var charge:=(1.-smoothstep(.29,.57,wind))*(1.-drive) if wind>0. else 0.
	var bite:=kind in [1,5,8,10,11,19,21,22]
	var caster:=kind in [3,4,6,7,12,17,23]
	var twist:float=side*(.52*charge-.43*strike) if not bite else 0.
	torso.position.y=height+(.26*sin(time*3)+absf(sin(stride))*.83*pace if not air else 1.4*sin(time*5))-charge
	torso.position.z=(5.5 if bite else 3.7)*strike-2.1*charge
	torso.rotation.x=(.39 if not caster else .18)*strike-.34*charge-flash*2
	torso.rotation.y=twist+side*flash*1.9
	torso.scale=Vector3(1.,1.+.024*sin(time*3.4)*(1.-pace),1.)
	if flag:
		flag.rotation.x=-.16-pace*.23+.095*sin(time*5.)
		flag.rotation.z=side*(.19+.044*sin(time*3.))
	torso.position.y-=hurt_pose*(.8+.46*sin(stride))
	torso.rotation.x+=hurt_pose*.18
	if air:torso.position.y+=3.1*charge-3.2*strike
	if mandible:mandible.rotation.x=.08+.06*sin(time*3)+charge*.65+strike*.26
	for f in feelers:f.rotation.x=.23*sin(time*5+f.position.x)
	head.rotation.y=.13*sin(time*2)*(1-pace)
	head.rotation.x=.055*sin(time*3)-.42*charge+(.61 if bite else .14)*strike
	if plan:plan.step(self,dt,velocity,charge,strike)
	if caster:torso.position.y+=charge*2.7
	if kind==19:head.rotation.x+=.68*charge
	if kind in [22,23]:torso.rotation.z+=side*(.42*charge-.25*strike)
	if kind in [20,21]:torso.position.y+=charge*2.5
	var travel:=velocity.rotated(rotation.y).normalized()
	for pair in limbs:
		if pair[2]:
			pair[0].rotation.x=sin(stride)*pace*.48*pair[1]-charge*(2.54 if caster or pair[1]==side else .95)-strike*1.61
			pair[0].rotation.z=pair[1]*(.83*charge-.22*strike)
		else:
			var phi:=stride+(PI if pair[1]<0 else 0.)
			var lift:=maxf(0,sin(phi))*pace
			pair[0].position.y=-2.+lift*1.2
			pair[0].rotation.x=-cos(phi)*pace*.49*travel.y
			pair[0].rotation.z=cos(phi)*pace*.49*travel.x
	for pair in wings:pair[0].rotation.z=pair[1]*(sin(time*(12 if air else 5))*.67+.92*charge-.6*strike)
	for pair in tails:
		if pair[1] and strike>0:pair[0].rotation.x=strike*.46
		else:pair[0].rotation.x=0.
		if not pair[1]:pair[0].rotation.y=.36*sin(time*5)
		else:pair[0].rotation.z=pair[1]*(-1.12-pair[3]*.49 if pair[2]==0 else .23+.22*sin(time*3+pair[2]+pair[3]*2))

func trophy(item:Dictionary):
	var kit:=Kit.new()
	kit.equip(item)
	var gear:=kit.finish(torso)
	gear.scale=Vector3.ONE*.78
	gear.position=Vector3(-7,0,1)
	gear.rotation.z=.61

var display:=false
func _process(dt:float):
	if display:
		animate(dt,Vector2.ZERO,Vector2.ZERO)
		rotation.y+=dt*.61

# Per-stage effects are shared by wild, promoted and bound forms.
static func defense(l:Dictionary,damage:int)->int:
	return maxi(1,roundi(damage*(1.-.06*l.stage))) if l.path==0 else damage

static func pursuit(l:Dictionary)->float:
	return 1.+.09*l.stage if l.path==1 else 1.

static func extension(l:Dictionary)->float:
	return .27*l.stage if l.path==2 else 0.

static func ability(l:Dictionary)->String:
	if not l.stage:return ""
	return ["Spine armor   •   %d%% less damage"%(6*l.stage),"Wing rush   •   %d%% faster pursuit"%(9*l.stage),"Tendril lash   •   +%.2f melee reach"%extension(l)][l.path]

const SCARS=["Clouded eye","Splinted jaw"]
static func wound(e:Dictionary,roll:float)->bool:
	if not (e.id or e.guardian) or e.hp<=0 or e.hp>e.max*.30:return false
	if e.get("checked_wound",false) or e.look.has("scar"):return false
	e.checked_wound=true
	if roll>=.05:return false
	e.look.scar=0 if roll<.025 else 1
	return true

func scar(index:int):
	var k:=Form.new()
	var s:=-side
	if index==0:
		k.box(s*2.27,.43,4.46,2.36,1.56,.45,"dbebff")
		for j in [-1,1]:k.box(s*(2.4+.44*j),.46+j*1.86,4.6,.67,2.25,.48,"952c3e",-.28*s)
	else:
		var z:=7.4 if kind in [1,8,11,16] else 4.5
		k.box(0,-2.65,z,7,1.68,.8,"492e35")
		for j in [-1,0,1]:k.box(j*2.46,-2.6,z+.48,1.35,2,.5,"dbb16d",j*.22)
		for j in [-1,1]:k.box(j*3.65,-2.29,z*.5,1.12,1.27,z,"6a4443")
	piece(k,head)

func anatomy(token:int):
	var k:=Form.new()
	var large:=1.+.11*((token/16)%4)
	match kind:
		5,10:
			# Separate jointed feelers above the mandibles.
			for s in [-1,1]:
				var feeler:=Form.new()
				feeler.box(s,2,1,.56,5.1,.6,INK,-s*.45,.38)
				feeler.box(2*s,4.15,2,1.15,1.15,1.15,trim)
				var tip:=piece(feeler,head,Vector3(3*s,2,2))
				tip.scale.y=large
				feelers.append(tip)
				k.box(s*3,-2,5,1.6,1.5,4,dark)
				k.box(s*2.2,-2,7,2.5,1,1.5,BONE)
		0,1,2,8,11,16:
			var jaw:=Form.new()
			var long_face:=kind in [1,8,11,16]
			jaw.box(0,-.5,1.5,4.6,1.3,3.3,dark)
			jaw.box(0,.16,1.5,3.8,.36,2.7,"b44b5b")
			for s in [-1,1]:jaw.box(s*1.85,.38,2.85,.62,1.38,.64,BONE)
			mandible=piece(jaw,head,Vector3(0,-3.1,3.5 if long_face else 1.1))
			for s in [-1,1]:
				for j in 3:k.box(s*(4.35+j*.41),-j*.78,-1-j*.84,2*large,2.5,3.8,mid if j%2 else dark,-s*.44,-.48)
		3,12,17:
			for j in 3:
				var x:=side*(3+j*1.3)
				k.box(x,3+j,-3,1,4+j,1,BONE,-side*.34)
				k.box(x+side,5+j*1.5,-3,3,1.8,3,trim if j%2 else mid)
		4,6,7,13,18:
			for s in [-1,1]:
				k.box(s*5,.25,0,2.1,3.4,2.25,dark,-s*.7)
				k.box(s*6,1.6,0,1.3,2.6*large,1.5,trim,-s*.6)
		_:
			for s in [-1,1]:
				k.box(s*4.45,-1.6,2,2,4*large,3,dark,s*.32)
				k.box(s*4.45,-1.6,3.6,1.2,3*large,.56,trim,s*.32)
	piece(k,head)

# Bake the secondary forms into the existing animated surfaces. Keep the
# creature's RNG sequence intact so scars and mutations match older saves.
func silhouette(k:Form):
	for s in [-1,1]:
		var length:=1.12 if s==side and mask!=3 else .92
		match kind:
			0,2:
				for j in 4:
					var p:=Vector3(s*(2.6+j*.43),2.43-j*.75,-.68)
					k.sweep([p,p+Vector3(s*1.72,1.28,-1),p+Vector3(s*(3.71-j*.44),length*(5.1-j*.71),-3.66)],[1.21,1.05,.02],mid if j%2 else dark,6,.58)
					k.bone(p+Vector3(0,0,.88),p+Vector3(s*2.88,3.11-j*.51,-1.93),.34,.02,trim)
			1,8,11,16,19:
				# Tufted cheek ruffs and swept ear cartilage.
				for j in 5:
					var p:=Vector3(s*(2.52+.28*j),-1.82+.49*j,2.53-.37*j)
					k.sweep([p,p+Vector3(s*1.87,-.37,-.62),p+Vector3(s*(2.26+j*.37),-3.25+j*.47,-2.18)],[1.19,1.52,.04],BONE if kind in [11,16] and j%2 else mid if j%2 else dark,6,.74)
				if kind in [8,11]:
					var p:=Vector3(s*3.21,2.22,-.61)
					k.sweep([p,p+Vector3(s*1.12,2,-.38),p+Vector3(s*2.64,5.13*length,-1.17)],[1.83,1.53,.08],dark,6,.58)
					k.bone(p+Vector3(s*.91,1,.92),p+Vector3(s*2.38,4.61,-.61),.86,.03,mid)
				if kind in [8,19]:
					k.sweep([Vector3(s*1.85,-2.21,4.31),Vector3(3.66*s,-2.27,5.43),Vector3(4.19*s,.15,5.92)],[.91,.67,.02],BONE)
			3:
				for j in 9:
					var a:float=s*(j+.5)*PI/9
					k.bone(Vector3(4*sin(a),2.28,3.6*cos(a)),Vector3(7.86*sin(a),3.63,6.79*cos(a)),.43,.16,"c78451")
				for j in 3:
					var p:=Vector3(s*(4.1+j*.34),-1+j*.68,1.)
					k.bone(p,p+Vector3(.41*s,1.42,.3),.22,.18,BONE)
					k.oval(p+Vector3(.41*s,1.42,.3),Vector3(.91,.58,.91),coat)
			4,6,7,13,14,15,18,20,23:
				# Temple lames and beaded hood trim.
				var metal:=kind in [13,14,15,18,20]
				for j in 3:
					var p:=Vector3(s*(4.14+j*.24),1.64-j*.46,1.88-j*.95)
					k.sweep([p,p+Vector3(s*.63,-2.1,.77),p+Vector3(s*(.71+j*.33),-5.63*length,-.48)],[.96,1.13,.07],GOLD if j==1 else dark if metal else coat,6,.56)
				for j in 4:
					var p:=Vector3(s*(.78+j*1.13),2.52+.13*j,4.18-.17*j*j)
					k.oval(p,Vector3.ONE*(.34 if j%2 else .43),GOLD if j%2 else trim,Basis.IDENTITY,5)
				if kind==4 or metal:
					for j in 3:k.bone(Vector3(s*(.41+j*.74),-1.91,4.02),Vector3(s*(.47+j*.79),-3.92+.34*j,3.47),.39,.17,BONE)
			5,10,21,24:
				for j in 3:
					var p:=Vector3(s*(2.91+j*.46),-.89-j*.48,2.26-j*.72)
					k.sweep([p,p+Vector3(s*1.31,-1.48,1.1),p+Vector3(s*.44,-2.66,3.89-j*.43)],[.91,.72,.035],BONE if j==0 else dark)
					k.oval(p+Vector3(s*.81,-.77,.84),Vector3.ONE*.43,trim)
			9,12,17:
				for j in 3:
					var p:=Vector3(s*(3.32+j),3.12+j*.51,-1.6)
					var tip:=p+Vector3(s*(1.51+j*.92),(5.37-j*.93)*length,-3.56+j*.41)
					k.bone(p,tip,1.51 if kind==9 else .84,.07,trim if kind==9 else dark,5)
					if kind!=9:
						k.bone(p.lerp(tip,.53),tip+Vector3(s*1.8,-1,.4),.57,.05,mid)
						k.oval(tip,Vector3(.83,1.62,.45),trim,Basis(Vector3.BACK,-s*.71),5)
			22:
				for j in 4:
					var p:=Vector3(s*(2.6+j*.48),2.32-j*.71,.2)
					k.sweep([p,p+Vector3(s*1.53,.33,-.66),p+Vector3(s*2.61,2.22-j*.76,-2.84)],[1.19,.91,.02],mid if j%2 else dark,5)

func mantle(k:Form):
	for s in [-1,1]:
		match kind:
			0,2,4:
				for j in 4:
					var p:=Vector3(s*(.48+j*.81),2.66-j*.49,2.74-j*.26)
					k.sweep([p,p+Vector3(.32*s,-2.51,.86),p+Vector3(.1*s,-6.34+j*.73,.06)],[.86,1.03,.045],trim if j==0 else mid if j%2 else dark,5,.47)
			1,8,11,16,19:
				for j in 5:
					var p:=Vector3(s*(2.9+.39*j),3.41-j*.84,2.1-j*.73)
					k.sweep([p,p+Vector3(1.31*s,.52,-1.21),p+Vector3(s*2.41,1.-j*.61,-4.54)],[1.63,1.73,.04],mid if j%2 else dark,6)
				if kind==19:
					k.sweep([Vector3(s*6.46,3.91,2),Vector3(s*3.41,1.79,4.93),Vector3(.31*s,-1.72,4.11)],[.76,.88,.57],"583632",6,.57)
					k.oval(Vector3(3.41*s,1.84,5.46),Vector3.ONE*.48,GOLD)
			5,10,21,24:
				for j in 4:
					var p:=Vector3(0,5.1,-5+j*2.7) if kind!=24 else Vector3(0,4.13,-10+j*2.14)
					if kind==21:p.y+=1.2
					var x:=3.21 if kind==24 else 5.28
					k.sweep([p,p+Vector3(s*x*.72,-.49,-.75),p+Vector3(s*x,-2.76,-1.66)],[.28,.61,.11],GOLD if j%2 else mid,6)
			3,12,17:
				for j in 4:
					var p:=Vector3(s*(.67+j*.86),2.87,2.84-j*.11)
					k.sweep([p,p+Vector3(s*1.24,-2,.94),p+Vector3(s*.73,-6.46+j*.64,-.32)],[1.01,1.32,.02],mid if j%2 else dark,6,.48)
			22,23:
				for j in 4:
					var p:=Vector3(s*(1.74+j*.37),1.83-j*.7,1.33)
					k.sweep([p,p+Vector3(.8*s,.18,.34),p+Vector3(1.58*s,-1.61,-.92)],[.81,.9,.02],GOLD if j==1 else mid)
			_:
				var origin:=Vector3(0,5.72,4.02) if kind==20 else Vector3.ZERO
				var wide:=kind in [9,14,15]
				for j in 3:
					var p:=origin+Vector3(s*.34,-2.84+j*1.1,4.21 if wide else 3.71)
					k.sweep([p,p+Vector3(s*(3.81 if wide else 2.16),.67,-.44),p+Vector3(s*(6.27 if wide else 3.94),1.94,-2.14)],[.27,.76,.16],GOLD if j==2 else mid if j else dark,6,.65)
