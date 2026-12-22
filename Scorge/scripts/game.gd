extends Node3D

const Scenery = preload("res://scripts/scenery.gd")
const Layout = preload("res://scripts/layout.gd")
const Art = preload("res://scripts/art.gd")
const MapView = preload("res://scripts/map.gd")
const Actor = preload("res://scenes/Actor.tscn")
const REGIONS = ["Caverns","Desert","Frostlands","Forest","Undead Settlement"]
const Beast=preload("res://scripts/beast.gd")
const GUARDIANS = ["Hollow Sentinel","Sand Colossus","Pale Behemoth","Ancient Briar","Forgotten King"]
const COLORS = ["595571","96704e","587d91","47694e","70555f"]
const GOLD = Color("edc989")
const MINT = Color("78eed3")
@onready var camera: Camera3D = $Camera
@onready var dungeon: Node3D = $Dungeon
@onready var ui: CanvasLayer = $Interface
var rng := RandomNumberGenerator.new()
var active := false
var frozen := false
var region := 0
var scenery_id:=0
var pos := Vector2.ZERO
var yaw := 0.45
var angular_speed:=0.0
var zoom_target:=13.0
var follow := Vector2.ZERO
var aim := Vector2.RIGHT
const Figure=preload("res://scripts/figure.gd")
var player:Figure
var travel:=Vector2.ZERO
var looking:=Vector2.DOWN
var aim_hold:=0.0
var queued:=-1
var queue_time:=0.0
var aftermath:=preload("res://scripts/aftermath.gd").new()
var enemies := []
var tiles := {}
var seen := {}
var loot := []
var materials := {}
var meshes := {}
var health: Label
var floor_label: Label
var hint: Label
var note: Label
var audio:=preload("res://scripts/sound.gd").new()
var warnings:=[]

var clock := 0.0
var cooldown := 0.0
var invulnerable := 0.0
var dodge := 0.0
var dash_dir := Vector2.ZERO
var holding := false
var charge := 0.0
var notice_time := 0.0
var warp: MeshInstance3D
var minimap: Control
var melee:={}
var last_style:=""
var quick_draw:=false
var queued_hold:=0.
var release_aim:=Vector2.RIGHT

var hud_portrait:Figure
var exhausted:=false
var buffered_direction:=Vector2.ZERO
var hp_bar: ProgressBar
var stamina_bar: ProgressBar
var boss := false
var camp_open := false

const R=preload("res://scripts/record.gd")
const Lodge=preload("res://scripts/lodge.gd")
var record:=R.new()
var lodge:=Lodge.new()
var d:Dictionary
var wilds:=preload("res://scripts/wilds.gd").new()
var haven:=preload("res://scripts/haven.gd").new()
var slot:=0
var save_path:=""
var build_version:String=ProjectSettings.get_setting("application/config/version","unversioned")
var save_prefix:="user://scorge20-"
var floor_seed:int
var layout_version:=5
var depths:Array
var cap:Array
var pets:={}
var shots:=[]
var hunter_used:=false
var escape_path:Array[Vector2]=[]
var staff:=[]
var camp_room:=false
const Trap=preload("res://scripts/trap.gd")
var trap_plates:=[]
var sites:=[]
var impact_pause:=0.
var shrine_used:={}
var pact:={}
var altar:Node3D
var combat:=0.0
var drink:=0.0
var mana_bar:ProgressBar
var belt:Control
var objectives:Label
var last_cell:=Vector2i(-1,-1)
var combo:=0
var chain:=0.0
var hp:float:
	get:return d.hp
	set(v):d.hp=v
var stamina:float:
	get:return d.sp
	set(v):d.sp=v

var locked:Dictionary={}
var silence:=0.
var grip:=0
const Feud=preload("res://scripts/feud.gd")
const Speaker=preload("res://scripts/speaker.gd")
const Conversation=preload("res://scripts/conversation.gd")
var rival_intro:={}
var pending_speech:Array[Dictionary]=[]

func show_speech(line:Dictionary):
	if rival_time>0:
		pending_speech.append(line)
		return
	rival_intro=line
	rival_time=4.2

func advance_speech(dt:float):
	if banner_time>0:return
	rival_time=maxf(0,rival_time-dt)
	if rival_time<=0 and pending_speech:show_speech(pending_speech.pop_front())

var rival_time:=0.
var banner:=""
func location()->String:
	return REGIONS[region]+" F"+str(depths[region])

func leave_rivals(how:String):
	for e in enemies:
		if not e.id or not e.met:continue
		var h:=record.find_hunter(e.id)
		if h:Feud.remember(record,h,how,location())
		if how in ["crystal","bone"]:e.met=false

func announce_rival(h:Dictionary,quote:String):
	h.last_words=quote
	h.spoke_at=location()
	var line={"portrait":Speaker.BEAST+h.look.kind,"title":h.name+"  /  "+h.role,"quote":quote,"color":Feud.COLORS[h.art_id]}
	for e in enemies:
		if e.id==h.id:
			var projected:=camera.unproject_position(xyz(e.pos,1.68*e.scale))
			line.low=projected.y<209.
			break
	show_speech(line)
	audio.cue("alert",-15.,.84)

var banner_time:=0.
var nav:=AStarGrid2D.new()
var roll_buffer:=0.
var roll_lock:=0.
var camp_alarm:=false
var queued_mercy:=false
@export var opening:=false
func _ready():
	add_child(audio)
	print("Scorge ",build_version," • ",ProjectSettings.globalize_path("res://project.godot"))
	var environment := Environment.new()
	environment.background_mode = Environment.BG_COLOR
	environment.background_color = Color("10111c")
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color("a6b3de")
	environment.ambient_light_energy = 0.45
	camera.environment = environment
	sun = DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-52,32,0)
	sun.light_energy = 0.57
	sun.light_color = Color("d3dfff")
	sun.shadow_enabled = true
	add_child(sun)
	load_art()
	lodge.attach(self)
	import_worlds()
	opening=opening or get_tree().current_scene==self
	lodge.profiles(not opening)
	if opening:
		var intro=preload("res://scripts/opening.gd").new()
		intro.name="Opening"
		intro.music=audio
		ui.add_child(intro)

func path_for(i:int)->String:
	return save_prefix+"%d.cfg"%i

func import_worlds():
	if save_prefix!="user://scorge20-":return
	for i in 3:
		var target:=path_for(i)
		if FileAccess.file_exists(target) or FileAccess.file_exists(target+".bak") or FileAccess.file_exists(target+".archived"):continue
		var old:=R.new()
		# The last shared prefix covers 0.15 through 0.19. Never write a new run to it.
		var previous_slot:="user://scorge15-%d.cfg"%i
		if FileAccess.file_exists(previous_slot+".archived") and not FileAccess.file_exists(previous_slot):continue
		if old.load_slot(previous_slot):
			old.store(target)
			continue
		if FileAccess.file_exists(previous_slot) or FileAccess.file_exists(previous_slot+".bak"):continue
		var v14:="user://scorge14-%d.cfg"%i
		if FileAccess.file_exists(v14+".archived") and not FileAccess.file_exists(v14):continue
		if old.load_slot(v14):
			old.store(target)
			continue
		var v13:="user://scorge13-%d.cfg"%i
		if FileAccess.file_exists(v13+".archived") and not FileAccess.file_exists(v13):continue
		if old.load_slot(v13):
			old.store(target)
			continue
		var v12:="user://scorge12-%d.cfg"%i
		if FileAccess.file_exists(v12+".archived") and not FileAccess.file_exists(v12):continue
		if old.load_slot(v12):
			old.store(target)
			continue
		var v11:="user://scorge11-%d.cfg"%i
		if FileAccess.file_exists(v11+".archived") and not FileAccess.file_exists(v11):continue
		if old.load_slot(v11):
			old.store(target)
			continue
		var v10:="user://scorge10-%d.cfg"%i
		if FileAccess.file_exists(v10+".archived") and not FileAccess.file_exists(v10):continue
		if old.load_slot(v10):
			old.store(target)
			continue
		var recent:="user://scorge09-%d.cfg"%i
		if FileAccess.file_exists(recent+".archived") and not FileAccess.file_exists(recent):continue
		if old.load_slot(recent):
			old.store(target)
			continue
		var current:="user://scorge08-%d.cfg"%i
		if FileAccess.file_exists(current+".archived") and not FileAccess.file_exists(current):continue
		if old.load_slot(current):
			old.store(target)
			continue
		var previous:="user://scorge07-%d.cfg"%i
		if FileAccess.file_exists(previous+".archived") and not FileAccess.file_exists(previous):continue
		if old.load_slot(previous):
			old.store(target)
			continue
		var latest:="user://scorge06-%d.cfg"%i
		if FileAccess.file_exists(latest+".archived") and not FileAccess.file_exists(latest):continue
		if old.load_slot(latest):
			old.store(target)
			continue
		var prior:="user://scorge05-%d.cfg"%i
		if FileAccess.file_exists(prior+".archived") and not FileAccess.file_exists(prior):continue
		if old.load_slot(prior):
			old.store(target)
			continue
		if FileAccess.file_exists("user://haven-world-%d.cfg.archived"%i) and not FileAccess.file_exists("user://haven-world-%d.cfg"%i):continue
		if old.load_slot("user://haven-world-%d.cfg"%i) or old.load_slot("user://world-%d.cfg"%i):
			old.store(target)

func legacy()->bool:
	return not FileAccess.file_exists(path_for(0)+".archived") and FileAccess.file_exists("user://stonehaven.cfg")

func select_slot(i:int):
	slot=i
	save_path=path_for(i)
	if not record.load_slot(save_path):
		var cfg:=ConfigFile.new()
		if i!=0 or cfg.load("user://stonehaven.cfg")!=OK:return
		record.fresh("Wanderer",0,0,false)
		for key in ["bank","depths","power"]:record.d[key]=cfg.get_value("run",key,record.d[key])
		record.d.town.Bank=1
		record.log_event("Arrived from the old Stonehaven.")
	sync_in()
	if d.dead:report()
	elif d.snapshot:enter(d.snapshot.region,true)
	else:
		town()
		if d.pending:show_perks()

func sync_in():
	d=record.d
	if record.wears("Skeleton Head"):silence=0.
	while d.members.size()>2:d.farm.append(d.members.pop_back())
	if not d.has("bones"):d.bones=0
	for it in d.gear+d.bag+d.stash:
		if it.get("title","")=="Cursed" and it.get("slot",-1)==0:it.traits=["Razor edge","Brittle"]
	if not d.has("blood"):d.blood=true
	audio.music=d.music
	audio.sound=d.sound
	lodge.attach(self)
	depths=d.depths
	cap=record.limits()
	hp=minf(hp,cap[0])
	d.mp=minf(d.mp,cap[1])
	stamina=minf(stamina,cap[2])
	if active:equipment_effects()

func checkpoint()->bool:
	if active:
		var state:={"rewarded":d.snapshot.get("rewarded",false),"hunter_used":hunter_used,"layout":layout_version,"region":region,"seed":floor_seed,"seen":seen.duplicate(),"mobs":[],"drops":[],"camp":warp.visible,"escaped":d.snapshot.get("escaped",false),"drink":drink,"used":shrine_used.duplicate(),"pact":pact.duplicate()}
		for e in enemies:
			var data:Dictionary=e.duplicate()
			for key in ["body","shade","tag"]:data.erase(key)
			state.mobs.append(data)
		for l in loot:state.drops.append([l.pos,l.data])
		d.snapshot=state
	if record.store(save_path):return true
	push_error("Save failed")
	if active:say("Save failed. Check free disk space.")
	return false

func town(message:=""):
	if active or d.dead or d.snapshot:return
	audio.scene(0)
	d.snapshot={}
	if d.town.has("Bank"):
		d.bank+=d.cash
		d.cash=0
	record.heal()
	sync_in()
	apply_art(active)
	haven.build(self,message if checkpoint() else "Save failed. Check free disk space.")

func clear_scene():
	if not banner.begins_with("FLOOR FAILED"):
		banner=""
		banner_time=0.
	rival_time=0.
	pending_speech.clear()
	rival_intro={}
	haven.clear()
	aftermath.clear()
	lodge.overlay=null
	lodge.tab=""
	shots.clear()
	melee.clear()
	quick_draw=false
	charge=0.
	last_style=""
	warnings.clear()

	pets.clear()
	trap_plates.clear()
	hunter_used=false
	escape_path.clear()
	staff.clear()
	sites.clear()
	shrine_used.clear()
	impact_pause=0.
	pact={}
	altar=null
	for root in [ui,dungeon]:
		for child in root.get_children():
			root.remove_child(child)
			child.queue_free()
	enemies.clear()
	loot.clear()
	seen.clear()
	holding = false
	frozen = false
	camp_open = false

func label(parent: Node, text: String, size_px: int, color := Color("f1ebdb")) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size",size_px)
	l.add_theme_color_override("font_color",color)
	l.add_theme_color_override("font_outline_color",Color("11141a"))
	l.add_theme_constant_override("outline_size",4)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(l)
	return l

func panel(where: Vector2, width: float) -> VBoxContainer:
	var shell := PanelContainer.new()
	ui.add_child(shell)
	shell.position = where
	shell.custom_minimum_size.x = width
	var box := StyleBoxFlat.new()
	box.bg_color = Color("11141df5")
	box.border_color = Color("817253")
	box.set_border_width_all(1)
	box.set_content_margin_all(20)
	shell.add_theme_stylebox_override("panel",box)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation",9)
	shell.add_child(column)
	return column

func block(at: Vector3, dimensions: Vector3, color: Color, glow := false) -> MeshInstance3D:
	var key := color.to_html()+str(glow)
	if not materials.has(key):
		var m := StandardMaterial3D.new()
		m.albedo_color = color
		if glow:
			m.emission_enabled = true
			m.emission = color
			m.emission_energy_multiplier = 1.3
		materials[key] = m
	if not meshes.has(dimensions):
		var mesh := BoxMesh.new()
		mesh.size = dimensions
		meshes[dimensions] = mesh
	var node := MeshInstance3D.new()
	node.mesh = meshes[dimensions]
	node.material_override = materials[key]
	node.position = at
	dungeon.add_child(node)
	return node

