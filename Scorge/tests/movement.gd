extends SceneTree
const B=preload("res://scripts/beast.gd")
func _initialize():run.call_deferred()
func run():
	var g=load("res://scenes/Stonehaven.tscn").instantiate()
	g.save_prefix="user://movement-%d-"%Time.get_ticks_usec()
	root.add_child(g)
	g.set_physics_process(false)
	var l=g.lodge
	l.create(0)
	for j in [0,3,4,5]:l.cycle(0,j,-1)
	l.begin(0)
	assert(g.d.cut==8 and g.d.head==3 and g.d.legs==3 and g.d.torso==3)
	g.checkpoint()
	g.select_slot(0)
	assert(g.d.cut==8 and g.d.head==3 and g.d.legs==3 and g.d.torso==3)
	var f=g.player
	var sample=g.d.duplicate(true)
	for j in [1,2,3]:sample.gear.append(g.record.item(1,j,true))
	for kind in 3:
		for j in 12:
			sample.merge({"kind":kind,"torso":j%4,"legs":(j+kind)%4,"head":(j+2)%4,"cut":j%9,"hide":j<9},true)
			f.dress(sample)
			f.strike(false,j%3)
			for frame in 36:
				var vel:=Vector2.DOWN.rotated(frame*.14)*3.17 if frame<25 else Vector2.ZERO
				f.animate(1./30.,vel,Vector2.DOWN)
				for node in [f.head,f.weapon,f.shoes[0],f.shoes[1]]:assert(node.global_transform.is_finite())
			assert(f.stride==0 and is_equal_approx(f.hip.position.y,6.46*f.leg_length+1.28))
	print("PASS saved body options, 36 clothed and armored builds, turns, stops and attacks")
	var seen:={}
	for region in 5:
		g.enter(region)
		for e in g.enemies:
			if e.skin>=19:
				seen[e.skin]=true
				var b=e.body
				assert(b.kind==e.skin and b.plan)
				assert(b.plan.legs.size()==[2,4,8,0,0,6][b.kind-19])
				assert(b.plan.tail.size()==(14 if b.kind in [22,23] else 0))
				b.visible=true
				for frame in 48:
					var v:=Vector2.DOWN.rotated(frame*.08)
					b.animate(1./60,e.pos+v,v)
					for limb in b.plan.legs:
						assert(limb[2].transform.is_finite() and limb[3].transform.is_finite())
	assert(seen.size()==6)
	var target=g.enemies.filter(func(e):return e.skin>=19).front()
	var kind=target.skin
	g.bind_pet(target,1.)
	assert(g.aftermath.fallen.is_empty() and g.d.members.back().look.kind==kind)
	g.checkpoint()
	g.select_slot(0)
	assert(g.pets[g.d.members.back().id].body.kind==kind)
	var mortal=g.enemies.filter(func(e):return e.skin>=19).front()
	mortal.defiant=false
	g.hit(mortal,10000)
	assert(g.aftermath.fallen.size()==1 and g.aftermath.fallen.front().pool!=null)
	for n in 30:g.aftermath.tick(g,.02)
	g.d.blood=false
	g.aftermath.tick(g,.1)
	assert(not g.aftermath.fallen[0].pool.visible)
	g.aftermath.tick(g,13.)
	assert(g.aftermath.fallen.is_empty() and g.aftermath.drops.is_empty())
	print("PASS regional spawning, six movement rigs, binding, reloading, blood toggle and cleanup")
	g.queue_free()
	await create_timer(.6).timeout
	quit()
