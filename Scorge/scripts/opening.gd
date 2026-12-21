extends Control
const LOGO=preload("res://art/scorge.svg")
const CHORD=preload("res://audio/opening.ogg")
const GOLD=Color("f3c780")
const MINT=Color("89ffe4")
const END=4.12
var music
var tone:=AudioStreamPlayer.new()
var painting:=TextureRect.new()
var started:=false
var veil:=ColorRect.new()
var ink:=ShaderMaterial.new()
var elapsed:=0.
var skipping:=-1.
var mark:=Control.new()
var motes:=[]
var switched:=false

func _ready():
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter=Control.MOUSE_FILTER_STOP
	ink.shader=preload("res://art/veil.gdshader")
	veil.material=ink
	veil.mouse_filter=Control.MOUSE_FILTER_IGNORE
	add_child(veil)
	veil.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	painting.texture=preload("res://art/ashgate.webp")
	painting.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	painting.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_COVERED
	painting.mouse_filter=Control.MOUSE_FILTER_IGNORE
	painting.modulate.a=0.
	add_child(painting)
	painting.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(mark)
	mark.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mark.mouse_filter=Control.MOUSE_FILTER_IGNORE
	mark.draw.connect(paint.bind(mark))
	var rng:=RandomNumberGenerator.new()
	rng.seed=151
	for i in 46:motes.append(Vector3(rng.randf_range(-480,480),rng.randf_range(-176,201),rng.randf_range(.4,1.)))
	add_child(tone)
	tone.stream=CHORD
	if DisplayServer.get_name()=="headless":begin()
	else:RenderingServer.frame_post_draw.connect(begin,CONNECT_ONE_SHOT)

func begin():
	started=true
	if music.sound:tone.play()

func _input(event):
	if not is_visible_in_tree():return
	if (event is InputEventKey and event.pressed and not event.echo and event.keycode in [KEY_SPACE,KEY_ENTER,KEY_ESCAPE,KEY_KP_ENTER]) or (event is InputEventMouseButton and event.pressed and event.button_index==MOUSE_BUTTON_LEFT) or (event is InputEventScreenTouch and event.pressed):
		if elapsed>.35 and skipping<0.:skipping=0.
	if event is InputEventKey or event is InputEventMouseButton or event is InputEventScreenTouch or event is InputEventJoypadButton:
		get_viewport().set_input_as_handled()

func _process(dt):
	if not started:return
	if DisplayServer.get_name()!="headless":dt=minf(dt,.067)
	elapsed+=dt
	painting.modulate.a=smoothstep(0.,1.05,elapsed)*(1.-smoothstep(2.72,3.28,elapsed))
	if skipping>=0.:
		skipping+=dt
		tone.volume_db=-54.*smoothstep(0.,.19,skipping)
	if not switched and (elapsed>=3.21 or skipping>=0.):
		switched=true
		music.scene(0)
	ink.set_shader_parameter("phase",elapsed)
	ink.set_shader_parameter("strength",smoothstep(0.,.95,elapsed)*(1.-smoothstep(2.63,3.23,elapsed)))
	modulate.a=(1.-smoothstep(3.18,END,elapsed))*(1.-smoothstep(0.,.24,skipping))
	mark.queue_redraw()
	if elapsed>=END or skipping>=.24:queue_free()

func paint(c:Control):
	var t:=elapsed
	var alpha:=smoothstep(.14,1.15,t)*(1.-smoothstep(2.43,3.15,t))
	if alpha<=0.:return
	c.modulate.a=alpha
	var scale_factor:=minf(size.x/1280.,size.y/720.)*.84*(.973+.027*smoothstep(.06,2.9,t))
	c.draw_set_transform(size*.5,0.,Vector2.ONE*scale_factor)
	for p in motes:
		var center:=Vector2(p.x+sin(t+p.y)*5.,p.y-t*p.z*13.)
		var col:=Color(GOLD if p.x>0 else MINT,.14+.21*sin(t*2.+p.y)*.55)
		c.draw_circle(center,p.z*1.36,col)
	c.draw_texture_rect(LOGO,Rect2(-340,-46,680,155.69),false)
	var crest:=Vector2(0.,-116.-sin(t*2.1)*2.)
	for s in [-1,1]:
		var dir:Vector2=Vector2.RIGHT*s
		c.draw_arc(crest,39.,-.92+(PI if s<0 else 0.),.92+(PI if s<0 else 0.),40,GOLD,1.65,true)
		for j in 3:
			var start:Vector2=crest+dir*(43.+4.*j)+Vector2.DOWN*(j*8.-5.)
			var tip:Vector2=start+dir*(80.-22.*j)+Vector2.UP*(14.-4.*j)
			c.draw_colored_polygon(PackedVector2Array([start,tip,start+Vector2.DOWN*4.]),Color(GOLD,1.-j*.22))
		c.draw_line(Vector2(0,125)+dir*33,Vector2(0,125)+dir*163,Color(GOLD,.58),1.,true)
	var a:=crest+Vector2.UP*52.
	var b:=crest+Vector2(23,1)
	var d:=crest+Vector2(-23,1)
	var e:=crest+Vector2.DOWN*48.
	var o:=crest+Vector2(-5,5)
	c.draw_colored_polygon(PackedVector2Array([a,b,o]),Color("89f2dc"))
	c.draw_colored_polygon(PackedVector2Array([a,d,o]),Color("e0ffed"))
	c.draw_colored_polygon(PackedVector2Array([e,b,o]),Color("449491"))
	c.draw_colored_polygon(PackedVector2Array([e,d,o]),Color("3bc4bd"))
	c.draw_polyline(PackedVector2Array([a,b,e,d,a]),MINT,1.5,true)
	for j in 5:
		var p:=Vector2((j-2)*12,125)
		var v:=Vector2.UP*(6. if j==2 else 2.8)
		var w:=v.orthogonal()*.62
		c.draw_colored_polygon(PackedVector2Array([p+v,p+w,p-v,p-w]),MINT if j==2 else GOLD)
	var shine:=exp(-pow((t-1.64)*5.,2.))
	c.draw_line(a-Vector2.RIGHT*51.*shine,a+Vector2.RIGHT*51.*shine,Color(MINT,shine),1.3,true)
	c.draw_circle(a,3.6*shine,Color(Color.WHITE,shine))
