extends SceneTree

func _initialize():
	run.call_deferred()

func run():
	var g=load("res://scenes/Stonehaven.tscn").instantiate()
	var old=g.R.new()
	var shared="user://scorge15-0.cfg"
	if FileAccess.file_exists(shared) or FileAccess.file_exists(g.path_for(0)) or FileAccess.file_exists("user://illustration.cfg"):
		push_error("Run only with isolated blank user data")
		quit(1)
		return
	old.fresh("Old guard",0,0,false)
	old.d.cash=241
	old.d.courier_complete=true
	assert(old.store(shared))
	var before=FileAccess.get_sha256(shared)
	root.add_child(g)
	g.set_physics_process(false)
	g.select_slot(0)
	assert(g.d.cash==241 and g.d.courier_complete and g.haven.live)
	g.d.cash=349
	assert(g.checkpoint())
	g.import_worlds()
	assert(old.load_slot(g.path_for(0)) and old.d.cash==349)
	assert(FileAccess.get_sha256(shared)==before and old.load_slot(shared) and old.d.cash==241)
	print("PASS 0.19 copy, isolated save, repeat import and rollback")
	assert(g.art_mode==0 and g.sun.light_energy>.7)
	g.enter(0)
	assert(g.sun.light_energy<.6)
	var key=InputEventKey.new()
	key.pressed=true
	key.keycode=KEY_F4
	root.push_input(key,true)
	assert(g.art_mode==1 and g.sun.light_energy>.7)
	root.push_input(key,true)
	assert(g.art_mode==2 and g.sun.light_energy<.6)
	g.art_mode=0
	g.load_art()
	assert(g.art_mode==2)
	print("PASS automatic light change, F4 and saved style")
	for kind in 25:
		var beast=g.Beast.new()
		g.dungeon.add_child(beast)
		beast.build({"kind":kind,"seed":416,"stage":0,"path":-1},"",true)
		beast.animate(.016,Vector2.ZERO,Vector2.DOWN)
		assert(beast.head and beast.head.material_override.shader==g.Figure.Kit.surface().shader)
		beast.queue_free()
	print("PASS Ashgate material and animation on all 25 creature bodies")
	g.queue_free()
	await create_timer(.7).timeout
	quit()
