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
	rotation(g)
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
	var target=g.enemies.back()
	var near=g.enemies.front()
	near.pos=g.pos+Vector2.RIGHT
	target.pos=g.pos+Vector2.RIGHT*4
	g.locked=target
	g.d.items[4]=3
	g.offer_bind()
	assert(not g.frozen and g.d.items[4]==3 and g.note.text.contains("closer"))
	target.pos=g.pos+Vector2.RIGHT*2
	g.offer_bind()
	await check(g,S.BEAST+target.body.kind,"Domination")
	g.lodge.close()
	assert(g.d.items[4]==3)
	g.locked={}
	print("PASS distant target keeps lock, nearby target has correct portrait and cancel costs nothing")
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
		if i==0:
			assert(g.pending_speech.size()==1 and g.rival_intro.has("low"))
			g.banner_time=1.
			g.advance_speech(5.)
			assert(g.pending_speech.size()==1)
			g.banner_time=0.
		g.advance_speech(4.3)
		assert(g.rival_intro.portrait==S.BEAST+i)
		assert(h.last_words==g.rival_intro.quote and h.spoke_at==g.location())
	g.lodge.inspect_beast(h)
	await check(g,S.BEAST+24,"Rematch")
	g.lodge.close()
	print("PASS queued speakers wait for floor banner and the latest words appear in rival details")
	g.d.last_killer=h.id
	g.d.fallen=["Test"]
	g.d.dispatch="A new challenger"
	g.report()
	await check(g,S.BEAST+24,"Rival")
	print("PASS 25 rival identities and killer portrait")
	g.queue_free()
	await create_timer(.5).timeout
	quit()

func rotation(g):
	var c=g.Conversation
	for i in 9:
		var seen=[]
		for j in 4:
			var line=c.town(g,i,g.haven.LINES[i])
			assert(line not in seen)
			seen.append(line)
	for z in 5:
		var person=g.haven.survivor(14+z,z,3,g.REGIONS[z])
		assert(c.resident(g,person)==person.line)
		assert(c.resident(g,person)!=person.line)
	assert(g.record.store("user://conversation-test.cfg"))
	var saved=load("res://scripts/record.gd").new()
	assert(saved.load_slot("user://conversation-test.cfg"))
	assert(saved.d.conversation==g.d.conversation)
	var rival=g.record.hunter(0,1)
	g.Feud.prepare(rival)
	for event in g.Feud.REPLIES:
		rival.last=event
		var seen=[]
		for j in 3:
			rival.meetings=j
			var line=g.Feud.greeting(rival)
			assert(line not in seen)
			seen.append(line)
	print("PASS rotating town voices, five regional stories, save continuity and eight rival memories")
