extends SceneTree
const S=preload("res://scripts/speaker.gd")
func _initialize():run.call_deferred()

func check(g,id:int,caption:String):
	await process_frame
	await process_frame
	var portrait=g.ui.find_child("SpeakerPortrait",true,false)
	assert(portrait!=null and portrait.face_id==id,caption)
	assert(portrait.is_visible_in_tree() and portrait.size.x>=96)
	assert(root.get_visible_rect().encloses(portrait.get_global_rect()))
	assert(portrait.find_children("*","SubViewport",true,false).is_empty())

func run():
	seed(420)
	var g=load("res://scenes/Stonehaven.tscn").instantiate()
	g.save_prefix="user://dialogue-test-"
	root.add_child(g)
	g.set_physics_process(false)
	g.lodge.create(0)
	g.lodge.begin(0)
	await check(g,S.CORIN,"Courier")
	g.haven.courier.leave()
	g.haven.courier.board_menu()
	await check(g,S.CORIN,"Board")
	g.pos=Vector2(0,-7)
	g.haven.square.counter=-1
	for i in 9:
		g.haven.near=i
		g.haven.talk()
		await check(g,i,g.haven.NAMES[i])
	print("PASS courier, board and all nine Stonehaven speakers")
	var neighbor=g.haven.survivor(4132,0,1,"Caverns")
	g.haven.neighbor=neighbor
	g.haven.talk()
	await check(g,S.traveler(neighbor),"Resident")
	g.depths[0]=2
	g.enter(0)
	for i in 5:
		g.Camp.talk(g,{"index":i})
		await check(g,S.CAMP+i,g.Camp.PEOPLE[i])
	g.pact={"element":"Fire"}
	g.bargain()
	await check(g,S.LEDGER,"Bargain")
	g.lodge.close()
	if not g.sites.any(func(site):return site.kind==2):g.landmark(2,Vector2(5,6))
	g.visit(g.sites.filter(func(site):return site.kind==2).front())
	assert(g.rival_intro.portrait==S.traveler(g.survivor_data()))
	print("PASS camp staff, ledger and survivor portrait continuity")
	var h=g.record.hunter(0,1)
	g.Feud.prepare(h)
	for i in 25:
		h.look={"kind":i,"seed":32,"path":-1,"stage":0}
		g.announce_rival(h,g.Feud.greeting(h))
		assert(g.rival_intro.portrait==S.BEAST+i)
	g.d.last_killer=h.id
	g.d.fallen=["Test"]
	g.d.dispatch="A new challenger"
	g.report()
	await check(g,S.BEAST+24,"Rival")
	print("PASS 25 rival identities and killer portrait")
	g.queue_free()
	await create_timer(.5).timeout
	quit()
