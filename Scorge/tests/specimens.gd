extends SceneTree
const Beast=preload("res://scripts/beast.gd")
var world:=Node3D.new()
func _initialize():
	run.call_deferred()
func label(text:String,x:float,y:float,w:float,font:int,color:String):
	var l:=Label.new()
	l.text=text
	l.position=Vector2(x,y)
	l.size=Vector2(w,36)
	l.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	l.add_theme_font_size_override("font_size",font)
	l.modulate=Color(color)
	world.add_child(l)
func run():
	root.add_child(world)
	var camera:=Camera3D.new()
	camera.projection=Camera3D.PROJECTION_ORTHOGONAL
	camera.size=9
	camera.position=Vector3(0,6,16)
	camera.look_at_from_position(camera.position,Vector3.ZERO)
	world.add_child(camera)
	var env:=Environment.new()
	env.background_mode=Environment.BG_COLOR
	env.background_color=Color("17172b")
	camera.environment=env
	for page in 2:
		label("S C O R G E     /     "+["FIELD GUIDE      •      CREATURES OF THE FIVE GATES","FIELD GUIDE      •      INDIVIDUALS & MUTATIONS"][page],0,12,1280,21,"ffce77")
		for i in 20:
			var col:=i%5
			var row:=floori(i/5.)
			var kind:int=(i if i<19 else 11) if not page else [11,9,10,6][row]
			var token:int=i+200 if not page else [224,228,229,233,230][col] if not row else 225+row
			var look:={"kind":kind,"seed":token,"stage":col if page and row else 0,"path":0 if row==1 else 2 if row==2 else 1}
			var b=Beast.new()
			world.add_child(b)
			b.build(look,"Overlord" if i==19 and not page else "")
			var y:=168+row*164
			var point:=Vector2((col-2)*3.2,(y-360)/28.09)
			b.last=point
			b.scale=Vector3.ONE*(.71 if not page else .75)
			b.animate(0,point,Vector2.DOWN)
			b.rotation.y=-.53 if not page else .42 if not row else -.35
			var caption:String=Beast.NAMES[kind] if i!=19 else "Overlord · Rime wolf"
			if page:caption=Beast.MARKS[token%8] if not row else Beast.PATHS[look.path]+"   /   "+str(col) if col else Beast.NAMES[kind]
			label(caption,20+col*240,y+13,240,17,"cee5e8" if row<2 else "efbc92")
		await RenderingServer.frame_post_draw
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("user://field%d.png"%page)
		for n in world.get_children():
			if n!=camera:n.queue_free()
		await process_frame
	quit()
