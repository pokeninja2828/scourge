extends Node3D
const Kit=preload("res://scripts/gear.gd")
const Form=preload("res://scripts/form.gd")
const Portrait=preload("res://scripts/portrait.gd")
var leg_length:=1.
var leg_width:=1.
var chest_width:=1.
var chest_height:=1.
var gait_scale:=1.
var step_dir:=Vector2.DOWN
var shoes:=[]
var sparks:CPUParticles3D
const CLOTH=["902437","1e6156","563779","b83c42","27886c","3366ae"]
const HAIR=["592e25","302435","eac77e","9b4a26","d5dee2","242033"]
const SKIN=["eca370","7daa58","f4c69b","ad6449","7d463d","f1c393"]
const NPC=["914039","294582","608448","d58234","214052","79428d","943655","437375","482c7c"]
const DARK="241d2d"
const LINEN="f9dfad"
const BRASS="c58e4b"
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
var alternate:=false
var forms:={}
func thrust()->bool:
	return alternate and combo==0 and style in ["Shortsword","Greatsword"]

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
	var fingerprint:=str([d.get("torso",0),d.get("legs",0),d.get("head",0),d.job,d.kind,d.get("tint",0),d.get("hair",0),d.get("tone",0),d.get("cut",0),d.get("hide",false),npc])
	for item in d.gear:fingerprint+=str([item.name,item.title,item.rank,item.elem,item.unique])
	if last_key==fingerprint:return
	last_key=fingerprint
	if is_instance_valid(sparks):sparks.queue_free()
	sparks=null
	if is_instance_valid(base):
		remove_child(base)
		base.queue_free()
	for a in [arms,hands,legs,knees,shoes,rings,equipped_names]:a.clear()
	mode=d.job
	role=npc
	time=0.0 if npc<0 else npc*.73
	var species:int=d.kind
	var cloth:String="286660" if npc==99 else NPC[npc%9] if npc>=0 else CLOTH[mode if not d.get("tint",0) else 2+d.tint]
	var skin:String=SKIN[species if not d.get("tone",0) else 2+d.tone]
	var hair:String=HAIR[d.get("hair",species)]
	var cut:int=d.get("cut",species)
	var body:int=d.get("torso",0)
	var lower:int=d.get("legs",0)
	chest_width=[1.,1.17,.91][species]*[1.,.86,1.19,1.12][body]
	chest_height=1.15*[1.,1.03,1.05][species]*[1.,1.06,1.11,.88][body]
	leg_length=1.56*[1.,.92,1.1][species]*[1.,1.19,.97,.82][lower]
	leg_width=.89*[1.,1.1,.92][species]*[1.,.9,1.18,1.04][lower]
	var wear:={}
	var bands:=[]
	for it in d.gear:
		if it.slot==4:bands.append(it)
		elif it.slot>=5 or not it.slot or not d.get("hide",false):wear[it.slot]=it
	base=joint(self)
	base.scale=Vector3(.063,.083,.067)
	hip=joint(base,Vector3(0,7.8,0))
	spine=joint(hip,Vector3(0,3.75,0))
	cape=joint(spine,Vector3(0,2.9,-2.8))
	head=joint(spine,Vector3(0,3.89*chest_height+3.87,.52 if species==1 else 0.))
	head.scale=Vector3.ONE*.59
	head.position.y-=1.01
	if not label_anchor:label_anchor=joint(self)
	label_anchor.position.y=.54*leg_length+chest_height*.72+.91
	var k=Form.new()
	k.loft(Vector3.ZERO,[[-4.18,0,0],[-3.94,4.21,2.8],[-1.7,3.32,2.44],[1.64,4.81,2.84],[2.93,4.1,2.35],[3.92,1.62,1.44]],cloth,10)
	k.oval(Vector3(0,3.58,0),Vector3(1.93,1.88,1.83),skin)
	k.box(0,-1.03,2.56,1.1,5,.47,BRASS)
	k.spindle(0,0,[[-3.42,4.39,.695],[-1.94,4.01]],"4e3030")
	for s in [-1,1]:
		k.bone(Vector3(0,1,3),Vector3(3*s,3.4,1.88),.21,.34,BRASS)
		k.oval(Vector3(1.91*s,-2.59,2.69),Vector3.ONE*.26,BRASS)
	k.box(0,-2.62,2.85,2.45,1.63,.51,BRASS)
	k.box(0,-2.62,3.18,1.22,.72,.2,DARK)
	for s in [-1,1]:
		k.box(3.4*s,-4,0,2.2,2.3,5,cloth)
		k.box(3.4*s,-5,0,2.25,.56,5.1,BRASS)
	# Worn leather baldric with a brass clasp.
	k.sweep([Vector3(-3.48,2.77,1.78),Vector3(-1.97,1.72,2.81),Vector3(.11,.16,2.94),Vector3(2.78,-2.46,2.12)],[.64,.71,.68,.52],"512e2a",6,.37)
	k.box(-1.61,1.49,3.14,1.48,1.6,.23,BRASS,.78)
	k.box(-1.61,1.49,3.29,.78,.87,.2,DARK,.78)
	for s in [-1,1]:
		k.box(s*3.13,-2.72,2.,1.92,2.12,1.47,"542f28")
		k.box(s*3.13,-2.26,2.74,1.93,.77,.24,"885133")
		k.box(s*3.13,-2.51,2.94,.37,.39,.19,BRASS)
	k.finish(spine).scale=Vector3(chest_width,chest_height,1.)
	k=Form.new()
	k.spindle(0,0,[[-9.69,5.27,.16],[-6,4.68],[-2,4.13],[0,3.64]],cloth)
	k.spindle(0,0,[[-9.73,5.31,.17],[-9.14,5.28]],BRASS)
	for s in [-1,1]:k.sweep([Vector3(s*1.4,0,-.23),Vector3(s*2.4,-5,-.5),Vector3(s*3.75,-9.1,-.54)],[.27,.45,.3],cloth)
	k.box(0,-5,-.76,3,3,.43,BRASS,.785)
	k.box(0,-5,-1,1.77,1.77,.33,cloth,.785)
	for i in range(-2,3):
		k.sweep([Vector3(i*1.89,-8.9,0),Vector3(i*2.,-9.82,0),Vector3(i*2.28,-10.63-abs(i%2)*1.48,-.37)],[1.09,1.04,.025],cloth,5,.48)
	k.finish(cape).scale.y=1.37
	eyes=Portrait.face(head,species,d.get("head",0),skin,hair,cut,wear.has(1))
	k=Form.new()
	k.oval(Vector3.ZERO,Vector3(5.,1.1,3.25),cloth)
	k.oval(Vector3(0,-.59,2.86),Vector3(2.48,.59,.63),cloth)
	if npc<0:
		match mode:
			0:
				# A riveted half mantle over the free shoulder.
				for j in 3:
					k.spindle(3.79+j*.61,0,[[-1.62-j*.44,1.61,1.54],[-.63-j*.44,1.86],[.26-j*.44,.86]],"5c4650" if j%2 else "443947",9)
					k.oval(Vector3(3.91+j*.61,-.84-j*.44,2.86),Vector3.ONE*.23,BRASS)
			1:
				# Three real fletchings on a back-mounted quiver.
				k.sweep([Vector3(2,-6,-3.41),Vector3(5,.31,-3.55)],[1.11,1.46],"55342e",9)
				for j in 3:
					var a:=Vector3(4.24+j*.71,0,-3.64)
					var p:=a+Vector3(1.22+.43*j,3.8-j*.41,0)
					k.bone(a,p,.13,.13,"b48752")
					k.bone(p-Vector3(.61,.99,0),p,.41,.11,"e8d09a")
			2:
				for s in [-1,1]:
					k.sweep([Vector3(s*2.86,-.21,-1.3),Vector3(s*4.16,.88,-2),Vector3(s*5.73,2.4,-2.56)],[1.63,1.12,.02],cloth,6)
				k.box(0,-.42,3.48,1.61,1.61,.5,BRASS,.785)
				k.box(0,-.42,3.81,1.04,1.04,.27,"74e6e9",.785)
	k.finish(spine,"scarf17"+str([cloth,mode,npc<0]),Vector3(0,3.13*chest_height,.14)).scale.x=chest_width
	if npc>=0:profession(npc,cloth)
	for s in [-1,1]:
		var leg:=joint(hip,Vector3(s*2.48*leg_width,0,0))
		var knee:=joint(leg,Vector3(0,-4*leg_length,0))
		var boot:=joint(knee,Vector3(0,-2.46*leg_length,0))
		legs.append(leg)
		knees.append(knee)
		shoes.append(boot)
		k=Form.new()
		k.bone(Vector3.ZERO,Vector3.DOWN*4.35*leg_length,2.08*leg_width,1.41*leg_width,"383148")
		k.finish(leg)
		k=Form.new()
		k.bone(Vector3.UP*.6,Vector3.DOWN*2.75*leg_length,1.62*leg_width,1.32*leg_width,"63362a")
		k.bone(Vector3.DOWN*.13,Vector3.DOWN*.71,1.84*leg_width,1.83*leg_width,BRASS)
		k.finish(knee)
		k=Form.new()
		k.oval(Vector3(0,0,.59),Vector3(1.89,1.36,2.79),"773f2b")
		k.spindle(0,.56,[[-1.26,1.83,1.51],[-1.06,2.01],[-.48,2]],DARK)
		k.finish(boot,"boot9").scale.x=leg_width
		var arm:=joint(spine,Vector3(4.82*s*chest_width,1.98*chest_height,0))
		var hand:=joint(arm,Vector3(0,-5.15,.94))
		arms.append(arm)
		hands.append(hand)
		k=Form.new()
		k.oval(Vector3(0,-1,0),Vector3(1.95,2.63,2.22),cloth)
		k.bone(Vector3(0,-1,0),Vector3(0,-4.62,.84),1.67,1.32,cloth)
		k.box(0,-2.91,0,2.99,.73,4.38,BRASS)
		k.box(0,-3.93,.35,2.4,1.66,3.27,"503138")
		if wear.has(2):
			k.spindle(.27*s,0,[[-1.47,2.1,1.36],[-.48,2.44],[.71,2.26],[1.72,1.18]],Kit.IRON)
			k.spindle(.27*s,0,[[.08,2.51,1.36],[1.28,2.08],[1.87,1.12]],Kit.PALE)
			k.spindle(.27*s,0,[[-1.57,2.29,1.36],[-1.02,2.49]],BRASS)
			k.box(.27*s,-.4,3.27,.92,.92,.41,BRASS,.785)
			for j in 3:
				k.spindle(.48*s,.13,[[-2.37+j*.61,2.26+j*.23,1.36],[-1.89+j*.61,2.18+j*.23]],Kit.IRON if j%2 else Kit.PALE)
				k.box(2.42*s,-1.97+j*.63,1.78,.42,.38,.41,BRASS)
			k.spindle(0,.71,[[-4.49,1.59,1.2],[-3.31,1.84]],Kit.IRON)
			k.spindle(0,.71,[[-4.57,1.64,1.2],[-4.21,1.72]],BRASS)
		k.finish(arm)
		k=Form.new()
		k.oval(Vector3.ZERO,Vector3(1.51,1.53,1.69),skin)
		k.oval(Vector3(-s*1.12,.23,.68),Vector3(.65,.67,.84),skin)
		k.box(0,.99,.1,2.91,.72,3.19,"442a30")
		k.finish(hand,"grip9"+skin+str(s))
	weapon=joint(hands[0],Vector3(0,0,1.75))
	if trail:
		trail.queue_free()
		trail=null
	arrow=null
	cords.clear()
	attack=0.
	style=""
	if npc>=0:
		k=Kit.new()
		match -1 if npc==99 else npc%9:
			-1:
				k.spindle(0,0,[[-2.7,.61],[2.7,.61]],LINEN)
				k.spindle(0,0,[[-.57,.69],[.57,.69]],"a93235")
				k.box(0,0,.73,.7,.7,.18,BRASS,.785)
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
		if slot>=5:
			k=Kit.new()
			k.equip(it)
			var mount:Node3D=head if slot==5 else spine
			var height:float=[3.86,2.42*chest_height,-2.82*chest_height][slot-5]
			var ornament=k.finish(mount,"",Vector3.UP*height)
			if slot!=5:ornament.scale.x=chest_width
			continue
		var targets:Array=[[weapon],[head],[spine],knees][slot]
		if slot==0:style=it.name
		for target in targets:
			k=Form.new() if slot in [1,2,3] else Kit.new()
			k.equip(it,true)
			var part:MeshInstance3D=k.finish(target)
			if slot==2:part.scale=Vector3(chest_width,chest_height,1.)
			if slot==3:part.scale=Vector3(leg_width,leg_length,1.)
			if not slot and style in ["Shortsword","Greatsword"]:
				trail=preload("res://scripts/blade_trail.gd").new()
				add_child(trail)
				trail.tint=Color(Kit.gem(it)) if it.elem else Color("ffda86")
				trail.life=.14 if style=="Greatsword" else .105
			if not slot and style in ["Yew bow","Crossbow"]:bow_parts(part,it)
	if wear.has(3):
		for i in 2:
			k=Form.new()
			for j in 3:
				k.spindle(0,0,[[-3.31+j*.77,2.29,1.14],[-2.73+j*.77,2.12]],Kit.IRON)
				k.spindle(0,0,[[-3.4+j*.77,2.3,1.14],[-3.22+j*.77,2.3]],BRASS)
			k.finish(legs[i]).scale=Vector3(leg_width,leg_length,1.)
	for i in bands.size():
		if bands[i].name in Kit.R.RELICS:
			equipped_names.append(bands[i].name)
			wear_relic(bands[i].name)
			continue
		k=Kit.new()
		k.equip(bands[i])
		var ring:MeshInstance3D=k.finish(hands[i%2],"",Vector3(0,.18-(i>>1)*.83,.05))
		ring.rotation.x=PI*.5
		ring.scale=Vector3.ONE*.59
		rings.append(ring)
		equipped_names.append(bands[i].name)
	animate(0,Vector2.ZERO,Vector2.DOWN)

