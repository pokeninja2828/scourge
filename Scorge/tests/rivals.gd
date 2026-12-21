extends SceneTree
func _initialize():run.call_deferred()
func run():
	var g=load("res://scenes/Stonehaven.tscn").instantiate()
	g.save_prefix="user://v11test-%d-"%Time.get_ticks_usec()
	root.add_child(g)
	g.set_physics_process(false)
	g.lodge.create(0)
	g.lodge.begin(0)
	var r=g.record
	var stats=[r.damage(),r.armor(),r.limits(),r.ring_count()]
	for i in 3:
		var it=r.accessory(2,i)
		g.d.bag.append(it)
		g.lodge.open("Pack")
		g.lodge.swap(it,true)
		assert(g.lodge.wardrobe.model.equipped_names.has(it.name))
		g.lodge.close()
	assert(stats==[r.damage(),r.armor(),r.limits(),r.ring_count()])
	var counts:={}
	for n in 10000:
		var what=r.reward(n/10000.)
		counts[what]=counts.get(what,0)+1
	assert(counts=={"":8200,"gear":550,"relic":150,"cosmetic":100,"crystal":200,"supply":800})
	print("PASS accessory models, stats, slots and drop thresholds")
	for z in 5:
		g.depths[z]=2
		g.enter(z)
		g.warp.visible=true
		g.checkpoint()
		g.select_slot(0)
		assert(g.staff.size()==5 and g.camp_room and g.player.equipped_names.size()==4)
		for trap in g.trap_plates:assert(not g.protected(trap.cell))
		for post in g.staff:
			g.pos=post.pos+Vector2.RIGHT*.8
			g.interact()
			assert(g.frozen and g.lodge.tab=="Camp")
			g.extract()
			assert(g.active)
			if post.index<3:
				var service=g.Camp.TARGET[post.index]
				g.lodge.open(service)
				assert(g.lodge.tab==service)
			if post.index==3:
				g.hp=12
				g.camp_heal()
				assert(g.hp==g.cap[0] and g.shrine_used.has(9))
			else:g.lodge.close()
		var hunter=g.enemies.back()
		assert(hunter.id and hunter.art_id==r.find_hunter(hunter.id).art_id)
		hunter.pos=Vector2(5,5)
		g.pos=Vector2(5,6)
		if not z:
			for index in 4:
				hunter.art_id=index
				hunter.hp=120
				g.d.slow=0.
				g.hp=g.cap[0]
				g.invulnerable=0
				g.cast_hunt(hunter)
				assert(g.warnings.size()>=2)
				g.update_attacks(2.)
				assert(g.hp<g.cap[0])
				if index==1:assert(g.d.slow>0)
				if index==2:assert(hunter.hp>120)
				if index==3:assert(hunter.echoes>=2)
		hunter.flee=1.
		hunter.tested=true
		hunter.stun=1.
		g.think(hunter,.1)
		assert(hunter.pos==Vector2(5,5))
		for n in 80:g.think(hunter,.075)
		assert(g.enemies.has(hunter) and hunter.pos!=Vector2(5,5))
		g.checkpoint()
		g.select_slot(0)
		hunter=g.enemies.back()
		assert(hunter.flee>0 and g.shrine_used.has(9))
		for n in 1000:
			g.think(hunter,.075)
			assert(not g.protected(hunter.pos))
			if not g.enemies.has(hunter):break
		assert(g.d.snapshot.escaped and hunter.pos.distance_to(Vector2(g.Layout.EXIT))<.47)
		await process_frame
	print("PASS four abilities, five camp services, healing limit, ward routing and mid-flight reload in five regions")
	g.queue_free()
	await create_timer(.6).timeout
	quit()
