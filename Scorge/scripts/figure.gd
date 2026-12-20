extends Node3D
const Kit=preload("res://scripts/gear.gd")
const CLOTH=["a33845","28745f","62439b","b83c42","27886c","3366ae"]
const HAIR=["592e25","302435","eac77e","9b4a26","d5dee2","242033"]
const SKIN=["eca370","7daa58","f4c69b","ad6449","7d463d","f1c393"]
const NPC=["914039","294582","608448","d58234","214052","79428d","943655","437375","482c7c"]
const DARK="241d2d"
const LINEN="f9dfad"
const BRASS="df9846"
var base:Node3D
var hip:Node3D
var spine:Node3D
var head:Node3D
var cape:Node3D
var arms:=[]
var hands:=[]
var legs:=[]
var knees:=[]
var weapon:Node3D
var eyes:Node3D
var label_anchor:Node3D
var mode:=0
var role:=-1
var time:=0.0
var phase:=0.0
var stride:=0.0
var attack:=0.0
var duration:=.3
var heavy:=false
var combo:=0
var drink:=0.0
var stumble:=0.0
var last_key:=""
var rings:=[]
var equipped_names:=[]
var cords:=[]
var arrow:Node3D
var style:=""
var preview:=false

func joint(parent:Node,point:=Vector3.ZERO)->Node3D:
	var bone:=Node3D.new()
	parent.add_child(bone)
	bone.position=point
	return bone