func xyz(point: Vector2, elevation := 0.0) -> Vector3:
	return Vector3(point.x,elevation,point.y)

func actor(point: Vector2, texture: Texture2D, factor := 1.0) -> Sprite3D:
	var node: Sprite3D = Actor.instantiate()
	node.texture = texture
	node.pixel_size=2.0/texture.get_width()
	node.scale = Vector3.ONE*factor
	node.position = xyz(point,.74*factor)
	dungeon.add_child(node)
	return node

func lantern(cell: Vector2i, color: Color):
	var light := OmniLight3D.new()
	light.light_color = color
	light.omni_range = 5
	light.light_energy = 2.0
	light.position = xyz(Vector2(cell),1.25)
	dungeon.add_child(light)

func enter(index:int,restoring:=false):
	if not restoring:d.snapshot={}
	if not restoring and d.get("shelved",{}).has(index):
		d.snapshot=d.shelved[index]
		d.rescue=d.snapshot.get("rescue",false)
		d.shelved.erase(index)
		restoring=true
	floor_seed=d.snapshot.seed if restoring else randi()
	rng.seed=floor_seed
	last_cell=Vector2i(-1,-1)
	combat=0
	chain=0
	drink=d.snapshot.drink if restoring else 0.0
	clear_scene()
	region = index
	scenery_id=(depths[index]-1)%3
	atmosphere()
	active = true
	apply_art(true)
	boss = depths[index] % 10 == 0
	audio.scene(6 if boss else region+1+(6 if depths[index]%2==0 else 0))
	layout_version=d.snapshot.get("layout",4) if restoring else 7
	tiles = Layout.generate(rng,region,boss,layout_version)
	camp_room=not boss and (d.snapshot.camp if restoring else randf()<camp_chance(d.misses[region]))
	if camp_room:
		# Two tiles around the ward form a continuous bypass for retreating enemies.
		for x in range(-6,7):
			for y in range(-6,7):tiles[Layout.CAMP+Vector2i(x,y)]=true
	nav.region=Rect2i(0,0,44,44)
	nav.diagonal_mode=AStarGrid2D.DIAGONAL_MODE_NEVER
	nav.update()
	nav.fill_solid_region(nav.region,true)
	for tile in tiles:nav.set_point_solid(tile,false)
	locked={}
	roll_lock=0.
	roll_buffer=0.
	exhausted=false
	buffered_direction=Vector2.ZERO
	travel=Vector2.ZERO
	queued=-1
	holding=false
	camp_alarm=false
	silence=0.
	grip=0
	pos = Vector2(Layout.START)
	follow = pos
	yaw = .45
	angular_speed=0.0
	camera.size=zoom_target
	cooldown = 0
	dodge = 0
	invulnerable = 0.75
	
	var walls := {}
	var candidates := []
	for cell: Vector2i in tiles:
		
		if cell != Layout.CAMP and cell != Layout.EXIT and cell.distance_to(Layout.START)>5 and cell.distance_to(Layout.CAMP)>3 and not protected(Vector2(cell)):
			candidates.append(cell)
		for offset in [Vector2i.UP,Vector2i.DOWN,Vector2i.LEFT,Vector2i.RIGHT]:
			var edge: Vector2i = cell+offset
			if not tiles.has(edge):
				walls[edge] = true
	Scenery.new().build(dungeon,tiles,walls,index,scenery_id,boss or camp_room or layout_version<7)
	for n in 5:
		block(xyz(Vector2(Layout.EXIT)+Vector2(0,n*.23-.46),.04+n*.07),Vector3(1.45,.09,.22),GOLD.darkened(n*.1),true)
	
	warp = block(xyz(Vector2(Layout.CAMP),1.35),Vector3(.52,.52,.52),MINT,true)
	var crystal := CylinderMesh.new()
	crystal.radial_segments = 5
	crystal.rings = 1
	crystal.bottom_radius = .40
	crystal.top_radius = 0
	crystal.height = .75
	warp.mesh = crystal
	var lower := MeshInstance3D.new()
	lower.mesh = crystal
	lower.material_override = warp.material_override
	lower.rotation.z = PI
	lower.position.y = -.60
	lower.scale.y = .60
	warp.add_child(lower)
	warp.visible = not boss
	lantern(Layout.EXIT,GOLD)
	travel=Vector2.ZERO
	looking=Vector2.DOWN
	aim_hold=0.0
	queued=-1
	player=make_figure(pos,d)
	var light := OmniLight3D.new()
	light.light_color = Color("ffe1af")
	light.light_energy = 1.32
	light.omni_range = 5
	light.position=Vector3(-.34,3.12,.72)
	player.add_child(light)
	var owner:=record.ruler(region)
	if owner:preload("res://scripts/standard.gd").occupation(self,owner)
	if not boss:
		for n in 10:
			var location:Vector2=candidates.pop_at(rng.randi_range(0,candidates.size()-1))
			if layout_version<7 and n<(2 if layout_version>=6 else 4) and spaced(location):add_machine(location,Vector2.DOWN,Trap.Type.PLATE,0.)
	if restoring:shrine_used=d.snapshot.get("used",{}).duplicate()
	if not boss:
		for kind in 3:
			var at:Vector2=candidates.pop_at(rng.randi_range(0,candidates.size()-1))
			if layout_version>=7 and kind<2 and not feature(kind,[42,28][kind]):continue
			if kind==2 and not has_survivor(floor_seed):continue
			if not shrine_used.has(kind):landmark(kind,at)
		if layout_version<7:place_wall_traps(candidates)
		else:route_traps(candidates)
	if restoring:
		seen=d.snapshot.seen.duplicate()
		warp.visible=d.snapshot.camp
		for e in d.snapshot.mobs:
			if not e.id or record.find_hunter(e.id):spawn(e.duplicate(true))
		hunter_used=hunter_used or d.snapshot.get("hunter_used",false) or d.snapshot.get("escaped",false)
		for l in d.snapshot.drops:drop(l[0],l[1])
	else:populate(candidates)
	if d.ambush and not boss and not hunter_used:
		var local:=record.rivals(region,"Hunter")
		if local:make_enemy(hunter_point(candidates),local.pick_random())
	if not boss and (layout_version<7 or feature(3,34)):
		pact=d.snapshot.get("pact",{}).duplicate()
		if not pact:
			var point:=Vector2(Layout.START)+Vector2(1.55,-1.55)
			pact={"pos":point,"state":"offer","element":R.ELEMS[absi(floor_seed)%R.ELEMS.size()]}
		if pact.state=="offer":
			# The pact is a ledger, visually distinct from a warp crystal.
			var book:=Figure.Kit.new()
			book.box(0,2,0,11,4,9,"514054")
			book.box(0,5,0,8,5,6,"80566e")
			book.box(0,8,0,13,1,9,"442348")
			for s in [-1,1]:
				book.box(s*3,9,0,6,1.6,8,"ffdc9e",s*.18)
				for j in 3:book.box(s*3,9.88,j*1.6-1,4,.21,.55,"9d5060",s*.18)
			book.box(0,9.7,2,1,.4,6,"b44048")
			altar=book.finish(dungeon,"",xyz(pact.pos))
			altar.scale=Vector3.ONE*.095
			var pact_tag:=tag(altar,GOLD)
			pact_tag.position.y=14
			pact_tag.pixel_size=.08
			pact_tag.text="Bargain"
	wilds.place(self,walls)
	if warp.visible:make_ward()
	for a in d.members:add_pet(a)
	var hud_marks=preload("res://scripts/field_hud.gd").new()
	hud_marks.g=self
	ui.add_child(hud_marks)
	hud_marks.mouse_filter=Control.MOUSE_FILTER_IGNORE
	hud_marks.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var hud := panel(Vector2(22,20),295)
	hud.get_parent().mouse_filter = Control.MOUSE_FILTER_IGNORE
	var badge=lodge.row(hud)
	hud_portrait=lodge.Wardrobe.preview(badge,d,43,43,-.24)
	label(badge,d.name+"   /   "+R.CLASSES[d.job].to_upper(),14,GOLD)
	hp_bar = meter(hud,Color("d65854"),110)
	mana_bar=meter(hud,Color("748eed"),100)
	stamina_bar = meter(hud,Color("69c6ad"),100)
	health = label(hud,"",15)
	floor_label = label(hud,"",15,GOLD)
	minimap = MapView.new()
	minimap.game = self
	minimap.size = Vector2(166,166)
	ui.add_child(minimap)
	minimap.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	minimap.position = Vector2(get_viewport().get_visible_rect().size.x-188,22)
	minimap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hint = label(ui,"",17)
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	hint.offset_top=-104
	hint.offset_bottom=-76
	note=label(ui,"",19,MINT)
	note.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	note.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	note.offset_top=35
	note.offset_bottom=68
	belt=preload("res://scripts/hotbar.gd").new()
	belt.game=self
	belt.mouse_filter=Control.MOUSE_FILTER_IGNORE
	ui.add_child(belt)
	belt.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	belt.offset_left=-333
	belt.offset_right=333
	belt.offset_top=-68
	belt.offset_bottom=-14
	var quest_box:=panel(Vector2(minimap.position.x-48,219),214)
	objectives=label(quest_box,"",14)
	ignore_mouse(hud.get_parent())
	ignore_mouse(quest_box.get_parent())
	say("Guardian floor" if boss else ("Mint crystal to extract   •   Gold stairs to descend" if warp.visible else "No camp here   •   Find the gold stairs"))
	equipment_effects()
	update_camera(1)
	refresh()
	checkpoint()
	if d.pending:show_perks()
	elif not restoring:reunion()

func reunion():
	if d.members.size()>=2 or not d.returns or record.ring_count()>=5 or randf()>.52:return
	var a:Dictionary=d.returns[0]
	if randf()<.28:
		rejoin(a,false)
		return
	lodge.tab="reunion"
	var box=lodge.frame("A familiar face",false)
	var look=Beast.identity(a,a.zone,a.id)
	var speech=lodge.speaker_row(box,Speaker.BEAST+look.kind,a.name)
	lodge.text(speech,"Your companion has found you again. Accept the renewed ring?")
	lodge.btn(box,"Welcome them back",rejoin.bind(a,true),true)
	lodge.btn(box,"Decline and risk their anger",rejoin.bind(a,false))

func rejoin(a:Dictionary,accept:bool):
	d.returns.erase(a)
	if accept:
		d.members.append(a)
		add_pet(a)
		record.log_event(a.name+" found their way back to you.")
	else:
		var h:=record.hunter(region,depths[region],a.name)
		inherit_beast(h,a)
		if h:
			h.last="refused"
			h.memory.append("Refused a second chance in "+location())
			make_enemy(Vector2(7,6),h)
		record.log_event(a.name+" turned against you.")
	if frozen:lodge.close()
	checkpoint()

func ignore_mouse(n:Node):
	if n is Control:n.mouse_filter=Control.MOUSE_FILTER_IGNORE
	for child in n.get_children():ignore_mouse(child)

const SITE_NAMES=["Healing shrine","Abandoned camp","Lost survivor"]
func add_machine(at:Vector2,axis:Vector2,kind:int,offset:float):
	var trap:=Trap.new()
	dungeon.add_child(trap)
	trap.setup(at,axis,kind,offset)
	trap_plates.append(trap)

func spaced(at:Vector2)->bool:
	if layout_version<6:return true
	for machine in trap_plates:
		if machine.cell.distance_to(at)<7.:return false
	return true

func feature(key:int,chance:int)->bool:
	return hash([floor_seed,key])%100<chance

func route_traps(candidates:Array):
	# Rebuild traffic from the seed even when a landmark has already been looted.
	var traffic:={}
	for goal in [Layout.EXIT,Layout.CAMP,Vector2i(25,5),Vector2i(5,25)]:
		if not tiles.has(goal):continue
		for cell in nav.get_id_path(Layout.START,goal):
			traffic[cell]=traffic.get(cell,0)+1
	var open:={}
	for at in candidates:
		if at.distance_to(Layout.EXIT)>2.5 and at.distance_to(Layout.START)>6.:open[at]=true
	var plates:=[]
	var jets:=[]
	for at:Vector2i in open:
		var degree:=0
		for axis:Vector2i in [Vector2i.DOWN,Vector2i.UP,Vector2i.RIGHT,Vector2i.LEFT]:
			if tiles.has(at-axis):
				degree+=1
				continue
			var side:=Vector2i(-axis.y,axis.x)
			if not tiles.has(at+side) or not tiles.has(at-side):continue
			if not open.has(at+axis) or not open.has(at+axis*2):continue
			var weight:=0
			for n in 3:
				var target:=at+axis*n
				if traffic.has(target):
					weight+=3
					if traffic.has(target+side) or traffic.has(target-side):weight+=4
			jets.append([weight*100+hash([floor_seed,at,axis])%100,at,axis])
		if degree>=3 or (degree==2 and (tiles.has(at+Vector2i.UP) and tiles.has(at+Vector2i.DOWN) or tiles.has(at+Vector2i.LEFT) and tiles.has(at+Vector2i.RIGHT))):
			plates.append([traffic.get(at,0)*500+(4-degree)*100+hash([floor_seed,at])%100,at,Vector2i.DOWN])
	for pool in [jets,plates]:
		pool.sort_custom(func(a,b):return a[0]>b[0])
		var count:=0
		for option in pool:
			if not spaced(Vector2(option[1])):continue
			var mode:=Trap.Type.PLATE if pool==plates else (Trap.Type.FIRE if count%2 else Trap.Type.LANCES)
			add_machine(Vector2(option[1]),Vector2(option[2]),mode,fmod(count*1.43,Trap.PERIOD))
			count+=1
			if count==(2 if mode==Trap.Type.PLATE else 4):break

