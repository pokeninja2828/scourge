extends SceneTree
func _initialize():run.call_deferred()
func run():
	var g=load("res://scenes/Stonehaven.tscn").instantiate()
	g.save_prefix="user://relics-%d-"%Time.get_ticks_usec()
	root.add_child(g)
	g.set_physics_process(false)
	var r=g.record
	r.fresh("Edda",0,0,false)
	g.save_path=g.path_for(0)
	g.sync_in()
	g.enter(0)
	var items=[]
	for name in g.R.RELICS:
		var it=r.relic(1,name)
		items.append(it)
		g.d.bag.append(it)
		g.drop(g.pos+Vector2.UP*3,it.duplicate())
		assert(g.lodge.info(it).contains(g.R.RELICS[name]))
	g.lodge.open("Pack")
	g.lodge.swap(items[0],true)
	var extra=r.relic(1,"Hermes Boots")
	g.d.bag.append(extra)
	g.lodge.swap(extra,true)
	assert(r.ring_count()==1 and extra in g.d.bag)
	for i in range(1,5):g.lodge.swap(items[i],true)
	assert(r.ring_count()==5)
	g.lodge.swap(items[5],true)
	assert(not r.wears(items[5].name))
	g.lodge.close()
	assert(r.pace()==1.5 and r.recovery(0)==2. and r.recovery(1)==1.5 and r.recovery(2)==1.5)
	g.equipment_effects()
	g.player.animate(.02,Vector2.RIGHT*4.,Vector2.RIGHT)
	assert(g.player.sparks.emitting)
	g.player.animate(.02,Vector2.ZERO,Vector2.RIGHT)
	assert(not g.player.sparks.emitting)
	print("PASS five shared slots, recovery multipliers and trail start/stop")
	var e=g.enemies[0]
	e.body.kind=7
	g.invulnerable=0.
	var before=g.hp
	g.warn_zone(g.pos,1.,.3,e)
	g.update_attacks(.4)
	var spell=before-g.hp
	assert(g.silence==0. and spell>0.)
	g.hp=before
	g.d.gear.erase(items[1])
	g.invulnerable=0.
	g.warn_zone(g.pos,1.,.3,e)
	g.update_attacks(.4)
	assert(g.silence>0 and spell==roundi((before-g.hp)*.7))
	g.d.gear.append(items[1])
	g.sync_in()
	assert(g.silence==0.)
	g.d.gear.erase(items[0])
	g.d.gear.append(items[5])
	g.d.bag.erase(items[5])
	g.equipment_effects()
	assert(g.player.sparks==null and r.pace()==1.)
	before=g.hp
	g.hurt(20,{},"trap")
	assert(before-g.hp==10)
	before=g.hp
	g.hurt(20,{})
	assert(before-g.hp==20)
	print("PASS spell mitigation, silence immunity, unequip, trap resistance and physical damage")
	g.checkpoint()
	var copy=g.R.new()
	assert(copy.load_slot(g.save_path) and copy.wears("Star Cloak") and copy.ring_count()==5)
	print("PASS equipped relics persist on disk")
	g.queue_free()
	await create_timer(.5).timeout
	quit()