func dress(d:Dictionary,npc:=-1):
	var fingerprint:=str([d.job,d.kind,d.get("tint",0),d.get("hair",0),d.get("tone",0),d.get("cut",0),d.get("hide",false),npc])
	for item in d.gear:fingerprint+=str([item.name,item.title,item.rank,item.elem,item.unique])
	if last_key==fingerprint:return
	last_key=fingerprint
	if is_instance_valid(base):
		remove_child(base)
		base.queue_free()
	for a in [arms,hands,legs,knees,rings,equipped_names]:a.clear()
	mode=d.job
	role=npc
	time=0.0 if npc<0 else npc*.73
	var species:int=d.kind
	var cloth:String=NPC[npc%9] if npc>=0 else CLOTH[mode if not d.get("tint",0) else 2+d.tint]
	var skin:String=SKIN[species if not d.get("tone",0) else 2+d.tone]
	var hair:String=HAIR[d.get("hair",species)]
	var cut:int=d.get("cut",species)
	var wear:={}
	var bands:=[]
	for it in d.gear:
		if it.slot==4:bands.append(it)
		elif not it.slot or not d.get("hide",false):wear[it.slot]=it
	base=joint(self)
	base.scale=Vector3(1.1 if species==1 else .96,1.04 if species==2 else 1.,1.)*.074
	hip=joint(base,Vector3(0,7.8,0))
	spine=joint(hip,Vector3(0,3.75,0))
	cape=joint(spine,Vector3(0,2.9,-2.8))
	head=joint(spine,Vector3(0,7.7,0))
	if not label_anchor:label_anchor=joint(self,Vector3.UP*2.12)
	var k:=Kit.new()
	k.box(0,-.5,0,8,7.4,5,cloth)
	k.box(0,-1.03,2.56,1.1,5,.47,BRASS)
	k.box(0,-2.63,0,8.67,1.47,5.47,"4e3030")
	k.box(0,-2.62,2.85,2.45,1.63,.51,BRASS)
	k.box(0,-2.62,3.18,1.22,.72,.2,DARK)
	for s in [-1,1]:
		k.box(3.4*s,-4,0,2.2,2.3,5,cloth)
		k.box(3.4*s,-5,0,2.25,.56,5.1,BRASS)
	k.finish(spine)
	k=Kit.new()
	k.box(0,-3.5,0,8,7,1.3,cloth)
	k.box(0,-8,-.25,9,3,1.16,cloth)
	k.box(0,-9.44,-.25,9,.61,1.22,BRASS)
	k.box(0,-5,-.76,3,3,.43,BRASS,.785)
	k.box(0,-5,-1,1.77,1.77,.33,cloth,.785)
	k.finish(cape)
	k=Kit.new()
	k.box(0,0,0,9.4,8.1,8.1,skin)
	k.box(0,-3.86,0,7.5,1.17,7,skin)
	k.box(0,-1.47,4.13,1.38,1.2,.74,Color(skin).darkened(.17).to_html(false))
	k.box(0,-2.77,4.17,2,.35,.34,"8e4237")
	for s in [-1,1]:
		k.box(s*4.86,-.45,0,1.22,2.28,2.17,skin)
		k.box(s*2.23,.78,4.2,2.52,.71,.5,DARK,.17*s)
		if species==2:k.box(s*5.69,.35,-.36,3.39,1.35,1.7,skin,.49*s)
		if species==1:k.box(s*2,-2.38,4.46,.72,1.71,.65,LINEN,.23*s)
	k.finish(head)
	k=Kit.new()
	for s in [-1,1]:
		k.box(s*2.14,0,4.21,1.69,1.91,.5,DARK)
		k.box(s*2.14-.29,.48,4.56,.56,.61,.21,LINEN)
	eyes=k.finish(head,"eyes",Vector3(0,-.51,0))
	k=Kit.new()
	k.box(0,0,0,9.46,1.54,6.21,cloth)
	k.box(0,-.79,3.2,4.71,.82,1,cloth)
	k.finish(spine,"scarf"+cloth,Vector3(0,3.21,.14))
	if not wear.has(1):
		k=Kit.new()
		var shine:=Color(hair).lightened(.18).to_html(false)
		k.box(0,3.87,0,10.4,2.86,9.33,hair)
		k.box(0,1.47,-3.65,10,6.62,2.09,hair)
		for s in [-1,1]:
			k.box(s*4.62,2,1.25,1.47,4.2,5.8,hair)
		for i in 5:
			var high:float=[1.5,.4,1.07,1.75,.75][(i+cut)%5]
			k.box(-4+i*2,3.36,4.28,2.08,2.2+high,1.5,hair)
			k.box(-4+i*2,5.1,-.41,2.03,high,7.13,shine if i%3==0 else hair)
		if cut==1:
			k.box(0,6.22,-.65,3.37,2.6,7.2,hair)
			k.box(0,7.76,-1,2.34,1,5.8,shine)
		elif cut==2:
			k.box(0,-.68,-4.7,8.43,9.25,2.26,hair)
			k.box(0,-5.2,-5.2,5.5,2,1.91,hair)
		k.finish(head)
	if npc>=0:profession(npc,cloth)
	for s in [-1,1]:
		var leg:=joint(hip,Vector3(s*2.16,0,0))
		var knee:=joint(leg,Vector3(0,-4,0))
		legs.append(leg)
		knees.append(knee)
		k=Kit.new()
		k.box(0,-1.91,0,3.64,4.62,3.9,"383148")
		k.finish(leg,"pants")
		k=Kit.new()
		k.box(0,-1.85,0,3.52,3.6,3.97,"63362a")
		k.box(0,-2.45,.58,3.75,1.88,5.22,"773f2b")
		k.box(0,-3.43,.58,3.81,.71,5.28,DARK)
		k.box(0,-.64,0,3.72,.59,4.27,BRASS)
		k.finish(knee,"boots")
		var arm:=joint(spine,Vector3(5.04*s,2,0))
		var hand:=joint(arm,Vector3(0,-5.15,.94))
		arms.append(arm)
		hands.append(hand)
		k=Kit.new()
		k.box(0,-1,0,2.83,4.66,4.28,cloth)
		k.box(0,-2.91,0,2.99,.73,4.38,BRASS)
		k.box(0,-3.93,.35,2.4,1.66,3.27,"503138")
		if wear.has(2):
			k.box(.4*s,.21,0,3.9,3.2,5.86,Kit.IRON)
			k.box(.4*s,.98,0,3.97,1.6,6,Kit.PALE)
			k.box(.4*s,-1.23,0,4.06,.75,6.1,BRASS)
		k.finish(arm)
		k=Kit.new()
		k.box(0,0,0,2.7,2.57,3,skin)
		k.box(0,.99,.1,2.91,.72,3.19,"442a30")
		k.finish(hand,"grip"+skin)
	weapon=joint(hands[0],Vector3(0,0,1.75))
	arrow=null
	cords.clear()
	attack=0.
	style=""
	if npc>=0:
		k=Kit.new()
		match npc%9:
			0:
				k.box(0,1,0,1,8,1,"733e2a")
				k.box(0,5,0,4.6,2.6,2.8,Kit.IRON)
			2:
				k.box(0,0,0,1,15,1,"b67342")
				for i in [-1,0,1]:k.box(i*1.55,8,0,.6,4,1,Kit.PALE)
				k.box(0,6,0,4,.65,1,Kit.IRON)
			5,1:
				k.box(0,1,0,4.4,5.8,1.5,"6e2743")
				k.box(0,1,.35,4,5.4,1.6,LINEN)
				k.box(0,1,1.32,4.4,.85,.3,BRASS)
			8:k.equip({"name":"Ash staff"})
			_:
				k.box(0,0,0,2.9,3.1,2.9,"f2c079")
				k.box(0,1.8,0,3.5,.54,3.5,BRASS)
				k.box(0,-1.8,0,3.5,.54,3.5,BRASS)
		k.finish(weapon)
	for slot in wear:
		var it:Dictionary=wear[slot]
		equipped_names.append(it.name)
		var targets:Array=[[weapon],[head],[spine],knees][slot]
		if slot==0:style=it.name
		for target in targets:
			k=Kit.new()
			k.equip(it,true)
			var part:=k.finish(target)
			if not slot and style in ["Yew bow","Crossbow"]:bow_parts(part,it)
	for i in bands.size():
		k=Kit.new()
		k.equip(bands[i])
		var ring:=k.finish(hands[i%2],"",Vector3(0,.18-(i>>1)*.83,.05))
		ring.rotation.x=PI*.5
		ring.scale=Vector3.ONE*.59
		rings.append(ring)
		equipped_names.append(bands[i].name)
	animate(0,Vector2.ZERO,Vector2.DOWN)

