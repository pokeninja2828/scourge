extends SceneTree
func _initialize():run.call_deferred()
func run():
	var g=load("res://scenes/Stonehaven.tscn").instantiate()
	var old=g.R.new()
	old.fresh("Town test",1,0,false)
	old.d.cash=576
	var prefix="user://scorge14-2.cfg"
	assert(not FileAccess.file_exists(prefix) and not FileAccess.file_exists(g.path_for(2)),"Use a fresh XDG_DATA_HOME")
	assert(old.store(prefix))
	root.add_child(g)
	g.set_physics_process(false)
	g.select_slot(2)
	assert(g.d.name=="Town test" and g.d.cash==576 and FileAccess.file_exists(prefix))
	var h=g.haven
	assert(h.live and h.walkers.is_empty() and h.near==8)
	for i in 9:
		g.pos=h.SPOTS[i]+h.OFFSET[i]
		h.tick(.03)
		assert(h.near==i)
	print("PASS import, spawn and all nine NPC interaction points")
	var a=h.square
	for p in a.STALLS:
		g.pos=p+Vector2.DOWN*1.19
		h.tick(.016)
		assert(h.square.counter>=0 and h.near!=8)
		assert(a.slide(p+Vector2.DOWN*.79,p+Vector2.DOWN*.89).y>p.y+.8)
	h.talk()
	assert(g.frozen and g.lodge.tab=="Town Hall")
	g.lodge.close()
	g.d.town.Merchant=1
	h.refresh()
	h.tick(.016)
	h.talk()
	assert(g.frozen and g.lodge.tab=="Trade")
	g.lodge.close()
	print("PASS counter access, collision and merchant unlock")
	var key=InputEventKey.new()
	key.keycode=KEY_F2
	key.pressed=true
	h.input(key)
	assert(h.panels.all(func(n):return not n.visible))
	h.input(key)
	assert(h.panels.all(func(n):return n.visible))
	g.enter(1)
	assert(not h.live and not h.square)
	g.d.bones=1
	g.extract(true)
	assert(h.live and h.square and h.houses.size()==9)
	print("PASS interface visibility, expedition and town re-entry")
	g.queue_free()
	await create_timer(.45).timeout
	quit()