func place_wall_traps(candidates:Array):
	# Reserve the entire firing lane. No walls, camp, loot sites or intersecting jets.
	var open:Dictionary={}
	for tile in candidates:open[Vector2i(tile)]=true
	var start:=absi(floor_seed)%candidates.size()
	var count:=0
	for j in candidates.size():
		var at:=Vector2i(candidates[(j+start)%candidates.size()])
		if not open.has(at) or not spaced(Vector2(at)):continue
		for axis in [Vector2i.DOWN,Vector2i.LEFT,Vector2i.UP,Vector2i.RIGHT]:
			if tiles.has(at-axis) or not open.has(at+axis) or not open.has(at+axis*2):continue
			var mode:=Trap.Type.FIRE if count%2 else Trap.Type.LANCES
			add_machine(Vector2(at),Vector2(axis),mode,fmod(count*1.43,Trap.PERIOD))
			for n in 3:open.erase(at+axis*n)
			count+=1
			if count==(4 if layout_version>=6 else 6):return
			break

static func has_survivor(token:int)->bool:
	return absi(token)%100<12

func survivor_data()->Dictionary:
	return haven.survivor(floor_seed,region,depths[region],REGIONS[region])

func landmark(kind:int,at:Vector2):
	var base:=block(xyz(at,.12),Vector3(1.1,.24,1.1),Color("65515a"))
	var parts:=[]
	match kind:
		0,1:
			var site:=preload("res://scripts/masonry.gd").prop(dungeon,xyz(at,.24),kind)
			parts.append(site)
		2:
			var person:=survivor_data()
			var npc:=make_figure(at,person.look,person.role)
			npc.position.y=.24
			npc.scale=Vector3.ONE*.86
			parts.append(npc)
			var marker:=tag(npc.label_anchor,GOLD)
			marker.position.y=.46
			marker.text="!  "+person.name
	for part in parts:part.reparent(base)
	sites.append({"kind":kind,"pos":at,"body":base})

func nearby()->Dictionary:
	var closest:Dictionary={}
	var distance:=minf(1.55,pos.distance_to(Vector2(Layout.EXIT)))
	for site in sites:
		var gap:float=site.pos.distance_to(pos)
		if gap<distance and clear_path(site.pos,pos):
			closest=site
			distance=gap
	return closest

func visit(site:Dictionary):
	var k:int=site.kind
	shrine_used[k]=true
	site.body.queue_free()
	sites.erase(site)
	audio.cue("gain")
	match k:
		0:
			record.heal()
			say("The shrine restores your strength.")
		1:
			if randf()<.18:
				drop(site.pos,record.item(depths[region],randi()%5))
				say("You find equipment in the abandoned camp.")
			else:
				d.mats[0]+=2
				d.mats[1]+=1
				say("Salvaged two wood and one ore.")
		2:
			d.rescue=true
			var person:=survivor_data()
			show_speech({"portrait":Speaker.traveler(person),"title":person.name+"   /   Survivor","quote":Conversation.next_line(d,"rescue"+str(region),[Conversation.RESCUE[region],"Please clear the way to the stairs. I can follow you home.","I can follow your tracks. Clear the way to the stairs for me."]),"color":"8ae2c1","low":true})
	checkpoint()

const Camp=preload("res://scripts/encampment.gd")

func protected(at:Vector2)->bool:
	var gap:Vector2=(at-Vector2(Layout.CAMP)).abs()
	return camp_room and maxf(gap.x,gap.y)<=4.5

func post_nearby()->Dictionary:
	if camp_alarm:return {}
	for post in staff:
		if pos.distance_to(post.pos)<1.46:return post
	return {}

func camp_heal():
	if not camp_open or post_nearby().get("index",-1)!=3 or shrine_used.has(9):return
	shrine_used[9]=true
	record.heal()
	checkpoint()
	lodge.close()
	say("Vera restored your strength.")

func make_ward():
	lantern(Layout.CAMP,MINT)
	for i in 4:
		var width:float=[1.18,.92,.53,.78][i]
		block(xyz(Vector2(Layout.CAMP),[.09,.26,.61,.98][i]),Vector3(width,.56 if i==2 else .17,width),Color("52465b") if i!=3 else GOLD)
	if camp_room:Camp.furnish(self)

# -1 reserves a single camp-free floor following a crystal in this region.
static func camp_chance(misses:int)->float:
	return 0. if misses<0 else minf(.4,.1+.05*misses)

func hunter_point(candidates:Array)->Vector2:
	var far:=candidates.filter(func(c):return c.distance_to(Layout.EXIT)>=10 and c.distance_to(Layout.START)>9)
	return Vector2(far.pick_random())

func populate(candidates:Array):
	var depth:int=depths[region]
	var hunters:=record.rivals(region,"Hunter")
	if hunters.is_empty():hunters=[record.hunter(region,depth)]
	var ruler:=record.ruler(region)
	if boss:
		make_enemy(Vector2(Layout.CAMP),ruler,true)
		return
	warp.visible=camp_room
	d.misses[region]=-1 if warp.visible else d.misses[region]+1
	candidates=candidates.filter(func(c):return c.x>10 or c.y>10)
	for n in mini(54,27+depth):
		var at:=Vector2(candidates.pop_at(rng.randi_range(0,candidates.size()-1)))
		var skin:int=[-1,region,5+((n+region)%4),region][n%4]
		if n in [3,7,11]:
			var local:Array=[[19,21],[22,23],[20,19],[24,20],[21,23]][region]
			skin=local[(floor_seed+(n-3)/4)%2]
		make_enemy(at,{},false,skin)
	var guards:=record.rivals(ruler.region if ruler else region,"Guard")
	var quarry:=record.find_hunter(d.get("quarry",-1))
	var tracked:bool=quarry and (hunters.has(quarry) or guards.has(quarry))
	if (depth==2 or randf()<(.68 if tracked else .34)) and (not record.rings("Warding ring") or randf()<.2):
		make_enemy(hunter_point(candidates),quarry if tracked else Feud.select(record,guards if guards and randf()<.3 else hunters))

func make_enemy(at:Vector2,h:={},guardian:=false,skin:=-1):
	if protected(at):at=Vector2(15,10)
	var rank:int=maxi(depths[region],h.get("strength",0))
	if not guardian and not h:rank=maxi(1,rank+randi_range(-2,2))+(randi_range(5,9) if randf()<.025 else 0)
	var life:int=(160 if guardian else 68 if h else 30)+rank*(13 if guardian else 6)
	if h.get("title","")=="Mad":life+=20
	if skin in [0,2,4,6,7]:life=roundi(life*.74)
	if skin in [5,8,19]:life=roundi(life*1.32)
	spawn({"skin":skin,"pos":at,"hp":life,"max":life,"wind":0.0,"rest":0.0,"scale":1.75 if guardian else 1.22 if h else .91,
		"guardian":guardian,"id":h.get("id",0),"rank":rank,"name":h.get("name",GUARDIANS[region] if guardian else R.MOB[region] if skin<0 else Beast.NAMES[skin]),
		"fire":0.0,"ice":0.0,"stun":0.0,"flash":0.0,"met":false,"flee":0.0,"tested":false,"pulse":3.0})

func tag(body:Node3D,tint:Color)->Label3D:
	var l:=Label3D.new()
	l.billboard=BaseMaterial3D.BILLBOARD_ENABLED
	l.pixel_size=.008
	l.font_size=25
	l.outline_size=8
	l.modulate=tint
	l.position.y=1.08
	body.add_child(l)
	return l

func spawn(e:Dictionary):
	if banner in ["FLOOR CLEARED","PARTIAL CLEARED   /   +1 POTION"]:banner_time=0.
	var rival:=record.find_hunter(e.id)
	if not e.has("defiant"):e.defiant=not rival and not e.guardian and randf()<.035
	e.roam_until=0.
	e.next_rush=0.
	e.trap_time=0.
	e.alert=false
	if rival:Feud.prepare(rival)
	if rival and e.guardian:e.art_id=rival.art_id
	if rival and not e.guardian:
		e.art_id=record.signature(rival)
		if hunter_used or boss:return
		hunter_used=true
		if not e.has("hunt"):
			e.hunt=true
			var life:int=205+e.rank*17+int(rival.title=="Mad")*45
			e.hp=ceili(float(e.hp)*life/e.max)
			e.max=life
			e.pulse=1.65
	if rival:
		e.scale+=.065*rival.stage if not e.has("crowned") else 0.0
		e.crowned=true
	e.look=Beast.identity(rival,region,rival.id) if rival else Beast.identity(e,region,hash([floor_seed,e.pos,enemies.size()]),e.guardian)
	dress_enemy(e,rival)
	e.body.visible=false
	enemies.append(e)

func dress_enemy(e:Dictionary,rival:Dictionary):
	var model:=Beast.new()
	dungeon.add_child(model)
	model.scale=Vector3.ONE*e.scale
	model.build(e.look,rival.get("role",""),false,rival.get("art_id",-1))
	if rival and rival.stolen:model.trophy(rival.stolen.back())
	model.last=e.pos
	model.animate(0,e.pos,pos-e.pos)
	e.body=model
	e.tag=tag(model,GOLD if e.id or e.guardian else Color("ff9282"))
	e.tag.visible=false
	e.tag.position.y=maxf(2.25 if rival or e.guardian else 1.91,(model.height+model.head.position.y+6.)*model.size_y)

func inherit_beast(h:Dictionary,source:Dictionary):
	if not h:return
	if not source.has("look"):Beast.identity(source,source.zone,source.id,source.get("art",-1) in range(5))
	h.look=source.look.duplicate(true)
	h.stage=h.look.stage
	if source.has("loyalty"):
		if source.has("former"):
			var previous:Dictionary=source.former
			for key in ["title","origin","memory","last_words","spoke_at","art_id","resist","reads","counter","meetings","escapes","wins","retreats","feud"]:
				if previous.has(key):h[key]=previous[key]
			h.strength=maxi(h.strength,previous.strength)
			h.last="parted"
		else:h.origin="Once fought beside "+d.name
		h.memory.append("Served "+d.name+" before returning to the wild.")
		Feud.prepare(h)

func pet_model(a:Dictionary,at:Vector2,factor:float)->Beast:
	var body:=Beast.new()
	dungeon.add_child(body)
	body.scale=Vector3.ONE*factor
	body.build(Beast.identity(a,a.zone,a.id,a.get("art",-1) in range(5)),"",true)
	body.last=at
	body.animate(0,at,Vector2.DOWN)
	return body

func say(message: String):
	note.text = message
	notice_time = 3.0

# A single pulse on the empty track stays visible when the fill reaches zero.
func pulse_bar(bar:ProgressBar):
	if not is_instance_valid(bar) or bar.has_meta("pulse"):return
	var track:=bar.get_theme_stylebox("background") as StyleBoxFlat
	var fill:=bar.get_theme_stylebox("fill") as StyleBoxFlat
	var tint:=fill.bg_color
	var base:=track.bg_color
	var pulse:=bar.create_tween()
	bar.set_meta("pulse",true)
	track.bg_color=base.lerp(tint,.29)
	track.border_color=tint.lightened(.69)
	track.set_border_width_all(2)
	track.set_content_margin_all(0.)
	fill.bg_color=tint.lightened(.62)
	pulse.set_parallel()
	pulse.tween_property(track,"bg_color",base,.45).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	pulse.tween_property(fill,"bg_color",tint,.45)
	pulse.tween_property(track,"border_color",base,.45).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	pulse.chain().tween_callback(track.set_border_width_all.bind(0))
	pulse.chain().tween_callback(bar.remove_meta.bind("pulse"))

func spend(energy:float,mana:float)->bool:
	var short_sp:=stamina<energy
	var short_mp:bool=d.mp<mana
	if short_sp:pulse_bar(stamina_bar)
	if short_mp:pulse_bar(mana_bar)
	if short_sp or short_mp:
		say("Need %d stamina and %d MP"%[energy,mana] if short_sp and short_mp else "Need %d stamina"%energy if short_sp else "Need %d MP"%mana)
		notice_time=.85
		return false
	stamina-=energy
	d.mp-=mana
	if energy>0 and stamina<=0:
		exhausted=true
		pulse_bar(stamina_bar)
	if mana>0 and d.mp<=0:pulse_bar(mana_bar)
	return true

func meter(parent: Node,color: Color,limit: int) -> ProgressBar:
	var gauge := ProgressBar.new()
	gauge.max_value = limit
	gauge.show_percentage = false
	gauge.custom_minimum_size = Vector2(235,12)
	var bg := StyleBoxFlat.new()
	bg.bg_color = Color("383142")
	gauge.add_theme_stylebox_override("background",bg)
	var ink := StyleBoxFlat.new()
	ink.bg_color = color
	gauge.add_theme_stylebox_override("fill",ink)
	parent.add_child(gauge)
	return gauge

func make_figure(at:Vector2,data:Dictionary,role:=-1)->Figure:
	var f:=Figure.new()
	dungeon.add_child(f)
	f.position=xyz(at)
	f.dress(data,role)
	var shade:=MeshInstance3D.new()
	var disk:=CylinderMesh.new()
	disk.top_radius=.5
	disk.bottom_radius=.5
	disk.height=.008
	disk.radial_segments=16
	shade.mesh=disk
	shade.position.y=.04
	shade.scale.z=.71
	var shadow_material:=StandardMaterial3D.new()
	shadow_material.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	shadow_material.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	shadow_material.albedo_color=Color("100b21bc")
	shade.material_override=shadow_material
	f.add_child(shade)
	return f

func equipment_effects():
	if is_instance_valid(player):
		player.dress(d)
		if last_style!=player.style:
			melee.clear()
			quick_draw=false
			chain=0.
			queued=-1
			last_style=player.style
	if is_instance_valid(hud_portrait):hud_portrait.dress(d)
	for a in d.members:pet_gear(a)

