extends RefCounted
const K=preload("res://scripts/gear.gd")
const F=preload("res://scripts/form.gd")
const B=preload("res://scripts/burgh.gd")
const STONE=["766c72","847980","8d8487","978989","9a8e88"]
const STALLS=[Vector2(-2.9,-1.86),Vector2(2.9,-1.86),Vector2(-2.9,1.76),Vector2(2.9,1.76),Vector2(-2.9,7.54),Vector2(2.9,7.54)]
const YARDS=[Vector2(-19,0),Vector2(19,0),Vector2(-19,8),Vector2(19,8),Vector2(-10,8)]
var solids:=[]
var drops:=[]
var cloth:=[]
var counter:=-1
var rng:=RandomNumberGenerator.new()

func build(g):
	rng.seed=15
	for i in STALLS.size():
		var p:Vector2=STALLS[i]
		var k:=F.new()
		var key:="booth15"+str(i)
		if not K.cache.has(key):market(k,i)
		var m=k.finish(g.dungeon,key,g.xyz(p))
		var shadow:=F.new()
		shadow.oval(Vector3(.07,.025,.11),Vector3(1.19,.012,.84),"55454a")
		shadow.finish(g.dungeon,"stallshade",g.xyz(p))
		preload("res://scripts/art.gd").halo(m,Vector3(.91,1.32,.89),1.83,Color("ff9535"))
		place(p,Vector2(1.14,.82),m,2.32)
	for i in YARDS.size():
		var p:Vector2=YARDS[i]
		var key:="garden15"+str(i)
		var k:=F.new()
		if not K.cache.has(key):garden(k,i)
		var m=k.finish(g.dungeon,key,g.xyz(p))
		m.material_override=K.masonry()
		place(p,Vector2(2.51,1.7),m,3.2)
	# Individual orchard trees leave the cross streets open.
	for s in [-1,1]:
		for z in [-9.,.15,8.]:
			var p:=Vector2(6.96*s,z)
			var k:=F.new()
			var key:="elm15"+str(s)+str(z)
			if not K.cache.has(key):tree(k,Vector3.ZERO,1. if z!=8 else .83)
			var m=k.finish(g.dungeon,key,g.xyz(p))
			place(p,Vector2(.36,.36),m,3.2)
	var base:=F.new()
	if not K.cache.has("spring15"):
		base.loft(Vector3.ZERO,[[0,1.28,1.28],[.16,1.28,1.28],[.23,1.19,1.19],[.42,1.19,1.19],[.42,0,0]],"798591",16)
		base.loft(Vector3.ZERO,[[.43,1.1,1.1],[.43,0,0]],"43c7c2",24)
		for i in 20:
			var a:=TAU*i/20
			base.box(sin(a)*1.18,.43,cos(a)*1.18,.348,.21,.22,"ded1ac" if i%2 else "aba8a1",0.,0.) if i%5==0 else base.bone(Vector3(sin(a)*1.18,.47,cos(a)*1.18),Vector3(sin(a+.302)*1.18,.47,cos(a+.302)*1.18),.124,.124,"bfb29f",6)
	base.finish(g.dungeon,"spring15",g.xyz(g.haven.SPOTS[8]))
	for i in 32:
		var water=g.block(Vector3.ZERO,Vector3(.058,.105,.058),Color("a4f6f2") if i%3 else Color("38bbc9"),true)
		drops.append(water)
	var stone:=K.new()
	if not K.cache.has("rampart15"):keep(stone)
	stone.finish(g.dungeon,"rampart15").material_override=K.masonry()
	for s in [-1,1]:
		for x in [4.,13.,21.]:
			var p:=Vector3(x*s,3.8,-11.8)
			var flag:=K.new()
			flag.box(.58,0,0,1.16,.65,.05,"b52e45")
			flag.box(.45,0,.04,.31,.31,.07,"ffd993",.785)
			cloth.append(flag.finish(g.dungeon,"streamer15",p+Vector3.UP*3.7))

func place(at:Vector2,half:Vector2,m:MeshInstance3D,h:float):
	solids.append([at,half,m,h])

func slide(next:Vector2,old:Vector2)->Vector2:
	for entry in solids:
		var delta:Vector2=next-entry[0]
		var half:Vector2=entry[1]
		if absf(delta.x)<half.x and absf(delta.y)<half.y:
			if absf(old.x-entry[0].x)>=half.x:next.x=old.x
			else:next.y=old.y
	return next

func tick(p:Vector2,t:float):
	counter=-1
	for i in STALLS.size():
		if (p-STALLS[i]-Vector2.DOWN*.81).length()<1.13:
			counter=i
			break
	for entry in solids:
		var offset:Vector2=p-entry[0]
		entry[2].transparency=.82 if absf(offset.x)<entry[1].x+.49 and offset.y<-.1 and offset.y> -entry[3]-entry[1].y else 0.
	for i in drops.size():
		var f:=fmod(t*1.13+i*.25,1.)
		var a:=floorf(i/4.)*TAU/8.+t*.24
		drops[i].position=Vector3(sin(a)*(.45+.58*f),.71+.38*sin(PI*f)-.26*f,-.85+cos(a)*(.45+.58*f))
	for i in cloth.size():cloth[i].rotation.y=.44*sin(t*3.+i)

