extends RefCounted
const Form=preload("res://scripts/form.gd")
const INK="211c31"
const HORN="decaab"
const GOLD="c68e49"
const BULL=19
const HORSE=20
const SPIDER=21
const ASP=22
const LAMIA=23
const MANTIS=24
var legs:=[]
var tail:=[]
var blades:=[]
var trunk:Node3D

var walk_dir:=Vector2.DOWN
var distance:=0.

var variance:=1.

func build(b,rig:Node3D,role:String,ally:bool):
	var k:=Form.new()
	var c:String=b.coat
	var d:String=b.dark
	var m:String=b.mid
	var t:String=b.trim
	var n:int=b.kind
	var z:=0.
	var shoulder:=4.
	var head_point:=Vector3(0,6,1.5)
	match n:
		BULL:
			b.height=11.
			k.loft(Vector3.ZERO,[[-5,0,0],[-4,4,3],[-2,4.4,3.8],[2,7.4,4.3],[4,6.4,4],[5,2.5,2.1]],c,12)
			k.oval(Vector3(0,2,-2),Vector3(6.,5.2,3.7),d)
			k.bone(Vector3.DOWN*4,Vector3.DOWN*2.51,4.75,4.52,"562f29")
			for s in [-1,1]:
				k.oval(Vector3(3*s,1.6,2.1),Vector3(3.3,2.6,2.3),m)
				k.oval(Vector3(6*s,2.8,0),Vector3(2.9,2.93,3.2),c)
			shoulder=6.51
			head_point=Vector3(0,6,3.3)
		HORSE:
			b.height=9.5
			z=4.
			k.oval(Vector3(0,0,-2),Vector3(4.9,4.23,9.34),c)
			k.oval(Vector3(0,0,-7),Vector3(4.6,4.7,4.83),c)
			k.bone(Vector3(0,2,-10),Vector3(0,-4,-15),1.8,.88,d)
			k.bone(Vector3(0,-4,-15),Vector3(0,-6,-16),1.27,.17,d)
			k.loft(Vector3(0,0,z),[[0,3.6,3],[3,2.85,2.71],[7,4.4,2.9],[9,3.7,2.1],[10,1.8,1.8]],"ab623f")
			for s in [-1,1]:
				k.bone(Vector3(s*3.66,8,z),Vector3(-s*2.84,3,z+2.3),.77,.68,d)
				k.oval(Vector3(s*4,8,z),Vector3.ONE*1.95,GOLD)
				k.bone(Vector3(s*3,3,-7),Vector3(s*3,3,1),.69,.69,t)
			head_point=Vector3(0,12,z+.35)
		SPIDER:
			b.height=5.2
			for j in 4:
				var z0:=2.5-2.72*j
				k.oval(Vector3(0,2.41,z0),Vector3(5.24+.42*sin(j),4.19-.14*j,3.71),"b0956b" if j%2 else "cbb994",Basis(Vector3.RIGHT,-.24),12)
				k.oval(Vector3(0,2.04,z0+.23),Vector3(5.37+.42*sin(j),4.19-.14*j,3.64),"423139",Basis(Vector3.RIGHT,-.24),12)
			k.sweep([Vector3(0,4.51,1),Vector3(0,6.77,4.31),Vector3(0,9.22,6.21),Vector3(0,12.9,6.36)],[2.12,1.42,.91,.015],"cbb994",8)
			k.bone(Vector3(0,8.2,5.4),Vector3(.03,9.35,8.71),1.12,.02,"ecdcba")
			for s in [-1,1]:
				k.bone(Vector3(s*3.22,3.44,2.59),Vector3(s*5.8,7.7 if s==b.side else 5.9,4.21),1.5,.1 if s==b.side else .73,"cba77e")
			k.oval(Vector3(0,1,-4.04),Vector3(5.2,4.86,6.6),d)
			k.oval(Vector3(0,0,2),Vector3(4.8,3.12,4),c)
			for i in 3:
				for s in [-1,1]:
					k.bone(Vector3(0,5.98,-6+i*2),Vector3(s*3.55,4.38,-7+i*2),.49,.4,t)
			head_point=Vector3(0,.48,5.06)
		ASP,LAMIA:
			b.height=9.6
			if n==ASP:
				for s in [-1,1]:
					k.oval(Vector3(s*3.51,1.87,0),Vector3(3.11,6.71,1.61),d,Basis(Vector3.BACK,-s*.39))
					k.oval(Vector3(s*4.51,3.4,1.46),Vector3(1.03,2.02,.37),t)
				k.bone(Vector3(0,-4,0),Vector3(0,5,1),2.54,3.36,c)
				head_point=Vector3(0,5.,2.)
			else:
				k.loft(Vector3.ZERO,[[-5,2.7,2.5],[-2,2.32,2.23],[2,3.91,2.69],[3.46,3.51,1.95],[4.4,1.67,1.69]],"4a3665")
				k.bone(Vector3(0,-3,0),Vector3(0,-1.9,0),2.95,2.68,GOLD)
				for s in [-1,1]:k.bone(Vector3(s*3,3,1.83),Vector3(0,.1,2.87),.49,.25,t)
			for i in 4:k.oval(Vector3(0,-3.42+i*1.61,2.46),Vector3(1.98,.83,.67),GOLD if i==0 else m)
		MANTIS:
			b.height=7.2
			k.oval(Vector3(0,.41,-4.66),Vector3(3.23,3.72,7.5),c,Basis(Vector3.RIGHT,.32))
			k.bone(Vector3.ZERO,Vector3(0,7,1),2.8,1.66,m)
			for s in [-1,1]:
				k.oval(Vector3(s*2.17,2,-4),Vector3(1.74,2.36,7),d,Basis(Vector3.RIGHT,.29))
			head_point=Vector3(0,8.41,1.21)
	if role or ally:
		k.bone(Vector3(0,1,z),Vector3(0,2.5,z),4.45,4.81,"1e9885" if ally else "b63847")
		k.oval(Vector3(0,1.76,z+4.63),Vector3.ONE*1.01,GOLD)
	b.mantle(k)
	trunk=b.piece(k,rig,Vector3.UP*b.height)
	b.torso=trunk
	build_head(b,head_point,role)
	for s in [-1,1]:
		if n in [BULL,HORSE,LAMIA,MANTIS]:
			var at:=Vector3(shoulder*s,7.8 if n==HORSE else 4.43 if n==MANTIS else 2.4,z)
			forearm(b,s,at)
		var count:int={BULL:1,HORSE:2,SPIDER:4,MANTIS:3}.get(n,0)
		for j in count:add_leg(b,rig,s,j,count)
	if n in [ASP,LAMIA]:coils(b,rig)
	for s in [-1,1]:
		if n==MANTIS:
			k=Form.new()
			k.bone(Vector3.ZERO,Vector3(2*s,5,-1),.32,.11,INK)
			k.oval(Vector3(2*s,5,-1),Vector3.ONE*.58,t)
			b.feelers.append(b.piece(k,b.head,Vector3(2*s,1,0)))

