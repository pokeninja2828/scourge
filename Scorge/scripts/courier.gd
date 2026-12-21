extends RefCounted
const Form=preload("res://scripts/form.gd")
const Figure=preload("res://scripts/figure.gd")
const BOARD:=Vector2(-3.04,4.52)
const POST:=Vector2(-1.81,4.95)
const STOPS=[
	[8,"The world gate","Vale tends the crystal at the fountain. Press M in town to choose one of five regions. Each keeps its own depth. I’ll show you how to get back."],
	[1,"Town Hall","Edda keeps the builders paid. Bring wood, ore and gold from monster drops to reopen shuttered services. Start here when you’re ready to rebuild."],
	[0,"The forge","Ansel strengthens equipment for gold. Reforging changes its title. A crystal gives a weapon one property. Check the odds before replacing it. Failure costs the new crystal and gold."],
	[4,"The bank","Restore Bram’s vault and your gold goes straight in when you return. Shops spend pocket money first. Gold left in your pockets when you die is lost."],
	[5,"The archive","Iris records the hunters who remember your fights. Check the Chronicle with R to study rivals and their weaknesses before you leave."],
	[6,"The tavern","Perrin’s inn is one of the places you can rebuild at Town Hall. Look around the square for people you’ve rescued. They remember who brought them home."],
	[7,"The depot","Thom looks after storage. Put spare equipment here before a dangerous trip. Regular deaths cost you what you carry. In hardcore, the whole character is lost."],
	[3,"The market","Mara stocks supplies and buys unwanted gear. Once the market reopens, the striped stalls in the square trade too. Lock special finds in your Pack to protect them from sale or salvage."],
	[2,"The windmill farm","Fen looks after bound creatures. You can take two companions into battle. Leave the rest in the pen and they’ll bring back finds as you complete floors."],
	[-1,"The announcement board","Press Q for quests. If you need me, look for my feather by this board, south of the fountain. Ready for the old practice hall? I’ve laid out loaner supplies. Even a hardcore hero is safe here."]]
var g
var guide
var signpost
var running:=false
var step:=-1
var practice
var frame:Control
var header:Label
var copy:Label
var next_button:Button
var back:Button
var later:Button
var focus:=Vector2.ZERO
var span:=10.
var elapsed:=0.
var action:=""

func build(game):
	g=game
	var k:=Form.new()
	for s in [-1,1]:
		k.box(.89*s,1.,0,.17,2.,.2,"462c2b")
		k.box(.89*s,.55,0,.21,.14,.26,"b38145")
		k.box(.5*s,2.07,0,1.22,.13,.83,"396067",-.22*s)
	for j in 6:k.box(0,.8+.19*j,0,1.83,.18,.14,"865034" if j%2 else "703e2e")
	for j in 3:
		var x:float=.53*(j-1)
		k.box(x,1.32+.06*(j%2),.11,.45,.65,.046,"ffdfa3" if j==1 else "dbb988",.13*(j-1))
		for i in 3:k.box(x,1.26+.09*i,.15,.29-.04*i,.034,.025,"855945")
		k.box(x,1.53,.159,.084,.084,.028,"ac3136",.78)
	var board=k.finish(g.dungeon,"bulletin19",g.xyz(BOARD))
	g.haven.square.place(BOARD,Vector2(.97,.31),board,2.15)
	guide=g.make_figure(POST,look(),99)
	signpost=g.tag(guide.label_anchor,g.GOLD)
	signpost.text="Corin   •   Courier"
	signpost.position.y=.81

func look()->Dictionary:
	return {"job":0,"kind":0,"cut":0,"hair":3,"gear":[],"head":2,"torso":1}

func near()->bool:
	return g.pos.distance_to(POST)<1.39 or g.pos.distance_to(BOARD)<1.5

func idle(dt:float):
	var offset:Vector2=g.pos-POST
	guide.animate(dt,Vector2.ZERO,offset if offset.length()<2.6 else Vector2.DOWN)
	signpost.visible=g.haven.show_ui and offset.length()<4.

func board_menu():
	var box=g.lodge.frame("Stonehaven   /   Announcements")
	g.lodge.tab="Announcements"
	g.lodge.text(box,"Corin   •   Town courier",19,g.GOLD)
	var done:bool=g.d.get("courier_complete",false)
	if g.d.get("courier_parcel",false):
		g.d.items[4]+=5
		g.d.erase("courier_parcel")
		if g.record.used()>g.record.capacity() or not g.checkpoint():
			g.d.items[4]-=5
			g.d.courier_parcel=true
			g.lodge.text(box,"I’m holding your five rings. Make room in your Pack and try again.",17)
			return
		g.audio.cue("gain")
	g.lodge.text(box,"Your five rings have been delivered. Fancy another drill?" if done else "Walk the town and finish my drill for five domination rings.",17)
	g.lodge.btn(box,"Replay the tour   •   Practice only" if done else "Take the courier’s tour",start,true)
	g.lodge.btn(box,"Quest board",g.lodge.open.bind("Quests"))
	g.lodge.btn(box,"Rival reports",g.lodge.open.bind("Chronicle"))