func profession(i:int,cloth:String):
	var k:=Form.new()
	if i==99:
		k.spindle(0,0,[[3.2,5.82,.9],[3.65,7.21],[4.11,6.76],[4.54,5.32],[6.54,4.85],[7.33,2.68]],cloth,16)
		k.spindle(0,0,[[4.26,5.66,.92],[5.3,5.32]],"613433",16)
		k.box(3.96,4.94,3.46,1.78,1.78,.86,BRASS,.785)
		for j in 9:
			var p:=Vector3(4.2+j*.49,5.19+j*.97-j*j*.036,2.88-j*.37)
			var w:=.42+1.56*sin(PI*j/9.)
			k.bone(p-Vector3(.48,.83,-.32),p,.22,.12,BRASS)
			k.bone(p,p+Vector3(-w,w*.77,.05),.65,.02,"f89437" if j<5 else "ffda74",5)
			k.bone(p,p+Vector3(w,.12,0),.59,.02,"cc452c" if j<5 else "ffa543",5)
		k.finish(head)
		k=Form.new()
		k.box(3.1,-2.26,2.8,4.7,4.43,2.43,"79462b")
		k.box(3.1,-1.46,4.07,4.86,2.25,.29,"ad6540")
		k.box(3.1,-2.39,4.36,1.26,1.26,.32,BRASS,.785)
		k.finish(spine)
		return
	match i%9:
		0:
			for j in range(-3,4):
				k.sweep([Vector3(j,-1.95,3.25),Vector3(j,-3.41,4.22),Vector3(j*.73,-6.85+abs(j)*.94,4.37)],[.77,.99,.07],"733d2b" if j%2 else "623228",7)
			for s in [-1,1]:
				k.oval(Vector3(2.31*s,2.81,3.91),Vector3(1.87,1.62,1.18),BRASS)
				k.oval(Vector3(2.31*s,2.81,4.61),Vector3(1.39,1.16,.68),"305671")
				k.box(2.31*s-.31,3.17,5.28,.72,.35,.22,LINEN,.56)
		1:
			k.spindle(0,0,[[3.81,5.7,.91],[5.22,5.86]],BRASS)
			for s in [-1,0,1]:k.box(s*4.12,5.78,4.25,1.41,2.61,1.3,LINEN)
		2,3:
			k.spindle(0,0,[[3.98,7.68,.91],[4.55,7.8],[5.41,4.63]],LINEN if i%9==2 else cloth,16)
			k.spindle(0,0,[[5,4.76],[6.61,4.13],[7.63,2.57]],BRASS if i%9==2 else "76362d")
		4:
			k.spindle(0,0,[[4,6.22,.91],[4.8,6.34],[5,4.79],[7,4.58],[9,5.32]],DARK)
			k.spindle(0,0,[[5,4.89,.92],[6,4.83]],BRASS)
		5,8:
			k.spindle(0,0,[[3.71,6.68,.91],[4.15,7.58],[4.57,7.51],[5.21,4.94]],cloth,16)
			k.sweep([Vector3(0,4.4,0),Vector3(-.37,6.5,0),Vector3(-1.3,9.14,0),Vector3(-3.1,10.68,0),Vector3(-5.84,10.21,0)],[5.33,4.12,2.73,1.36,.08],cloth,12)
			k.spindle(-.24,0,[[5.11,5.01],[5.99,4.59]],BRASS)
			k.box(0,4.75,5.86,2.22,2.22,1.06,"67e3ed",.785)
		6:
			k.spindle(0,0,[[3.8,5.55,.92],[5.28,5.49]],LINEN)
			k.spindle(0,0,[[5,5.4,.92],[6.7,6.25],[8.19,4.38],[8.52,2.76]],"f8eee5")
		7:
			k.spindle(0,0,[[2.1,5.74,.91],[4.15,5.48]],cloth)
			k.box(0,3.12,5,2,2,1.6,BRASS)
	k.finish(head)
	if i%9 in [0,3,6,7]:
		k=Form.new()
		k.box(0,-1,2.91,6,7,.68,LINEN if i%9==6 else "713d2c")
		k.box(0,-.82,3.31,4.19,1.64,.42,BRASS)
		k.finish(spine)

