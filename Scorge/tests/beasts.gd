extends SceneTree
const B=preload("res://scripts/beast.gd")
func _initialize():run.call_deferred()
func run():
	for i in B.NAMES.size():
		for p in 3:
			var l=B.identity({"skin":i},0,100+i)
			for j in 5:
				var b=B.new()
				b.build(l,"Overlord" if j==4 else "")
				b.animate(.016,Vector2.RIGHT,Vector2.UP,.57)
				assert(b.kind==i and b.head.mesh and b.torso.mesh)
				assert(l.stage==j and (not j or l.path==p))
				b.free()
				B.grow(l,p if not j else (p+1)%3)
			assert(l.stage==4)
	print("PASS 375 models, stable mutation paths, cap and pose")
	var g=load("res://scenes/Stonehaven.tscn").instantiate()
	g.save_prefix="user://beast-test-%d-"%Time.get_ticks_usec()
	root.add_child(g)
	g.set_physics_process(false)
	g.lodge.create(0)
	g.lodge.begin(0)
	g.enter(2)
	var original=g.enemies[0].look.duplicate()
	g.checkpoint()
	g.select_slot(0)
	assert(g.enemies[0].look==original)
	g.bind_pet(g.enemies[0],1.)
	var a=g.d.members[0]
	assert(a.look==original)
	g.lodge.open("Pack")
	g.lodge.open("Party")
	g.lodge.inspect_beast(a)
	g.lodge.close()
	# Use a floor without an existing hunter for an immediate betrayal.
	if g.hunter_used:
		for enemy in g.enemies.duplicate():
			if enemy.id:g.remove_enemy(enemy,true)
		g.hunter_used=false
	a.loyalty=0
	g.companions(.017)
	var hunter=g.enemies.back()
	assert(hunter.look==original and hunter.id)
	g.fall(hunter)
	var h=g.record.ruler(2)
	assert(h.look.stage==1 and h.look.seed==original.seed)
	g.town()
	g.lodge.open("Chronicle")
	g.lodge.inspect_beast(h)
	g.lodge.close()
	g.depths[2]=10
	g.enter(2)
	assert(g.enemies[0].look==h.look and g.enemies[0].body.kind==original.kind)
	print("PASS reload, tame, view, betrayal, promotion, trophy, boss reunion")
	g.queue_free()
	await create_timer(.6).timeout
	quit()