func build_head(b,at:Vector3,role:String):
	var n:int=b.kind
	var k:=Form.new()
	var c:String=b.coat
	var d:String=b.dark
	var t:String=b.trim
	var face:String="cd8756" if n==HORSE else "bf947d" if n==LAMIA else c
	if n==MANTIS:
		k.loft(Vector3.ZERO,[[-3,0,0],[-2,1.36,1.63],[1.7,4.61,2.93],[2.56,0,0]],c)
	else:k.oval(Vector3.ZERO,Vector3(4.18,2.86 if n in [ASP,SPIDER] else 4.16,3.86),face)
	if n in [HORSE,LAMIA]:
		k.oval(Vector3(0,2.37,-.71),Vector3(4.62,2.95,4.57),d)
		for i in 7:
			k.bone(Vector3(i-3,3,-2),Vector3(1.33*(i-3),-6+i%3,-5),1.61,.35,d if i%2 else c)
		k.bone(Vector3(0,1.34,0),Vector3(0,2.21,0),4.21,4.41,GOLD)
		k.oval(Vector3(0,1.85,4.25),Vector3(.86,1.21,.5),t)
	if n in [BULL,ASP]:
		k.oval(Vector3(0,-1.26,3.38),Vector3(3.32,2.12,2.81),"a36550" if n==BULL else c)
		for s in [-1,1]:k.oval(Vector3(1.28*s,-1.26,5.89),Vector3(.52,.38,.26),INK)
		if n==BULL:
			for j in 12:k.oval(Vector3(1.1*cos(j*TAU/12),-2.52+1.1*sin(j*TAU/12),6.2),Vector3.ONE*.34,GOLD)
		else:
			for s in [-1,1]:k.bone(Vector3(s*1.64,-2.35,5.12),Vector3(s*1.36,-4.7,5.3),.57,.02,HORN)
	for s in [-1,1]:
		if n==BULL:
			var v:=Vector3(s*6.7,2.94,-.4)
			k.sweep([Vector3(s*3,1.73,0),Vector3(s*5.08,1.85,.04),v,v+Vector3(s*1.36,2.08*variance,.52),v+Vector3(s*1.6,4.11*variance,1.66)],[1.92,1.76,1.31,.81,.02],HORN,10)
			k.bone(Vector3(s*4.32,1.85,0),Vector3(s*4.95,1.91,.06),1.96,1.91,GOLD)
			k.bone(Vector3(s*3,0,0),Vector3(s*6.38,-.72,-.78),1.25,.19,c)
		if n==HORSE:k.bone(Vector3(s*3.16,2.5,-1),Vector3(s*3.62,5.6,-1.52),1.21,.14,c)
		if n==LAMIA:k.bone(Vector3(s*3.22,.1,0),Vector3(s*6.8,3.42,-2),1.46,.03,t)
		if n==SPIDER:
			for j in 3:k.oval(Vector3(s*(1.5+j),1.22-j*.2,3.4-j*.53),Vector3.ONE*.55,t)
			k.bone(Vector3(2.28*s,-1,2.55),Vector3(2.94*s,-2,5),.93,.66,d)
			k.bone(Vector3(2.94*s,-2,5),Vector3(1.3*s,-3.61,5.62),.71,.01,HORN)
		var eye:=Vector3(s*(3.36 if n==MANTIS else 1.56),.28,1.6 if n==MANTIS else 3.56)
		k.oval(eye,Vector3.ONE*(1.79 if n==MANTIS else 1.1),INK)
		k.oval(eye+Vector3.BACK*.47,Vector3.ONE*(1.51 if n==MANTIS else .82),"e4ebfb" if b.mask==4 and s==b.side else t)
		if n!=SPIDER:
			k.bone(eye+Vector3(-s*.85,.24,.86),eye+Vector3(s*1.62,1.31,.42),.39,.24,INK)
			k.oval(eye+Vector3.BACK*(1.93 if n==MANTIS else 1.24),Vector3(.16,.56,.12),INK)
		else:
			for j in 2:k.oval(eye+Vector3(s*(.82+j*.78),1.19-j*.31,-.16),Vector3.ONE*.39,t)
		if b.mask==5:k.bone(Vector3(s*1.8,-2.53,3.4),Vector3(s*2.1,-3.93,4.8),.49,.01,HORN)
	match b.mask:
		0,2:
			for j in 2:k.bone(Vector3(j-1,2.3,3.8),Vector3(j,.42,4.22),.31,.18,t)
		1:k.oval(Vector3(b.side*4,-1.14,1),Vector3(.63,1.05,.57),GOLD)
		3,7:
			for s in [-1,1]:k.bone(Vector3(2*s,2,0),Vector3(3*s,5.8,-2),1.2,.06,t)
		6:k.bone(Vector3(0,1.31,0),Vector3(0,2.29,0),4.42,4.45,"be3948")
	if role=="Overlord":
		k.bone(Vector3.UP*3,Vector3.UP*4.5,4.1,4.5,GOLD)
		for i in 7:
			var p:=Vector3(4*sin(i*TAU/7),4,4*cos(i*TAU/7))
			k.bone(p,p+Vector3.UP*2.85,1.26,.01,GOLD)
	elif role:k.oval(Vector3(0,2.21,4.41),Vector3.ONE*.98,"8bdfff" if role=="Guard" else "ff5032")
	b.silhouette(k)
	b.head=b.piece(k,trunk,at)

