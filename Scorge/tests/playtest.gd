extends SceneTree
const Figure=preload("res://scripts/figure.gd")
const Trap=preload("res://scripts/trap.gd")
func _initialize():run.call_deferred()
func run():
	var g=load("res://scenes/Stonehaven.tscn").instantiate()
	g.save_prefix="user://play-%d-"%Time.get_ticks_usec()
	root.add_child(g)
	g.set_physics_process(false)
	g.lodge.create(0)
	g.lodge.begin(0)
	assert(g.haven.walkers.is_empty())
	var found:=0
	for n in 1000:
		if g.has_survivor(n):found+=1
	assert(found==120)
	g.d.ambush=true
	g.record.hunter(0,3)
	g.record.hunter(0,4)
	g.record.hunter(0,5)
	g.depths[0]=2
	g.enter(0)
	assert(g.hunter_used and g.enemies.filter(func(e):return e.id!=0).size()==1)
	var h=g.enemies.back()
	assert(h.id and h.max>=239)
	h.pos=g.pos+Vector2.RIGHT*2.
	h.pulse=.01
	g.think(h,.05)
	assert(g.warnings.size()>=2)
	var others=g.record.rivals(0,"Hunter").filter(func(a):return a.id!=h.id)
	g.make_enemy(g.pos,others[0])
	assert(g.enemies.back()==h)
	g.enemies.front().pos=h.pos
	g.hit(h,99999)
	g.checkpoint()
	g.select_slot(0)
	assert(g.hunter_used and g.enemies.all(func(e):return not e.id))
	print("PASS one hunter across ambush, revenge and reload, Rift Hunt warning")
	assert(g.trap_plates.size() in range(3,7))
	var modes:={}
	for trap in g.trap_plates:
		modes[trap.kind]=true
		trap.timer=-1. if not trap.kind else 0.
		for frame in 240:
			assert(not trap.advance(1./60.,trap.origin+trap.front.orthogonal()*.41+trap.front*.15))
		trap.timer=-1. if not trap.kind else 0.
		var hits:=0
		for frame in 110:
			if trap.advance(1./60.,trap.origin+trap.front*.17):
				assert(frame>=(13 if trap.kind==0 else 46))
				hits+=1
		assert(hits==1)
	assert(modes.size()==3)
	print("PASS three trap builds, safe rails, warning lead time and single hit per cycle")
	if not g.sites.any(func(site):return site.kind==2):g.landmark(2,Vector2(5,6))
	var survivor=g.sites.filter(func(site):return site.kind==2).front()
	assert(survivor.body.get_child(0) is Figure)
	g._physics_process(.016)
	g.visit(survivor)
	var who=g.survivor_data()
	for foe in g.enemies.duplicate():
		foe.defiant=false
		g.hit(foe,99999)
	var items=g.d.bag.size()
	g.finish_floor()
	assert(g.d.residents.size()==1 and g.d.residents[0]==who and g.d.bag.size()==items+1)
	if g.d.pending:g.choose(g.d.pending.picks[0])
	g.warp.visible=true
	g.pos=Vector2(g.Layout.CAMP)
	g.interact()
	g.extract()
	g.select_slot(0)
	assert(g.haven.walkers.size()==1)
	var person=g.haven.walkers[0]
	for n in 500:
		var before=person.at
		g.haven.walk(person,.1)
		assert(before.x==person.at.x or before.y==person.at.y)
	g.pos=person.at
	g.haven.tick(.01)
	g.haven.talk()
	assert(g.frozen and g.haven.neighbor.name==who.name)
	print("PASS rare modular survivor, gift, persistent identity, street walking and dialogue")
	g.lodge.close()
	for j in 6:
		var data=g.d.duplicate(true)
		data.job=j%3
		data.gear[0].name=g.R.BASIC[j] if j<3 else g.R.OTHER[j%3]
		data.gear[0].job=data.job
		var f=g.player
		f.dress(data)
		var poses:=[]
		for i in 2:
			f.strike(false,0)
			f.animate(f.duration*.41,Vector2.ZERO,Vector2.DOWN)
			poses.append(f.weapon.global_transform)
			assert(f.thrust()==(i==1 and data.job==0))
		assert(not poses[0].is_equal_approx(poses[1]))
	print("PASS alternating forms on all six weapons")
	g.queue_free()
	await create_timer(.5).timeout
	quit()