func refresh():
	var bars:=[hp_bar,mana_bar,stamina_bar]
	for i in 3:
		bars[i].max_value=cap[i]
		bars[i].value=[hp,d.mp,stamina][i]
	health.text="HP %d / %d    MP %d    STA %d\nLv %d    XP %d / %d    %d G"%[ceili(hp),cap[0],floori(d.mp),floori(stamina),d.level,d.xp,record.need(),d.cash]
	floor_label.text="%s   /   F%d   /   %d foes"%[REGIONS[region],depths[region],enemies.size()]
	floor_label.text+="\n"+Scenery.NAMES[region][scenery_id]
	for a in d.members:floor_label.text+="\n%s   %d HP"%[a.name,a.hp]
	objectives.text=""
	for mob in enemies:
		if mob.flee>0:objectives.text+=mob.name+" → stairs!\n"
	for q in d.quests:objectives.text+=R.TASKS[q.kind]+"  %d/%d\n"%[q.done,q.target]
	if d.get("rescue",false):objectives.text+="Rescue   •   Clear floor\n"
	if pact.get("state")=="sealed":objectives.text+="Pact   •   %d left"%enemies.size()
	objectives.get_parent().get_parent().visible=not objectives.text.is_empty()
	belt.queue_redraw()
	if player.style=="Yew bow" and (holding or quick_draw):
		hint.text="Full draw   •   Release to pierce   /   16 stamina + 10 MP" if charge>=Figure.DRAW_TIME else "Drawing   %d%%   •   Release for 6 stamina"%floori(100.*charge/Figure.DRAW_TIME)
		if charge>=Figure.DRAW_TIME and (stamina<16 or d.mp<10):hint.text="Full draw   •   Need 16 stamina and 10 MP"
	elif wilds.trail.near():hint.text="[E]  Read the fallen scout’s orders"
	elif at_altar():hint.text="[E]  Hear the bargain"
	elif post_nearby():
		hint.text="[E]  Talk to "+Camp.PEOPLE[post_nearby().index]+"   •   "+Camp.ROLE[post_nearby().index]
	elif at_crystal():
		hint.text = "[E]  Observe the warp crystal"
	elif pos.distance_to(Vector2(Layout.EXIT))<1.8 and not nearby():
		if boss and enemies:hint.text="Defeat the guardian to unseal these stairs"
		elif enemies:hint.text="[E]  Descend   •   %d remaining   •   No perk credit"%enemies.size()+("   •   Rescue lost" if d.get("rescue",false) else "")
		elif full_clear():hint.text="[E]  Descend   •   "+("Choose a perk" if d.clears+1>=record.threshold() else "Perk progress   %d / %d"%[d.clears+1,record.threshold()])
		else:hint.text="[E]  Descend   •   Hunter escaped   •   No perk credit"
	else:
		var site:=nearby()
		hint.text="[E]   Hear the bargain" if at_altar() else "[E]  "+SITE_NAMES[site.kind] if site else "Click / hold   Attack      Space   Roll      T   Lock      M   Map      I   Pack      P   Party      Esc   Pause"
	minimap.queue_redraw()

func update_camera(dt: float):
	follow = follow.lerp(pos,1.-exp(-dt*10.))
	var mouse := get_viewport().get_mouse_position()
	var width := get_viewport().get_visible_rect().size.x
	var delta := clampf((mouse.x/width-.5)*2,-1,1)
	var target:=0.0
	if absf(delta)>.84 and mouse.x>0 and mouse.x<width and dt<.5:
		target=signf(delta)*smoothstep(.84,1.,absf(delta))*1.48
	angular_speed=lerpf(angular_speed,target,1.-exp(-dt*12))
	yaw+=angular_speed*dt
	camera.size=lerpf(camera.size,zoom_target,1.-exp(-dt*14))
	camera.position = xyz(follow)+Vector3(0,lerpf(8.,13.,smoothstep(5.,11.,camera.size)),13).rotated(Vector3.UP,yaw)
	var lift:=.8*(1.-smoothstep(5.,11.,camera.size))
	camera.position.y+=lift
	camera.look_at(xyz(follow,lift))
	var hit = Plane(Vector3.UP,0).intersects_ray(camera.project_ray_origin(mouse),camera.project_ray_normal(mouse))
	if hit != null:
		var offset:=Vector2(hit.x,hit.z)-pos
		if offset.length()>.24:aim=offset.normalized()

func clear_path(a: Vector2,b: Vector2) -> bool:
	var steps := ceili(a.distance_to(b)*4)
	for n in range(1,steps):
		if not tiles.has(Vector2i(a.lerp(b,float(n)/steps).round())):
			return false
	return true

func valid(point: Vector2, is_player: bool) -> bool:
	for off in [Vector2(.24,.24),Vector2(-.24,.24),Vector2(.24,-.24),Vector2(-.24,-.24)]:
		if not tiles.has(Vector2i((point+off).round())):
			return false
	if is_player and dodge<=0:
		for post in staff:
			if point.distance_to(post.pos)<.51:return false
		for e in enemies:
			if point.distance_to(e.pos)<(.49 if e.body.kind==21 else .62):
				return false
	return true

func steer(current:Vector2,target:Vector2,dt:float)->Vector2:
	if target==Vector2.ZERO:return current.move_toward(Vector2.ZERO,dt*56.)
	var rate:=29. if current.dot(target)>=0 else 53.
	return current.move_toward(target,dt*rate)

func move(point: Vector2, amount: Vector2, is_player := false) -> Vector2:
	if valid(point+Vector2(amount.x,0),is_player):
		point.x += amount.x
	if valid(point+Vector2(0,amount.y),is_player):
		point.y += amount.y
	return point


func popup(at:Vector2,words:String,color:Color):
	var l:=tag(dungeon,color)
	l.position=xyz(at,1.3)
	l.text=words
	var t:=l.create_tween()
	t.tween_property(l,"position:y",2.3,.55)
	t.tween_callback(l.queue_free)

func strike(heavy:bool,held:=0.,mercy:=false):
	if silence>0 or dodge>0:return
	if mercy and not record.skill("Mercy Hit"):return say("Unlock Mercy Hit in Skills")
	if cooldown>0:
		if cooldown<.24:
			queued=int(heavy)
			queued_hold=held
			queued_mercy=mercy
			queue_time=.26
		return
	var w:=record.equipped(0)
	var cost:=16 if heavy else 5
	if w.name=="Yew bow":
		var effort:=16 if heavy else 6
		if not spend(effort,10 if heavy else 0):return
	elif d.job==2:
		if not spend(0,cost):return
	elif heavy and not spend(18,0):return
	roll_lock=.0 if heavy else .05
	combo=(combo+1)%3 if chain>0 else 0
	audio.swing(Figure.Kit.ITEMS.find(w.name),heavy,combo,d)
	last_style=w.name
	aim_hold=.41
	var speed:float=1+.06*w.speed+.01*record.rings("Haste ring")+.15*int(w.title=="Swift" or w.elem=="Lightweight")+.1*int(d.job==2 and d.kind==2)
	cooldown=(.53 if heavy else .32)*(1.25 if w.name in R.OTHER else 1.0)*(1.45 if stamina<8 else 1.0)/speed
	player.strike(heavy,combo,held)
	if d.job==0 or w.name=="Crossbow":
		var pace:=clampf(speed,.75,1.42)
		cooldown=player.duration*(1.28 if stamina<8 else 1.)/pace
		player.duration=cooldown
	elif w.name=="Yew bow":
		cooldown=maxf(.23,cooldown)
		player.duration=minf(player.duration,cooldown)
	else:player.duration=minf(player.duration,cooldown)
	chain=cooldown+.82
	aim_hold=maxf(aim_hold,player.duration)
	release_aim=aim
	player.attack=player.duration
	var crit:=randf()<.06+.03*record.skill("Mastery")
	var multiplier:=2.15 if heavy else 1.35 if combo==2 else 1.0
	if w.name=="Yew bow" and not heavy:
		multiplier=lerpf(1.,1.86,clampf((held-Figure.QUICK_DRAW)/(Figure.DRAW_TIME-Figure.QUICK_DRAW),0.,1.))
		if combo==2:multiplier*=1.13
	var power:=roundi(record.damage()*multiplier*(1.7 if crit else 1.0))
	var color:=Color(R.COLORS[w.elem]) if w.elem else [GOLD,MINT,Color("c599ff")][d.job] as Color
	if w.name=="Sun totem" and not w.elem:color=Color("ffab3e")
	w.uses+=1
	if w.traits.size()<2 and w.uses>20 and randf()<.004*w.uses:
		var trait_name:String=R.TRAITS.pick_random()
		if not w.traits.has(trait_name):
			w.traits.append(trait_name)
			w.uses=0
			sync_in()
			say("Weapon acquired "+trait_name)
	if d.job!=0:
		var bolt:=projectile(w.name,color,heavy)
		bolt.rotation.y=atan2(aim.x,aim.y)
		shots.append({"node":bolt,"pos":pos,"dir":aim,"time":.85,"heavy":heavy,"power":power,"elem":w.elem,"crit":crit,"mercy":mercy,"hit":[],"physical":d.job==1})
		return
	melee={"power":power,"heavy":heavy,"elem":w.elem,"crit":crit,"mercy":mercy,"hit":[],"phase":0.,
		"thrust":player.thrust(),"spin":combo==2 and w.name=="Shortsword","over":combo==2 and w.name=="Greatsword",
		"side":-1. if combo==1 else 1.,"aim":aim}

func contact():
	if not melee:return
	var m:=melee
	var t:=1.-player.attack/player.duration
	if t<Figure.CUT_START:return
	if not m.get("smash",false):
		m.smash=true
		wilds.smash(pos,2.4 if m.heavy else 1.97,true)
	var phase:=Figure.cut_phase(t)
	var arc:=.5 if m.thrust else 1.71 if m.heavy else 1.28
	var previous:float=m.phase
	m.phase=phase
	# Sweep the interval since the last physics tick to catch fast edges.
	for e in enemies.duplicate():
		if m.hit.has(e):continue
		var delta:Vector2=e.pos-pos
		if delta.length()>=(2.65 if m.heavy else 2.06)+(.48 if m.thrust else 0.)+(.36 if e.body.kind==21 else 0.) or not clear_path(pos,e.pos):continue
		var angle:float=m.aim.angle_to(delta)
		var target:float
		if m.spin:target=fposmod(.93-angle,TAU)/TAU
		else:
			if absf(angle)>arc+(.26 if e.body.kind==21 else 0.):continue
			angle=clampf(angle,-arc,arc)
			target=.61 if m.over or m.thrust else .5+.5*angle*m.side/arc
		if target<previous-.07 or target>phase+.07:continue
		m.hit.append(e)
		hit(e,m.power,m.elem,m.heavy,m.crit,m.get("mercy",false),true)
	if phase>=1.:melee={}

func draw_input(dt:float):
	if player.style=="Yew bow":
		if (quick_draw or holding) and cooldown<=0.:
			charge=minf(Figure.DRAW_TIME,charge+dt)
			if quick_draw and charge>=Figure.QUICK_DRAW:
				quick_draw=false
				strike(charge>=Figure.DRAW_TIME,charge)
				charge=0.
	elif holding:charge+=dt

func projectile(style:String,color:Color,strong:bool)->Node3D:
	var root:=Node3D.new()
	dungeon.add_child(root)
	root.position=xyz(pos,.91)
	var k:=Figure.Kit.new()
	var tint:=color.to_html(false)
	match style:
		"Yew bow","Crossbow":
			var bolt:=style=="Crossbow"
			var w:=.105 if bolt else .052
			k.box(0,0,0,w,w,.66 if bolt else .92,"c4e2dc")
			k.box(0,0,.38,w*2,w*2,.26,tint)
			for s in [-1,1]:k.box(.057*s,0,-.32,.076,.13,.21,tint)
		"Ash staff":
			k.box(0,0,0,.22,.22,.46,tint,.78)
			for i in 4:k.box(.15*cos(i*PI/2),.15*sin(i*PI/2),-.19,.065,.065,.41,"eee3ff")
		_:
			for j in 8:
				var a:=j*PI/4
				k.box(cos(a)*.19,sin(a)*.19,0,.22,.09,.12,tint,a)
			k.box(0,0,0,.21,.21,.22,"fff8b2",.785)
	var shape:=k.finish(root)
	if strong:shape.scale*=1.38
	return root

func fly(dt:float):
	for s in shots.duplicate():
		s.time-=dt
		var last:Vector2=s.pos
		s.pos+=s.dir*dt*(14 if s.physical else 10)
		s.node.position=xyz(s.pos,.91)
		if not s.physical:s.node.get_child(0).rotate_z(dt*10.)
		wilds.smash(s.pos,.61)
		if s.time>0 and tiles.has(Vector2i(s.pos.round())):
			for e in enemies.duplicate():
				if s.hit.has(e) or e.pos.distance_to(Geometry2D.get_closest_point_to_segment(e.pos,last,s.pos))>(.92 if e.body.kind==21 else .62)*e.scale:continue
				s.hit.append(e)
				if not s.physical and s.heavy:
					var wave:=block(xyz(s.pos,.2),Vector3(.2,.06,.2),Color("c29bff"),true)
					var t:=wave.create_tween()
					t.tween_property(wave,"scale",Vector3(15,1,15),.13)
					t.tween_callback(wave.queue_free)
					for other in enemies.duplicate():
						if other.pos.distance_to(s.pos)<2.25 and clear_path(other.pos,s.pos):hit(other,s.power,s.elem,true,s.crit,s.get("mercy",false),true)
				else:hit(e,s.power,s.elem,s.heavy,s.crit,s.get("mercy",false),true)
				if not s.physical or not s.heavy:
					s.time=0
					break
			if s.time>0:continue
		s.node.queue_free()
		shots.erase(s)

