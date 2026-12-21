extends Control
var game
var expanded:=false
var terrain:=Control.new()
var mapped_count:=-1

func _ready():
	terrain.show_behind_parent=true
	terrain.mouse_filter=Control.MOUSE_FILTER_IGNORE
	add_child(terrain)
	terrain.draw.connect(paint_terrain)
	resized.connect(terrain.queue_redraw)

# Keep static tiles out of the per-frame marker pass.
func paint_terrain():
	if not game or not game.active:return
	terrain.draw_set_transform(Vector2.ZERO,0.,size/166.)
	terrain.draw_rect(Rect2(0,0,166,166),Color("10141df2"))
	terrain.draw_rect(Rect2(0,0,166,166),Color("877654"),false,1)
	for tile:Vector2i in game.tiles:
		terrain.draw_rect(Rect2(Vector2(tile)*3.8+Vector2(4,4),Vector2(4,4)),Color("625e70") if game.seen.has(tile) else Color("25232f"))


func explored()->int:
	var count:=0
	for cell in game.tiles:
		if game.seen.has(cell):count+=1
	return floori(100.*count/maxi(1,game.tiles.size()))

func dot(at:Vector2,r:float,c:Color):
	draw_circle(at,r+1.,Color("100e19"))
	draw_circle(at,r,c)

func _draw():
	if not game or not game.active:
		return
	draw_set_transform(Vector2.ZERO,0.,size/166.)
	if mapped_count!=game.seen.size():
		mapped_count=game.seen.size()
		terrain.queue_redraw()
	if expanded and game.enemies.is_empty():
		var route:=PackedVector2Array()
		for cell in game.nav.get_id_path(Vector2i(game.pos.round()),game.Layout.EXIT):
			route.append(Vector2(cell)*3.8+Vector2(6,6))
		if route.size()>1:draw_polyline(route,Color("ffd489"),1.1,true)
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
		elif enemy.body.visible and game.camera.is_position_in_frustum(game.xyz(enemy.pos,.8)):
			draw_circle(enemy.pos*3.8+Vector2(6,6),2,Color("fa8168"))
	if game.warp.visible:draw_circle(Vector2(63,63),4,Color("68efcd"))
	draw_rect(Rect2(98,98,7,7),Color("ffd489"))
	for pet in game.pets.values():dot(pet.pos*3.8+Vector2(6,6),2.25,Color("63afff"))
	var heading:Vector2=game.looking.normalized()
	var current: Vector2 = game.pos*3.8+Vector2(6,6)
	draw_line(current,current+heading*8,Color.WHITE,2)
	dot(current,3.3,Color.WHITE)
	if not expanded:
		draw_rect(Rect2(0,166,166,23),Color("100f1cef"))
		draw_string(ThemeDB.fallback_font,Vector2(12,182),"M   Map    •    %d left"%game.enemies.size(),0,-1,13,Color("ffe3ad"))