func strike(strong:bool,step:int,held:=0.):
	heavy=strong
	combo=step
	if step==0:
		alternate=forms.get(style,false)
		forms[style]=not alternate
	duration=(.405 if strong else .348) if style in ["Crossbow","Greatsword","Sun totem"] else .36 if strong else .255
	match style:
		"Shortsword":duration=(.77 if step==2 else .49)+(.07 if strong else 0.)
		"Greatsword":duration=(.82 if step==2 else .61)+(.09 if strong else 0.)
		"Crossbow":duration=.56 if step==2 else .43
		"Yew bow":duration=.32
	windup=clampf(held/.32,0.,1.)
	released_draw=clampf(held/DRAW_TIME,0.,1.)
	attack=duration

func animate(dt:float,velocity:Vector2,facing:Vector2,charge:=0.0,dash:=0.0):
	time+=dt
	attack=maxf(0,attack-dt)
	drink=maxf(0,drink-dt)
	stumble=maxf(0,stumble-dt)
	var speed:=velocity.length()
	if sparks:sparks.emitting=speed>.3 and not preview
	stride=move_toward(stride,clampf(speed/.95,0.,1.),dt*8.)
	gait_scale=lerpf(gait_scale,1.+.23*smoothstep(2.,4.8,speed),1.-exp(-dt*10.))
	phase=fposmod(phase+minf(speed,7.1 if sparks else 5.)*dt*TAU/(1.12*leg_length*gait_scale),TAU)
	if facing.length_squared()>.001:
		var angle:=atan2(facing.x,facing.y)
		rotation.y=lerp_angle(rotation.y,angle,1.0-exp(-dt*(29 if attack or charge else 16)))
	var wave:=sin(phase)*stride
	var breath:=sin(time*2.7)
	var prep:=minf(1,charge*3)
	var swing:=sin(PI*attack/duration)
	hip.rotation.y=0.
	hip.position.z=0.
	cape.rotation.z=.08*sin(time*2.1)+.13*wave
	spine.rotation.z=0.
	for palm in hands:palm.position=Vector3(0,-5.15,.94)
	spine.position.z=0.
	if speed>.01:
		step_dir=step_dir.lerp(velocity.rotated(rotation.y).normalized(),1.-exp(-dt*24.))
	var local:=step_dir
	var running:=smoothstep(3.25,4.7,speed) if dash<=0 else 0.
	var roll:=sin(PI*clampf(dash/.4,0,1))
	hip.position.y=6.46*leg_length+1.28-(.21+.19*cos(phase*2))*stride+roll*1.4+running*.44*absf(wave)
	hip.rotation.x=.09*stride-TAU*dash/.4+.22*running-.28*stumble
	spine.position.y=3.73*chest_height+breath*.14
	spine.rotation.y=wave*.14+(.35*swing-.21*prep)*(-1 if combo==1 else 1)
	spine.rotation.x=roll*.95+.16*swing-.1*prep
	head.rotation=Vector3(-.14-.03*breath,-.58*spine.rotation.y,.027*wave)
	eyes.scale.y=.05 if fmod(time,4.3)>4.16 else 1.0
	cape.rotation.x=.17+.44*stride+.065*sin(time*4)+.08*wave
	for i in 2:
		var step:=wave*(1 if i else -1)
		# Two-link leg solve. The supporting foot travels down the track at
		# ground speed for half a stride, then lifts and swings forward.
		var u:=fposmod(phase/TAU+.5*i,1.)
		var advance:=1.-4.*u if u<.5 else -1.+2.*smoothstep(.5,1.,u)
		var lift:=pow(sin(TAU*u),2.)*stride if u>.5 else 0.
		var offset:=local*advance*3.77*leg_length*stride*gait_scale
		var drop:=maxf(1.,hip.position.y-1.28-(1.74+running)*lift)
		# Shorten the step near full extension by pushing off the toe.
		drop=minf(drop,sqrt(maxf(.01,41.72*leg_length*leg_length-offset.length_squared())))
		var flex:=acos(clampf((Vector3(offset.x,-drop,offset.y).length_squared()-22.05*leg_length*leg_length)/(19.68*leg_length*leg_length),-1.,1.))
		var bend:=atan2(2.46*sin(flex),4.+2.46*cos(flex))
		legs[i].rotation=Vector3(-atan2(offset.y,drop)-bend-.3*roll,0,atan2(offset.x,drop))
		knees[i].rotation.x=flex
		var toe:=maxf(0.,hip.position.y-1.28-(1.74+running)*lift-drop)
		legs[i].position.y=-toe
		shoes[i].basis=(legs[i].basis*knees[i].basis).inverse()*Basis(Vector3.RIGHT,lift*.28)
		arms[i].rotation=Vector3(-.21+step*local.y*.54,0,(-1 if not i else 1)*.16)
	# The swing starts on release. Set the grip in torso space, then solve
	# the wrist against the moving shoulder so a raised bow still aims ahead.
	var hand:Node3D=arms[0]
	var progress:=1.-attack/duration
	var release:=1.-smoothstep(.0,.38,progress)
	var recover:=1.-smoothstep(.43,1.,progress)
	var impact:=sin(PI*smoothstep(0.,.78,progress))
	var load_pose:=maxf(prep,release*(1. if heavy else .54))
	var pose:=Vector3(.48,0,.46)
	hand.rotation=Vector3(-.35+wave*.18,0,-.33)
	match style:
		"Shortsword","Greatsword":
			sword_pose(progress,prep if not attack else 0.,wave)
			var blade:Transform3D=base.transform*hip.transform*spine.transform*hand.transform*hands[0].transform*weapon.transform
			trail.update_edge(dt,blade,18.8 if style=="Greatsword" else 16.5,progress>=CUT_START and progress<=CUT_END)
		"Yew bow","Crossbow":
			ranged_pose(progress,charge if not attack else 0.)
		"Ash staff":
			hand.rotation.z-=.18*load_pose
			hand.rotation.x-=.71*load_pose+1.17*impact
			hand.rotation.z-=.49*load_pose-.54*impact
			pose=Vector3(-.17-.22*load_pose+1.41*impact,.28*impact,.47+.33*load_pose-.39*impact)
			arms[1].rotation.x-=1.43*maxf(prep,impact)
			spine.rotation.x+=.23*impact
			if alternate:
				spine.rotation.y-=.86*impact
				hand.rotation.z+=1.21*impact
				arms[1].rotation.z+=1.3*impact
				pose=Vector3(.48+.46*impact,-1.12*impact,.46-1.72*impact)
				hip.position.y-=impact
		"Sun totem":
			var lift:=maxf(load_pose,impact*.78)
			hand.rotation.x-=1.8*lift
			hand.rotation.z+=.69*lift
			arms[1].rotation=Vector3(-.3-1.36*lift,0,-.78*lift)
			spine.rotation.y=wave*.1
			pose=Vector3(-.14*prep+.66*impact,0,.36*(1-lift)+TAU*smoothstep(.02,.91,progress))
			if alternate:
				pose.z=.36*(1-lift)-TAU*smoothstep(.02,.91,progress)
				pose.x-=1.38*impact
				hand.rotation.z-=1.46*lift
				spine.rotation.x-=.48*impact
				arms[1].rotation.z+=1.54*lift
	if role<0 and mode==2:weapon.basis=hand.basis.inverse()*Basis.from_euler(pose)
	if role<0 and dash<=0 and drink<=0:
		var settle:float=(1.-stride)*(1.-prep)*(1.-smoothstep(0.,.18,attack/duration))
		var lean:float=[.24,-.29,.12][mode]*settle
		spine.rotation.y+=lean
		head.rotation.y-=lean
		arms[0].rotation.x+=(-.26 if mode==0 else -.12)*settle+.034*breath
		arms[1].rotation.z-=.11*settle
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