func hit(e:Dictionary,power:int,elem:="",heavy:=false,crit:=false,mercy:=false,player_hit:=false):
	var h:=record.find_hunter(e.id)
	if h and player_hit:
		if Feud.learn(h,d.job):
			announce_rival(h,Feud.ANSWERS[d.job])
			popup(e.pos,Feud.READS[d.job],GOLD)
			record.log_event(h.name+" learned "+Feud.READS[d.job]+".")
		if h.counter==0 and not heavy and d.job==0:power=roundi(power*.68)
		if h.art_id==1 and heavy:power=roundi(power*.84)
		if h.counter==2 and d.job==2 and clock>=e.get("next_echo",0.):
			e.next_echo=clock+4.
			warn_zone(pos,1.12,.96,e)
	if h and elem:
		power=roundi(power*(1.0-h.resist.get(elem,0.0)))
		h.resist[elem]=minf(.55,h.resist.get(elem,0.0)+.04)
	if elem==["Lightning","Frost","Fire","Darkness","Light"][region]:power=roundi(power*1.3)
	match elem:
		"Fire":e.fire=3.0
		"Frost":e.ice=2.4
		"Lightning":e.stun=.36
		"Light":hp=minf(cap[0],hp+2)
		"Darkness":power+=ceili((e.max-e.hp)*.1)
	if heavy and not e.guardian and not h:
		e.wind=0.0
		e.rest=.45
	power=Beast.defense(e.look,power)
	e.alert=true
	if mercy:
		e.fire=0.
		power=mini(power,e.hp-1)
	e.hp-=power
	if player_hit and power>0:
		if crit:impact_pause=.042
		if heavy and not h and not e.guardian and e.hp>0:
			e.push=pos.direction_to(e.pos)*3.6
	if e.hp<=0 and e.get("defiant",false) and not e.get("revived",false):
		e.revived=true
		e.hp=ceili(e.max*.25)
		popup(e.pos,"Death Defiance",MINT)
	if h and h.title in ["Brave","Cunning"] and e.hp>0 and e.hp<e.max*.3 and not e.get("last",false):
		e.last=true
		e.rank+=maxi(4,ceili(e.rank*.25))
		e.pulse=.2
		popup(e.pos,"Last Stand",GOLD)
	audio.creature(e.body.kind,pos.distance_to(e.pos),crit)
	if heavy or crit or e.hp<=0:aftermath.bleed(self,e.pos,e.body.kind)
	if (h or e.guardian) and e.hp>0 and e.hp<=.30*e.max and not e.get("checked_wound",false) and Beast.wound(e,randf()):
		e.body.scar(e.look.scar)
		var event:String=e.name+" suffered a permanent injury — "+Beast.SCARS[e.look.scar]
		if h:h.memory.append(event)
		record.log_event(event)
		say(event)
	wilds.burst(e.pos,Color(R.COLORS.get(elem,"ffca82")))
	e.flash=.13
	popup(e.pos,str(power)+("!" if crit else ""),GOLD if crit else Color.WHITE)
	combat=3.0
	if e.hp<=0:remove_enemy(e,false)

func drop(at:Vector2,data:Dictionary):
	var node:=Node3D.new()
	dungeon.add_child(node)
	node.position=xyz(at,.46)
	if data.has("slot"):
		var k:=Figure.Kit.new()
		k.equip(data)
		var piece:=k.finish(node)
		piece.position.y=-.15 if data.slot==0 else 0.
		piece.scale=Vector3.ONE*(.049 if data.slot==0 else .067)
		piece.rotation.z=-.52
		if data.name in R.RELICS:tag(node,GOLD).text="✦  "+data.name
		elif data.slot>=5:tag(node,Color("ff99eb")).text=data.name+"  ✦"
	else:
		var crystal:=block(Vector3.ZERO,Vector3(.28,.4,.28),Color(R.COLORS[data.elem]),true)
		crystal.reparent(node,false)
		crystal.rotation.z=PI/4
	loot.append({"pos":at,"data":data,"node":node})

func collect():
	for l in loot.duplicate():
		if pos.distance_to(l.pos)>1.45 or record.used()>=record.capacity():continue
		if l.data.has("slot"):
			d.bag.append(l.data)
			say("Found "+record.name_of(l.data))
		else:
			d.crystals.append(l.data)
			say("Found "+l.data.elem+" crystal")
		l.node.queue_free()
		loot.erase(l)

func remove_enemy(e:Dictionary,bound:bool):
	Feud.observe(d,e,"bound" if bound else "slain")
	var h:=record.find_hunter(e.id)
	enemies.erase(e)
	if bound:e.body.queue_free()
	else:aftermath.down(self,e)
	if h:
		Feud.remember(record,h,"bound" if bound else "slain",location())
		Feud.settle(record,h,bound)
		for it in h.stolen:drop(e.pos,it)
		if h.role=="Overlord":record.vacate(h)
		d.rivals.erase(h)
		record.log_event(("Bound " if bound else "Defeated ")+e.name+" in "+REGIONS[region]+".")
		if not bound and enemies and not boss:
			for other in enemies:
				if other.id or other.pos.distance_to(e.pos)>5:continue
				var avenger:=record.hunter(region,e.rank+1)
				if avenger:
					inherit_beast(avenger,other)
					avenger.feud=h.name
					avenger.origin="Witnessed the fall of "+h.name
					avenger.memory.append("Swore vengeance in "+REGIONS[region])
					say(avenger.name+" will hunt you on a later floor.")
				break
	if not bound:
		if randf()<.006:
			d.bones+=1
			say("Homeward Bone   •   H to return to Stonehaven")
		d.kills+=1
		record.progress(0)
		record.gain(48 if e.guardian else 12,18 if e.guardian else 5)
		d.cash+=4+depths[region]+int(e.guardian)*40
		var resource:float=randf()
		d.mats[0 if resource<.36 else 1 if resource<.72 else 2 if resource<.88 else 3]+=1
		var award:=R.reward(randf()) if not (h or e.guardian) else ""
		if award=="supply" and record.used()<record.capacity():d.items[[0,1,2,3,4,5].pick_random()]+=1
		if award=="relic":drop(e.pos,record.relic(depths[region],R.RELICS.keys().pick_random()))
		if award=="cosmetic":drop(e.pos,record.accessory(depths[region],randi_range(0,2)))
		if h or e.guardian or award=="gear":
			var prize:=record.item(depths[region],randi()%5,false,3 if h and e.guardian else 2 if h and h.meetings>=3 else 1 if h else 0)
			if h:
				prize.taken_from=h.name
				prize.history.append("Won from "+h.name+" in "+location())
			drop(e.pos,prize)
		if award=="crystal" or (e.guardian and randf()<.25):drop(e.pos,{"elem":R.ELEMS.pick_random(),"quality":randi_range(1,3),"id":record.serial()})
		if e.guardian or h:record.progress(3)
		sync_in()
	resolve_floor()
	if boss and enemies.is_empty():
		for attack in warnings:attack.node.queue_free()
		warnings.clear()
		d.misses[region]=-1
		warp.visible=true
		make_ward()
		say("The seal breaks. Return to the crystal or descend.")
	elif enemies.is_empty():
		if pact.get("state")=="sealed":pay_pact(e.pos)
		elif d.snapshot.get("escaped",false):say("The hunter escaped. Descend without a full clear.")
		else:say("Floor cleared! Descend to claim progress.")

func bind_chance(target:Dictionary)->float:
	return clampf(.15+.73*(1.0-float(target.hp)/target.max)+.05*record.skill("Binding")+.12*int(target.stun>0 or target.ice>0)-.17*int(target.guardian or target.id),.03,.98)

func bind_block(target:Dictionary)->String:
	if d.items[4]<=0:return "No domination rings"
	if d.members.size()>=2:return "Party full • Visit the farm"
	if record.ring_count()>=5:return "Free an accessory slot first"
	if not target or not enemies.has(target):return "Move closer to a creature"
	if record.find_hunter(target.id).get("betrayed",false):return "Betrayer • Cannot bind"
	if pos.distance_to(target.pos)>=3.5:return "Move closer to bind"
	if not clear_path(pos,target.pos):return "Line of sight blocked"
	return ""

func offer_bind():
	var target:Dictionary=locked
	if not target:
		var distance:=3.5
		for e in enemies:
			var gap:float=e.pos.distance_to(pos)
			if gap<distance and clear_path(pos,e.pos):
				target=e
				distance=gap
	var reason:=bind_block(target)
	if reason:return say(reason)
	var chance:=bind_chance(target)
	var box=lodge.frame("Domination")
	var info=lodge.speaker_row(box,Speaker.BEAST+target.body.kind,target.name+"   /   Lv %d"%target.rank)
	var line=lodge.row(info)
	lodge.text(line,"%d%% chance"%roundi(chance*100),24,MINT)
	lodge.text(line,"   %d / %d HP"%[ceili(target.hp),target.max],18)
	var effects=["Binding +%d%%"%(record.skill("Binding")*5),"Wounds +%d%%"%roundi(73*(1.-float(target.hp)/target.max))]
	if target.stun>0 or target.ice>0:effects.append("Disabled +12%")
	if target.guardian or target.id:effects.append("Boss −17%")
	lodge.text(info,"Base 15%   •   "+"   •   ".join(effects),15)
	if target.get("defiant",false):lodge.text(info,"Death Defiance   •   Retained when bound",15,GOLD)
	lodge.text(info,"%d rings left   /   %d of 2 companions   /   %d of 5 slots used"%[d.items[4],d.members.size(),record.ring_count()],15)
	lodge.text(box,"Each attempt costs one ring, even on failure. Chance is limited to 3–98%.",16,GOLD)
	lodge.btn(box,"Spend 1 ring   /   Attempt domination",bind_pet.bind(target,chance),true)
	lodge.btn(box,"Keep the ring",lodge.close)

func bind_pet(e:Dictionary,chance:float):
	if d.members.size()>=2 or d.items[4]<=0 or not enemies.has(e):return
	d.items[4]-=1
	lodge.close()
	if randf()<chance:
		var life:int=55+d.level*5+int(e.guardian)*40
		var a:={"id":record.serial(),"zone":region,"name":e.name,"title":record.find_hunter(e.id).get("title",R.PERSONALITY.pick_random()),"hp":life,"max":life,"loyalty":50,"training":0,"trait":"","cmd":"Follow","skin":e.get("skin",-1),"art":5 if e.id else region if e.guardian else -1}
		a.defiant=e.get("defiant",false)
		a.look=e.look.duplicate(true)
		var former=record.find_hunter(e.id)
		if former:
			Feud.prepare(former)
			a.former=former.duplicate(true)
			a.former.stolen=[]
			a.former.memory.append("Bound to "+d.name+" at "+location())
		d.members.append(a)
		add_pet(a)
		audio.cue("bind")
		remove_enemy(e,true)
		record.progress(2)
		say(a.name+" joined your party.")
	else:
		var rival:=record.find_hunter(e.id)
		if rival:Feud.remember(record,rival,"ring",location())
		say("The ring shattered.")
	checkpoint()

func add_pet(a:Dictionary):
	var body:=pet_model(a,pos,1.04 if a.get("look",{}).get("kind",-1)==21 else .82)
	var mark:=tag(body,Color("46aeff"))
	mark.position.y=2.2
	mark.text=""
	pets[a.id]={"body":body,"pos":pos,"rest":0.0,"pieces":[]}
	pet_gear(a)

func pet_gear(a:Dictionary):
	if not pets.has(a.id):return
	var pet:Dictionary=pets[a.id]
	for old in pet.pieces:old.queue_free()
	pet.pieces.clear()
	for key in ["weapon","ring"]:
		if not a.get(key,{}):continue
		var model:=Figure.Kit.new()
		model.equip(a[key])
		var part:=model.finish(pet.body)
		part.scale=Vector3.ONE*.075
		part.position=Vector3(.68,.59,.3) if key=="weapon" else Vector3(-.49,.95,.38)
		part.rotation.z=-.65 if key=="weapon" else 0.
		pet.pieces.append(part)

func companions(dt:float):
	for a in d.members.duplicate():
		var p:Dictionary=pets[a.id]
		if a.loyalty<=0:
			p.body.queue_free()
			pets.erase(a.id)
			d.members.erase(a)
			var betrayer:=record.hunter(region,depths[region],a.name)
			if betrayer:
				inherit_beast(betrayer,a)
				betrayer.betrayed=true
				betrayer.memory.append("Crushed the ring in "+location())
				make_enemy(p.pos,betrayer)
			record.log_event(a.name+" betrayed you and crushed the ring.")
			say(a.name+" betrayed you!")
			continue
		var goal:=pos+Vector2.RIGHT.rotated(TAU*d.members.find(a)/d.members.size())*(1.8 if a.get("look",{}).get("kind",-1)==21 else 1.25)
		var reach:float={"Defend":2.6,"Attack":8.0,"Retreat":0.0,"Find":0.0}.get(a.cmd,5.0)
		var target:Dictionary={}
		for e in enemies:
			if e.pos.distance_to(pos)<reach and p.pos.distance_to(pos)<7 and clear_path(p.pos,e.pos):
				target=e
				reach=e.pos.distance_to(pos)
		p.rest-=dt
		if target:
			var spell:bool=p.body.kind in [1,3,4,6,7,23]
			var ranged:bool=spell or a.cmd=="Ranged"
			if not ranged or p.pos.distance_to(target.pos)>5.5:goal=target.pos
			else:goal=p.pos
			if p.rest<=0 and p.pos.distance_to(target.pos)<(6.0 if ranged else 1.4+Beast.extension(a.look)):
				if spell:
					var orb:=projectile("Ash staff",Color("64dfff"),false)
					orb.position=xyz(p.pos,.95)
					var flight:=orb.create_tween()
					flight.tween_property(orb,"position",xyz(target.pos,.88),.17)
					flight.tween_callback(orb.queue_free)
					if a.training>=3 or d.level>=8:target.stun=.65
				hit(target,6+d.level+a.training*2+3*record.skill("Bond")+int(record.value(a.get("weapon",{}))*.4),["Fire","Lightning","Frost","Light","Darkness"][a.zone])
				p.rest=1.05
		elif a.cmd=="Find" and loot:
			goal=loot[0].pos
			if p.pos.distance_to(goal)<1:loot[0].pos=pos
		if not valid(goal,false):goal=pos
		if p.pos.distance_to(pos)>7.:goal=pos
		var next:=waypoint(p.pos,goal)
		p.speed=lerpf(p.get("speed",0.),minf(7.,p.pos.distance_to(goal)*5.),1.-exp(-dt*12))
		p.pos=move(p.pos,p.pos.move_toward(next,dt*p.speed)-p.pos)
		p.body.animate(dt,p.pos,(target.pos if target else goal)-p.pos,0.,p.rest)

