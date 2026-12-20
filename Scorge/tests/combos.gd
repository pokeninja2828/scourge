extends SceneTree
func _initialize():run.call_deferred()

func mouse(g,down:bool):
	var event:=InputEventMouseButton.new()
	event.button_index=MOUSE_BUTTON_LEFT
	event.pressed=down
	g._unhandled_input(event)

func run():
	var g=load("res://scenes/Stonehaven.tscn").instantiate()
	g.save_prefix="user://moves-%d-"%Time.get_ticks_usec()
	root.add_child(g)
	g.set_physics_process(false)
	g.lodge.create(0)
	g.lodge.begin(0)
	g.enter(0)
	var f=g.player
	var item=g.record.equipped(0)
	for e in g.enemies:e.pos=Vector2(12,12)
	var targets=g.enemies.slice(0,4)
	g.aim=Vector2.DOWN
	for j in 4:
		targets[j].pos=g.pos+[Vector2(.87,.7),Vector2(-.87,.7),Vector2.DOWN,Vector2.UP][j]
		targets[j].hp=10000
		targets[j].max=10000
	for style in ["Shortsword","Greatsword"]:
		item.name=style
		item.job=0
		g.d.job=0
		g.equipment_effects()
		for step in 3:
			g.cooldown=0
			g.strike(false)
			assert(g.combo==step)
			var order:=[]
			var prior=targets.map(func(e):return e.hp)
			var trace:=false
			for n in 61:
				f.animate(f.duration/60.,Vector2.ZERO,g.aim)
				g.contact()
				if f.trail.samples.size()>=2:
					trace=true
					assert(f.trail.samples.back()[1].length()<4.)
				for k in 4:
					if targets[k].hp!=prior[k]:
						assert(n>10 and not order.has(k))
						prior[k]=targets[k].hp
						order.append(k)
			assert(trace)
			if step==0:assert(order==[0,2,1])
			elif step==1:assert(order==[1,2,0])
			elif style=="Shortsword":assert(order.size()==4)
			else:assert(order.size()==3 and not order.has(3))
	print("PASS delayed blade contact, opposing swings, trace bounds, spin and overhead")
	item.job=1
	g.d.job=1
	item.name="Crossbow"
	g.equipment_effects()
	var standing_height:float=f.hip.position.y
	for step in 3:
		g.cooldown=0
		g.strike(false)
		var top:=0.
		var kick:=0.
		for n in 61:
			f.animate(f.duration/60.,Vector2.ZERO,g.aim)
			top=maxf(top,f.hip.position.y)
			kick=minf(kick,f.hip.position.z)
		assert(kick<-.8 and (top>standing_height+2.)==(step==2))
		assert(is_equal_approx(f.hip.position.y,standing_height))
		g.fly(1.)
	print("PASS crossbow recoil, third-shot hop and landing")
	item.name="Yew bow"
	g.equipment_effects()
	for step in 3:
		g.cooldown=0.
		g.stamina=100
		mouse(g,true)
		g.draw_input(.21)
		f.animate(.21,Vector2.ZERO,g.aim,g.charge)
		var partial=f.arrow.position.z
		g.draw_input(.4)
		f.animate(.4,Vector2.ZERO,g.aim,g.charge)
		assert(f.arrow.visible and f.arrow.position.z<partial and not g.shots)
		mouse(g,false)
		assert(g.combo==step and g.shots.size()==1 and g.shots[0].heavy)
		f.animate(.6,Vector2.ZERO,g.aim)
		g.fly(1.)
	g.cooldown=0
	mouse(g,true)
	mouse(g,false)
	g.draw_input(.08)
	assert(not g.shots and g.quick_draw)
	g.draw_input(.085)
	assert(g.shots.size()==1 and not g.shots[0].heavy)
	print("PASS mouse draw and release for all bow hits, piercing and quick draw")
	g.queue_free()
	await create_timer(.6).timeout
	quit()
