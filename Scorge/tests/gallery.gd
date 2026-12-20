extends SceneTree
func _initialize():
	run.call_deferred()
func snap(key):
	await RenderingServer.frame_post_draw
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("user://"+key+".png")
func run():
	var game = load("res://scenes/Stonehaven.tscn").instantiate()
	root.add_child(game)
	await snap("start")
	game.lodge.create(1)
	await snap("create")
	game.record.fresh("Rowan",1,0,false)
	game.save_path="user://gallery-preview.cfg"
	game.sync_in()
	game.town()
	await snap("hub")
	game.lodge.open("Pack")
	await snap("pack")
	for r in 5:
		game.d.job=r%3
		if r==4:game.depths[r]=10
		game.enter(r)
		if r==4:game.barrage(game.enemies[0])
		game.enemies[0].pos=Vector2(7,5)
		game._physics_process(.017)
		game.frozen=true
		await snap("zone%d"%r)
	print("PASS rendered gallery")
	game.queue_free()
	await create_timer(.4).timeout
	quit()
