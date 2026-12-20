extends RefCounted
const Art=preload("res://scripts/art.gd")
const SPOTS=[Vector2(-6,-4),Vector2(0,-4.9),Vector2(10,0),Vector2(6,-4),Vector2(-10,0),Vector2(-6,4),Vector2(6,4),Vector2(0,5),Vector2(0,-.85)]
const PLACES=["Forge","Town Hall","Farm","Trade","Bank","Chronicle","Tavern","Storage","World map"]
const KEYS=["","","Farm","Merchant","Bank","Library","Tavern","",""]
const NAMES=["Ansel","Edda","Fen","Mara","Bram","Iris","Perrin","Thom","Vale"]
const LINES=["Bring a crystal and I'll set it in your blade.","We laid the first stone after the sky split.","The beasts are quieter here. So am I.","Herbs for the road? It's a long walk back.","What you leave with me, the dead can't take.","There's a name in the margins. Yours.","A warm hearth does wonders for old scars.","A spare sword has saved more than one life.","Five worlds. One way home. Choose your gate."]
var g
var live:=false
var motes:=[]
var lamps:=[]
var birds:=[]
var zoom:=14.8
var walkers:=[]
var houses:=[]
var cursor:Label
var banner:Label
var time:=0.0
var near:=-1
const OFFSET=[Vector2(.7,1.6),Vector2(1.6,1.33),Vector2(-1.0,1.6),Vector2(-.7,1.45),Vector2(1,1.6),Vector2(1.8,.2),Vector2(-1.8,.2),Vector2(1.83,.22),Vector2(1.33,.76)]
var facing:=Vector2.DOWN
var center:=Vector2(0,1.35)
var view:=Vector2.ZERO
var old_zoom:=13.0
var message_until:=0.0
var tokens:=[]
var saved_pos:=Vector2(0,1.35)
var slot:=-1

func clear():
	if live:
		saved_pos=g.pos
		g.camera.size=old_zoom
	live=false
	houses.clear()
	walkers.clear()
	tokens.clear()
	motes.clear()
	lamps.clear()
	birds.clear()

func build(game,message):
	if game.active or game.d.dead or game.d.snapshot:return
	g=game
	g.clear_scene()
	live=true
	if slot!=g.slot:saved_pos=center
	slot=g.slot
	old_zoom=g.camera.size
	zoom=14.8
	g.camera.size=zoom
	g.pos=saved_pos
	view=g.pos-Vector2(0,1.85)
	g.player=g.make_figure(g.pos,g.d)
	g.travel=Vector2.ZERO
	facing=Vector2.DOWN
	var floor_mesh:=MeshInstance3D.new()
	var plane:=PlaneMesh.new()
	plane.size=Vector2(50,50)
	var mat:=ShaderMaterial.new()
	mat.shader=preload("res://art/courtyard.gdshader")
	floor_mesh.mesh=plane
	floor_mesh.material_override=mat
	g.dungeon.add_child(floor_mesh)
	var random:=RandomNumberGenerator.new()
	random.seed=77
	for i in 125:
		var angle:=TAU*i/125
		var p:=Vector2(cos(angle)*13.4,sin(angle)*8.4)*random.randf_range(.96,1.32)
		var tree=g.actor(p,Art.prop(3),random.randf_range(1.2,2.15))
		tree.modulate=Color("828ba2") if i%2 else Color("606483")
		tree.flip_h=i%2
	for i in 9:
		var where:Vector2=SPOTS[i]
		var model=preload("res://scripts/house.gd").new()
		g.dungeon.add_child(model)
		model.position=g.xyz(where)
		model.build(i)
		var npc=g.make_figure(where+OFFSET[i],resident(i),i)
		npc.scale=Vector3.ONE*.86
		var nameplate=g.tag(npc.label_anchor,g.GOLD)
		nameplate.text=PLACES[i]
		nameplate.font_size=36
		nameplate.position.y=.45
		nameplate.no_depth_test=true
		nameplate.render_priority=8
		nameplate.pixel_size=.0085
		houses.append([model,npc,nameplate])
		if i!=8:
			g.actor(where+Vector2(-1.32,.65),Art.prop(6),.61)
		g.lantern(Vector2i(where.round()),Color("b687ff") if i==8 else Color("ffac5b"))
		lamps.append(g.dungeon.get_child(-1))
	for i in 16:
		var turn:=TAU*i/16.0
		var pt:=Vector2(cos(turn)*8.6,sin(turn)*6.65)
		if pt.distance_to(Vector2.ZERO)>7 and absf(pt.y)>2:
			g.actor(pt,Art.prop(3),1.48)
	for i in 6:
		var person=g.make_figure(Vector2.ZERO,resident(i+9),i+9)
		person.scale=Vector3.ONE*.71
		walkers.append(person)
	for a in g.d.farm.slice(0,3):
		var pet=g.pet_model(a,Vector2.ZERO,.61)
		walkers.append(pet)
	for i in 52:
		var spark=g.block(Vector3.ZERO,Vector3.ONE*.031,Color("ffd276") if i%3 else g.MINT,true)
		tokens.append(Vector3(random.randf_range(-11,11),random.randf_range(0,5),random.randf_range(-7,7)))
		tokens[-1]=[spark,tokens[-1]]
	g.lantern(Vector2i(0,2),Color("ffdd98"))
	for i in 42:
		var ember:bool=i<24
		var bit=g.block(Vector3.ZERO,Vector3.ONE*(.043 if ember else .17),Color("ffba56") if ember else Color("8f8191"),ember)
		motes.append(bit)
	for i in 5:
		var flock:=Node3D.new()
		g.dungeon.add_child(flock)
		for side in [-1,1]:
			var wing=g.block(Vector3.ZERO,Vector3(.32,.05,.13),Color("242037"))
			wing.reparent(flock,false)
			wing.position.x=side*.15
		birds.append(flock)
	var info=g.panel(Vector2(20,18),275)
	g.label(info,"S T O N E H A V E N",18,g.GOLD)
	banner=g.label(info,"",15)
	var shortcuts=g.panel(Vector2(g.get_viewport().get_visible_rect().size.x-212,18),190)
	g.lodge.btn(shortcuts,"Pack   I",g.lodge.open.bind("Pack"))
	g.lodge.btn(shortcuts,"World map   M",map,true)
	g.lodge.btn(shortcuts,"Quests   Q",g.lodge.open.bind("Quests"))
	g.lodge.btn(shortcuts,"Town services",g.lodge.open.bind("Town Hall"))
	g.lodge.btn(shortcuts,"Characters",g.lodge.profiles)
	cursor=g.label(g.ui,"",19,g.MINT)
	cursor.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	cursor.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	cursor.offset_top=-84
	cursor.offset_bottom=-56
	var help=g.label(g.ui,"WASD  Walk      E  Talk      I  Pack      C  Skills      P  Party      Q  Quests      Esc  Town menu",16)
	help.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	help.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	help.offset_top=-46
	help.offset_bottom=-16
	refresh()
	tick(0)
	if message:
		cursor.text=message
		message_until=time+3.5

