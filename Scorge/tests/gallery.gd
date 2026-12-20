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
	game.d.job=0
	game.d.gear.clear()
	for i in 5:
		var gear=game.record.item(6,i,true)
		if i==0:
			gear.name="Greatsword"
			gear.elem="Frost"
		game.d.gear.append(gear)
	for i in 13:
		var item=game.record.item(4,[0,0,0,0,0,0,1,2,3,4,4,4,4][i],true)
		item.name=game.Figure.Kit.ITEMS[i]
		if i<6:item.job=floori(i/2.0)
		game.d.bag.append(item)
	game.sync_in()
	game.lodge.open("Pack")
	await snap("armory")
	game.lodge.close()
	for r in 5:
		game.d.job=r%3
		game.record.equipped(0).name=game.R.BASIC[r%3]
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