func _physics_process(dt: float):
	if haven.live and not frozen:
		haven.tick(dt)
		return
	if not active or frozen:
		return
	if impact_pause>0.:
		impact_pause-=dt
		return
	clock += dt
	silence=maxf(0,silence-dt)
	roll_lock=maxf(0,roll_lock-dt)
	if roll_buffer>0:
		if roll_lock<=0:roll(buffered_direction)
		roll_buffer=maxf(0.,roll_buffer-dt)
	banner_time-=dt
	advance_speech(dt)
	cooldown = maxf(0,cooldown-dt)
	aim_hold=maxf(0,aim_hold-dt)
	queue_time-=dt
	if queued>=0 and cooldown<=0:
		if queue_time>0:strike(bool(queued),queued_hold,queued_mercy)
		queued=-1
	dodge = maxf(0,dodge-dt)
	invulnerable = maxf(0,invulnerable-dt)
	notice_time -= dt
	if notice_time<0:
		note.text = ""
	draw_input(dt)
	warp.rotation.y += dt*1.7
	warp.position.y = 1.62+sin(clock*3)*.10
	update_camera(dt)
	if locked:
		if not enemies.has(locked) or not camera.is_position_in_frustum(xyz(locked.pos,.8)) or locked.pos.distance_to(pos)>16 or not clear_path(pos,locked.pos):locked={}
		else:aim=pos.direction_to(locked.pos)
	wilds.tick(dt)
	aftermath.tick(self,dt)
	var direction:=move_input()
	if grip>0:direction=Vector2.ZERO
	if stamina>=10:exhausted=false
	if stamina<=0:exhausted=true
	var sprint:=Input.is_key_pressed(KEY_SHIFT) and not exhausted and direction!=Vector2.ZERO and dodge<=0.
	stamina=clampf(stamina+(-18 if sprint else (3.5+.95*record.perk("Breath"))*record.recovery(2))*dt,0,cap[2])
	if sprint and stamina<=0:
		exhausted=true
		pulse_bar(stamina_bar)
	hp=minf(cap[0],hp+(.65+.12*record.skill("Mending")+.22*record.perk("Renewal"))*record.recovery(0)*dt)
	d.mp=minf(cap[1],d.mp+((1.3 if direction==Vector2.ZERO else .55)+.65*record.perk("Clarity"))*record.recovery(1)*dt)
	drink=maxf(0,drink-dt)
	combat=maxf(0,combat-dt)
	chain-=dt
	d.slow-=dt
	var motion:=dash_dir*7 if dodge>0 else direction*record.pace()*(4.72*(1+.12*record.perk("Windrunner")) if sprint else 3.17)*(1+.06*record.perk("Stride"))*(.52 if d.slow>0 else 1.0)
	var before:=pos
	travel=steer(travel,motion,dt) if dodge<=0 else Vector2.ZERO
	pos=move(pos,(motion if dodge>0 else travel)*dt,true)
	if dodge<=0:
		if is_equal_approx(before.x,pos.x):travel.x=0.
		if is_equal_approx(before.y,pos.y):travel.y=0.
	if dodge<=0:audio.walk(pos.distance_to(before),region+1)
	player.position=xyz(pos)
	if dodge>0:looking=dash_dir
	elif melee or (player.attack>0 and d.job==1):looking=release_aim
	elif locked:looking=aim
	elif holding or quick_draw or aim_hold>0:looking=aim
	elif direction.length()>0:looking=direction
	player.animate(dt,(pos-before)/maxf(dt,.0001),looking,charge if holding or quick_draw else 0.0,dodge)
	contact()
	var cell:=Vector2i(pos.round())
	if cell!=last_cell:
		last_cell=cell
		var radius:=mini(31,4+record.perk("Foresight"))
		for dx in range(-radius,radius+1):
			for dy in range(-radius,radius+1):seen[cell+Vector2i(dx,dy)]=true
	if staff:evacuate(dt)
	for site in sites:
		if site.kind==2:site.body.get_child(0).animate(dt,Vector2.ZERO,pos-site.pos)
	for machine in trap_plates:
		var struck:bool=machine.advance(dt,pos)
		for enemy in enemies.duplicate():
			if machine.touches(enemy.pos) and clock>=enemy.get("trap_time",0.):
				enemy.trap_time=clock+1.6
				hit(enemy,1)
		if struck and invulnerable<=0:
			if region==2 and machine.kind!=Trap.Type.FIRE:d.slow=2.8
			hurt([12,16,19][machine.kind]+depths[region],{},"trap")
			if not active:return
	update_attacks(dt)
	if not active:return
	fly(dt)
	companions(dt)
	for l in loot:
		l.node.rotation.y+=1.8*dt
		l.node.position=xyz(l.pos,.53+.085*sin(clock*3))
		if pos.distance_to(l.pos)<1.3 and record.used()>=record.capacity():say("Pack full. Equipment left on the floor.")
	collect()
	for e in enemies.duplicate():
		think(e,dt)
		if not active:return
	refresh()


# Each guardian telegraphs a pattern at the player's last position.
func barrage(e:Dictionary):
	audio.cue("alert")
	var dir:Vector2=e.pos.direction_to(pos)
	var side:=dir.orthogonal()
	match region:
		0:
			for i in range(-2,3):warn_zone(pos+dir*i*1.65,.96,.8+.12*(i+2),e)
		1:
			for i in range(-3,4):warn_zone(pos+side*i*1.35,.84,.86,e)
		2:
			warn_zone(pos,2.2,1.18,e)
		3:
			warn_zone(pos,.95,.78,e)
			for i in 6:warn_zone(pos+Vector2.RIGHT.rotated(i*TAU/6)*2.45,.8,1.15,e)
		4:
			for i in range(-3,4):
				warn_zone(pos+Vector2(i,i),.92,1.05,e)
				if i:warn_zone(pos+Vector2(-i,i),.92,1.05,e)
	if e.id:warn_zone(pos+aim*2.1,1.25,.94,e)

func route_out(from:Vector2)->Array[Vector2]:
	var origin:=Vector2i(from.round())
	var queue:=[origin]
	var previous:={origin:origin}
	var i:=0
	while i<queue.size() and not previous.has(Layout.EXIT):
		var here:Vector2i=queue[i]
		i+=1
		for step in [Vector2i.UP,Vector2i.LEFT,Vector2i.DOWN,Vector2i.RIGHT]:
			var cell:Vector2i=here+step
			if previous.has(cell) or not tiles.has(cell) or protected(Vector2(cell)):continue
			previous[cell]=here
			queue.append(cell)
	var path:Array[Vector2]=[]
	if previous.has(Layout.EXIT):
		var cursor:=Layout.EXIT
		while cursor!=origin:
			path.push_front(Vector2(cursor))
			cursor=previous[cursor]
		path.push_front(Vector2(origin))
	return path

func cast_hunt(e:Dictionary):
	var enraged:bool=e.hp<=e.max*.5
	var line:Vector2=e.pos.direction_to(pos)
	if line==Vector2.ZERO:line=Vector2.DOWN
	say(e.name+"   /   "+R.ARTS[e.art_id]+"   •   "+R.TELLS[e.art_id])
	match e.art_id:
		0:
			for step in [-1,0,1]:warn_zone(pos+line*step*1.55,1.14,.86+.13*step,e)
			if enraged:
				for side in [-1,1]:warn_zone(pos+line.orthogonal()*side*2.1,.92,1.32,e)
		1:
			warn_zone(pos,1.55,.95,e)
			for j in 6:
				warn_zone(pos+line.rotated(TAU*j/6)*2.4,1.16 if enraged else .88,1.43,e)
		2:
			warn_zone(e.pos,3.15 if enraged else 2.65,1.08,e)
			warn_zone(pos,1.12,.83,e)
		3:
			warn_zone(pos,1.04,.69,e)
			warn_zone(pos+travel.normalized()*1.85,1.17,1.1,e)
			e.echoes=3 if enraged else 2
			e.echo_time=.57

func warn_zone(at:Vector2,radius:float,wait:float,e:Dictionary):
	if not tiles.has(Vector2i(at.round())):return
	var mesh:=TorusMesh.new()
	mesh.rings=24
	mesh.ring_segments=6
	mesh.inner_radius=radius-.09
	mesh.outer_radius=radius
	var tint:=Color(["ff8422","62dfff","ff3472","be91ff"][e.get("art_id",0)])
	var node:=block(xyz(at,.11),Vector3.ONE,tint,true)
	node.mesh=mesh
	warnings.append({"pos":at,"radius":radius,"node":node,"time":wait,"source":e})

func update_attacks(dt:float):
	for attack in warnings.duplicate():
		attack.time-=dt
		attack.node.position.y=.11+.035*sin(attack.time*22)
		if attack.time>0:continue
		warnings.erase(attack)
		var node:MeshInstance3D=attack.node
		node.mesh=SphereMesh.new()
		node.scale=Vector3(attack.radius*2,.23,attack.radius*2)
		var t:=node.create_tween()
		t.tween_property(node,"scale",Vector3(.1,1,.1),.22)
		t.tween_callback(node.queue_free)
		if enemies.has(attack.source) and invulnerable<=0 and pos.distance_to(attack.pos)<attack.radius:
			var source:Dictionary=attack.source
			if source.get("art_id",-1)==1 or region==2:d.slow=2
			if source.get("art_id",-1)==2:
				var gain:=mini(24,source.max-source.hp)
				source.hp+=gain
				popup(source.pos,"+"+str(gain),MINT)
			if source.body.kind in [3,4,7,23] and not record.wears("Skeleton Head"):silence=1.6
			hurt((28 if attack.source.guardian else 36 if attack.source.id else 13)+attack.source.rank,attack.source,"spell" if source.body.kind in [1,3,4,6,7,23] or source.guardian or source.id else "physical")
			if not active:return

func think(e:Dictionary,dt:float):
	var delta:Vector2=pos-e.pos
	var skin:int=e.get("skin",-1) if not e.id else -1
	var dist:=delta.length()
	var h:=record.find_hunter(e.id)
	var species:int=e.body.kind
	if e.has("push"):
		e.pos=move(e.pos,e.push*minf(dt,.04))
		e.push*=exp(-dt*9.)
		if e.push.length()<.2:e.erase("push")
	e.body.hurt_pose=move_toward(e.body.hurt_pose,1. if e.hp<e.max*.25 else 0.,dt*4)
	e.body.visible=clear_path(pos,e.pos)
	var sight:bool=e.body.visible and (e.alert or dist<(35 if e.guardian else 19 if h else 14))
	e.alert=sight
	if sight and not e.get("recorded",false):Feud.observe(d,e,"seen")
	if depths[region]==1 and pos.distance_to(Vector2(Layout.START))<.4 and combat<=0 and e.hp==e.max:sight=false
	if e.get("echoes",0)>0:
		if not sight or e.stun>0 or e.flee>0:e.echoes=0
		else:
			e.echo_time-=dt
			if e.echo_time<=0:
				warn_zone(pos,1.12,.68,e)
				e.echoes-=1
				e.echo_time=.59
	if sight:
		combat=3
		if skin in [1,3,4,6,7,23] and dist<=8 and e.stun<=0 and dist>1.2 and e.wind<=0:
			e.pulse-=dt*1.55
			if e.pulse<=0 and e.rest<=0:
				e.pulse=4.2
				e.rest=1.05
				warn_zone(pos,1.35 if skin in [3,7] else .85,.87,e)
				if skin in [7,23]:warn_zone(pos+aim*1.7,.82,1.25,e)
		if h and not e.guardian and e.stun<=0 and e.flee<=0 and e.wind<=0:
			e.pulse-=dt
			if e.pulse<=0 and e.rest<=0:
				e.pulse=3.8 if e.hp>e.max*.5 else 2.8
				e.rest=1.05
				audio.cue("alert")
				cast_hunt(e)
		if e.guardian and e.stun<=0 and e.wind<=0:
			e.pulse-=dt
			if e.pulse<=0 and e.rest<=0:
				e.rest=1.05
				e.pulse=3.4 if e.hp>e.max*.5 else 2.5
				if h and e.get("signature_next",false):
					cast_hunt(e)
				else:barrage(e)
				e.signature_next=not e.get("signature_next",false)
	if h and sight and not e.met:
		for a in d.members:
			if a.loyalty<35 and randf()<.4:a.loyalty=0
		e.met=true
		announce_rival(h,Feud.greeting(h))
		Feud.remember(record,h,"met",location())
	if h and h.role=="Hunter" and not e.tested and e.hp<e.max*.27:
		e.tested=true
		if randf()<{"Mad":0,"Coward":.9,"Brave":.12,"Cunning":.55}[h.title]:
			e.flee=1.
			e.wind=0.
			say(e.name+" is fleeing to the gold stairs! Intercept them!")
	for key in ["stun","ice","rest","flash"]:e[key]=maxf(0,e[key]-dt)
	if e.fire>0:
		var tick:int=ceili(e.fire)
		e.fire-=dt
		if ceili(e.fire)<tick:
			hit(e,4)
			if e.hp<=0:return
	e.body.modulate=Color(2,2,2) if e.flash>0 else Color("60bdff") if e.ice>0 else Color("ff8161") if e.fire>0 else Color.WHITE
	if e.stun>0:
		e.rush=0.
		e.prep=0.
		e.body.modulate=Color("ac94e5")
		e.wind=0.0
	elif e.flee>0:
		if sight and e.rest<=0:
			warn_zone(pos,.96,.54,e)
			e.rest=1.9
		if not escape_path:
			escape_path=route_out(e.pos)
			if not escape_path:
				for cell in nav.get_id_path(Vector2i(e.pos.round()),Layout.EXIT):escape_path.append(Vector2(cell))
		if escape_path:
			var goal:=escape_path.front() as Vector2
			delta=e.pos-goal
			e.pos=e.pos.move_toward(goal,dt*(1.25 if e.ice>0 else 2.8))
			if e.pos==goal:escape_path.pop_front()
		if e.pos.distance_to(Vector2(Layout.EXIT))<.47:
			escape_path.clear()
			Feud.remember(record,h,"escaped",location())
			record.log_event(e.name+" escaped down the stairs.")
			Beast.grow(h.look,1)
			h.stage=h.look.stage
			h.strength+=1
			e.body.queue_free()
			enemies.erase(e)
			d.snapshot["escaped"]=true
			resolve_floor()
			if pact.get("state")=="sealed":
				pact.state="lost"
				say(e.name+" reached the stairs! Pact broken.")
			else:say(e.name+" escaped down the stairs. Full clear lost.")
			checkpoint()
			return
	elif maneuver(e,sight,species,dist,dt):
		pass
	elif e.wind>0:
		e.wind-=dt
		e.body.modulate=Color(2.4,1.15,.22)
		if e.wind<=0:
			e.rest=1.05
			var damage:int=(36 if e.guardian else 31 if h else 14)+e.rank
			var reach:=(2.65 if e.guardian else 1.65)+Beast.extension(e.look)
			for a in d.members.duplicate():
				if pets[a.id].pos.distance_to(e.pos)<reach:
					a.hp-=Beast.defense(a.look,maxi(1,damage-int(record.value(a.get("ring",{}))*.4)))
					if a.hp<=0 and a.get("defiant",false) and not a.get("revived",false):
						a.revived=true
						a.hp=ceili(a.max*.25)
						popup(pets[a.id].pos,"Death Defiance",MINT)
					if a.hp<=0:
						pets[a.id].body.queue_free()
						pets.erase(a.id)
						d.members.erase(a)
						record.log_event(a.name+" fell in battle.")
						if randf()<.22:
								var revenant:=record.hunter(region,e.rank,a.name)
								inherit_beast(revenant,a)
								if revenant:revenant.last="revenant"
						say(a.name+" has fallen.")
			if sight and dist<reach and invulnerable<=0:
				if species in [21,22,23] and grip==0:grip=4
				hurt(damage,e)
				if not active:return
	elif sight and e.rest<=0:
		if dist<(2.0 if e.guardian else 1.19)+Beast.extension(e.look):e.wind=.57
		elif h and not e.guardian:
			var pace:=3.45*Beast.pursuit(e.look)*(.4 if e.ice>0 else 1.)
			var way:=delta.normalized()
			if h.counter==1 and dist>3.:pace*=1.34
			if h.art_id==2 and hp<cap[0]*.5:pace*=1.26
			if h.art_id in [0,3] and dist>2. and dist<(5. if h.art_id==0 else 9.):
				way=way.rotated((1 if h.id%2 else -1)*(.59 if h.art_id==0 else .83))
			var step:=move(e.pos,way*pace*dt)
			if step==e.pos:step=move(e.pos,delta.normalized()*pace*dt)
			e.pos=step
		elif skin in [1,3,4,6,7,23] and dist<4.5:
			var kite:Vector2=delta.normalized().orthogonal()*.81
			if dist<2.7:kite-=delta.normalized()
			e.pos=move(e.pos,kite*dt)
		elif skin in [8,19,20] and dist>2.3:
			e.pos=move(e.pos,delta.normalized()*dt*(4.2 if skin==8 else 2.84 if skin==20 else 2.17)*Beast.pursuit(e.look))
		else:
			var next:=move(e.pos,delta.normalized()*dt*1.2*Beast.pursuit(e.look)*(2.94 if h else 2.45 if e.guardian or skin in [0,2] else 1.05 if skin==5 else 1.7)*(.4 if e.ice>0 else 1.0))
			if next.distance_to(pos)>.65:e.pos=next
	elif not sight and e.rest<=0 and not e.guardian:
		if clock>=e.get("roam_until",0.):
			e.roam_until=clock+randf_range(1.3,3.4)
			e.roam=e.pos+Vector2.RIGHT.rotated(randf()*TAU)*randf_range(1.,3.)
		if e.roam.x>10 or e.roam.y>10:
			delta=e.roam-e.pos
			e.pos=move(e.pos,delta.limit_length(.81*dt))
	if not active:return
	e.body.animate(dt,e.pos,-delta if e.flee>0 else delta,e.wind,e.rest,e.flash)
	if e.get("rush",0.)>0 and species in [0,2,4]:e.body.position.y=sin(PI*e.rush/.52)*.95