func resident(i:int)->Dictionary:
	return {"job":0,"kind":[1,0,0,2,0,2,0,1,2][i%9],"tone":[0,1,0,3,2,0,1,0,0][i%9],"cut":i%3,"hair":[0,4,2,1,4,3,2,5,4][i%9],"gear":[]}

func refresh():
	for i in 9:
		var unlocked:bool=not KEYS[i] or g.d.town.has(KEYS[i])
		houses[i][0].restore(unlocked)
		houses[i][2].modulate=g.GOLD if unlocked else Color("b7a6c1")
	banner.text="%s   •   Level %d\n%d gold   /   %d banked"%[g.d.name,g.d.level,g.d.cash,g.d.bank]

func town_motion(dt:float):
	g.camera.size=lerpf(g.camera.size,zoom,1-exp(-dt*9))
	for i in lamps.size():lamps[i].light_energy=2.1+.35*sin(time*5+i)+.15*sin(time*12+i)
	for i in motes.size():
		var bit=motes[i]
		var t:=fmod(time*(.34 if i>=24 else 1.25)+i*.618,1.)
		if i>=24:
			var origin:=Vector3(-6.8,3.22,-4) if i%2 or not g.d.town.has("Tavern") else Vector3(6.18,3.22,4)
			bit.position=origin+Vector3(.87*t+.11*sin(time*4+i),1.93*t,.04*i-.99)
			bit.scale=Vector3.ONE*(.28+1.36*t)
			bit.transparency=.43+.57*t
		else:
			var origin:=Vector3(-6.86,.48,-2.45) if i<12 else Vector3(0,.68,-.85)
			bit.position=origin+Vector3(.51*sin(i*2.71+time)*t,(1.15 if i<12 else 1.9)*t,.31*cos(time+2*i))
			bit.scale=Vector3.ONE*(1-t)
	for i in birds.size():
		var bird=birds[i]
		var x:=fmod(time*2.23+1.5+i*.46,39.)-18.5
		bird.position=Vector3(x,4.32+.48*sin(time+i),-2.5+.22*x+i*.55)
		for j in 2:bird.get_child(j).rotation.z=(j*2-1)*sin(9*time+i)*.75

