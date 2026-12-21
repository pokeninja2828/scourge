extends SceneTree

func _initialize():
	run.call_deferred()

func press_key(code):
	for state in [true,false]:
		var event:=InputEventKey.new()
		event.keycode=code
		event.pressed=state
		root.push_input(event,true)
	await process_frame

func click(at:Vector2):
	var motion:=InputEventMouseMotion.new()
	motion.position=at
	root.push_input(motion,true)
	for state in [true,false]:
		var event:=InputEventMouseButton.new()
		event.position=at
		event.button_index=MOUSE_BUTTON_LEFT
		event.pressed=state
		root.push_input(event,true)
	await process_frame

func button(g,caption):
	await process_frame
	await process_frame
	for node in g.ui.find_children("*","Button",true,false):
		if node.text.contains(caption) and node.is_visible_in_tree():
			await click(node.get_global_rect().get_center())
			return
	assert(false,"Missing button "+caption)

func run():
	var g=load("res://scenes/Stonehaven.tscn").instantiate()
	g.save_prefix="user://gate-%d-"%Time.get_ticks_usec()
	root.add_child(g)
	var save=preload("res://scripts/record.gd").new()
	for i in 2:
		save.fresh(["Gale","Tor"][i],0,0,false)
		assert(save.store(g.path_for(i)) and save.store(g.path_for(i)))
	g.lodge.profiles()
	await button(g,"Gale")
	await button(g,"Delete")
	await button(g,"Cancel")
	assert(save.load_slot(g.path_for(0)))
	await button(g,"Delete")
	await button(g,"Delete permanently")
	assert(not save.load_slot(g.path_for(0)))
	assert(FileAccess.file_exists(g.path_for(0)+".archived"))
	await button(g,"Tor")
	await button(g,"Load")
	assert(g.d.name=="Tor")
	print("PASS cancel, delete, backup cleanup and separate slot load")
	var features:={}
	for region in 5:
		for n in 3:
			g.enter(region)
			var before:=[]
			for t in g.trap_plates:
				before.append(t.cell)
				if t.kind:
					var side=Vector2i(t.front.orthogonal())
					assert(g.tiles.has(Vector2i(t.cell)+side) and g.tiles.has(Vector2i(t.cell)-side))
			assert(before.size()>=3)
			features[[g.sites.size(),g.pact.is_empty(),g.wilds.supplies.size()]]=true
			g.checkpoint()
			g.enter(region,true)
			assert(before==g.trap_plates.map(func(t):return t.cell))
			await process_frame
	assert(features.size()>1)
	print("PASS varied sites, straight wall mounts and consistent traps after reload in five regions")
	g.queue_free()
	await create_timer(.45).timeout
	quit()