func hurt(amount:int,e:Dictionary,category:="physical"):
	var damage:=maxi(1,amount-record.armor())
	if category=="spell" and record.wears("Skeleton Head"):damage=maxi(1,roundi(damage*.7))
	if category=="trap" and record.wears("Delver’s Seal"):damage=maxi(1,roundi(damage*.5))
	audio.cue("wound",-9.)
	audio.voice(d,2)
	player.stumble=.33
	var before_health:=hp
	hp-=damage
	if before_health>cap[0]*.25 and hp<=cap[0]*.25:pulse_bar(hp_bar)
	aftermath.bleed(self,pos,-1)
	invulnerable=.54
	popup(pos,"−"+str(damage),Color("ff8275"))
	if hp<=0:fall(e)

func fall(e:={}):
	active=false
	d.last_killer=-1
	var cause:String=e.get("name","The depths")
	if e:
		var h:=record.find_hunter(e.id)
		if h:
			Feud.remember(record,h,"victory",location())
			record.promotion(h)
			Feud.dispatch(record,h if record.find_hunter(h.id) else record.ruler(h.region))
			Beast.grow(h.look,0 if h.resist.has("Frost") else 2 if h.resist.has("Darkness") else h.look.seed%3,h.stage-h.look.stage)
		else:
			var new_hunter:=record.hunter(region,e.rank+1)
			if new_hunter:
				inherit_beast(new_hunter,e)
				new_hunter.origin="Once a "+cause+" in "+location()
				Feud.remember(record,new_hunter,"victory",location())
				Feud.dispatch(record,new_hunter)
	audio.cue("fall")
	d.bones=0
	d.deaths+=1
	d.shelved={}
	d.rescue=false
	if boss:record.conquest()
	if not d.hard:
		for a in d.members:d.returns.append(a)
	var line:="%s   •   Floor %d   /   Lv %d   /   %s   /   Lost %d gold"%[REGIONS[region],depths[region],d.level,cause,d.cash]
	d.fallen.push_front(line)
	record.log_event(line)
	d.reputation=maxi(0,d.reputation-d.quests.size())
	d.snapshot={}
	if d.hard:d.dead=true
	else:
		record.reset_life()
		sync_in()
	checkpoint()
	report()

func report():
	lodge.page()
	var box=lodge.frame("In memory of "+d.name if d.dead else "The shard calls you home",false)
	var failed=lodge.text(box,"FLOOR FAILED",24,Color("ff7059"))
	var warning=failed.create_tween().set_loops(3)
	warning.tween_property(failed,"modulate:a",.45,.22)
	warning.tween_property(failed,"modulate:a",1.,.22)
	lodge.text(box,d.fallen.front(),21)
	var killer=record.find_hunter(d.get("last_killer",-1))
	if killer:
		var row=lodge.row(box)
		Speaker.mount(row,Speaker.BEAST+killer.look.kind,154)
		var report_box:=VBoxContainer.new()
		row.add_child(report_box)
		lodge.text(report_box,d.dispatch,17,Color(Feud.COLORS[killer.art_id]))
		lodge.text(report_box,Feud.victory_line(killer,d.hard),16)
		lodge.text(report_box,Feud.tell(killer),14,GOLD)
	lodge.text(box,"Kills  %d   •   Floors  %d   •   Deaths  %d"%[d.kills,d.total,d.deaths],18,GOLD)
	lodge.text(box,"Hardcore   /   This journey has ended." if d.dead else "Gear and perks lost. Your skills, stash, town and rivals remain.")
	lodge.btn(box,"Characters" if d.dead else "Return to Stonehaven",lodge.profiles if d.dead else town,true)
	if d.dead:lodge.btn(box,"Archive memorial",archive_confirm)

func archive_confirm():
	var box=lodge.frame("Archive this memorial?",false)
	lodge.text(box,"A copy stays in the local save folder. This frees the slot for a new hero.")
	lodge.btn(box,"Keep on the character screen",report,true)
	lodge.btn(box,"Archive and free this slot",archive_memorial)

func archive_memorial():
	var path:="user://memorial-%d-%d.cfg"%[slot,Time.get_unix_time_from_system()]
	if d.dead and record.store(path):
		var marker:=FileAccess.open(save_path+".archived",FileAccess.WRITE)
		if marker:
			marker.store_string(path)
			marker.close()
		for suffix in [".bak",".tmp",""]:
			if FileAccess.file_exists(save_path+suffix):DirAccess.remove_absolute(save_path+suffix)
		lodge.profiles()

var rescue_notice:=""

func finish_floor(returning:=false):
	if returning and not (boss and crystal_dialogue()):return
	if boss and enemies:return
	leave_rivals("fled")
	if depths[region]%4==0:Feud.challenge(record,region)
	if enemies:flash("FLOOR FAILED  /  LEFT UNCLEARED")
	var full:=full_clear()
	audio.cue("gain")
	if d.get("rescue",false):
		d.rescue=false
		if full:
			d.reputation+=1
			d.points+=1
			var person:=survivor_data()
			var gift:=record.item(depths[region],randi_range(0,4))
			var receipt:String=person.name+" joined Stonehaven. Gift: "+record.name_of(gift)
			if record.used()<record.capacity():d.bag.append(gift)
			elif d.stash.size()<record.capacity(true):
				d.stash.append(gift)
				receipt+=" (storage)"
			else:
				person.gift=gift
				receipt+=" (speak in town)"
			if not d.has("residents"):d.residents=[]
			d.residents.append(person)
			record.log_event(receipt)
			rescue_notice=receipt
		else:record.log_event("A survivor was lost in "+REGIONS[region]+".")
	d.total+=1
	d.cash+=depths[region]*2
	depths[region]+=1
	d.ambush=false
	record.progress(1)
	record.gain(20,10)
	for a in d.farm:
		d.farm_gold+=2+a.training
		if randf()<.3:d.safe[a.zone%4]+=1
		a.hp=a.max
	for a in d.members:
		a.loyalty=mini(100,a.loyalty+1)
		if a.loyalty>=60:a.trait="Stalwart"
		a.max=roundi((55+d.level*5+10*int(a.trait!=""))*(1+.18*record.perk("Kinship")))
	if d.total%10==0:
		d.milestones=d.get("milestones",0)+1
		record.offers()
		record.promote_guard()
	sync_in()
	if full:
		d.clears+=1
		if d.clears>=record.threshold():
			d.clears=0
			d.perk_rank+=1
			d.pending={"returning":returning,"picks":[]}
			roll_perks()
	if returning:
		active=false
		d.snapshot={}
		if d.pending:
			town("Floor cleared.")
			show_perks()
		else:town("Guardian defeated. Next floor unlocked.")
	else:enter(region)
	if rescue_notice:
		say(rescue_notice)
		rescue_notice=""

func roll_perks():
	var pool:Array=R.PERKS.keys() if d.perks.size()<5 else d.perks.keys()
	pool.shuffle()
	d.pending.picks=pool.slice(0,3)

func show_perks():
	var box=lodge.frame("Full clear   /   Choose a blessing",false)
	for key in d.pending.picks:
		lodge.btn(box,"%s   •   Rank %d     /     %s"%[key,record.perk(key)+1,R.PERKS[key]],choose.bind(key),false,true,58)
	lodge.btn(box,"Reroll   •   10 G",reroll).disabled=record.wealth()<10

func reroll():
	if record.pay(10):
		roll_perks()
		checkpoint()
		show_perks()

func choose(key:String):
	d.perks[key]=record.perk(key)+1
	if d.pending.get("left",1)>1:
		d.pending.left-=1
		roll_perks()
		sync_in()
		checkpoint()
		show_perks()
		return
	d.pending={}
	sync_in()
	checkpoint()
	lodge.close()

func at_crystal()->bool:
	return active and is_instance_valid(warp) and warp.visible and pos.distance_to(Vector2(Layout.CAMP))<1.8 and (not boss or enemies.is_empty())

func crystal_dialogue()->bool:
	return at_crystal() and frozen and camp_open and lodge.tab=="Crystal" and is_instance_valid(lodge.overlay)

func extract(bone:=false):
	if bone:
		if d.bones<=0:return say("No Homeward Bones")
		d.bones-=1
	elif not crystal_dialogue():return
	if boss and not bone:finish_floor(true)
	else:
		leave_rivals("bone" if bone else "crystal")
		checkpoint()
		if not d.has("shelved"):d.shelved={}
		d.snapshot.rescue=d.get("rescue",false)
		d.rescue=false
		d.shelved[region]=d.snapshot
		record.log_event("Extracted from "+REGIONS[region]+" F"+str(depths[region]))
		active=false
		d.snapshot={}
		town("Extracted safely. Your floor and perks are preserved.")

func at_altar()->bool:
	return pact.get("state")=="offer" and pos.distance_to(pact.pos)<1.22

func bargain():
	var box=lodge.frame("The violet ledger")
	var speech=lodge.speaker_row(box,Speaker.LEDGER,"Voice of the ledger")
	lodge.text(speech,"Clear this floor and I’ll give you a quality 3 "+pact.element+" crystal.",17)
	lodge.text(box,"Every remaining enemy gains 35% health and hits harder. Defeat or bind them all.")
	lodge.text(box,"A fleeing hunter or leaving by the stairs breaks the pact. Camp extraction preserves it.")
	lodge.btn(box,"Seal the bargain   /   %d foes"%enemies.size(),seal,true).disabled=enemies.is_empty() or d.snapshot.get("escaped",false)
	lodge.btn(box,"Close the ledger",lodge.close)

func seal():
	if not enemies or pact.get("state")!="offer":return
	pact.state="sealed"
	altar.queue_free()
	for e in enemies:
		e.hp+=ceili(e.max*.35)
		e.max+=ceili(e.max*.35)
		e.rank+=3
	lodge.close()
	audio.cue("alert")
	say("Pact sealed. Defeat or bind every foe.")
	checkpoint()

func pay_pact(at:Vector2):
	pact.state="paid"
	drop(at,{"elem":pact.element,"quality":3,"id":record.serial()})
	record.log_event("Kept the pact in "+REGIONS[region]+" and earned a "+pact.element+" crystal.")
	say("Pact fulfilled. Collect your crystal.")
	audio.cue("gain")
	checkpoint()

func interact():
	if wilds.trail.near():return wilds.trail.read()
	if at_altar():return bargain()
	if post_nearby():return Camp.talk(self,post_nearby())
	if at_crystal():
		camp_open=true
		lodge.tab="Crystal"
		var box=lodge.frame("The warp crystal")
		lodge.text(box,"It glows with otherworldly light. The way home is open.")
		lodge.btn(box,"Return to Stonehaven",extract,true)
		if camp_room and not camp_alarm:lodge.text(box,"Speak to the people at the four stalls for supplies and services.")
		lodge.btn(box,"Stay here",lodge.close)
	elif nearby():visit(nearby())
	elif pos.distance_to(Vector2(Layout.EXIT))<1.8:finish_floor()

