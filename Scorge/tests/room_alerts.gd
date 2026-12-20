extends SceneTree
func _initialize():run.call_deferred()
func run():
	var g=load("res://scenes/Stonehaven.tscn").instantiate()
	root.add_child(g)
	g.set_physics_process(false)
	g.save_prefix="user://alerts-"
	g.save_path=g.path_for(0)
	g.record.fresh("Scout",0,0,false)
	g.sync_in()
	g.enter(0)
	var last=g.enemies.back()
	last.pos=Vector2(25,25)
	for e in g.enemies.duplicate():
		if e==last:continue
		e.defiant=false
		g.hit(e,100000)
		assert(g.banner_time<=0 and not g.full_clear())
	g.bind_pet(last,1.)
	assert(g.full_clear() and g.banner=="FLOOR CLEARED")
	g.finish_floor()
	assert(g.d.pending and g.banner_time<=0)
	print("PASS every intermediate kill stays quiet, last tame grants full clear and perk at stairs")
	g.choose(g.d.pending.picks[0])
	g.depths[1]=2
	g.enter(1)
	var hunter=g.enemies.back()
	assert(hunter.id)
	hunter.flee=1.
	hunter.tested=true
	hunter.pos=Vector2(g.Layout.EXIT)
	g.think(hunter,.02)
	assert(g.d.snapshot.escaped and g.banner_time<=0)
	g.checkpoint()
	g.enter(1,true)
	while g.enemies.size()>1:
		g.remove_enemy(g.enemies.front(),true)
		assert(g.banner_time<=0)
	var potions=g.d.items[0]
	g.remove_enemy(g.enemies.front(),true)
	assert(g.banner.begins_with("PARTIAL CLEARED") and not g.full_clear())
	g.resolve_floor()
	assert(g.d.items[0]==potions+1)
	var progress=g.d.clears
	g.finish_floor()
	assert(g.d.clears==progress and not g.d.pending and g.banner_time<=0)
	print("PASS escape, reload, partial clear, single potion and no perk progress")
	g.queue_free()
	await create_timer(.5).timeout
	quit()