func start():
	if running or not g.haven.live or g.active or g.d.dead or g.d.snapshot or g.d.pending:return
	if is_instance_valid(g.lodge.overlay):
		g.lodge.overlay.queue_free()
		g.lodge.overlay=null
	g.lodge.tab=""
	g.frozen=false
	running=true
	g.travel=Vector2.ZERO
	for panel in g.haven.panels:panel.hide()
	signpost.hide()
	var box=g.panel(Vector2.ZERO,940)
	frame=box.get_parent()
	frame.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	frame.offset_left=-470
	frame.offset_right=470
	frame.offset_bottom=-18
	frame.offset_top=-219
	frame.grow_vertical=Control.GROW_DIRECTION_BEGIN
	var row=g.lodge.row(box)
	var image:=TextureRect.new()
	image.custom_minimum_size=Vector2(134,150)
	image.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	row.add_child(image)
	var v=g.lodge.Wardrobe.studio(image,Vector2i(134,150),Vector3(0,1.36,0),2.32,false)
	var model:=Figure.new()
	v.add_child(model)
	model.dress(look(),99)
	model.rotation.y=-.34
	image.texture=v.get_texture()
	var text:=VBoxContainer.new()
	text.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	text.add_theme_constant_override("separation",8)
	row.add_child(text)
	header=g.label(text,"",20,g.GOLD)
	copy=g.label(text,"",17)
	copy.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	copy.custom_minimum_size.y=76
	var buttons=g.lodge.row(text)
	later=g.lodge.btn(buttons,"Later   •   Esc",leave)
	back=g.lodge.btn(buttons,"Back",previous)
	g.lodge.gap(buttons)
	next_button=g.lodge.btn(buttons,"Continue",advance,true)
	show_stop(-1)
	g.haven.view=focus
	g.camera.size=span
	tick(0.)

func show_stop(index:int):
	step=index
	action=""
	elapsed=0.
	back.visible=index>=0
	next_button.show()
	next_button.text="Continue   •   E"
	for i in g.haven.houses.size():
		var house=g.haven.houses[i]
		house[0].visible=true
		house[2].visible=false
		house[1].visible=index>=0 or i!=8
	if index<0:
		header.text="CORIN   /   Stonehaven courier"
		copy.text="There you are, "+g.d.name+"! I’ve got a parcel for you. Five domination rings, once you’ve shown me you can get home. Come on, I’ll introduce you to the town." if not g.d.get("courier_complete",false) else "One more round, "+g.d.name+"? We’ll use loaners again. Your five rings are already accounted for."
		next_button.text="Show me around   •   E"
		guide.position=g.xyz(g.pos+Vector2(-1.38,.1))
		focus=g.pos+Vector2(-.65,1.07)
		span=6.4
		return
	var entry:Array=STOPS[index]
	var i:int=entry[0]
	header.text="CORIN    /    %02d   •   %s"%[index+1,entry[1]]
	copy.text=entry[2]
	var p:Vector2=g.haven.SPOTS[i] if i>=0 else BOARD
	focus=p+Vector2(0,1.58 if i!=8 else 2.63)
	span=11.8 if i>=0 and i!=8 else 8.6
	if i>=0 and i!=8:
		focus.y=p.y-.14
		span=14.3 if i==1 else 12.4
		for j in g.haven.SPOTS.size():
			var diff:Vector2=g.haven.SPOTS[j]-p
			if absf(diff.x)<3 and diff.y>4:g.haven.houses[j][0].hide()
	guide.position=g.xyz(p+Vector2([1.92,-1.43,-.64,1.44,-1.43,-1.43,.48,-.65,-1.38][i],2.99 if i in [3,7] else 2.33) if i>=0 else POST)
	if i<0:next_button.text="Enter practice hall   •   E"

func previous():
	if not practice and step>=0:show_stop(step-1)

func advance():
	if not running:return
	if practice:
		practice.advance()
	elif step+1<STOPS.size():
		show_stop(step+1)
	else:
		back.hide()
		later.text="Leave drill   •   Esc"
		practice=preload("res://scripts/drill.gd").new()
		practice.build(g,self)

func input(event):
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode==KEY_ESCAPE:return leave()
		if event.keycode in [KEY_E,KEY_ENTER,KEY_SPACE]:return advance()
	if practice:practice.input(event)

func tick(dt:float):
	elapsed+=dt
	if practice:
		practice.tick(dt)
		return
	var h=g.haven
	h.view=h.view.lerp(focus,1.-exp(-dt*6.7))
	g.camera.size=lerpf(g.camera.size,span,1.-exp(-dt*7.))
	g.camera.position=g.xyz(h.view)+Vector3(0,12,14)
	g.camera.look_at(g.xyz(h.view))
	guide.animate(dt,Vector2.ZERO,Vector2(.61,.75))
	g.player.animate(dt,Vector2.ZERO,Vector2(-.78,.52))
	for pair in h.houses:
		pair[0].tick(h.time)
		pair[1].animate(dt,Vector2.ZERO,Vector2.DOWN)

func complete():
	if not running or not practice or not practice.finished():return
	var message:="Drill complete. Corin is back at the announcement board."
	if not g.d.get("courier_complete",false):
		g.d.items[4]+=5
		if g.record.used()>g.record.capacity():
			g.d.items[4]-=5
			g.d.courier_parcel=true
			message="Pack full. Make room and collect five rings from Corin by the board."
		g.d.courier_complete=true
		if not g.checkpoint():
			if g.d.get("courier_parcel",false):g.d.erase("courier_parcel")
			else:g.d.items[4]-=5
			g.d.erase("courier_complete")
			copy.text="Couldn’t save the delivery. Check free disk space and try the crystal again."
			return
		if not g.d.get("courier_parcel",false):message="Corin delivered 5 domination rings. Find him by the announcement board."
		g.audio.cue("gain")
	close_tour(message)

func leave():
	close_tour("Corin is by the board south of the fountain. Press E to restart the tour.")

func close_tour(message:String):
	if not running:return
	running=false
	practice=null
	g.pos=Vector2(-.53,4.96)
	g.town(message)
