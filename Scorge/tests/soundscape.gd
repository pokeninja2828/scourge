extends SceneTree
func _initialize():run.call_deferred()
func run():
	var g=load("res://scenes/Stonehaven.tscn").instantiate()
	g.save_prefix="user://music-%d-"%Time.get_ticks_usec()
	root.add_child(g)
	g.set_physics_process(false)
	var a=g.audio
	for n in 12:
		a.scene(n)
		var music=a.decks[a.active].stream
		assert(music.loop and music.get_length()>(22 if n==10 else 24))
		a._process(1.)
		assert(a.decks[a.active].playing)
	a.music=false
	assert(a.decks[a.active].stream_paused)
	a.music=true
	for n in 25:assert(a.sample("beast%d"%n).get_length()>.2)
	for n in 6:
		assert(a.sample("weapon%d"%n).get_length()>.2)
		assert(a.sample("step%d"%n).get_length()>.1)
		assert(a.sample("voice%d_%d"%[n/3,n%3]).get_length()>.2)
	print("PASS twelve looping scores and all monster, weapon, terrain and voice cues")
	g.lodge.create(0)
	var slider=g.ui.find_children("*","HSlider",true,false)[0]
	var menu=g.ui.find_children("*","OptionButton",true,false)[0]
	menu.item_selected.emit(1)
	slider.value=4
	assert(a.speaker.playing and a.speaker.pitch_scale>1.2)
	g.lodge.begin(0)
	g.select_slot(0)
	assert(g.d.voice==1 and g.d.pitch==4 and a.track==0)
	a.walk(.44,0)
	assert(not a.left)
	a.walk(.46,0)
	assert(a.left)
	a.sound=false
	assert(not a.speaker.playing)
	print("PASS voice preview, save and reload, alternating footsteps, mute")
	for i in 3:
		g.depths[0]=i+1
		g.enter(0)
		assert(g.scenery_id==i and a.track==(7 if i==1 else 1))
	g.checkpoint()
	g.select_slot(0)
	assert(g.scenery_id==2)
	g.depths[2]=10
	g.enter(2)
	assert(a.track==6)
	print("PASS consecutive looks, scenery restore and boss music")
	g.queue_free()
	await create_timer(.65).timeout
	quit()
