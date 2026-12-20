extends Node3D
const Form=preload("res://scripts/form.gd")
enum Type {PLATE, LANCES, FIRE}
const WIDTH:=.32
const WARN:=.78
const PERIOD:=3.9
var kind:int
var cell:Vector2
var front:Vector2
var origin:Vector2
var reach:float
var timer:=0.
var metal:MeshInstance3D
var signal_light:MeshInstance3D
var flames:=[]
var light:OmniLight3D
var hit:=false
var extension:=0.

func setup(at:Vector2,axis:Vector2,mode:int,offset:float):
	kind=mode
	cell=at
	front=axis
	origin=cell if kind==Type.PLATE else cell-front*.41
	position=Vector3(origin.x,0,origin.y)
	rotation.y=atan2(axis.x,axis.y)
	timer=-1. if kind==Type.PLATE else offset
	reach=[1.05,1.78,2.55][kind]
	var frame:=Form.new()
	var warning:=Form.new()
	var steel:=Form.new()
	var hot:=kind==Type.FIRE
	var trim:="ff6433" if hot else "f6b942"
	var depth:=.81 if kind==Type.PLATE else reach
	var center:=0. if kind==Type.PLATE else depth*.5
	# Brass runners sit outside the actual damage strip.
	for side in [-1,1]:
		frame.box(side*.413,.055,center,.103,.09,depth,"342532")
		for j in ceili(depth*4):
			var z:=center-depth*.5+.12+j*.25
			frame.box(side*.413,.108,z,.102,.023,.134,trim)
			warning.box(side*.34,.11,z,.055,.022,.19,"fff7b2")
	if kind==Type.PLATE:
		frame.box(0,.042,0,.79,.08,.81,"592a31")
		for i in [-1,0,1]:
			for j in [-1,0,1]:
				frame.box(i*.237,.094,j*.235,.208,.04,.201,"171622")
				frame.spindle(i*.237,j*.235,[[.11,.116],[.132,.098]],"966243",8)
				steel.loft(Vector3(i*.237,0,j*.235),[[0,.095,.095],[.21,.097,.097],[.91,.041,.041],[1.1,0,0]],"c2d8f2",5)
				steel.loft(Vector3(i*.237,0,j*.235),[[.82,.05,.05],[1.12,0,0]],"fff4cd",5)
		metal=steel.finish(self,"",Vector3.UP*.11)
	else:
		frame.box(0,.59,-.135,1.,1.2,.34,"342535")
		for side in [-1,1]:
			frame.box(side*.46,.61,.04,.095,1.22,.17,"966243")
			for y in [.18,1.06]:frame.oval(Vector3(side*.46,y,.15),Vector3.ONE*.061,"ffcf67")
		for j in 4:frame.box(j*.25-.375,1.23,0,.17,.12,.43,"966243")
		frame.box(0,1.17,0,1.08,.12,.5,"543c43")
		warning.box(0,1.25,0,.85,.045,.29,"ff6a26")
		if hot:
			var turn:=Basis(Vector3.RIGHT,PI/2)
			frame.loft(Vector3.UP*.61,[[0,.43,.43],[.23,.34,.34],[.27,.32,.32],[.27,.24,.24],[.19,.22,.22]],"c96c32",10,turn)
			frame.bone(Vector3(0,.61,.01),Vector3(0,.61,.17),.24,.24,"501923")
			warning.oval(Vector3(0,.61,.19),Vector3(.22,.22,.08),"ffd451")
			for i in 9:
				var flame:=Form.new()
				flame.loft(Vector3.ZERO,[[-.25,0,0],[-.14,.22,.26],[.11,.17,.24],[.5,0,0]],"ff5022" if i%2 else "ffb022",7)
				flame.oval(Vector3(.06,0,.08),Vector3(.15,.25,.22),"fff187")
				flames.append(flame.finish(self))
			light=OmniLight3D.new()
			light.light_color=Color("ff7020")
			light.omni_range=2.6
			light.position=Vector3(0,.81,.91)
			add_child(light)
		else:
			for x in [-.26,0.,.26]:
				for y in [.38,.84]:
					frame.box(x,y,.046,.215,.22,.065,"100f1c")
					steel.bone(Vector3(x,y,0),Vector3(x,y,1.28),.097,.078,"839fc1")
					steel.bone(Vector3(x,y,1.24),Vector3(x,y,1.77),.127,0.,"ffedbb",5)
			metal=steel.finish(self)
	frame.finish(self)
	signal_light=warning.finish(self)
	pose()

func pose():
	var floor_trap:=kind==Type.PLATE
	var start:=.23 if floor_trap else WARN
	var duration:=1.04 if kind==Type.FIRE else .58
	var t:=timer-start
	var arming:=timer>=0 and t<0
	extension=smoothstep(0.,.12,t)*(1.-smoothstep(duration,duration+.27,t))
	signal_light.visible=extension>.01 or (arming and fmod(timer,.16)<.105)
	if floor_trap:
		metal.scale.y=.2+.8*extension-.12*float(arming)
	elif kind==Type.LANCES:
		metal.scale.z=.13+.87*extension
	else:
		light.light_energy=extension*2.5+float(arming)*timer
		for i in flames.size():
			var flame=flames[i]
			flame.visible=extension>.02
			var phase:=timer*23+i*2.6
			flame.position=Vector3(.13*sin(phase),.58+.13*cos(phase),(.24+i*.26)*extension)
			flame.scale=Vector3(1.15,1.34+.51*sin(phase),1.25)*maxf(.01,extension)
			flame.rotation.x=.43+.25*sin(phase)

func advance(dt:float,p:Vector2)->bool:
	var d:=p-origin
	var plate:=kind==Type.PLATE
	var inside:=absf(d.dot(front.orthogonal()))<WIDTH
	if plate:
		inside=inside and absf(d.dot(front))<WIDTH
		if timer<0 and not inside:return false
		if timer<0:timer=0.
	timer+=dt
	if timer>=(1.95 if plate else PERIOD):
		timer=-1. if plate else fmod(timer,PERIOD)
		hit=false
	pose()
	if hit or extension<.28 or not inside:return false
	if not plate and (d.dot(front)<0 or d.dot(front)>reach*extension):return false
	hit=true
	return true

func touches(at:Vector2)->bool:
	var d:=at-origin
	if absf(d.dot(front.orthogonal()))>=WIDTH:return false
	if kind==Type.PLATE:
		if absf(d.dot(front))>=WIDTH:return false
		if timer<0:timer=0.
	elif d.dot(front)<0 or d.dot(front)>reach*extension:return false
	return extension>.28
