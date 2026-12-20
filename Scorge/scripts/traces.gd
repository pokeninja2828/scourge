extends RefCounted
const Form=preload("res://scripts/form.gd")
const Sign=preload("res://scripts/standard.gd")
const Feud=preload("res://scripts/feud.gd")
const SIGNS=["A sword cut splits the scout’s shield.","A blue crust seals the scout’s eyes.","Three red fingers mark the stone.","A copper wire still hums in the dust."]
const LOCAL=["The rock answers each footstep twice.","The sand has swallowed a caravan whole.","The thaw exposed a courier still holding her orders.","Roots have grown through a hunter’s ribs.","Someone has been putting coins in the mouths of the dead."]
var g
var marker:MeshInstance3D
var point:Vector2
var id:=0
var wisps:=[]
var last:=Vector2.INF
var yaw:=INF
var zoom:=INF

func build(game):
	g=game
	if g.boss or g.shrine_used.has(55):return
	var h:Dictionary={}
	for e in g.enemies:
		if e.id:
			h=g.record.find_hunter(e.id)
			if h:break
	if not h and g.floor_seed%3!=0:return
	point=Vector2(g.Layout.START)+Vector2(-1.65,-1.15)
	var k:=Form.new()
	var dye:="ffe0a2"
	if h:
		id=h.id
		dye=Feud.COLORS[h.art_id]
		Sign.pennant(k,h.art_id,h.look.seed)
	k.oval(Vector3(-2,-6,1),Vector3(3,1.4,3),"574355")
	k.oval(Vector3(-3,-4,1),Vector3(2.3,2.1,2.3),"bdb3a1")
	for x in [-4,-2]:k.box(x,-4,3,.96,1.13,.87,"251f34")
	for i in 4:k.box(1+i,-5.8,1,.52,1.5,4-i*.53,"e3cfaa",.13*i)
	k.box(4,-4,-1,4,5,1,"795445",.63)
	k.box(4,-4,-.39,1,5,.34,dye,.63)
	marker=k.finish(g.dungeon,"",g.xyz(point,.7))
	marker.scale=Vector3.ONE*.1
	var label=g.tag(marker,Color(dye))
	label.position.y=11
	label.pixel_size=.078
	label.text="Hunter’s trail" if h else "Lost scout"
	for i in 4:
		var glow:=Form.new()
		glow.oval(Vector3.ZERO,Vector3(.04,.03,.066),dye)
		wisps.append(glow.finish(g.dungeon))

func update():
	if not is_instance_valid(marker):return
	var nearby:bool=g.pos.distance_squared_to(point)<59
	marker.visible=nearby
	for i in wisps.size():
		var w=wisps[i]
		w.visible=nearby and not g.d.get("lean",false)
		if not w.visible:continue
		var t:float=g.clock*(1.+.12*i)+i*1.56
		w.position=g.xyz(point+Vector2(cos(t),sin(t))*(.6+.21*cos(t*3)),.75+.47*sin(t*2))
		w.rotation.y=-t

func near()->bool:
	return is_instance_valid(marker) and not g.shrine_used.has(55) and g.pos.distance_to(point)<1.18

func read():
	var h=g.record.find_hunter(id)
	var box=g.lodge.frame("The scout’s last watch")
	g.lodge.text(box,LOCAL[g.region])
	if h:
		g.lodge.text(box,SIGNS[h.art_id])
		g.lodge.text(box,h.name+"   /   "+g.record.ARTS[h.art_id],21,Color(Feud.COLORS[h.art_id]))
		g.lodge.text(box,Feud.tell(h))
		if h.stolen:g.lodge.text(box,"On the back, a sketch of your "+h.stolen.back().name+".")
		g.lodge.btn(box,"Mark this rival for later hunts",resolve.bind(true),true)
	g.lodge.btn(box,"Salvage the scout’s purse   /   +8 gold",resolve.bind(false))
	g.lodge.btn(box,"Leave untouched",g.lodge.close)

