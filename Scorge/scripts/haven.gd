extends RefCounted
const Art=preload("res://scripts/art.gd")
const SPOTS=[Vector2(-6,-4),Vector2(0,-4.9),Vector2(10,0),Vector2(6,-4),Vector2(-10,0),Vector2(-6,4),Vector2(6,4),Vector2(0,5),Vector2(0,-.85)]
const PLACES=["Forge","Town Hall","Farm","Trade","Bank","Chronicle","Tavern","Storage","World map"]
const KEYS=["","","Farm","Merchant","Bank","Library","Tavern","",""]
const NAMES=["Ansel","Edda","Fen","Mara","Bram","Iris","Perrin","Thom","Vale"]
const LINES=["Bring a crystal and I'll set it in your blade.","We laid the first stone after the sky split.","The beasts are quieter here. So am I.","Herbs for the road? It's a long walk back.","What you leave with me, the dead can't take.","There's a name in the margins. Yours.","A warm hearth does wonders for old scars.","A spare sword has saved more than one life.","Five worlds. One way home. Choose your gate."]
var g
var live:=false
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

func build(game,message):
	g=game
	g.clear_scene()
	live=true
	if slot!=g.slot:saved_pos=center
	slot=g.slot
	old_zoom=g.camera.size
	g.camera.size=14.8
	g.pos=saved_pos
	view=g.pos-Vector2(0,1.85)
	g.faces=[Art.hero(g.d.job,0),Art.hero(g.d.job,1),Art.hero(g.d.job,2)]
	g.player=g.actor(g.pos,g.faces[0],.87)
	g.player.render_priority=9
	g.player.no_depth_test=true
	g.hero_shade=Art.shadow(g.player)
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
		var size:float=[2.15,2.68,2.1,1.92,2.1,2.1,2.15,1.53,1.26][i]
		var model=g.actor(where,Art.house(i),size)
		model.position.y=.85*size
		var shade=Art.shadow(model)
		shade.scale=Vector3(1.45,1,1)
		shade.position.y=-.837
		var npc=g.actor(where+OFFSET[i],Art.hero((i+2)%3,0),.75)
		npc.render_priority=4
		npc.no_depth_test=true
		Art.shadow(npc)
		var nameplate=g.tag(npc,g.GOLD)
		nameplate.text=PLACES[i]
		nameplate.font_size=36
		nameplate.position.y=1.68
		nameplate.no_depth_test=true
		nameplate.render_priority=8
		nameplate.pixel_size=.01
		houses.append([model,npc,nameplate])
		if i!=8:
			g.actor(where+Vector2(-1.32,.65),Art.prop(6),.61)
		g.lantern(Vector2i(where.round()),Color("b687ff") if i==8 else Color("ffac5b"))
	for i in 16:
		var turn:=TAU*i/16.0
		var pt:=Vector2(cos(turn)*8.6,sin(turn)*6.65)
		if pt.distance_to(Vector2.ZERO)>7 and absf(pt.y)>2:
			g.actor(pt,Art.prop(3),1.48)
	for i in 6:
		var person=g.actor(Vector2.ZERO,Art.hero(i%3,1),.66)
		person.modulate=Color(["ede7c1","b2c5fb","e7b5b3"][i%3])
		Art.shadow(person)
		walkers.append(person)
	for a in g.d.farm.slice(0,3):
		var pet=g.actor(Vector2.ZERO,Art.pet(a),.61)
		Art.shadow(pet)
		walkers.append(pet)
	for i in 52:
		var spark=g.block(Vector3.ZERO,Vector3.ONE*.031,Color("ffd276") if i%3 else g.MINT,true)
		tokens.append(Vector3(random.randf_range(-11,11),random.randf_range(0,5),random.randf_range(-7,7)))
		tokens[-1]=[spark,tokens[-1]]
	g.lantern(Vector2i(0,2),Color("ffdd98"))
	var info=g.panel(Vector2(20,18),275)
	g.label(info,"S T O N E H A V E N",18,g.GOLD)
	banner=g.label(info,"",15)
	var shortcuts=g.panel(Vector2(g.get_viewport().get_visible_rect().size.x-212,18),190)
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
		message_until=time+2.6

func refresh():
	for i in 9:
		var unlocked:bool=not KEYS[i] or g.d.town.has(KEYS[i])
		houses[i][0].modulate=Color.WHITE if unlocked else Color("65607b")
		houses[i][2].modulate=g.GOLD if unlocked else Color("b7a6c1")
	banner.text="%s   •   Level %d\n%d gold   /   %d banked"%[g.d.name,g.d.level,g.d.cash,g.d.bank]

func tick(dt:float):
	time+=dt
	var dir:=Vector2(float(Input.is_key_pressed(KEY_D))-float(Input.is_key_pressed(KEY_A)),float(Input.is_key_pressed(KEY_S))-float(Input.is_key_pressed(KEY_W))).normalized()
	if dir.length()>0:facing=dir
	var next:Vector2=g.pos+dir*dt*(6 if Input.is_key_pressed(KEY_SHIFT) else 4)
	next=next.clamp(Vector2(-11,-5.9),Vector2(11,6.2))
	for p in SPOTS:
		var dif:Vector2=next-p
		if dif.length()<.83:next=p+dif.normalized()*.83
	g.pos=next
	view=view.lerp(next-Vector2(0,1.85),minf(1,dt*8))
	g.camera.position=g.xyz(view)+Vector3(0,14,12)
	g.camera.look_at(g.xyz(view))
	g.player.position=g.xyz(next,.72+absf(sin(time*11))*.07*dir.length())
	g.player.flip_h=facing.x<0
	g.player.texture=g.faces[1 if facing.x else 2 if facing.y<0 else 0]
	g.player.modulate=Color(["ffffff","ff9898","97ffbe","98cdff"][g.d.tint])
	near=-1
	var distance:=2.7
	for i in 9:
		var dis:=minf(next.distance_to(SPOTS[i]),next.distance_to(SPOTS[i]+OFFSET[i]))
		if dis<distance:
			near=i
			distance=dis
		houses[i][0].transparency=.65 if next.y<SPOTS[i].y and absf(next.x-SPOTS[i].x)<1.7 and next.y>SPOTS[i].y-3.2 else 0
	for i in walkers.size():
		var phase:=time*(.28+.02*i)+i*1.77
		var where:=Vector2(7*sin(phase),2.9*cos(phase)) if i<6 else Vector2(9+.85*sin(phase),1.7+cos(phase))
		walkers[i].position=g.xyz(where,.52+.047*absf(sin(phase*22)))
		walkers[i].flip_h=cos(phase)<0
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
	if event is InputEventKey and event.pressed and not event.echo:
		match event.keycode:
			KEY_E:talk()
			KEY_M:map()
			KEY_ESCAPE:g.lodge.home("")
			KEY_I:g.lodge.open("Pack")
			KEY_C:g.lodge.open("Skills")
			KEY_P:g.lodge.open("Party")
			KEY_Q:g.lodge.open("Quests")
