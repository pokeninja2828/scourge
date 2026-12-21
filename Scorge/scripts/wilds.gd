extends RefCounted
const Art=preload("res://scripts/art.gd")
var g
var decor:=[]
var supplies:=[]
var random:=RandomNumberGenerator.new()
const Traces=preload("res://scripts/traces.gd")
var trail:Traces
var weather:CPUParticles3D

func place(game,walls):
	g=game
	decor.clear()
	supplies.clear()
	random.seed=g.floor_seed
	trail=Traces.new()
	trail.build(g)
	trail.nest()
	var taken:={}
	# Deep rows and a brighter near layer give the walls a physical setting.
	for pass_id in 2:
		for tile:Vector2i in walls:
			if random.randf()>.56:continue
			var outward:=Vector2.ZERO
			for off in [Vector2i.UP,Vector2i.LEFT,Vector2i.RIGHT,Vector2i.DOWN]:
				if g.tiles.has(tile+off):outward-=Vector2(off)
			if outward==Vector2.ZERO:continue
			var at:=Vector2(tile)+outward.normalized()*(3.25 if not pass_id else .68)
			var key:=Vector2i((at/1.95).round())
			if taken.has(key) or g.tiles.has(Vector2i(at.round())):continue
			taken[key]=true
			var size:=random.randf_range(1.5,2.4) if not pass_id else random.randf_range(1.04,1.65)
			var choice:=1 if pass_id and random.randf()<.21 else 0
			if pass_id and (tile.x+tile.y)%3!=0:
				decor.append(Traces.border(g.dungeon,g.xyz(at,.26),g.region,absi(tile.x+tile.y*7)%3,size*.86))
				continue
			var variant:=int((absi(tile.x*11+tile.y*7)+choice+g.scenery_id)%3)
			var prop=Traces.border(g.dungeon,g.xyz(at,.29 if pass_id else -1.13),g.region,variant,size*.88)
			prop.rotation.y+=PI*float(random.randi()%2)
			if not pass_id:prop.material_override=preload("res://scripts/gear.gd").masonry()
			decor.append(prop)
	for i in 9:
		var room:=Vector2(5+(i%3)*10,5+floori(i/3.)*10)
		if i==4 or g.boss:continue
		var at:=room+Vector2(-1.45,1.17)
		if g.layout_version>=7:
			if i==0 or not g.feature(10+i,32):continue
			if g.trap_plates.any(func(t):return t.cell.distance_to(at)<3.):continue
		if g.tiles.has(Vector2i(at.round())) and not g.shrine_used.has(10+i):
			var stack=preload("res://scripts/masonry.gd").prop(g.dungeon,g.xyz(at),2)
			supplies.append({"node":stack,"pos":at,"key":10+i})
	weather=CPUParticles3D.new()
	weather.amount=135
	weather.lifetime=4.0
	weather.preprocess=3
	weather.emission_shape=CPUParticles3D.EMISSION_SHAPE_BOX
	weather.emission_box_extents=Vector3(11,2,8)
	weather.direction=Vector3(.43,1 if g.region in [0,4] else -1,.1)
	weather.gravity=Vector3.ZERO
	weather.spread=26
	weather.initial_velocity_min=.46
	weather.initial_velocity_max=1.47
	weather.scale_amount_min=.4
	weather.scale_amount_max=1.23
	var speck:=BoxMesh.new()
	speck.size=Vector3(.042,.044,.037) if g.region!=3 else Vector3(.1,.06,.027)
	var material:=StandardMaterial3D.new()
	material.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	material.albedo_color=Color(["e9a2ff","ffca72","dff8ff","deae44","8fffde"][g.region])
	if g.scenery_id:
		material.albedo_color=Color(g.Scenery.palette(g.region,g.scenery_id)[4])
		weather.direction=Vector3(.8 if g.scenery_id==1 else -.36,1. if g.region==0 or g.scenery_id==2 else -1.,.15)
	speck.material=material
	weather.mesh=speck
	g.dungeon.add_child(weather)
	tick()

func tick(dt:=0.):
	trail.flutter(dt)
	trail.update()
	weather.emitting=not g.d.get("lean",false)
	weather.position=g.xyz(g.pos,1.3 if g.region in [0,4] else 4.1)
	if trail.last.distance_squared_to(g.pos)<.014 and absf(trail.yaw-g.yaw)<.025 and absf(trail.zoom-g.camera.size)<.15:return
	trail.last=g.pos
	trail.yaw=g.yaw
	trail.zoom=g.camera.size
	for item in decor:
		var delta:=Vector2(item.position.x,item.position.z)-Vector2(g.pos)
		item.visible=delta.length_squared()<245
		if not item.visible:continue
		var local:=delta.rotated(g.yaw)
		item.transparency=.84 if local.y>0 and local.y<4.2 and absf(local.x)<2.25 else .36*smoothstep(12.,22.,g.camera.size)

func smash(at:Vector2,radius:float,arc:=false):
	for box in supplies.duplicate():
		var delta:Vector2=box.pos-at
		if delta.length()>radius or not g.clear_path(at,box.pos):continue
		if arc and delta.normalized().dot(g.aim)<.2:continue
		g.shrine_used[box.key]=true
		box.node.queue_free()
		supplies.erase(box)
		var coins:=random.randi_range(3,8)
		g.d.cash+=coins
		var item:int=[0,1,2,3,5][random.randi()%5]
		var words:="+%d G"%coins
		if random.randf()<.16 and g.record.used()<g.record.capacity():
			g.d.items[item]+=1
			words+="   + "+g.lodge.SUPPLY[item]
		g.popup(box.pos,words,g.GOLD)
		g.audio.cue("gain")
		burst(box.pos,Color("ffbc69"))

func burst(at:Vector2,color:Color):
	for i in 7:
		var point:Vector3=g.xyz(at,.65)
		var dir:=Vector3(random.randf_range(-1,1),random.randf_range(.15,1),random.randf_range(-1,1))
		var shard=g.block(point,Vector3(.052,.115,.052),color,true)
		shard.rotation=dir*3
		var t=shard.create_tween()
		t.tween_property(shard,"position",point+dir*.65,.19)
		t.parallel().tween_property(shard,"scale",Vector3.ONE*.16,.23)
		t.tween_callback(shard.queue_free)