func forearm(b,s:int,at:Vector3):
	var k:=Form.new()
	var thick:=2.41 if b.kind==BULL else 1.29
	k.bone(Vector3.ZERO,Vector3(s,-4,1),thick,thick*.83,b.coat)
	k.bone(Vector3(s,-4,1),Vector3(s,-6,3),thick*.98,thick*.72,b.dark)
	k.oval(Vector3(s,-6,3),Vector3.ONE*thick,b.mid)
	if b.kind==MANTIS:
		k.bone(Vector3(s,-6,3),Vector3(2*s,1,6),1.33,.82,b.trim)
		k.sweep([Vector3(2*s,1,6),Vector3(1.81*s,3,5.23),Vector3(s,4,3)],[.92,.69,.04],HORN)
		for j in 3:k.bone(Vector3(s*(1.27+j*.21),-4+j*1.44,4+j*.64),Vector3(s,-2.27+j*1.44,3+j*.64),.45,.01,HORN)
	elif s==1:
		k.bone(Vector3(s,-10,3),Vector3(s,6,3),.61,.61,"764336")
		if b.kind==BULL:
			for x in [-1,1]:k.oval(Vector3(s+x*2,4,3),Vector3(1.71,2.67,.62),"b4bcca")
		else:k.bone(Vector3(s,6,3),Vector3(s,10,3),1.43,.02,b.trim)
	var joint=b.piece(k,trunk,at)
	blades.append([joint,s])

