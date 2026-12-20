extends Node3D

const Scenery = preload("res://scripts/scenery.gd")
const Layout = preload("res://scripts/layout.gd")
const Art = preload("res://scripts/art.gd")
const MapView = preload("res://scripts/map.gd")
const Actor = preload("res://scenes/Actor.tscn")
const REGIONS = ["Caverns","Desert","Frostlands","Forest","Undead Settlement"]
const GUARDIANS = ["Hollow Sentinel","Sand Colossus","Pale Behemoth","Ancient Briar","Forgotten King"]
const COLORS = ["595571","96704e","587d91","47694e","70555f"]
var save_path := "user://stonehaven.cfg"
const GOLD = Color("edc989")
const MINT = Color("78eed3")
@onready var camera: Camera3D = $Camera
@onready var dungeon: Node3D = $Dungeon
@onready var ui: CanvasLayer = $Interface
var rng := RandomNumberGenerator.new()
var active := false
var frozen := false
var region := 0
var depths := [1,1,1,1,1]
var bank := 0
var gold := 0
var potions := 3
var hp := 110.0
var stamina := 100.0
var pos := Vector2.ZERO
var yaw := 0.45
var follow := Vector2.ZERO
var aim := Vector2.RIGHT
var player: Sprite3D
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
var pause_panel: PanelContainer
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
var slash: MeshInstance3D
var power := 0
var swing_time := 0.0
var swing_angle := 0.0
var hero_shade: MeshInstance3D
var hp_bar: ProgressBar
var stamina_bar: ProgressBar
var boss := false
var camp_open := false

func _ready():
	var config := ConfigFile.new()
	if config.load(save_path) == OK:
		bank = config.get_value("run","bank",0)
		depths = config.get_value("run","depths",depths)
		power = config.get_value("run","power",0)
	var environment := Environment.new()
	environment.background_mode = Environment.BG_COLOR
	environment.background_color = Color("10111c")
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color("c0c3eb")
	environment.ambient_light_energy = 0.45
	camera.environment = environment
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-52,32,0)
	sun.light_energy = 0.68
	sun.shadow_enabled = true
	add_child(sun)
	town()

func save_hub():
	var config := ConfigFile.new()
	config.set_value("run","bank",bank)
	config.set_value("run","depths",depths)
	config.set_value("run","power",power)
	if config.save(save_path) != OK:
		push_warning("Unable to save Stonehaven progress")

func clear_scene():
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

func button(parent: Node, caption: String, callback: Callable):
	var b := Button.new()
	b.text = caption
	if caption.contains("Floor"):
		b.icon = Art.sprite(parent.get_child_count()-3)
		b.expand_icon = true
		b.add_theme_constant_override("icon_max_width",40)
		b.icon_alignment = HORIZONTAL_ALIGNMENT_LEFT
	b.custom_minimum_size.y = 46
	b.add_theme_font_size_override("font_size",17)
	b.add_theme_color_override("font_color",Color("f6e5c4"))
	for state in ["normal","hover","pressed"]:
		var box := StyleBoxFlat.new()
		box.bg_color = Color("242936") if state == "normal" else Color("534433")
		box.border_color = Color("79674f") if state == "normal" else GOLD
		box.set_border_width_all(1)
		b.add_theme_stylebox_override(state,box)
	b.pressed.connect(callback)
	parent.add_child(b)

func town(message := ""):
	active = false
	clear_scene()
	var art := TextureRect.new()
	art.texture = preload("res://art/stonehaven.png")
	art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	ui.add_child(art)
	art.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var menu := panel(Vector2(56,42),440)
	label(menu,"S T O N E H A V E N     /     THE LAST REFUGE",13,GOLD)
	label(menu,"SCORGE",54)
	label(menu,"Choose your next expedition",21)
	label(menu,"Banked gold  %d     •     Sword bonus  +%d" % [bank,power],16,GOLD)
	for i in REGIONS.size():
		button(menu,"%s     /     Floor %d" % [REGIONS[i],depths[i]],enter.bind(i))
	var help := label(menu,"WASD move   •   Shift sprint   •   Space dodge\nClick to strike. Hold and release for a heavy hit.\nE interacts with the crystal or stairs. 1 heals.",15)
	help.modulate = Color("ced5df")
	if message:
		label(menu,message,15,MINT)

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