func tick(dt:float):
	time+=dt
	town_motion(dt)
	var dir:=Vector2(float(Input.is_key_pressed(KEY_D))-float(Input.is_key_pressed(KEY_A)),float(Input.is_key_pressed(KEY_S))-float(Input.is_key_pressed(KEY_W))).normalized()
	if dir.length()>0:facing=dir
	var before:Vector2=g.pos
	g.travel=g.steer(g.travel,dir*(4.72 if Input.is_key_pressed(KEY_SHIFT) else 3.17),dt)
	var next:Vector2=g.pos+g.travel*dt
	next=next.clamp(Vector2(-11,-5.9),Vector2(11,6.2))
	for p in SPOTS:
		var dif:Vector2=next-p
		var edge:=Vector2(.83,.83) if p==SPOTS[8] else Vector2(1.42,1.08)
		if absf(dif.x)<edge.x and absf(dif.y)<edge.y:
			if edge.x-absf(dif.x)<edge.y-absf(dif.y):next.x=p.x+signf(dif.x)*edge.x
			else:next.y=p.y+signf(dif.y)*edge.y
	if is_equal_approx(before.x,next.x):g.travel.x=0.
	if is_equal_approx(before.y,next.y):g.travel.y=0.
	g.pos=next
	view=view.lerp(next-Vector2(0,1.85),minf(1,dt*8))
	g.camera.position=g.xyz(view)+Vector3(0,14,12)
	g.camera.look_at(g.xyz(view))
	g.player.position=g.xyz(next)
	g.player.animate(dt,(next-before)/maxf(.0001,dt),facing)
	near=-1
	var distance:=2.7
	for i in 9:
		var dis:=minf(next.distance_to(SPOTS[i]),next.distance_to(SPOTS[i]+OFFSET[i]))
		var toward:Vector2=next-(SPOTS[i]+OFFSET[i])
		houses[i][1].animate(dt,Vector2.ZERO,toward if toward.length()<2.7 else Vector2.DOWN)
		houses[i][0].tick(time)
		if dis<distance:
			near=i
			distance=dis
		houses[i][0].transparency=.65 if next.y<SPOTS[i].y and absf(next.x-SPOTS[i].x)<1.7 and next.y>SPOTS[i].y-3.2 else 0
	for i in walkers.size():
		var phase:=time*(.28+.02*i)+i*1.77
		var where:=Vector2(7*sin(phase),2.9*cos(phase)) if i<6 else Vector2(9+.85*sin(phase),1.7+cos(phase))
		if i<6:
			var v:=Vector2(7*cos(phase),-2.9*sin(phase))*(.28+.02*i)
			walkers[i].position=g.xyz(where)
			walkers[i].animate(dt,v,v)
			continue
		walkers[i].animate(dt,where,Vector2(.85*cos(phase),-sin(phase)))
	for token in tokens:
		var seed_pos:Vector3=token[1]
		token[0].position=seed_pos+Vector3(.3*sin(seed_pos.y+time),fmod(time*.45+seed_pos.y,3)-seed_pos.y,0)
	if time>message_until:cursor.text="[E]   "+NAMES[near]+"   /   "+PLACES[near] if near>=0 else "Explore the settlement or press M to choose a region."

func map():
	g.lodge.tab="World map"
	var frame=g.lodge.frame("The Scorge   /   Select a gate")
	for i in 5:
		var line=g.lodge.row(frame)
		g.lodge.icon(line,Art.prop(i),60)
		var owner:Dictionary=g.record.ruler(i)
		var desc:String=owner.get("name","Unclaimed")
		g.lodge.btn(line,"%s     /     Floor %d     •     %s"%[g.REGIONS[i],g.depths[i],desc],g.enter.bind(i),false,true,55)

func talk():
	if near<0:return
	if near==8:return map()
	var locked:bool=KEYS[near]!="" and not g.d.town.has(KEYS[near])
	var page:String="Town Hall" if locked or near in [4,6] else PLACES[near]
	g.lodge.open(page,NAMES[near]+"   /   "+("Restore the "+KEYS[near]+" at Town Hall." if locked else LINES[near]))

func input(event):
	if event is InputEventMouseButton and event.pressed:
		if event.button_index==MOUSE_BUTTON_WHEEL_UP:zoom=maxf(7,zoom-1)
		if event.button_index==MOUSE_BUTTON_WHEEL_DOWN:zoom=minf(17,zoom+1)
	if event is InputEventKey and event.pressed and not event.echo:
		match event.keycode:
			KEY_E:talk()
			KEY_M:map()
			KEY_ESCAPE:g.lodge.home("")
			KEY_I:g.lodge.open("Pack")
			KEY_C:g.lodge.open("Skills")
			KEY_P:g.lodge.open("Party")
			KEY_Q:g.lodge.open("Quests")