const DRAW_TIME:=.60
const QUICK_DRAW:=.16
const CUT_START:=.20
const CUT_END:=.76
var trail:MeshInstance3D
var released_draw:=0.
var windup:=0.

static func cut_phase(t:float)->float:
	return smoothstep(CUT_START,CUT_END,t)

# Place the palm at a grip target in torso space. The sleeve turns with
# the shoulder, while the hand can twist around the weapon independently.
func grip(index:int,at:Vector3,blend:float):
	var arm:Node3D=arms[index]
	var local_hand:=Vector3(0,-5.15,.94)
	var reach:=at-arm.position
	var q:=Quaternion(local_hand.normalized(),reach.normalized())
	arm.quaternion=arm.quaternion.slerp(q,blend)
	hands[index].position=local_hand*lerpf(1.,clampf(reach.length()/local_hand.length(),.74,1.38),blend)

func sword_pose(t:float,prep:float,wave:float):
	var broad:=style=="Greatsword"
	var spin:=combo==2 and not broad
	var overhead:=combo==2 and broad
	var side:=1. if combo!=1 else -1.
	var cut:=cut_phase(t)
	var active:=1.-smoothstep(.76,1.,t)
	var ready:=maxf(prep,lerpf(windup,1.,smoothstep(0.,CUT_START,t))*active)
	var follow:=sin(cut*PI)
	var pull:=1.-cut
	var bend:=ready*(.68+float(heavy)*.32)
	var yaw:float=side*(1.-2.*cut)
	var pitch:=1.23+.53*cut
	var guard:=Vector3(-3.4,1.1,5.9)
	var lean:=.32*follow-.15*pull*ready
	var turn:=yaw*.54*ready
	if thrust():
		var drive:=smoothstep(.05,.64,cut)*(1.-smoothstep(.69,1.,t))
		guard=Vector3(-3.9+2.6*drive,1.32-.5*drive,1.6+5.72*drive)
		turn=(.49-.72*drive)*ready
		yaw=-turn
		lean=(-.18+.54*drive)*ready
		pitch=1.52+.08*drive
		hip.position.z+=drive*1.45
		arms[1].rotation.z+=.83*drive
	elif spin:
		# Pivot the entire rig, leaving the camera, shadow and aim alone.
		hip.rotation.y=TAU*cut
		guard=Vector3(-5.8,1.1,5.8)
		yaw=-.72
		turn=-.31*ready
		pitch=1.45+.13*sin(cut*TAU) if not alternate else 1.91-.92*cut
		if alternate:guard.y+=4.*cut-2.
		lean=.11*follow
		arms[1].rotation.z+=.89*ready
		cape.rotation.z=.73*follow
	elif overhead:
		guard=Vector3(-1.5,6.7-8.1*cut,4.1+2.1*follow)
		yaw=0.
		pitch=lerpf(-.68,1.95,cut)
		turn=0.
		if alternate:
			yaw=.73-1.46*cut
			guard.x+=yaw*3.6
			turn=.35*yaw*ready
		lean=(-.29+.68*cut)*ready
	else:
		guard.x+=yaw*3.9
		guard.y+=(-3.8+7.6*cut if alternate else side*(1.55-3.*cut))
		if alternate:pitch=2.24-1.57*cut
		yaw*=.81
		arms[1].rotation.x-=.73*ready
		arms[1].rotation.z+=.34*follow
	hip.position.y-=bend*(.85+.6*follow)
	hip.position.z+=follow*1.04
	spine.rotation=Vector3(lean,turn+.1*wave*(1.-ready),-.11*yaw*ready)
	head.rotation.y=-turn*.78
	head.rotation.x=-.13-lean*.5
	knees[0].rotation.x+=bend*.38
	legs[0].rotation.x-=bend*.46
	legs[1].rotation.x+=follow*.38
	legs[1].rotation.z+=ready*.17
	arms[0].rotation=Vector3(-.35+wave*.18,0,-.33)
	grip(0,guard,ready)
	var idle:=Basis.from_euler(Vector3(1.66,-.64,1.08))
	var swing_basis:=Basis(Vector3.UP,yaw)*Basis(Vector3.RIGHT,pitch)*Basis(Vector3.UP,.48*side)
	var edge:=idle.slerp(swing_basis,ready)
	if broad:grip(1,guard-edge.y*2.65+Vector3(.7,0,0),ready)
	weapon.position=Vector3(0,0,1.75*(1.-ready))
	weapon.basis=arms[0].basis.inverse()*edge

