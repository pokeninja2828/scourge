extends SceneTree
const Layout = preload("res://scripts/layout.gd")
func _initialize():
	run.call_deferred()

func run():
	var rng := RandomNumberGenerator.new()
	for i in 5:
		for j in 40:
			rng.seed = 100*i+j
			var tiles := Layout.generate(rng,i,j%10==9)
			var reached := {}
			var frontier := [Layout.START]
			while not frontier.is_empty():
				var here: Vector2i = frontier.pop_back()
				if reached.has(here):
					continue
				reached[here] = true
				for offset in [Vector2i.DOWN,Vector2i.UP,Vector2i.LEFT,Vector2i.RIGHT]:
					if tiles.has(here+offset):
						frontier.append(here+offset)
			assert(reached.size()==tiles.size() and reached.has(Layout.CAMP) and reached.has(Layout.EXIT))
	print("PASS 200 connected layouts")
	var g=load("res://scenes/Stonehaven.tscn").instantiate()
	g.save_prefix="user://test-check-%d-"%Time.get_ticks_usec()
	root.add_child(g)
	g.set_physics_process(false)
	var l=g.lodge
	var r=g.record
	for i in 3:
		assert(not FileAccess.file_exists(g.path_for(i)),"Use an isolated user directory for tests")
		l.create(i)
		l.field.text="Aydin"
		l.set_option(i,0,i)
		l.set_option(i,1,i)
		l.set_option(i,2,int(i==2))
		l.begin(i)
		assert(g.d.name=="Aydin" and g.d.job==i)
		g.enter(i)
		var e=g.enemies[0]
		e.pos=Vector2(6,5)
		e.defiant=false
		e.hp=20
		g.aim=Vector2.RIGHT
		g.strike(true)
		if g.melee:
			g.player.animate(g.player.duration*.6,Vector2.ZERO,g.aim)
			g.contact()
		for j in 10:g.fly(.017)
		assert(e.hp<=0)
		g.collect()
		g._physics_process(.017)
		g.combat=3
		var health=g.hp
		var remaining=g.enemies.size()
		g.save_quit()
		g.select_slot(i)
		assert(g.active and g.enemies.size()==remaining and g.hp<health and g.pos==Vector2(Layout.START))
		g.warp.visible=true # Fixture for crystal interaction
		g.pos=Vector2(Layout.CAMP)
		g.interact()
		assert(g.frozen and g.camp_open)
		l.open("Storage")
		g.extract()
		assert(g.active)
		g.interact()
		g.extract()
		assert(not g.active and g.depths[i]==1)
		await process_frame
	print("PASS class combat, slots, save penalty, reload and camp extraction")
	g.select_slot(2)
	g.enter(2)
	g.fall(g.enemies[0])
	g.select_slot(2)
	assert(g.d.dead and not g.active)
	g.select_slot(0)
	assert(not g.d.dead)
	g.d.cash=1000
	g.d.mats=[30,30,30,30]
	g.d.points=10
	for key in l.TABS:l.open(key)
	l.open("Town Hall")
	for i in 5:l.build(i)
	assert(g.d.bank>0 and g.d.town.size()==5)
	l.open("Skills")
	l.train("Fortitude")
	l.train("Mending")
	l.refund()
	assert(r.skill("Fortitude")==1 and not r.skill("Mending"))
	l.open("Pack")
	l.craft(1)
	var helmet=r.item(3,1)
	g.d.bag.append(helmet)
	l.swap(helmet,true)
	assert(r.armor()>0)
	l.swap(helmet,false)
	l.open("Storage")
	l.transfer(helmet,true)
	l.open("Forge")
	var sword=r.equipped(0)
	l.inspect_item(sword)
	l.alter(sword,"strength")
	var gem={"elem":"Fire","quality":2,"id":r.serial()}
	g.d.crystals.append(gem)
	r.forge(sword,gem,0)
	g.d.crystals.append(gem)
	r.forge(sword,gem,1)
	assert(sword.elem=="Fire" and sword.attempts==2 and sword.rank==1)
	l.open("Trade")
	l.purchase(4,10)
	l.open("Quests")
	l.accept(g.d.offers[0])
	g.d.quests[0].done=100
	l.resolve(g.d.quests[0])
	assert(g.d.reputation==1)
	l.close()
	print("PASS hardcore memorial, buildings, skills, gear, crystal failure, stash, quests")
	g.enter(0)
	g.enemies[0].pos=Vector2(6,5)
	g.offer_bind()
	g.bind_pet(g.enemies[0],1.0)
	assert(g.d.members.size()==1)
	g.companions(.05)
	for e in g.enemies.duplicate():
		e.defiant=false
		g.hit(e,1000)
	g.finish_floor()
	assert(g.frozen and g.d.pending.picks.size()==3)
	g.reroll()
	g.choose(g.d.pending.picks[0])
	assert(g.d.perks.size()==1 and g.depths[0]==2)
	g.checkpoint()
	g.select_slot(0)
	assert(g.d.members.size()==1 and g.depths[0]==2)
	g.town()
	g.extract()
	g.finish_floor(true)
	assert(g.active and not g.haven.live)
	g.warp.visible=true
	g.pos=Vector2(Layout.CAMP)
	g.interact()
	g.extract()
	assert(g.haven.live)
	l.open("Farm")
	l.transfer_pet(g.d.members[0],true)
	l.close()
	g.enter(0)
	var hunter=g.enemies.back()
	assert(hunter.id)
	g.fall(hunter)
	assert(r.rivals(0,"Overlord").size()==1 and g.depths[0]==1 and g.d.perks.is_empty())
	assert(g.d.farm.size()==1 and g.d.stash.size()==1 and r.skill("Fortitude")==1)
	g.town()
	g.depths[0]=10
	g.enter(0)
	assert(g.boss and g.enemies[0].id==hunter.id)
	g.hit(g.enemies[0],10000)
	g.pos=Vector2(Layout.CAMP)
	g.collect()
	assert(g.d.bag.any(func(it):return it.elem=="Fire"))
	g.interact()
	g.extract()
	g.choose(g.d.pending.picks[0])
	assert(not g.active and g.depths[0]==11 and g.d.farm_gold>0)
	print("PASS binding, perk, farm, promotion, death, overlord, stolen gear and floor 11")
	l.open("Town Hall")
	l.change_job(2)
	assert(g.d.job==2 and r.equipped(0).job==2)
	l.close()
	g.d.perks={"Vigor":2}
	l.open("Skills")
	l.reset_blessing("Vigor")
	g.choose(g.d.pending.picks[0])
	g.choose(g.d.pending.picks[0])
	assert(g.d.pending.is_empty())
	var ruler=r.hunter(1,15)
	r.promotion(ruler)
	r.conquest()
	assert(g.d.occupied.size()==1)
	assert(r.ruler(g.d.occupied.keys()[0])==ruler)
	r.vacate(ruler)
	assert(g.d.occupied.is_empty())
	for index in 5:
		g.depths[index]=10
		g.enter(index)
		var boss=g.enemies[0]
		g.barrage(boss)
		assert(g.warnings.size()>0)
		g.invulnerable=0
		var before=g.hp
		g.update_attacks(2.0)
		assert(g.hp<before and g.warnings.is_empty())
		g.pos=Vector2(Layout.CAMP)
		g.interact()
		g.extract()
		assert(g.active and not g.warp.visible)
		g.hit(boss,10000)
		g.interact()
		g.extract()
		if g.d.pending:g.choose(g.d.pending.picks[0])
	g.depths[4]=1
	g.enter(4)
	var seed_before=g.floor_seed
	var foe=g.enemies[0]
	foe.hp=4
	g.warp.visible=true # Fixture for crystal interaction
	g.pos=Vector2(Layout.CAMP)
	g.interact()
	g.extract()
	g.enter(4)
	assert(g.floor_seed==seed_before and g.enemies[0].hp==4)
	var ally=g.d.farm.pop_back()
	g.d.returns.append(ally)
	g.rejoin(ally,true)
	assert(g.d.members.has(ally))
	ally.loyalty=0
	g.companions(.015)
	assert(g.d.members.is_empty())
	print("PASS class change, perk reset, conquest, five guardian patterns, floor persistence, reunion and betrayal")
	# Interact beside the exit without descending. A nearby landmark must win at its center.
	if not g.sites.any(func(site):return site.kind==2):g.landmark(2,Vector2(Layout.EXIT)+Vector2.LEFT)
	var current_depth=g.depths[4]
	for site in g.sites.duplicate():
		g.pos=site.pos
		g.interact()
	assert(g.sites.is_empty() and g.d.rescue and g.depths[4]==current_depth)
	g.checkpoint()
	g.select_slot(0)
	assert(g.sites.is_empty() and g.d.rescue)
	g.d.members.append(ally)
	g.add_pet(ally)
	l.open("Party")
	l.outfit(ally)
	var ring=r.item(1,4)
	g.d.bag.append(ring)
	l.pet_swap(ally,"ring",ring)
	assert(ally.ring==ring and not g.d.bag.has(ring))
	l.pet_swap(ally,"ring",{})
	assert(g.d.bag.has(ring))
	l.close()
	g.enter(3)
	g.combat=1
	g.hp=1
	g.save_quit()
	assert(not g.active and g.d.level==1 and g.d.deaths>=2)
	g.select_slot(2)
	g.archive_memorial()
	assert(not FileAccess.file_exists(g.path_for(2)))
	print("PASS shrine, cache, rescue state, pet equipment, lethal combat quit, memorial archive")
	g.select_slot(0)
	g.d.returns=[]
	assert(g.haven.live and g.haven.houses.size()==9)
	g.pos=g.haven.SPOTS[0]+g.haven.OFFSET[0]
	g.haven.tick(.02)
	g.haven.talk()
	assert(g.lodge.tab=="Forge")
	g.lodge.close()
	g.haven.map()
	assert(g.lodge.tab=="World map")
	g.enter(0)
	assert(g.enemies.any(func(e):return e.get("skin",-1)==0))
	for attempt in 40:
		if g.pact and g.wilds.supplies:break
		g.enter(0)
		await process_frame
	assert(g.wilds.supplies.size()>0)
	var supply=g.wilds.supplies[0]
	var coins=g.d.cash
	g.wilds.smash(supply.pos,.35)
	assert(g.d.cash>coins and g.shrine_used.has(supply.key))
	g.pos=g.pact.pos
	g.interact()
	assert(g.frozen)
	g.seal()
	var rank=g.enemies[0].rank
	g.warp.visible=true # Fixture for crystal interaction
	g.pos=Vector2(Layout.CAMP)
	g.interact()
	g.extract()
	g.enter(0)
	assert(g.pact.state=="sealed" and g.enemies[0].rank==rank)
	assert(g.wilds.supplies.all(func(box):return box.key!=supply.key))
	for enemy in g.enemies.duplicate():
		enemy.defiant=false
		g.hit(enemy,1000)
	assert(g.pact.state=="paid" and g.loot.any(func(l):return l.data.get("quality")==3))
	g.select_slot(0)
	assert(g.pact.state=="paid")
	print("PASS settlement interaction, portal, new creatures, breakables, pact extraction and reward")
	await process_frame
	g.queue_free()
	await create_timer(.4).timeout
	quit()
