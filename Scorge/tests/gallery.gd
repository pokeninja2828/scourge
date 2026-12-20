extends SceneTree
func _initialize():
	run.call_deferred()
func run():
	var game = load("res://scenes/Stonehaven.tscn").instantiate()
	game.save_path = "user://gallery-preview.cfg"
	root.add_child(game)
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("user://hub.png")
	for r in 5:
		game.rng.seed = 311+r
		game.enter(r)
		game.frozen = true
		game.seen[Vector2i(5,5)] = true
		for cell in game.tiles:
			if cell.distance_to(Vector2i(5,5))<5:
				game.seen[cell] = true
		game.refresh()
		game.enemies[0].pos = Vector2(6.8,5.5)
		game.enemies[0].body.position = Vector3(6.8,.68,5.5)
		game.enemies[0].body.flip_h = true
		await RenderingServer.frame_post_draw
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("user://zone%d.png"%r)
	quit()