func segment(b,rig:Node3D,r1:float,r2:float,color:String)->Node3D:
	var k:=Form.new()
	k.spindle(0,0,[[-1,r2],[-.68,lerpf(r1,r2,.71)],[-.22,r1*1.07],[0,r1]],color,7)
	if r1<1.:k.spindle(0,0,[[-.32,r1],[-.27,r1*1.12],[-.21,r1*1.1]],b.mid,7)
	return b.piece(k,rig)

func add_leg(b,rig:Node3D,s:int,j:int,count:int):
	var insect:bool=count>2
	var z:float=(j-(count-1)*.5)*(3.13 if insect else 10.)-(1.9 if count>1 else 0.)
	var start:=Vector3(s*(3.34 if insect else 2.6),-.87 if insect else -2.,z)
	var end:=Vector3(s*(11.85 if insect else 3.51),.15 if insect else .92,z*(1.84 if insect else 1.))
	var radius:=1.41 if b.kind==SPIDER else .97 if insect else 1.76 if count==2 else 2.08
	var brass:bool=b.kind==SPIDER and s==b.side and j==3 and b.mask%2==0
	var upper:=segment(b,rig,radius,radius*.7,GOLD if brass else b.coat)
	var lower:=segment(b,rig,radius*.73,.09 if insect else radius*.71,GOLD if brass else b.dark)
	var k:=Form.new()
	k.oval(Vector3.ZERO,Vector3.ONE*radius*.86,"c58941" if brass else "973826" if b.kind==SPIDER else b.trim if insect else b.mid)
	var knee=b.piece(k,rig)
	var foot=null
	if not insect:
		k=Form.new()
		k.bone(Vector3.UP*.54,Vector3.DOWN*.89,radius*.67,radius*.97,INK)
		k.oval(Vector3(0,-.41,.53),Vector3(radius,.63,radius),INK)
		k.spindle(0,0,[[.09,radius*.86],[.45,radius*.81]],b.mid,9)
		foot=b.piece(k,rig)
	legs.append([start,end,upper,lower,knee,foot,float((j+int(s>0))%2)*.5,s,insect])

