extends SceneTree
func _initialize():run.call_deferred()
func press(g,key):
	var ev:=InputEventKey.new()
	ev.pressed=true
	ev.keycode=key
	g._unhandled_input(ev)
func run():
	var g=load("res://scenes/Stonehaven.tscn").instantiate()
	g.save_prefix="user://frontier-%d-"%Time.get_ticks_usec()
	root.add_child(g)
	g.set_physics_process(false)
	g.record.fresh("Scout",1,0,false)
	g.save_path=g.path_for(0)
	g.sync_in()
	g.enter(0)
	var sp=g.stamina
	var mp=g.d.mp
	g.strike(false)
	assert(g.stamina==sp-6 and g.d.mp==mp)
	g.cooldown=0
	g.strike(true)
	assert(g.stamina==sp-22 and g.d.mp==mp-10)
	g.d.mp=0
	g.cooldown=0
	g.strike(true)
	assert(g.stamina==sp-22)
	assert(g.enemies.size()>=28 and g.enemies.all(func(e):return e.pos.x>10 or e.pos.y>10))
	for t in g.trap_plates:
		for m in g.trap_plates:
			if t!=m:assert(t.cell.distance_to(m.cell)>=7.)
	print("PASS bow spending, insufficient MP, spawn room, density, trap spacing")
	var e=g.enemies[0]
	e.pos=Vector2(6,5)
	e.body.visible=true
	press(g,KEY_T)
	assert(g.locked==e)
	press(g,KEY_T)
	assert(not g.locked)
	e.defiant=true
	g.hit(e,99999,"Fire",false,false,true)
	assert(e.hp==1 and e.fire==0.)
	g.hit(e,99999)
	assert(e.hp==ceili(e.max*.25) and e.revived)
	g.bind_pet(e,1.)
	assert(g.d.members[0].defiant)
	g.bind_pet(g.enemies.front(),1.)
	g.bind_pet(g.enemies.front(),1.)
	assert(g.d.members.size()==2)
	print("PASS target lock, Mercy, Death Defiance and two-member limit")
	g.make_enemy(Vector2(6,5),{},false,21)
	var spider=g.enemies.back()
	spider.wind=.01
	g.invulnerable=0.
	g.think(spider,.02)
	assert(g.grip==4)
	for i in 4:press(g,KEY_SPACE)
	assert(g.grip==0 and g.dodge==0)
	press(g,KEY_SPACE)
	assert(g.dodge>0 and g.invulnerable>0 and g.valid(spider.pos,true))
	g.dodge=0
	g.invulnerable=0
	g.make_enemy(Vector2(6,5),{},false,7)
	g.warn_zone(g.pos,1.,.01,g.enemies.back())
	g.update_attacks(.02)
	assert(g.silence>0)
	print("PASS spider restraint and escape, roll phasing, spell silence")
	g.d.bones=1
	press(g,KEY_H)
	assert(g.haven.live and g.d.bones==0 and g.d.shelved.has(0))
	g.enter(0)
	assert(g.d.members.size()==2)
	g.d.snapshot.escaped=true
	for enemy in g.enemies.duplicate():
		enemy.defiant=false
		g.hit(enemy,100000)
	assert(g.d.snapshot.rewarded and g.banner.contains("PARTIAL"))
	var count=g.d.items[0]
	g.resolve_room(spider)
	assert(g.d.items[0]==count)
	print("PASS Bone extraction, saved party, one partial-clear reward")
	seed(411)
	g.d.misses[1]=100
	for i in 32:
		g.enter(1)
		if g.camp_room:break
	assert(g.camp_room)
	var before=g.staff[0].pos
	var foe=g.enemies.front()
	foe.pos=Vector2(15,15)
	g.evacuate(.1)
	assert(g.camp_alarm and g.staff[0].pos!=before)
	foe.pos=Vector2(5,5)
	for i in 20:g.evacuate(.05)
	assert(not g.camp_alarm and g.staff[0].pos.distance_to(before)<.06)
	print("PASS camp breach, evacuation and return")
	g.queue_free()
	await create_timer(.6).timeout
	quit()