func ranged_pose(t:float,charge:float):
	var cross:=style=="Crossbow"
	var draw:=clampf(charge/(.32 if cross else DRAW_TIME),0.,1.)
	var brace:=maxf(smoothstep(0.,QUICK_DRAW,charge),1.-smoothstep(.51,1.,t))
	var recoil:=smoothstep(0.,.13,t)*(1.-smoothstep(.13,.46,t))
	var settle:=sin(PI*smoothstep(.33,.88,t))
	var anchor:=Vector3(-2.75,1.65,6.1)
	var tilt:=-.04*recoil
	var string:=maxf(draw,released_draw*(1.-smoothstep(0.,.105,t)))
	var support:=Vector3(1.,1.35,2.8-4.1*string)
	var turn:=.4*brace
	if cross:
		var last:=combo==2
		var kick:=recoil*(1.4 if last else 1.)*(1.14 if heavy else 1.)
		var air:=clampf((t-.045)/.58,0.,1.) if last else 0.
		var leap:=4.*air*(1.-air)
		var land:=sin(PI*smoothstep(.62,.88,t)) if last else 0.
		hip.position.y+=3.65*leap-.97*land
		hip.position.z-=1.02*kick
		for i in 2:
			legs[i].rotation.x-=leap*(.53 if i else .23)+land*.34
			knees[i].rotation.x+=leap*.72+land*.4
		turn=.1*brace
		tilt=-.32*kick+.49*settle
		anchor=Vector3(-1.85,1.03+.39*draw+.82*kick-1.26*settle,4.7-2.25*kick)
		support=Vector3(.35,1.08-.86*settle,5.4-2.5*settle)
		spine.rotation.x=-.22*kick+.09*settle
		string=1.-smoothstep(0.,.1,t)+smoothstep(.33,.8,t)
	else:
		anchor.y+=draw*.78
		anchor.z+=draw*.74
		spine.rotation.x=-.095*draw-.05*recoil
		support+=Vector3(2.75,-.42,-.85)*recoil
		legs[1].rotation.z+=brace*.2
	if alternate:
		# Low, canted stance. Move both grips together during the draw.
		hip.position.y-=1.47*brace
		knees[0].rotation.x+=.69*brace
		legs[0].rotation.x-=.64*brace
		spine.rotation.z=-.19*brace
		anchor.y-=1.25*brace
		support.y-=1.25*brace
		turn-=.29*brace
	spine.rotation.y=turn
	head.rotation.y=-turn*.92
	arms[0].rotation=Vector3(-1.21 if cross else -.48,0,.35 if cross else -.32)
	if cross:arms[1].rotation=Vector3(-1.37,0,-.66)
	grip(0,anchor,brace)
	var idle:=Vector3(.25,-.17,.28) if cross else Vector3(0,-.68,.43)
	var pose:=idle.lerp(Vector3(tilt,-turn,.66 if alternate else 0. if cross else .08),brace)
	weapon.basis=arms[0].basis.inverse()*Basis.from_euler(pose)
	weapon.position=Vector3(0,0,1.75*(1.-brace))
	if not cross:
		var nock:=anchor+Basis.from_euler(pose)*Vector3(.85,0,-1.9-4.2*string)
		support=nock+Vector3(2.75,-.42,-.85)*recoil
	grip(1,support,brace)
	draw_string(string,t)