func profession(i:int,cloth:String):
	var k:=Kit.new()
	match i%9:
		0:
			k.box(0,-3.36,3.83,7,3.6,2.11,"623228")
			k.box(0,-5.45,3.65,4.5,2.18,1.8,"733d2b")
			for s in [-1,1]:k.box(2.4*s,2.87,4.63,3,2,1.4,BRASS)
		1:
			k.box(0,4.46,0,11,1.41,10,BRASS)
			for s in [-1,0,1]:k.box(s*4.12,5.78,4.25,1.41,2.61,1.3,LINEN)
		2,3:
			k.box(0,4.34,0,15,1,13,LINEN if i%9==2 else cloth)
			k.box(0,6,0,8,3,8,BRASS if i%9==2 else "76362d")
		4:
			k.box(0,4.59,0,12,1.18,11,DARK)
			k.box(0,6.51,0,9.31,4.7,8.37,DARK)
			k.box(0,5.63,0,9.5,.93,8.48,BRASS)
		5,8:
			k.box(0,4.4,0,14,1.19,12,cloth)
			for j in 4:k.box(-.67*j,5.63+j*1.51,0,9-j*2,1.72,8-j*2,cloth)
			k.box(0,4.75,5.86,2.22,2.22,1.06,"67e3ed",.785)
		6:
			k.box(0,4.5,0,11,1.4,10,LINEN)
			k.box(0,6.49,0,10.4,3.1,9.46,"f8eee5")
		7:
			k.box(0,3.12,0,11,2,10.26,cloth)
			k.box(0,3.12,5,2,2,1.6,BRASS)
	k.finish(head)
	if i%9 in [0,3,6,7]:
		k=Kit.new()
		k.box(0,-1,2.91,6,7,.68,LINEN if i%9==6 else "713d2c")
		k.box(0,-.82,3.31,4.19,1.64,.42,BRASS)
		k.finish(spine)

