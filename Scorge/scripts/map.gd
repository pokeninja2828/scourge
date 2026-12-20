extends Control
var game
func _draw():
	if not game or not game.active:
		return
	draw_rect(Rect2(0,0,166,166),Color("10141df2"))
	draw_rect(Rect2(0,0,166,166),Color("877654"),false,1)
	for tile: Vector2i in game.tiles:
		draw_rect(Rect2(Vector2(tile)*3.8+Vector2(4,4),Vector2(4,4)),Color("515763") if game.seen.has(tile) else Color("292e38"))
	if game.camp_room:
		draw_rect(Rect2(46,46,34,34),Color("72ffdb26"))
		draw_rect(Rect2(46,46,34,34),Color("78eed3"),false,1.)
		for post in game.staff:draw_circle(post.pos*3.8+Vector2(6,6),1.65,Color("fff0bc"))
	for trap in game.trap_plates:
		if game.seen.has(Vector2i(trap.cell)):
			var point:Vector2=trap.cell*3.8+Vector2(6,6)
			draw_colored_polygon(PackedVector2Array([point+Vector2(0,-3),point+Vector2(-2,2),point+Vector2(2,2)]),Color("ff782e") if trap.kind==2 else Color("ffd065"))
	for s in game.sites:
		if game.seen.has(Vector2i(s.pos)):draw_circle(s.pos*3.8+Vector2(6,6),2.5,Color("a1d3ff"))
	for l in game.loot:
		if game.seen.has(Vector2i(l.pos.round())):draw_circle(l.pos*3.8+Vector2(6,6),2,Color("ffe27e"))
	for enemy in game.enemies:
		if enemy.flee>0:
			var point:Vector2=enemy.pos*3.8+Vector2(6,6)
			var trail:=PackedVector2Array([point])
			for cell in game.escape_path:trail.append(cell*3.8+Vector2(6,6))
			if trail.size()>1:draw_polyline(trail,Color("ffb14a"),1.8)
			draw_arc(Vector2(101,101),8+2*sin(game.clock*9),0,TAU,20,Color("ffbf56"),2.)
			draw_circle(point,4.,Color("ff5646"))
		elif enemy.id and enemy.body.visible and enemy.has("art_id"):
			var center:Vector2=enemy.pos*3.8+Vector2(6,6)
			draw_circle(center,4.,Color("130f20"))
			draw_arc(center,4.,0.,TAU,12,Color(game.Feud.COLORS[enemy.art_id]),2.)
		elif enemy.pos.distance_to(game.pos)<5:
			draw_circle(enemy.pos*3.8+Vector2(6,6),2,Color("fa8168"))
	if game.warp.visible:draw_circle(Vector2(63,63),4,Color("68efcd"))
	draw_rect(Rect2(98,98,7,7),Color("ffd489"))
	var heading := Vector2.UP.rotated(-game.yaw)
	var current: Vector2 = game.pos*3.8+Vector2(6,6)
	draw_line(current,current+heading*8,Color.WHITE,2)
	draw_circle(current,3.5,Color.WHITE)