func wear_relic(key:String):
	var k:=Kit.new()
	match key:
		"Hermes Boots":
			for i in 2:
				k=Kit.new()
				k.pinion(2*i-1)
				k.spindle(0,0,[[.31,2.38,1.16],[.87,2.49]],Kit.GOLD)
				k.finish(shoes[i]).scale.x=leg_width
			sparks=CPUParticles3D.new()
			sparks.emitting=false
			sparks.local_coords=false
			sparks.amount=34
			sparks.lifetime=.37
			sparks.gravity=Vector3(0,.84,0)
			sparks.emission_shape=CPUParticles3D.EMISSION_SHAPE_BOX
			sparks.emission_box_extents=Vector3(.15,.03,.06)
			sparks.position.y=.11
			var fleck:=BoxMesh.new()
			fleck.size=Vector3(.048,.048,.048)
			var glow:=StandardMaterial3D.new()
			glow.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
			glow.albedo_color=Color("ffe692")
			fleck.material=glow
			sparks.mesh=fleck
			sparks.scale_amount_curve=Curve.new()
			sparks.scale_amount_curve.add_point(Vector2(0,1))
			sparks.scale_amount_curve.add_point(Vector2(1,0))
			add_child(sparks)
		"Star Cloak":
			k.spindle(0,-.22,[[-10.32,5.42,.21],[-5,4.95],[0,3.96]],"302557")
			k.spindle(0,-.22,[[-10.49,5.53,.21],[-10.03,5.49]],"bdb3ed")
			for j in 11:
				k.star(Vector3((j%4-1.5)*1.84+(j%2)*.24,-2.4-floorf(j/4.)*2.86-sin(j),-1.39),1. if j==5 else .49)
			k.finish(cape).scale.y=1.37
		_:
			k.relic(key)
			var at:Vector3={"Skeleton Head":Vector3(0,2.49,4.1),"Briar Heart":Vector3(-3,-3.31,3.06),"Gale Feather":Vector3(4.63,4.24,-1.41),"Delver’s Seal":Vector3(3,-3.31,3.06)}[key]
			at.x*=chest_width
			at.y*=chest_height
			k.finish(spine,"",at).scale=Vector3.ONE*(.49 if key=="Gale Feather" else .33)