func floor_map():
	lodge.tab="Floor map"
	var panel_box=lodge.frame(REGIONS[region]+"   /   Floor "+str(depths[region]))
	var row=lodge.row(panel_box)
	row.add_theme_constant_override("separation",25)
	var chart:=MapView.new()
	chart.game=self
	chart.expanded=true
	chart.custom_minimum_size=Vector2(468,468)
	row.add_child(chart)
	var legend:=VBoxContainer.new()
	legend.add_theme_constant_override("separation",9)
	row.add_child(legend)
	lodge.text(legend,Scenery.NAMES[region][scenery_id],23,GOLD)
	lodge.text(legend,"%d remaining   •   %d%% mapped"%[enemies.size(),chart.explored()],16)
	lodge.text(legend,"PERK   /   %d of %d full clears"%[d.clears,record.threshold()],16,MINT)
	var progress:=meter(legend,MINT,record.threshold())
	progress.value=d.clears
	if full_clear():
		lodge.text(legend,"Clear secured. Descend for credit.",16,MINT)
	elif d.snapshot.get("escaped",false):
		lodge.text(legend,"Hunter escaped. No perk credit.",16,Color("ffa16e"))
	else:lodge.text(legend,"Defeat or bind every foe for credit.",16)
	for entry in [["You   /   facing direction","fff7e5"],["Stairs   /   descend","ffd489"],["Crystal   /   return to Stonehaven","68efcd"],["Companions","63afff"],["Enemies in sight","fa8168"],["Traps","ff994f"],["Points of interest","a1d3ff"],["Dropped items","ffe27e"]]:
		lodge.text(legend,"   ◆   "+entry[0],15,Color(entry[1]))
	if enemies.is_empty():lodge.text(legend,"Gold line   •   Route to stairs",15,GOLD)
	lodge.text(legend,"M or Esc   •   Resume",15,Lodge.MUTED)

func pause_menu():
	var box=lodge.frame("Expedition paused   /   Scorge "+build_version)
	lodge.text(box,"Space   Roll    •    T   Lock target    •    Right click   Mercy Hit    •    G   Wayfinder",16)
	lodge.text(box,"H   Homeward Bone  × %d    •    Consumes one to return to Stonehaven"%d.bones,16)
	var toggles=lodge.row(box)
	for key in ["music","sound","blood"]:lodge.btn(toggles,key.capitalize()+("   On" if d[key] else "   Off"),toggle.bind(key),d[key],true)
	d.lean=d.get("lean",false)
	lodge.btn(toggles,"Particles   "+("Low" if d.lean else "Full"),toggle.bind("lean"),not d.lean,true)
	lodge.btn(box,"Resume",lodge.close,true)
	lodge.btn(box,"Floor map   •   M",floor_map)
	for key in ["Pack","Skills","Party","Quests"]:lodge.btn(box,key,lodge.open.bind(key))
	lodge.btn(box,"Save and quit"+("   •   Combat costs 5% health" if combat>0 else ""),save_quit)

func toggle(key:String):
	d[key]=not d[key]
	sync_in()
	checkpoint()
	pause_menu()

func save_quit():
	if combat>0:
		hp-=ceilf(cap[0]*.05)
		if hp<=0:return fall()
		if d.hard:
			d.quit_count+=1
			if d.quit_count>5 and randf()<.33:d.ambush=true
	if checkpoint():lodge.profiles()

func supply(i:int):
	if not d.items[i]:return say("Out of "+Lodge.SUPPLY[i])
	if i==4:return offer_bind()
	if drink>0:return say("Supplies ready in %.1f s"%drink)
	if i==3:
		for e in enemies:
			if pos.distance_to(e.pos)<5:e.stun=10.0 if e.id else 3.0
		say("Smoke released")
	else:
		var k:=i if i<3 else 0
		var key:String=["hp","mp","sp"][k]
		if d[key]>=cap[k]:return say(["Health","Mana","Stamina"][k]+" already full")
		d[key]=minf(cap[k],d[key]+45)
	d.items[i]-=1
	drink=1.2
	player.drink=.62

func _unhandled_input(event: InputEvent):
	if not active:
		if haven.live and not frozen:return haven.input(event)
		if lodge.tab and not d.pending and (event.is_action_pressed("ui_cancel") or (lodge.tab=="Pack" and event is InputEventKey and event.pressed and event.keycode==KEY_I and not event.echo)):lodge.close()
		return
	if frozen and event is InputEventKey and event.pressed and not event.echo and {"Pack":KEY_I,"Skills":KEY_C,"Party":KEY_P,"Quests":KEY_Q,"Floor map":KEY_M}.get(lodge.tab,-1)==event.keycode:
		lodge.close()
		return
	if event.is_action_pressed("ui_cancel"):
		if frozen:
			if not d.pending and lodge.tab!="reunion":lodge.close()
		else:pause_menu()
		return
	if frozen:
		return
	if event is InputEventMouseButton:
		if event.button_index==MOUSE_BUTTON_RIGHT and event.pressed:strike(false,0.,true)
		elif event.button_index == MOUSE_BUTTON_LEFT:
			if event.pressed:
				if quick_draw:return
				holding = true
				charge = 0
			elif holding:
				holding = false
				if player.style=="Yew bow" and charge<Figure.QUICK_DRAW:
					quick_draw=true
				else:
					strike(charge>=(Figure.DRAW_TIME if player.style=="Yew bow" else .32),charge)
					charge=0.
		elif event.pressed and event.button_index in [MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN]:
			zoom_target = clampf(zoom_target+(-1 if event.button_index==MOUSE_BUTTON_WHEEL_UP else 1),5,22)
	elif event is InputEventKey and event.pressed and not event.echo:
		match event.keycode:
			KEY_SPACE:
				if grip>0:grip-=1
				elif roll_lock>0:
					roll_buffer=.065
					buffered_direction=roll_direction()
				else:roll()
			KEY_T:target_lock()
			KEY_M:floor_map()
			KEY_H:extract(true)
			KEY_G:
				if not full_clear() or not record.skill("Wayfinder"):return say("Requires Wayfinder and a clear floor")
				pos=Vector2(Layout.EXIT)
				travel=Vector2.ZERO
			KEY_1,KEY_2,KEY_3,KEY_4,KEY_5,KEY_6:supply(event.keycode-KEY_1)
			KEY_I:lodge.open("Pack")
			KEY_C:lodge.open("Skills")
			KEY_P:lodge.open("Party")
			KEY_Q:lodge.open("Quests")
			KEY_E:interact()

func atmosphere():
	var backdrop := MeshInstance3D.new()
	var quad := QuadMesh.new()
	quad.size = Vector2(140,140)
	backdrop.mesh = quad
	backdrop.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var shader := ShaderMaterial.new()
	shader.shader = preload("res://art/depths.gdshader")
	shader.set_shader_parameter("mist",Color(Scenery.palette(region,scenery_id)[3]))
	shader.set_shader_parameter("look",scenery_id)
	shader.set_shader_parameter("zone",region)
	backdrop.material_override = shader
	dungeon.add_child(backdrop)
	backdrop.position = Vector3(15,-28,15)
	backdrop.rotation.x = -PI/2
	var layer := CanvasLayer.new()
	layer.layer = 0
	dungeon.add_child(layer)
	var rect := ColorRect.new()
	layer.add_child(rect)
	rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var vignette := ShaderMaterial.new()
	vignette.shader = preload("res://art/vignette.gdshader")
	rect.material = vignette

func move_input()->Vector2:
	return Vector2(float(Input.is_key_pressed(KEY_D))-float(Input.is_key_pressed(KEY_A)),float(Input.is_key_pressed(KEY_S))-float(Input.is_key_pressed(KEY_W))).normalized().rotated(-yaw)

func roll_direction()->Vector2:
	var keys:=move_input()
	return keys if keys!=Vector2.ZERO else aim

func roll(towards:=Vector2.ZERO):
	if dodge>0 or grip>0 or not spend(20,0):return
	audio.cue("tumble",-9.)
	dash_dir=towards if towards!=Vector2.ZERO else roll_direction()
	dodge=.4
	invulnerable=maxf(.31,invulnerable)
	roll_buffer=0.
	charge=0.
	melee={}
	queued=-1
	player.attack=0.
	holding=false
	quick_draw=false

func target_lock():
	if locked:
		locked={}
		say("Target released")
		return
	var best:=INF
	for e in enemies:
		if not camera.is_position_in_frustum(xyz(e.pos,.8)) or not e.body.visible or e.pos.distance_to(pos)>16 or not clear_path(pos,e.pos):continue
		var score:float=absf(aim.angle_to(e.pos-pos))*4+pos.distance_to(e.pos)
		if score<best:
			best=score
			locked=e
	if locked:
		note.text=""
		notice_time=0.
	else:say("No target in sight")

func flash(words:String):
	banner=words
	banner_time=3.

# The HUD, Wayfinder and the perk meter all use the same floor-wide rule.
func full_clear()->bool:
	return enemies.is_empty() and not d.snapshot.get("escaped",false)

func resolve_floor():
	if not enemies.is_empty():return
	if full_clear():
		flash("FLOOR CLEARED")
	elif not d.snapshot.get("rewarded",false):
		d.items[0]+=1
		d.snapshot.rewarded=true
		flash("PARTIAL CLEARED   /   +1 POTION")

func waypoint(at:Vector2,goal:Vector2)->Vector2:
	if clear_path(at,goal) and clear_path(at+Vector2(.24,.24),goal+Vector2(.24,.24)) and clear_path(at-Vector2(.24,.24),goal-Vector2(.24,.24)):return goal
	var route:=nav.get_id_path(Vector2i(at.round()),Vector2i(goal.round()))
	if route.size()<2:return goal
	var step:=Vector2(route[1])
	if not valid(at.move_toward(step,.12),false):return at.round()
	return step

func evacuate(dt:float):
	var danger:=enemies.any(func(e):return protected(e.pos))
	if danger!=camp_alarm:say("Camp under attack! Staff fleeing." if danger else "The camp staff are returning.")
	camp_alarm=danger
	for post in staff:
		if not post.has("home"):post.home=post.pos
		var goal:Vector2=Vector2(Layout.EXIT) if danger else post.home
		var old:Vector2=post.pos
		if old.distance_to(goal)>.04:
			var dest:=waypoint(old,goal)
			post.pos=move(old,old.move_toward(dest,dt*3.4)-old)
			post.actor.position=xyz(post.pos)
		var speed:Vector2=(post.pos-old)/dt
		post.actor.animate(dt,speed,speed if speed.length()>.1 else pos-post.pos)

func maneuver(e:Dictionary,sight:bool,k:int,dist:float,dt:float)->bool:
	var flying:=k in [0,2,4]
	if not flying and k not in [5,8,9,12,14,15,16,17,18,19,20]:return false
	if not sight:
		e.prep=0.
		e.rush=0.
		return false
	if e.get("prep",0.)>0:
		e.body.modulate=Color(2.5,1.25,.25)
		e.prep-=dt
		if e.prep<=0:e.rush=.52
		return true
	if e.get("rush",0.)>0:
		e.rush-=dt
		e.pos=move(e.pos,e.line*(13. if flying else 10.)*dt)
		if e.pos.distance_to(pos)<1.05:
			e.rush=0.
			if invulnerable<=0:hurt((17 if flying else 23)+e.rank,e)
		if e.rush<=0:e.rest=.85
		return true
	if dist>2.7 and dist<6.4 and e.rest<=0 and e.wind<=0 and clock>=e.get("next_rush",0.):
		e.next_rush=clock+6.
		e.line=e.pos.direction_to(pos)
		e.prep=.65
		popup(e.pos,"Swoop" if flying else "Charge",GOLD)
		return true
	return false

# A machine preference shared by the main view, portraits and equipment studios.
const ART_MODES=["Auto","Daylight","Candlelight"]
var sun:DirectionalLight3D
var art_mode:=0
var art_label:Label
var art_timer:Tween
func load_art():
	var prefs:=ConfigFile.new()
	if prefs.load("user://illustration.cfg")==OK:
		art_mode=clampi(int(prefs.get_value("art","mode",0)),0,2)
	apply_art(active)

func apply_art(dungeon_view:bool):
	var light:bool=art_mode==1 or (art_mode==0 and not dungeon_view)
	RenderingServer.global_shader_parameter_set("scorge_day",1. if light else 0.)
	if camera.environment:
		camera.environment.ambient_light_color=Color("ffefdb" if light else "8184ae")
		camera.environment.ambient_light_energy=.49 if light else .27
	if sun:
		sun.light_color=Color("ffe4af" if light else "89caff")
		sun.light_energy=.83 if light else .49
		sun.rotation_degrees=Vector3(-49,-37,0)

func _input(event:InputEvent):
	if event is InputEventKey and event.pressed and not event.echo and event.keycode==KEY_F4 and not event.alt_pressed:
		get_viewport().set_input_as_handled()
		art_mode=(art_mode+1)%ART_MODES.size()
		apply_art(active)
		var prefs:=ConfigFile.new()
		prefs.set_value("art","mode",art_mode)
		var saved:=prefs.save("user://illustration.cfg")==OK
		if not is_instance_valid(art_label):
			art_label=Label.new()
			ui.add_child(art_label)
			art_label.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
			art_label.offset_left=-240
			art_label.offset_right=240
			art_label.offset_top=54
			art_label.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
			art_label.add_theme_font_size_override("font_size",21)
			art_label.add_theme_constant_override("outline_size",7)
			art_label.add_theme_color_override("font_outline_color",Color("191427"))
			art_label.mouse_filter=Control.MOUSE_FILTER_IGNORE
		art_label.text="F4    •    "+ART_MODES[art_mode]+("" if saved else "   (session only)")
		art_label.modulate=Color("ffe3a8")
		if art_timer:art_timer.kill()
		art_timer=art_label.create_tween()
		art_timer.tween_property(art_label,"modulate:a",0.,.36).set_delay(1.35)