func market(k,i:int):
	var color:String=["94283a","294360","aa7139","326256","683654","883442"][i]
	for s in [-1,1]:
		for z in [-.52,.52]:k.box(s*.88,.97,z,.09,1.94,.09,B.INK)
		for j in 9:
			var dye:String=color if j%2==0 else "d7bd93"
			k.box((j-4)*.24,2.05,s*.37,.238,.09,.87,dye,0,s*.47)
			k.box((j-4)*.24,1.78,s*.74,.236,.24,.07,dye)
			k.oval(Vector3((j-4)*.24,1.68,s*.74),Vector3(.118,.081,.043),dye)
	for s in [-1,1]:
		k.bone(Vector3(s*.91,1.85,.74),Vector3(s*.91,1.43,.74),.025,.025,B.INK)
		k.spindle(s*.91,.74,[[1.12,.09],[1.38,.13],[1.48,.04]],B.INK,6)
		k.spindle(s*.91,.74,[[1.18,.13],[1.36,.146]],"ffbd59",6)
	k.box(0,.36,.13,1.9,.71,.94,B.WOOD)
	k.box(0,.71,.13,2,.1,1.1,"ca8c55")
	for j in 10:k.box(.18*j-.81,.39,.63,.144,.57,.08,"925238" if j%2 else "ad6943")
	for j in 3:
		var x:float=(j-1)*.6
		k.box(x,.79,.19,.56,.12,.76,"563136")
		var dye:String=["e14739","a6cc51","ffc55b","a48dd6","5cb6bf","ef9d32"][(j+i)%6]
		for n in 6:k.oval(Vector3(x+.21*(n%2)-.11,.92,.41-.23*floori(n/2.)),Vector3(.109,.147 if i%2 else .11,.109),dye,Basis.IDENTITY,5)
		k.oval(Vector3(x,1.07,.24),Vector3(.11,.125,.11),dye)

func tree(k,p:Vector3,r:float):
	k.bone(p,p+Vector3.UP*2.35*r,.19,.105,"624032")
	for j in 6:
		var center:=p+Vector3(.56*cos(j*2.4),1.79+j*.147,.56*sin(j*2.4))*r
		k.oval(center,Vector3(.79,.79,.72)*r,["203744","224845","2b594e","3b6953","5a7955","456148"][j],Basis.IDENTITY,6)
		for i in 6:k.oval(center+Vector3(.69*cos(i),.19,.65*sin(i))*r,Vector3(.1,.11,.1),"efa44a" if j%2 else "b6bd5b",Basis.IDENTITY,4)
	k.oval(p+Vector3.UP*2.85*r,Vector3(.77,.63,.76)*r,"6d8155",Basis.IDENTITY,7)

func garden(k,i:int):
	for s in [-1,1]:
		for j in 6:k.box(j*.88-2.2,.34,s*1.41,.12,.68,.12,"704236")
		for y in [.23,.5]:k.box(0,y,s*1.41,4.56,.096,.09,"b07a4b")
	if i in [1,2]:
		for j in 3:
			var x:float=-1.5+j*.76
			var y:=.38+(.64 if j==1 else 0.)
			k.box(x,y,-.48,.99,.72,1.02,"e5a32d")
			for b in [-.32,.32]:k.box(x+b,y,-.48,.065,.76,1.07,"9b5826")
			for n in 5:k.box(x,y-.23+n*.107,.05,.97,.04,.04,"ffce52")
	elif i==3:
		k.loft(Vector3(-1.,0,0),[[0,.86,.86],[.9,.81,.81],[1.,.7,.7],[1.,0,0]],"928686")
		for s in [-1,1]:k.box(-1+s*.62,1.1,0,.17,2.2,.18,"653d2a")
		for s in [-1,1]:k.box(-1+s*.52,2.23,0,1.28,.15,1.63,"bc5034",-.52*s)
	else:tree(k,Vector3(-1.,0,-.36),1.06)
	tree(k,Vector3(1.36,0,-.45),.73)
	for j in 28:
		var p:=Vector3(rng.randf_range(-2.06,2.06),.19,rng.randf_range(.36,1.27))
		k.oval(p,Vector3(.25,.27,.25),"5a832e" if j%2 else "466741",Basis.IDENTITY,5)
		k.oval(p+Vector3.UP*.26,Vector3(.096,.096,.096),["ffe166","ed6b59","ffc0b5","eee3a6"][(j+i)%4],Basis.IDENTITY,5)

func keep(k):
	for s in [-1,1]:
		for x in [4.,13.,21.]:
			var cx:float=x*s
			k.box(cx,3.18,-12.55,2.53,6.36,2.55,"544e5b")
			for row in 15:
				for j in 4:
					k.box(cx-.93+j*.62,.21+.414*row,-11.24,.603,.399,.18,STONE[rng.randi()%5])
			for y in [1.7,4.2]:
				for off in [-.58,.58]:k.box(cx+off,y,-11.12,.21,1,.09,"251f32")
			k.box(cx,6.14,-12.5,2.99,.32,3.09,"bbb2a7")
			for j in 4:
				for d in [-1,1]:k.box(cx+j*.82-1.23,6.62,-12.5+d*1.23,.52,.67,.53,"9c9796")
				k.box(cx+1.22,6.62,-12.5+j*.82-1.23,.5,.67,.52,"a9a1a2")
			k.box(cx,6.86,-11.8,.06,2.11,.06,"e2ab64")
			k.box(cx,3.,-11.06,.73,2.16,.05,"9c253b")
			k.box(cx,3.,-11.,.45,.45,.09,"ffce72",.785)
