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
	if FileAccess.file_exists("user://test-run.cfg"):
		DirAccess.remove_absolute("user://test-run.cfg")
	var packed = load("res://scenes/Stonehaven.tscn")
	var game = packed.instantiate()
	game.save_path = "user://test-run.cfg"
	root.add_child(game)
	await process_frame
	assert(not game.active)
	for i in 5:
		game.enter(i)
		await physics_frame
		await physics_frame
		assert(game.enemies.size()==7 and game.active)
		game.pos = Vector2(Layout.EXIT)
		game.interact()
		assert(game.depths[i]==2)
	print("PASS five region entries and descents")
	game.enter(0)
	var foe = game.enemies[0]
	foe.pos = game.pos+Vector2.RIGHT
	game.aim = Vector2.RIGHT
	game.strike(true)
	assert(game.enemies.size()==7)
	await physics_frame
	assert(game.gold>0)
	game.pos = Vector2(Layout.CAMP)
	game.interact()
	assert(game.frozen and game.camp_open)
	game.extract()
	assert(game.bank>0 and not game.active)
	var saved = game.bank
	game.queue_free()
	await process_frame
	game = packed.instantiate()
	game.save_path = "user://test-run.cfg"
	root.add_child(game)
	await process_frame
	assert(game.bank==saved and game.depths[0]==2)
	print("PASS heavy strike, gold, camp extraction, saved depths and bank reload")
	game.depths[0]=10
	game.enter(0)
	assert(not game.warp.visible)
	game.pos = Vector2(Layout.EXIT)
	game.interact()
	assert(game.depths[0]==10)
	game.enemies[0].hp=1
	game.pos = Vector2(Layout.CAMP)-Vector2.RIGHT
	game.aim = Vector2.RIGHT
	game.strike(false)
	assert(game.warp.visible)
	game.interact()
	game.extract()
	assert(game.depths[0]==11 and game.power==2)
	game.enter(0)
	game.fall()
	assert(game.depths[0]==1 and game.bank==saved and game.power==0)
	print("PASS boss seal, clear, extraction and death reset")
	DirAccess.remove_absolute("user://test-run.cfg")
	quit()