func enter(index: int):
	clear_scene()
	region = index
	atmosphere()
	active = true
	boss = depths[index] % 10 == 0
	tiles = Layout.generate(rng,region,boss)
	pos = Vector2(Layout.START)
	follow = pos
	yaw = .45
	cooldown = 0
	dodge = 0
	invulnerable = 0.75
	
	var walls := {}
	var candidates := []
	for cell: Vector2i in tiles:
		
		if cell != Layout.CAMP and cell != Layout.EXIT and cell.distance_to(Layout.START)>5 and cell.distance_to(Layout.CAMP)>3:
			candidates.append(cell)
		for offset in [Vector2i.UP,Vector2i.DOWN,Vector2i.LEFT,Vector2i.RIGHT]:
			var edge: Vector2i = cell+offset
			if not tiles.has(edge):
				walls[edge] = true
	Scenery.new().build(dungeon,tiles,walls,index)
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
	lantern(Layout.CAMP,MINT)
	lantern(Layout.EXIT,GOLD)
	player = actor(pos,Art.sprite(0))
	hero_shade = Art.shadow(player)
	var light := OmniLight3D.new()
	light.light_color = Color("ffe1af")
	light.light_energy = 2.3
	light.omni_range = 5
	player.add_child(light)
	slash = Art.slash_mesh()
	dungeon.add_child(slash)
	swing_time = 0
	slash.visible = false
	var enemy_texture := Art.sprite(index+1)
	for n in (1 if boss else mini(18,6+depths[index])):
		var at := Vector2(candidates.pop_at(rng.randi_range(0,candidates.size()-1)))
		if boss:
			at = Vector2(Layout.CAMP)
		elif n == 0:
			at = Vector2(7,7)
		var factor := 1.62 if boss else .91
		var life: int = (155 if boss else 32) + depths[index]*4
		var body := actor(at,enemy_texture,factor)
		var shade := Art.shadow(body)
		if boss:
			for k in 5:
				var gem := block(Vector3.ZERO,Vector3(.092,.092,.092),GOLD,true)
				gem.reparent(body,false)
				gem.position = Vector3((k-2)*.14,1.08-.06*abs(k-2),0)
				gem.rotation.z = PI/4
		enemies.append({"pos":at,"body":body,"shade":shade,"hp":life,"max":life,"wind":0.0,"rest":0.0,"scale":factor})
	var hud := panel(Vector2(22,20),295)
	hud.get_parent().mouse_filter = Control.MOUSE_FILTER_IGNORE
	label(hud,"STONEHAVEN    /    WARRIOR",12,GOLD)
	hp_bar = meter(hud,Color("d65854"),110)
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
	hint.offset_top = -52
	hint.offset_bottom = -24
	note = label(ui,"",19,MINT)
	note.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	note.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	note.offset_top = 35
	note.offset_bottom = 68
	say("Defeat "+GUARDIANS[index] if boss else "Green crystal to extract   •   Gold stairs to descend")
	update_camera(1)
	refresh()

func say(message: String):
	note.text = message
	notice_time = 3.0

func meter(parent: Node,color: Color,limit: int) -> ProgressBar:
	var gauge := ProgressBar.new()
	gauge.max_value = limit
	gauge.show_percentage = false
	gauge.custom_minimum_size = Vector2(235,10)
	var bg := StyleBoxFlat.new()
	bg.bg_color = Color("383142")
	gauge.add_theme_stylebox_override("background",bg)
	var ink := StyleBoxFlat.new()
	ink.bg_color = color
	gauge.add_theme_stylebox_override("fill",ink)
	parent.add_child(gauge)
	return gauge

func refresh():
	hp_bar.value = hp
	stamina_bar.value = stamina
	health.text = "HP %d / 110     STA %d / 100\n%d gold     •     %d potions" % [ceili(hp),ceili(stamina),gold,potions]
	floor_label.text = "%s   /   F%d   /   %d foes" % [REGIONS[region],depths[region],enemies.size()]
	if boss and enemies.size():
		floor_label.text += "\n%s   %d HP" % [GUARDIANS[region],enemies[0].hp]
	if pos.distance_to(Vector2(Layout.CAMP))<1.8 and warp.visible:
		hint.text = "[E]  Observe the warp crystal"
	elif pos.distance_to(Vector2(Layout.EXIT))<1.8:
		hint.text = "[E]  Descend" if not boss or enemies.is_empty() else "Defeat the guardian to unseal these stairs"
	else:
		hint.text = "WASD  Move      Click / hold  Attack      Space  Dodge      1  Heal      Esc  Pause"
	minimap.queue_redraw()