func coils(b,rig:Node3D):
	for i in 14:
		var k:=Form.new()
		var w:=2.77*(1.-i/16.)
		k.oval(Vector3.ZERO,Vector3(w,w,2.24-i*.061),b.coat if i%4 else b.dark)
		k.oval(Vector3(0,w*.86,0),Vector3(.68*w,.24*w,1.09),b.trim if i%4==0 else b.mid)
		for s in [-1,1]:k.bone(Vector3(w*s*.51,w*.73,.56),Vector3(w*s*.88,w*.49,-1.12),w*.19,.03,b.mid)
		tail.append(b.piece(k,rig))

func link(part:Node3D,a:Vector3,b:Vector3):
	var len:=a.distance_to(b)
	if len<.001:return
	part.position=a
	part.basis=Basis(Quaternion(Vector3.DOWN,a.direction_to(b))).scaled_local(Vector3(1,len,1))

func step(b,dt:float,velocity:Vector2,wind:float,strike:float):
	var speed:=velocity.length()
	var scale:float=maxf(.01,b.size_y*b.scale.y)
	if speed>.01:walk_dir=walk_dir.lerp(velocity.rotated(b.rotation.y).normalized(),1.-exp(-dt*20.))
	var cycle:=13. if b.kind==SPIDER else 17. if b.kind==HORSE else 15.
	distance=fposmod(distance+minf(speed,5.)*dt/(scale*cycle),1.)
	var beat:=distance*TAU
	var pace:float=b.pace
	var lean:=sin(beat)*pace
	trunk.rotation.z=.043*lean
	trunk.position.y=b.height+.19*sin(b.time*2.7)+(.18 if b.kind==SPIDER else .39)*cos(beat*2)*pace-.77*wind
	for limb in legs:
		var u:=fposmod(distance+limb[6],1.)
		var support:=.58
		var x:float=(support*.5-u if u<support else support*(smoothstep(support,1.,u)-.5))*cycle*pace
		var lift:float=0. if u<support else pow(sin(PI*(u-support)/(1.-support)),2)*pace
		var origin:Vector3=trunk.transform*limb[0]
		var target:Vector3=limb[1]+Vector3(walk_dir.x*x,1.94*lift,walk_dir.y*x)
		if b.kind in [HORSE,SPIDER] and limb[1].z>0:
			target+=Vector3(0,3.6*wind,2.7*strike)
		var bend:Vector3
		if limb[8]:
			bend=(origin+target)*.5+Vector3(limb[7]*1.76,5.45+lift,0)
		else:
			var axis:=origin.direction_to(target)
			var normal:=Vector3.BACK.slide(axis).normalized()
			var flex:=sqrt(maxf(.51,21.3-origin.distance_squared_to(target)*.25))
			var sign_z:float=-1. if b.kind==HORSE and limb[1].z<0 else 1.
			bend=(origin+target)*.5+normal*flex*sign_z
			limb[5].position=target
			limb[5].rotation.x=lift*.32
		link(limb[2],origin,bend)
		link(limb[3],bend,target)
		limb[4].position=bend
	for blade in blades:
		blade[0].rotation.x=-.14+.35*lean*blade[1]-(2.49 if b.kind==MANTIS else 1.95)*wind-1.26*strike
		blade[0].rotation.z=blade[1]*(.21+.94*wind-.56*strike)
	if tail:
		var phase:=beat
		var root:=trunk.position+Vector3.DOWN*3.2
		var prev:=root
		for i in tail.size():
			var u:=i/13.
			var sway:=sin(phase-i*.68)*pace+sin(b.time*2.2-i*.42)*.53
			sway+=wind*sin(i*.51)*.88
			var direction:=Vector2(sway*(.74+1.2*u),-1.).normalized()
			if i<3:direction*=.36
			var at:=prev+Vector3(direction.x*1.43,0,direction.y*1.43)
			at.y=maxf(2.77*(1.-i/16.),root.y-(i+1)*1.36)
			tail[i].position=at
			tail[i].rotation.y=atan2(-direction.x,-direction.y)
			prev=at
		trunk.rotation.z=.12*sin(phase)*pace+.043*sin(b.time*2.)
		trunk.position.x=sin(phase)*.86*pace
