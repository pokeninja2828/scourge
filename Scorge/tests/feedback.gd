extends SceneTree

func _initialize():
	run.call_deferred()

func key(g,code:int):
	var ev:=InputEventKey.new()
	ev.keycode=code
	ev.pressed=true
	g._unhandled_input(ev)

func run():
	var g=load("res://scenes/Stonehaven.tscn").instantiate()
	root.add_child(g)
	g.set_physics_process(false)
	g.record.fresh("Sable",1,0,false)
	g.save_path="user://feedback-test.cfg"
	g.sync_in()
	seed(817)
	g.enter(0)
	g.stamina=16.
	g.d.mp=9.
	g.strike(true)
	assert(g.stamina==16 and g.d.mp==9 and g.mana_bar.has_meta("pulse") and not g.stamina_bar.has_meta("pulse"))
	g.d.mp=10.
	g.strike(true)
	assert(g.stamina==0 and g.d.mp==0 and g.stamina_bar.has_meta("pulse"))
	assert(g.exhausted and not g.hp_bar.has_meta("pulse"))
	g.hurt(int(g.cap[0]*.8),{})
	assert(g.hp_bar.has_meta("pulse"))
	await create_timer(.62).timeout
	for bar in [g.hp_bar,g.stamina_bar,g.mana_bar]:
		assert(not bar.has_meta("pulse"))
		assert(bar.get_theme_stylebox("background").border_width_left==0)
	print("PASS exact depletion, isolated resource rejection, low health and pulse cleanup")
	g.queued=1
	g.quick_draw=true
	g.holding=true
	g.roll_buffer=.05
	key(g,KEY_M)
	assert(g.frozen and g.lodge.tab=="Floor map" and not g.quick_draw and not g.holding and g.queued==-1 and not g.roll_buffer)
	var clock=g.clock
	g._physics_process(.016)
	assert(g.clock==clock)
	key(g,KEY_M)
	assert(not g.frozen)
	g.stamina=20.
	g.travel=Vector2.RIGHT
	g.aim=Vector2.LEFT
	g.roll()
	assert(g.dash_dir==Vector2.LEFT and g.stamina==0)
	print("PASS paused floor map toggle, cancelled inputs and stationary roll direction")
	var gear=g.record.item(1,0,true)
	gear.traits=["Brittle","Razor edge"]
	var snapshot=g.d.duplicate(true)
	var changes=g.lodge.wardrobe.comparison(g.record,gear)
	assert(g.d==snapshot and changes.size()>=2 and changes.has(["-5 max HP",false]))
	print("PASS loadout preview includes trait tradeoffs without changing equipment")
	g.d.bag.append(gear)
	g.lodge.open("Pack")
	var pack=g.lodge.wardrobe
	pack.change_category(1,g.lodge)
	assert(pack.selected=="g"+str(gear.id))
	pack.change_category(2,g.lodge)
	assert(pack.selected.begins_with("s"))
	pack.change_category(4,g.lodge)
	assert(pack.selected!="g"+str(gear.id))
	g.lodge.close()
	assert(not g.frozen and g.d.bag.has(gear))
	print("PASS gear, supply and empty locked filters preserve the inventory")
	g.pos=Vector2(g.Layout.EXIT)
	g.refresh()
	assert("No perk credit" in g.hint.text)
	for e in g.enemies.duplicate():g.remove_enemy(e,true)
	g.refresh()
	assert("Choose a perk" in g.hint.text)
	g.d.snapshot.escaped=true
	g.refresh()
	assert("Hunter escaped" in g.hint.text)
	print("PASS stair hints for unfinished, full and escaped-hunter outcomes")
	g.queue_free()
	await create_timer(.3).timeout
	quit()
