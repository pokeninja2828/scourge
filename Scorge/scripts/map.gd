extends Control
var game
func _draw():
	if not game or not game.active:
		return
	draw_rect(Rect2(0,0,166,166),Color("10141df2"))
	draw_rect(Rect2(0,0,166,166),Color("877654"),false,1)
	for tile: Vector2i in game.tiles:
		draw_rect(Rect2(Vector2(tile)*5+Vector2(6,6),Vector2(5,5)),Color("515763") if game.seen.has(tile) else Color("292e38"))
	for trap in game.trap_plates:
		if game.seen.has(Vector2i(trap.cell)):
			var point:Vector2=trap.cell*5+Vector2(8,8)
			draw_colored_polygon(PackedVector2Array([point+Vector2(0,-3),point+Vector2(-2,2),point+Vector2(2,2)]),Color("ff782e") if trap.kind==2 else Color("ffd065"))
	for s in game.sites:
		if game.seen.has(Vector2i(s.pos)):draw_circle(s.pos*5+Vector2(8,8),2.5,Color("a1d3ff"))
	for l in game.loot:
		if game.seen.has(Vector2i(l.pos.round())):draw_circle(l.pos*5+Vector2(8,8),2,Color("ffe27e"))
	for enemy in game.enemies:
		if enemy.pos.distance_to(game.pos)<5:
			draw_circle(enemy.pos*5+Vector2(8,8),2,Color("fa8168"))
	if game.warp.visible:draw_circle(Vector2(83,83),4,Color("68efcd"))
	draw_rect(Rect2(130,130,7,7),Color("ffd489"))
	var heading := Vector2.UP.rotated(-game.yaw)
	var current: Vector2 = game.pos*5+Vector2(8,8)
	draw_line(current,current+heading*8,Color.WHITE,2)
	draw_circle(current,3.5,Color.WHITE)
