extends SceneTree
func _initialize():run.call_deferred()
func run():
	seed(243)
	var g=load("res://scenes/Stonehaven.tscn").instantiate()
	g.save_prefix="user://trailtest-"
	root.add_child(g)
	g.set_physics_process(false)
	g.lodge.create(0)
	g.lodge.begin(0)
	g.depths[0]=2
	g.enter(0)
	var enemy=g.enemies.back()
	var id=enemy.id
	assert(id and g.wilds.trail.id==id)
	g.pos=g.wilds.trail.point
	g.interact()
	assert(g.frozen)
	g.wilds.trail.resolve(true)
	assert(g.d.quarry==id and not g.frozen)
	g.select_slot(0)
	assert(g.d.quarry==id and g.shrine_used.has(55) and not g.wilds.trail.marker)
	enemy=g.enemies.back()
	enemy.pos=g.pos+Vector2.RIGHT
	g.think(enemy,.017)
	var kind=enemy.look.kind
	var rival=g.record.find_hunter(id)
	var look=rival.look.duplicate(true)
	assert(g.d.journal[kind].seen==1)
	g.checkpoint()
	g.select_slot(0)
	enemy=g.enemies.back()
	g.think(enemy,.017)
	assert(g.d.journal[kind].seen==1)
	g.bind_pet(enemy,1.)
	assert(g.d.journal[kind].bound==1 and g.d.legends.front().outcome=="Bound")
	var ally=g.d.members.front()
	assert(ally.former.art_id==rival.art_id)
	ally.loyalty=0
	g.companions(.017)
	var turned=g.d.rivals.back()
	assert(turned.betrayed and turned.look==look and turned.art_id==rival.art_id)
	assert(turned.meetings==1 and g.Feud.greeting(turned).contains("carried"))
	assert(g.enemies.all(func(e):return not e.id))
	print("PASS scout, saved choice, journal, binding, companion memory and single hunter cap")
	g.d.bones=1
	g.extract(true)
	g.lodge.open("Chronicle")
	g.lodge.journal(0)
	g.lodge.close()
	g.checkpoint()
	var cfg=ConfigFile.new()
	cfg.set_value("save","record",{"version":3})
	cfg.save(g.save_path)
	assert(g.record.load_slot(g.save_path) and g.record.d.journal[kind].bound==1)
	print("PASS journal rendering and malformed slot fallback")
	g.queue_free()
	await create_timer(.55).timeout
	quit()