func resolve(track:bool):
	if not near():return
	if track:g.d.quarry=id
	else:g.d.cash+=8
	g.shrine_used[55]=true
	marker.queue_free()
	marker=null
	for w in wisps:w.queue_free()
	wisps.clear()
	g.lodge.close()
	g.say("Trail marked in Rivals." if track else "Recovered 8 gold.")
	g.checkpoint()

# Outer dressing shares 15 meshes across all generated floors.
static func border(parent,at:Vector3,z:int,n:int,size:float):
	var k:=Form.new()
	var key:="edge-%d-%d"%[z,n]
	if not k.cache.has(key):
		match z:
			0:
				for i in 4:
					var a:=Vector3(.27*i-.43,0,.18*(i%2))
					var b:=a+Vector3(a.x*.64,.42+((n+i)%4)*.37,0)
					k.bone(a,b,.18,.13,["593676","493d78","475391"][n],5)
					k.bone(b,b+Vector3.UP*.31,.13,.001,["cb84ff","9393ef","69bcd4"][n],5)
					k.bone(b-Vector3.UP*.065,b,.143,.143,"8275bc",5)
					k.bone(a+Vector3.BACK*.15,b+Vector3.BACK*.133,.022,.008,"a8bbff",4)
			1:
				for i in 4:
					var p:=Vector3(0,0,i*.32-.48)
					var b:=p+Vector3(.37,.67+.17*((n+i)%4),0)
					k.bone(p,b,.13,.075,"af714d")
					k.sweep([b,b+Vector3(-.19,.24,.0),b+Vector3(-.52,.37,0)],[.081,.068,.005],"e6bc7b",6)
				k.oval(Vector3(-.41,.26,.15),Vector3(.34,.29,.35),"c69568")
				for s in [-1,1]:k.oval(Vector3(-.42+.134*s,.32,.43),Vector3(.091,.112,.061),"382237")
			2,3:
				k.bone(Vector3.ZERO,Vector3.UP*1.73,.23,.07,"482e42")
				for i in 3:
					var r:=.77-.14*i
					var c:=Vector3(0,.55+.45*i,0)
					if z==2:
						k.loft(c,[[0,0,0],[.02,r*.87,r*.87],[1.,0,0]],"173652",7)
						for j in 8:
							var ray:=Vector3.RIGHT.rotated(Vector3.UP,.7854*j+i*.35)
							var branch:=c+ray*r+Vector3.DOWN*(.09+.068*((j+n)%3))
							k.bone(c+Vector3.UP*.41,branch,.28,.012,"24485c",5)
							k.bone(c+Vector3.UP*.54,branch+Vector3.UP*.115,.237,.006,"a4c3d8" if j%2 else "769bbc",5)
						k.loft(c,[[.31,0,0],[.35,r*.67,r*.67],[1.04,0,0]],"b7d7e5",7)
					else:
						var p:=c+Vector3(.56,.66,0).rotated(Vector3.UP,i*2.4+n)
						k.sweep([c,c.lerp(p,.57)-Vector3.UP*.11,p,p+Vector3(.16,.52,.04)],[.18,.14,.09,.003],"4c3637",6)
						for j in 5:
							var ray:=Vector3.RIGHT.rotated(Vector3.UP,1.257*j+n)
							var twig:=p+ray*r*.8+Vector3.UP*(.09*(j%3))
							k.bone(p,twig,.089,.03,"513336",5)
							if n==1 and j%2:continue
							k.loft(twig,[[-.18,0,0],[-.07,r*.48,r*.53],[.21,r*.37,r*.43],[.35,0,0]],["183936","245047","456338"][i],6)
							k.bone(twig,twig+ray*.09-Vector3.UP*(.37+.14*((j+n)%3)),.084,.012,"536738",5)
							if j==1:k.oval(twig-Vector3.UP*.25,Vector3(.04,.08,.04),"ffad3a",Basis.IDENTITY,5)
			4:
				k.box(0,.16,0,1,.33,.82,"403247")
				for s in [-1,1]:
					k.spindle(s*.43,.29,[[.22,.052],[.37+n*.054,.052]],"bcbfa5",6)
					k.bone(Vector3(s*.43,.37+n*.054,.29),Vector3(s*.43,.54+n*.054,.29),.046,.002,"60ffb9",5)
				k.spindle(0,0,[[.31,.31],[.48,.23]],"73637b",6)
				k.box(0,.86,0,.39,1.41,.34,"69516a",.16*n)
				k.box(-.16*n,1.21,0,1.03,.32,.31,"8a7180",.16*n)
				k.box(-.16*n,1.21,.17,.24,.24,.075,"6dd9af",.78)
		for i in 6:
			var foot:=Vector3(.45,0,0).rotated(Vector3.UP,i)
			k.bone(foot,foot*1.32+Vector3.UP*(.18+i*.049),.092,.001,["70518f","af6b41","638aba","64873c","486559"][z],4)
	var node=k.finish(parent,key,at)
	node.scale=Vector3.ONE*size
	node.rotation.y=n*1.92+at.x*.3
	return node

