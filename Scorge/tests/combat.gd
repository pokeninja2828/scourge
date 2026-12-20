extends SceneTree
const B=preload("res://scripts/beast.gd")
const Game=preload("res://scripts/game.gd")
func _initialize():go.call_deferred()
func go():
	assert(Game.camp_chance(-1)==0 and Game.camp_chance(0)==.1)
	assert(is_equal_approx(Game.camp_chance(1),.15) and Game.camp_chance(12)==.4)
	var e={"id":1,"guardian":false,"hp":31,"max":100,"look":{"seed":11,"kind":9,"path":-1,"stage":0}}
	assert(not B.wound(e,0.))
	e.hp=30
	assert(not B.wound(e,.05))
	assert(not B.wound(e,0.))
	for j in 2:
		var enemy=e.duplicate(true)
		enemy.erase("checked_wound")
		enemy.guardian=j==1
		enemy.id=1-j
		assert(B.wound(enemy,.01+.025*j))
		assert(enemy.look.scar==j)
		var b=B.new()
		b.build(enemy.look)
		assert(b.head.get_child_count()>0)
		b.free()
		enemy.erase("checked_wound")
		assert(not B.wound(enemy,0.))
	e.erase("checked_wound")
	e.id=0
	assert(not B.wound(e,0.))
	e.guardian=true
	e.hp=0
	assert(not B.wound(e,0.))
	for j in 3:
		var look=e.look.duplicate()
		B.grow(look,j,4)
		assert(B.defense(look,100)==(76 if j==0 else 100))
		assert(is_equal_approx(B.pursuit(look),1.36 if j==1 else 1.))
		assert(is_equal_approx(B.extension(look),1.08 if j==2 else 0.))
	print("PASS wound eligibility, single roll, lifetime cap, three mutation effects and camp curve")
	var g=load("res://scenes/Stonehaven.tscn").instantiate()
	g.save_prefix="user://combat-%d-"%Time.get_ticks_usec()
	root.add_child(g)
	g.set_physics_process(false)
	g.lodge.create(0)
	g.lodge.begin(0)
	g.d.misses[0]=-1
	g.enter(0)
	assert(not g.warp.visible and g.d.misses[0]==0)
	g.pos=Vector2(g.Layout.CAMP)
	g.interact()
	g.extract()
	assert(g.active and not g.at_crystal())
	g.checkpoint()
	g.select_slot(0)
	assert(not g.warp.visible and g.d.misses[0]==0)
	for j in 6:
		g.d.job=j%3
		var item=g.record.equipped(0)
		item.name=g.R.BASIC[j] if j<3 else g.R.OTHER[j%3]
		item.job=g.d.job
		g.equipment_effects()
		g.cooldown=0
		g.d.mp=100
		g.stamina=100
		g.strike(true)
		assert(g.player.style==item.name)
		if j%3:
			assert(g.shots.size()==1)
			g.fly(.02)
			g.fly(1.)
			assert(not g.shots)
		else:assert(g.melee and g.player.attack>0)
	g.depths[0]=10
	g.enter(0)
	assert(not g.warp.visible)
	var boss=g.enemies[0]
	boss.look.scar=0
	g.checkpoint()
	g.select_slot(0)
	assert(g.enemies[0].look.scar==0)
	g.enemies[0].defiant=false
	g.hit(g.enemies[0],99999)
	assert(g.warp.visible and g.d.misses[0]==-1)
	print("PASS absent camp on reload, six attack paths, saved injury and boss crystal")
	g.queue_free()
	await create_timer(.6).timeout
	quit()