func strike(strong:bool,step:int):
	heavy=strong
	combo=step
	duration=(.405 if strong else .348) if style in ["Crossbow","Greatsword","Sun totem"] else .36 if strong else .255
	attack=duration

func animate(dt:float,velocity:Vector2,facing:Vector2,charge:=0.0,dash:=0.0):
	time+=dt
	attack=maxf(0,attack-dt)
	drink=maxf(0,drink-dt)
	stumble=maxf(0,stumble-dt)
	var speed:=velocity.length()
	stride=move_toward(stride,minf(1,speed*.4),dt*11)
	phase+=speed*dt*3.55
	if facing.length_squared()>.001:
		var angle:=atan2(facing.x,facing.y)
		rotation.y=lerp_angle(rotation.y,angle,1.0-exp(-dt*(29 if attack or charge else 16)))
	var wave:=sin(phase)*stride
	var breath:=sin(time*2.7)
	var prep:=minf(1,charge*3)
	var swing:=sin(PI*attack/duration)
	spine.position.z=0.
	var local:=velocity.rotated(rotation.y).normalized()
	var roll:=sin(PI*clampf(dash/.22,0,1))
	hip.position.y=7.84+absf(wave)*.69-roll*3.4
	hip.rotation.x=.09*stride+.78*roll-.28*stumble
	spine.position.y=3.73+breath*.14
	spine.rotation.y=wave*.14+(.35*swing-.21*prep)*(-1 if combo==1 else 1)
	spine.rotation.x=.16*swing-.1*prep
	head.rotation=Vector3(-.14-.03*breath,-.58*spine.rotation.y,.027*wave)
	eyes.scale.y=.05 if fmod(time,4.3)>4.16 else 1.0
	cape.rotation.x=.17+.44*stride+.065*sin(time*4)+.08*wave
	for i in 2:
		var step:=wave*(1 if i else -1)
		legs[i].rotation.x=-step*local.y*.62-.18*stride-.7*roll
		legs[i].rotation.z=step*local.x*.54
		knees[i].rotation.x=maxf(0,.67*cos(phase+PI*i)*stride)+.11*stride+.78*roll
		arms[i].rotation=Vector3(-.21+step*local.y*.54,0,(-1 if not i else 1)*.16)
	# The swing starts on release. Set the grip in torso space, then solve
	# the wrist against the moving shoulder so a raised bow still aims ahead.
	var hand:Node3D=arms[0]
	var progress:=1.-attack/duration
	var release:=1.-smoothstep(.0,.38,progress)
	var recover:=1.-smoothstep(.43,1.,progress)
	var impact:=sin(PI*smoothstep(0.,.78,progress))
	var force:=1. if not heavy else 1.28
	var load_pose:=maxf(prep,release*(1. if heavy else .54))
	var side:float=-1. if combo==1 else 1.
	var pose:=Vector3(.48,0,.46)
	hand.rotation=Vector3(-.35+wave*.18,0,-.33)
	match style:
		"Shortsword":
			var thrust:=combo==2 and not heavy
			var cut:=(smoothstep(0.,.56,progress)*2.-1.)*recover if attack else 0.
			spine.rotation.y+=side*cut*.43
			hand.rotation.x-=1.26*impact+.41*load_pose
			hand.rotation.z+=.46*impact-.32*load_pose
			pose.x+=1.03*impact-.75*load_pose
			pose.y=side*cut*1.15 if not thrust else .21*impact
			pose.z+=.58*load_pose-.33*impact
			if thrust:spine.position.z=1.34*impact
		"Greatsword":
			var chop:=heavy or combo==2
			var cut:=smoothstep(.04,.64,progress)*recover
			hand.rotation.x-=1.62*load_pose+1.16*impact
			hand.rotation.z+=.74*maxf(load_pose,impact)
			spine.rotation.x+=.23*impact-.08*load_pose
			pose.x+=1.23*impact-1.03*load_pose
			pose.z=.81-.78*maxf(impact,load_pose)
			if not chop:pose.y=side*(1.07*cut-load_pose*1.93)
			arms[1].rotation=Vector3(-.55-1.32*maxf(load_pose,impact),0,-.94*maxf(load_pose,impact))
		"Yew bow":
			var brace:=maxf(prep,recover)
			spine.rotation.y=wave*.12+.27*brace
			hand.rotation.x=-.48-1.09*brace
			hand.rotation.z=-.32+.49*brace
			arms[1].rotation=Vector3(-.32-.88*brace+.63*impact,0,-1.05*brace+.46*impact)
			pose=Vector3(-.21*impact,-.68*(1-brace)-.27*brace,.43*(1-brace)+.13*brace)
			draw_string(load_pose,progress)
		"Crossbow":
			var kick:=sin(PI*clampf(progress*3.,0.,1.))*force
			var reset:=sin(PI*smoothstep(.24,1.,progress))
			hand.rotation=Vector3(-1.21-.36*prep+.22*kick+.48*reset,0,.35)
			arms[1].rotation=Vector3(-1.37+.87*reset,0,-.66)
			spine.rotation.x-=.18*kick
			spine.rotation.y*=.22
			pose=Vector3(.25*(1.-prep-recover)-.21*kick+.51*reset,-.17*(1.-prep-recover)+.27*reset,.28*(1.-prep-recover)+.45*reset)
			draw_string(1.-reset,progress)
		"Ash staff":
			hand.rotation.z-=.18*load_pose
			hand.rotation.x-=.71*load_pose+1.17*impact
			hand.rotation.z-=.49*load_pose-.54*impact
			pose=Vector3(-.17-.22*load_pose+1.41*impact,.28*impact,.47+.33*load_pose-.39*impact)
			arms[1].rotation.x-=1.43*maxf(prep,impact)
			spine.rotation.x+=.23*impact
		"Sun totem":
			var lift:=maxf(load_pose,impact*.78)
			hand.rotation.x-=1.8*lift
			hand.rotation.z+=.69*lift
			arms[1].rotation=Vector3(-.3-1.36*lift,0,-.78*lift)
			spine.rotation.y=wave*.1
			pose=Vector3(-.14*prep+.66*impact,0,.36*(1-lift)+TAU*smoothstep(.02,.91,progress))
	if role<0:weapon.basis=hand.basis.inverse()*Basis.from_euler(pose)
	if drink>0:arms[1].rotation=Vector3(-2.25,0,-.47)*sin(drink/.62*PI)
	if role>=0:
		arms[0].rotation.x-=maxf(0,sin(time*1.35)-.74)*7.2
		head.rotation.y+=sin(time*1.15)*.28
		weapon.rotation.x=-arms[0].rotation.x
		if role==0:
			var hammer:=.5+.5*sin(4.7*time)
			arms[0].rotation.x=-1.12-.91*hammer
			weapon.rotation.x=-arms[0].rotation.x+1.61*(1-hammer)
		if role in [1,5]:
			arms[0].rotation.x=-1.19
			weapon.rotation.x=.89

func _process(dt:float):
	if preview:animate(dt,Vector2.ZERO,Vector2.ZERO)

func bow_parts(root:Node3D,it:Dictionary):
	var k:=Kit.new()
	k.missile(style,Kit.gem(it))
	arrow=k.finish(root)
	for s in [-1,1]:
		k=Kit.new()
		k.box(0,0,0,.21,1,.21,LINEN)
		cords.append(k.finish(root))

func draw_string(pull:float,progress:float):
	if not arrow:return
	var cross:=style=="Crossbow"
	var center:=Vector3(0,.4 if cross else 0.,(.9 if cross else -1.9)-pull*4.2)
	for j in 2:
		var tip:=Vector3(7.6*(j*2-1),.4,.9) if cross else Vector3(0,9.6*(j*2-1),-1.9)
		var line:Node3D=cords[j]
		line.position=(tip+center)*.5
		line.basis=Basis(Quaternion(Vector3.UP,center.direction_to(tip))).scaled_local(Vector3(1,tip.distance_to(center),1))
	arrow.visible=attack<=0 or progress>.79
	arrow.position.z=center.z+2.7
