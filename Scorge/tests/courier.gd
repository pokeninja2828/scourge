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
	root.add_child(g)
	g.set_physics_process(false)
	g.save_prefix="user://courier-test-"
	g.lodge.create(0)
	g.lodge.hard=true
	g.lodge.begin(0)
	var initial=g.d.items.duplicate()
	assert(g.haven.courier.running)
	for i in 11:await press_key(KEY_E)
	var c=g.haven.courier
	assert(c.practice)
	c.complete()
	assert(c.running)
	await press_key(KEY_1)
	await press_key(KEY_ESCAPE)
	assert(g.d.items==initial and not g.haven.courier.running and g.haven.courier.near())
	print("PASS cancel and early completion preserve real supplies")
	for attempt in 2:
		await press_key(KEY_E)
		await button(g,"Replay" if attempt else "Take the courier")
		c=g.haven.courier
		for i in 11:await press_key(KEY_E)
		for key in [KEY_1,KEY_4,KEY_I,KEY_E,KEY_E]:await press_key(key)
		assert(c.practice.lesson==5)
		var key:=InputEventKey.new()
		key.keycode=KEY_D
		key.pressed=true
		Input.parse_input_event(key)
		Input.flush_buffered_events()
		for n in 100:c.tick(.02)
		assert(c.practice.lesson==6)
		await click(Vector2(560,220))
		await press_key(KEY_5)
		for n in 115:c.tick(.02)
		key.pressed=false
		Input.parse_input_event(key)
		Input.flush_buffered_events()
		assert(c.practice.lesson==9)
		await press_key(KEY_E)
		await press_key(KEY_E)
		assert(not g.active and not g.d.dead and g.d.courier_complete)
		g.select_slot(0)
		assert(not g.haven.courier.running and g.d.items[4]==initial[4]+5 and g.d.members.is_empty())
		print("PASS guided completion, extraction and reload" if not attempt else "PASS no repeat reward")
	g.queue_free()
	await process_frame
	await create_timer(.7).timeout
	quit()