func update_camera(dt: float):
	follow = follow.lerp(pos,minf(1,dt*10))
	var mouse := get_viewport().get_mouse_position()
	var width := get_viewport().get_visible_rect().size.x
	var delta := clampf((mouse.x/width-.5)*2,-1,1)
	if absf(delta)>.8 and mouse.x>0 and mouse.x<width:
		yaw += signf(delta)*(absf(delta)-.8)*7*dt
	camera.position = xyz(follow)+Vector3(0,15,11).rotated(Vector3.UP,yaw)
	camera.look_at(xyz(follow))
	var hit = Plane(Vector3.UP,0).intersects_ray(camera.project_ray_origin(mouse),camera.project_ray_normal(mouse))
	if hit != null:
		aim = (Vector2(hit.x,hit.z)-pos).normalized()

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
	if is_player:
		for e in enemies:
			if point.distance_to(e.pos)<.62:
				return false
	return true

func move(point: Vector2, amount: Vector2, is_player := false) -> Vector2:
	if valid(point+Vector2(amount.x,0),is_player):
		point.x += amount.x
	if valid(point+Vector2(0,amount.y),is_player):
		point.y += amount.y
	return point

func strike(heavy: bool):
	if cooldown > 0 or (heavy and stamina < 18):
		return
	cooldown = (.63 if heavy else .33) * (1.4 if stamina < 5 else 1.0)
	stamina = maxf(0,stamina-(18 if heavy else 4))
	slash.position = xyz(pos,.56)
	swing_time = .20
	swing_angle = atan2(aim.x,aim.y)
	slash.rotation.y = atan2(aim.x,aim.y)
	slash.visible = true
	slash.scale = Vector3(1.29,1,1.29) if heavy else Vector3.ONE
	for foe in enemies.duplicate():
		var dir: Vector2 = foe.pos-pos
		if dir.length() > (2.5 if heavy else 2.05) or dir.normalized().dot(aim)<(.15 if heavy else .42) or not clear_path(pos,foe.pos):
			continue
		foe.hp -= (43 if heavy else 20)+power
		if heavy:
			foe.wind = 0
			foe.rest = .45
		if foe.hp <= 0:
			var coin := block(xyz(foe.pos,.28),Vector3(.24,.24,.24),GOLD,true)
			var token := CylinderMesh.new()
			token.radial_segments = 10
			token.top_radius = .17
			token.bottom_radius = .17
			token.height = .065
			coin.mesh = token
			coin.rotation.z = 1.18
			loot.append({"node":coin,"pos":foe.pos})
			foe.body.queue_free()
			enemies.erase(foe)
			if enemies.is_empty():
				warp.visible = true
				say("Floor clear! Collect your gold and reach the stairs or crystal.")
	refresh()

func _physics_process(dt: float):
	if not active or frozen:
		return
	clock += dt
	cooldown = maxf(0,cooldown-dt)
	dodge = maxf(0,dodge-dt)
	invulnerable = maxf(0,invulnerable-dt)
	notice_time -= dt
	if notice_time<0:
		note.text = ""
	if holding:
		charge += dt
	if slash.visible:
		swing_time -= dt
		slash.rotation.y = swing_angle+(swing_time-.1)*4
		if swing_time <= 0:
			slash.visible = false
	warp.rotation.y += dt*1.7
	warp.position.y = 1.62+sin(clock*3)*.10
	update_camera(dt)
	var direction := Vector2(float(Input.is_key_pressed(KEY_D))-float(Input.is_key_pressed(KEY_A)),float(Input.is_key_pressed(KEY_S))-float(Input.is_key_pressed(KEY_W))).normalized().rotated(-yaw)
	var sprint := Input.is_key_pressed(KEY_SHIFT) and stamina>2 and direction.length()>0
	stamina = clampf(stamina + (-18 if sprint else 12)*dt,0,100)
	hp = minf(110,hp+.75*dt)
	var motion := dash_dir*9 if dodge>0 else direction*(5.5 if sprint else 3.6)
	pos = move(pos,motion*dt,true)
	player.position = xyz(pos,.74+absf(sin(clock*10))*.065*direction.length())
	hero_shade.position.y = .032-player.position.y
	player.flip_h = aim.rotated(yaw).x<0
	player.modulate = Color("ffa868") if holding and charge>.32 else Color("ff9184") if invulnerable>.35 else Color.WHITE
	var cell := Vector2i(pos.round())
	if not seen.has(cell) or not seen.has(str(cell)):
		for dx in range(-4,5):
			for dy in range(-4,5):
				seen[cell+Vector2i(dx,dy)] = true
		seen[str(cell)] = true
	for item in loot.duplicate():
		item.node.rotation.y += dt*3
		if pos.distance_to(item.pos)<1.1:
			gold += 5+depths[region]
			item.node.queue_free()
			loot.erase(item)
	for foe in enemies:
		var dir: Vector2 = pos-foe.pos
		var sight := dir.length() < (25 if boss else 6) and clear_path(pos,foe.pos)
		foe.rest = maxf(0,foe.rest-dt)
		foe.body.modulate = Color.WHITE
		if foe.wind>0:
			foe.wind -= dt
			foe.body.modulate = Color(2.4,1.15,.22)
			if foe.wind<=0:
				foe.rest = 1.05
				if dir.length()<1.65 and invulnerable<=0 and sight:
					hp -= (18 if boss else 7)+depths[region]
					invulnerable = .55
					if hp<=0:
						fall()
						return
		elif sight and foe.rest<=0:
			if dir.length()<1.18:
				foe.wind = .52
			else:
				var next := move(foe.pos,dir.normalized()*dt*1.75)
				if next.distance_to(pos)>.65:
					foe.pos = next
		foe.body.position = xyz(foe.pos,.74*foe.scale+sin(clock*5+foe.pos.x)*.032)
		foe.shade.position.y = (.032-foe.body.position.y)/foe.scale
		foe.body.flip_h = dir.rotated(yaw).x < 0
	for i in enemies.size():
		enemies[i].body.visible = clear_path(pos,enemies[i].pos)
	refresh()

