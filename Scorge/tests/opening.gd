extends SceneTree
func _initialize():run.call_deferred()

func launch():
	var game=load(ProjectSettings.get_setting("application/run/main_scene")).instantiate()
	game.save_prefix="user://opening-test-"
	root.add_child(game)
	var intro=game.get_node("Interface/Opening")
	intro.set_process(false)
	assert(intro.tone.playing and game.audio.track==-1)
	assert(not intro.tone.stream.loop and intro.tone.stream.get_length()>3.8)
	return game

func run():
	var g=launch()
	var intro=g.get_node("Interface/Opening")
	intro._process(3.17)
	assert(g.audio.track==-1 and intro.modulate.a==1.)
	intro._process(.48)
	assert(g.audio.track==0 and intro.modulate.a>.4 and intro.modulate.a<.6)
	intro._process(.5)
	await process_frame
	await process_frame
	assert(not g.has_node("Interface/Opening"))
	g.lodge.profiles()
	assert(not g.has_node("Interface/Opening") and g.audio.track==0)
	print("PASS startup chime, timed theme transition, one launch per session")
	g.queue_free()
	await process_frame
	for code in [0,KEY_SPACE,KEY_ESCAPE,KEY_ENTER]:
		g=launch()
		intro=g.get_node("Interface/Opening")
		await process_frame
		intro._process(.4)
		var button=g.ui.find_children("*","Button",true,false)[0]
		var at=button.get_global_rect().get_center()
		for state in [true,false]:
			var e
			if code==0:
				e=InputEventMouseButton.new()
				e.position=at
				e.button_index=MOUSE_BUTTON_LEFT
			else:
				e=InputEventKey.new()
				e.keycode=code
			e.pressed=state
			root.push_input(e,true)
		assert(intro.skipping==0. and button.is_inside_tree())
		intro._process(.26)
		await process_frame
		await process_frame
		assert(g.audio.track==0 and not g.has_node("Interface/Opening") and button.is_inside_tree())
		g.queue_free()
		await process_frame
	print("PASS click, Space, Escape and Enter skip without entering a slot")
	await create_timer(.4).timeout
	quit()