# A small, non-hostile flock rests by a side chamber until the player comes near.
var flock:=[]
var roost:=Vector2.ZERO
var flight:=-1.
var escape:=Vector2.ZERO
func nest():
	if g.boss or g.shrine_used.has(56):return
	var candidates:Array=g.sites.filter(func(site):return site.kind!=2)
	if candidates.is_empty():return
	roost=candidates[absi(g.floor_seed)%candidates.size()].pos
	var color:String=["855c99","b57042","98c6df","f29d4a","699f8c"][g.region]
	for i in 4:
		var body:=Form.new()
		body.oval(Vector3.ZERO,Vector3(.052,.045,.112),"241e35")
		body.oval(Vector3(0,.015,.094),Vector3(.034,.036,.038),color)
		var m=body.finish(g.dungeon,"moth-%d"%g.region,g.xyz(roost))
		var wings:=[]
		for side in [-1,1]:
			var wing:=Form.new()
			wing.oval(Vector3(.113,0,.02),Vector3(.13,.017,.082),color)
			wing.oval(Vector3(.087,0,-.053),Vector3(.088,.015,.063),"463351")
			wing.oval(Vector3(.16,.016,.02),Vector3(.038,.009,.046),"ffe9ab")
			var leaf=wing.finish(m,"wing-%d"%g.region)
			leaf.scale.x=side
			wings.append(leaf)
		flock.append([m,wings])

func flutter(dt:float):
	if not flock:return
	var dist:float=g.pos.distance_to(roost)
	if flight<0 and dist<2.65 and g.clear_path(g.pos,roost):
		flight=0.
		escape=g.pos.direction_to(roost)
		g.shrine_used[56]=true
	if flight>=0:flight+=dt
	if flight>1.38:
		for bird in flock:bird[0].queue_free()
		flock.clear()
		return
	var visible:bool=dist<10 and not g.d.get("lean",false) and g.clear_path(g.pos,roost)
	for i in flock.size():
		var m=flock[i][0]
		m.visible=visible
		if not visible:continue
		var t:=maxf(0,flight-i*.054)
		var theta:float=i*TAU*.25+g.clock*.67
		var at:=roost+Vector2.from_angle(theta)*(.91+.19*cos(theta*3))+escape.rotated(i*.4-.6)*t*2.55
		m.position=g.xyz(at,.55+.13*sin(theta*4)+t*1.87)
		m.rotation.y=atan2(escape.x,escape.y) if t>0 else -theta
		m.scale=Vector3.ONE*(1.-.99*smoothstep(.68,1.20,t))
		for j in 2:flock[i][1][j].rotation.z=(1 if j else -1)*(.36+.75*sin(g.clock*(24.+i*1.2)))
