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
	g.save_prefix="user://test-control-%d-"%Time.get_ticks_usec()
	root.add_child(g)
	assert(not FileAccess.file_exists(g.path_for(2)),"Run with isolated user directory")
	await button(g,"Slot 3")
	await button(g,"Mage")
	await button(g,"Elf")
	await button(g,"Enter Stonehaven")
	await button(g,"Later")
	assert(g.d.job==2 and g.d.kind==2)
	var helm=g.record.item(1,1,true)
	g.d.bag.append(helm)
	await press_key(KEY_I)
	await process_frame
	await process_frame
	var found:=false
	for cell in g.ui.find_children("*","Button",true,false):
		if cell.tooltip_text.begins_with(g.record.name_of(helm)):
			await click(cell.get_global_rect().get_center())
			found=true
			break
	assert(found)
	await button(g,"Try on")
	assert(g.lodge.wardrobe.model.equipped_names.has("Helm") and g.record.equipped(1).is_empty())
	await button(g,"Equip")
	assert(g.record.equipped(1)==helm)
	await button(g,"Hide armor")
	assert(not g.lodge.wardrobe.model.equipped_names.has("Helm"))
	await button(g,"Show armor")
	await press_key(KEY_I)
	assert(not g.frozen and g.player.equipped_names.has("Helm"))
	print("PASS grid click, try on, equip, hide, show, close")
	await button(g,"World map")
	await button(g,"Caverns")
	assert(g.active)
	await press_key(KEY_I)
	assert(g.frozen and g.lodge.tab=="Pack")
	await press_key(KEY_ESCAPE)
	assert(not g.frozen)
	g.set_physics_process(false)
	g.aim=Vector2.RIGHT
	await click(Vector2(835,361))
	assert(g.shots.size()==1)
	await press_key(KEY_SPACE)
	assert(g.roll_buffer>0 and g.dodge==0)
	g._physics_process(.05)
	assert(g.dodge>0)
	g.warp.visible=true # Fixture for crystal interaction
	g.pos=Vector2(Layout.CAMP)
	g.interact()
	await button(g,"Return to Stonehaven")
	assert(not g.active)
	await button(g,"World map")
	await button(g,"Caverns")
	await press_key(KEY_ESCAPE)
	await button(g,"Save and quit")
	assert(not g.active)
	await button(g,"Field guide")
	await button(g,"Return")
	await button(g,"Resume")
	await button(g,"Load")
	assert(g.active)
	print("PASS real mouse and keyboard events, menus, spell, dodge, camp, quit, guide and resume")
	g.queue_free()
	await create_timer(.5).timeout
	quit()

const Layout=preload("res://scripts/layout.gd")