func fall():
	hp = 110
	stamina = 100
	depths.fill(1)
	gold = 0
	power = 0
	potions = 3
	save_hub()
	town("You fell. Depths reset. Banked gold is safe.")

func finish_floor():
	if enemies.is_empty():
		power += 2
	depths[region] += 1

func extract():
	if boss:
		finish_floor()
	bank += gold
	var recovered := gold
	gold = 0
	hp = 110
	stamina = 100
	potions = 3
	save_hub()
	town("Extracted safely. Deposited %d gold." % recovered)

func resume():
	frozen = false
	camp_open = false
	pause_panel.queue_free()

func pause_menu(crystal: bool):
	frozen = true
	camp_open = crystal
	holding = false
	var box := panel(get_viewport().get_visible_rect().size*.5-Vector2(215,125),430)
	pause_panel = box.get_parent()
	label(box,"Warp crystal" if crystal else "Expedition paused",26,GOLD)
	if crystal:
		label(box,"It glows with otherworldly light.",16)
		button(box,"Extract to Stonehaven",extract)
	else:
		label(box,"Move the mouse to either edge to rotate.\nScroll to zoom. Orange warns of an attack.",16)
	button(box,"Stay here" if crystal else "Resume",resume)

func interact():
	if pos.distance_to(Vector2(Layout.CAMP))<1.8 and warp.visible:
		pause_menu(true)
	elif pos.distance_to(Vector2(Layout.EXIT))<1.8 and (not boss or enemies.is_empty()):
		finish_floor()
		enter(region)

func _unhandled_input(event: InputEvent):
	if not active:
		return
	if event.is_action_pressed("ui_cancel"):
		if frozen:
			resume()
		else:
			pause_menu(false)
		return
	if frozen:
		return
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT:
			if event.pressed:
				holding = true
				charge = 0
			elif holding:
				holding = false
				strike(charge>=.32)
		elif event.pressed and event.button_index in [MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN]:
			camera.size = clampf(camera.size+(-1 if event.button_index==MOUSE_BUTTON_WHEEL_UP else 1),8,22)
	elif event is InputEventKey and event.pressed and not event.echo:
		match event.keycode:
			KEY_SPACE:
				if stamina>=20 and dodge<=0:
					dash_dir = aim
					dodge = .22
					invulnerable = .31
					stamina -= 20
			KEY_1:
				if potions>0 and hp<110:
					potions -= 1
					hp = minf(110,hp+45)
			KEY_E:
				interact()

func atmosphere():
	var backdrop := MeshInstance3D.new()
	var quad := QuadMesh.new()
	quad.size = Vector2(140,140)
	backdrop.mesh = quad
	backdrop.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var shader := ShaderMaterial.new()
	shader.shader = preload("res://art/depths.gdshader")
	shader.set_shader_parameter("mist",Color(Scenery.PALETTES[region][3]))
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
