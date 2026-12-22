extends RefCounted
const Art=preload("res://scripts/art.gd")
const SPOTS=[Vector2(-10,-8),Vector2(0,-9),Vector2(19,-8),Vector2(10,-8),Vector2(-19,-8),Vector2(-10,0),Vector2(10,0),Vector2(10,8),Vector2(0,-.85)]
const LANES=[-15.,-5.,5.,15.]
const ROADS=[-4.,4.,12.]
var pets:=[]
var neighbor:Dictionary={}

const PLACES=["Forge","Town Hall","Farm","Trade","Bank","Chronicle","Tavern","Storage","World map"]
const KEYS=["","","Farm","Merchant","Bank","Library","Tavern","",""]
const NAMES=["Ansel","Edda","Fen","Mara","Bram","Iris","Perrin","Thom","Vale"]
const LINES=["Bring a crystal and I'll set it in your blade.","We laid the first stone after the sky split.","The beasts are quieter here. So am I.","Herbs for the road? It's a long walk back.","What you leave with me, the dead can't take.","There's a name in the margins. Yours.","A warm hearth does wonders for old scars.","A spare sword has saved more than one life.","Five worlds. One way home. Choose your gate."]
var square
var courier
var panels:=[]
var show_ui:=true
var g
var live:=false
var motes:=[]
var lamps:=[]
var birds:=[]
var zoom:=19.2
var walkers:=[]
var houses:=[]
var cursor:Label
var banner:Label
var time:=0.0
var near:=-1
const OFFSET=[Vector2(.7,2.17),Vector2(1.6,2.18),Vector2(.91,2.13),Vector2(-.7,2.8),Vector2(1,2.11),Vector2(1.35,2.13),Vector2(-1.31,2.12),Vector2(1.33,2.8),Vector2(1.58,.76)]
var facing:=Vector2.DOWN
var center:=Vector2(0,1.35)
var view:=Vector2.ZERO
var old_zoom:=13.0
var message_until:=0.0
var tokens:=[]
var saved_pos:=Vector2(0,1.35)
var slot:=-1

func clear():
	if live:
		saved_pos=g.pos
		g.camera.size=old_zoom
	live=false
	courier=null
	panels.clear()
	square=null
	houses.clear()
	walkers.clear()
	pets.clear()
	neighbor={}
	tokens.clear()
	motes.clear()
	lamps.clear()
	birds.clear()

func build(game,message):
	if game.active or game.d.dead or game.d.snapshot:return
	g=game
	g.clear_scene()
	live=true
	if slot!=g.slot:saved_pos=center
	slot=g.slot
	old_zoom=g.camera.size
	zoom=19.2
	g.camera.size=zoom
	g.pos=saved_pos
	view=g.pos-Vector2(0,1.85)
	g.player=g.make_figure(g.pos,g.d)
	g.travel=Vector2.ZERO
	facing=Vector2.DOWN
	var floor_mesh:=MeshInstance3D.new()
	var plane:=PlaneMesh.new()
	plane.size=Vector2(100,80)
	var mat:=ShaderMaterial.new()
	mat.shader=preload("res://art/courtyard.gdshader")
	floor_mesh.mesh=plane
	floor_mesh.material_override=mat
	g.dungeon.add_child(floor_mesh)
	preload("res://scripts/masonry.gd").castle(g.dungeon)
	square=preload("res://scripts/square.gd").new()
	square.build(g)
	var random:=RandomNumberGenerator.new()
	random.seed=77
	# Lit junctions and hanging street pennants.
	for x in LANES:
		for y in ROADS:
			if absf(x)<6:continue
			var corner:=Vector2(x-1.67,y-1.62)
			g.block(g.xyz(corner,1.08),Vector3(.105,2.16,.105),Color("68433b"))
			g.block(g.xyz(corner,2.13),Vector3(.3,.44,.3),Color("ffbc56"),true)
			Art.halo(g.dungeon,g.xyz(corner,2.28),3.59,Color("ff9636"))
			g.block(g.xyz(corner,2.4),Vector3(.42,.11,.42),Color("49394a"))
			g.block(g.xyz(corner+Vector2(.34,0),1.74),Vector3(.78,.08,.08),g.GOLD)
			g.block(g.xyz(corner+Vector2(.37,0),1.28),Vector3(.49,.9,.06),Color("964556") if x<0 else Color("376b80"))
			g.block(g.xyz(corner+Vector2(.37,.04),1.37),Vector3(.2,.2,.05),g.GOLD).rotation.z=PI/4
	for i in 9:
		var where:Vector2=SPOTS[i]
		var model=preload("res://scripts/house.gd").new() if i==8 else preload("res://scripts/burgh.gd").new()
		g.dungeon.add_child(model)
		model.position=g.xyz(where)
		model.build(i)
		
		var npc=g.make_figure(where+OFFSET[i],resident(i),i)
		npc.scale=Vector3.ONE*.86
		var nameplate=g.tag(npc.label_anchor,g.GOLD)
		nameplate.text=PLACES[i]
		nameplate.font_size=31
		nameplate.position.y=.45
		nameplate.no_depth_test=true
		nameplate.render_priority=8
		nameplate.pixel_size=.0085
		houses.append([model,npc,nameplate])
		if i!=8:
			preload("res://scripts/masonry.gd").prop(g.dungeon,g.xyz(where+Vector2(-2.5,1.58)),2)
		g.lantern(Vector2i(where.round()),Color("b687ff") if i==8 else Color("ffac5b"))
		lamps.append(g.dungeon.get_child(-1))
		if i!=8:lamps.back().position.z+=2.17
		else:Art.halo(g.dungeon,g.xyz(where,1.),3.85,Color("57e9ff"))
	var residents:Array=g.d.get("residents",[]).duplicate()
	if residents.size()>24:
		residents.shuffle()
		residents.sort_custom(func(a,b):return a.has("gift") and not b.has("gift"))
	for person in residents.slice(0,24):
		var npc=g.make_figure(Vector2.ZERO,person.look,person.role)
		npc.scale=Vector3.ONE*.86
		var start:=Vector2i(person.seed%4,(person.seed/4)%3)
		var point:=junction(start,person)
		var label=g.tag(npc.label_anchor,g.MINT)
		label.position.y=.38
		label.text=person.name+("  ✦" if person.has("gift") else "")
		walkers.append({"npc":npc,"tag":label,"person":person,"at":point,"to":point,"node":start,"recent":[],"stops":2+person.seed%3,"wait":randf(),"face":Vector2.DOWN})
	for a in g.d.farm.slice(0,3):
		var yard:=Vector2(16.86+.51*pets.size(),-7.88)
		pets.append({"body":g.pet_model(a,yard,.61),"at":yard,"goal":yard,"wait":randf_range(.4,2.)})
	for i in 52:
		var spark=g.block(Vector3.ZERO,Vector3.ONE*.031,Color("ffd276") if i%3 else g.MINT,true)
		tokens.append(Vector3(random.randf_range(-11,11),random.randf_range(0,5),random.randf_range(-7,7)))
		tokens[-1]=[spark,tokens[-1]]
	g.lantern(Vector2i(0,2),Color("ffdd98"))
	for i in 42:
		var ember:bool=i<24
		var bit=g.block(Vector3.ZERO,Vector3.ONE*(.043 if ember else .17),Color("ffba56") if ember else Color("8f8191"),ember)
		motes.append(bit)
	for i in 5:
		var flock:=Node3D.new()
		g.dungeon.add_child(flock)
		for side in [-1,1]:
			var wing=g.block(Vector3.ZERO,Vector3(.32,.05,.13),Color("242037"))
			wing.reparent(flock,false)
			wing.position.x=side*.15
		birds.append(flock)
	var info=g.panel(Vector2(20,18),275)
	g.label(info,"STONEHAVEN    •    v"+g.build_version,17,g.GOLD)
	banner=g.label(info,"",15)
	g.label(info,"Music   •   "+("Stonehaven Waltz" if g.audio.music else "Off"),14,g.MINT)
	var shortcuts=g.panel(Vector2(g.get_viewport().get_visible_rect().size.x-212,18),190)
	g.lodge.btn(shortcuts,"Pack   I",g.lodge.open.bind("Pack"))
	g.lodge.btn(shortcuts,"World map   M",map,true)
	g.lodge.btn(shortcuts,"Quests   Q",g.lodge.open.bind("Quests"))
	g.lodge.btn(shortcuts,"Rivals   R",g.lodge.open.bind("Chronicle"))
	g.lodge.btn(shortcuts,"Town services",g.lodge.open.bind("Town Hall"))
	g.lodge.btn(shortcuts,"Characters",g.lodge.profiles)
	cursor=g.label(g.ui,"",19,g.MINT)
	cursor.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	cursor.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	cursor.offset_top=-84
	cursor.offset_bottom=-56
	var help=g.label(g.ui,"WASD  Walk      E  Talk      I  Pack      C  Skills      P  Party      Q  Quests      Esc  Town menu     F2  Hide HUD",16)
	help.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	help.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	help.offset_top=-46
	help.offset_bottom=-16
	panels=[info.get_parent(),shortcuts.get_parent(),cursor,help]
	for p in panels:p.visible=show_ui
	courier=preload("res://scripts/courier.gd").new()
	courier.build(g)
	refresh()
	tick(0)
	if message:
		cursor.text=message
		message_until=time+3.5

func resident(i:int)->Dictionary:
	return {"job":0,"kind":[1,0,0,2,0,2,0,1,2][i%9],"tone":[0,1,0,3,2,0,1,0,0][i%9],"head":i%4,"torso":(i+1)%4,"cut":i%9,"hair":[0,4,2,1,4,3,2,5,4][i%9],"gear":[]}

func refresh():
	for i in 9:
		var unlocked:bool=not KEYS[i] or g.d.town.has(KEYS[i])
		houses[i][0].restore(unlocked)
		houses[i][2].modulate=g.GOLD if unlocked else Color("b7a6c1")
	banner.text="%s   •   Level %d\n%d gold   /   %d banked"%[g.d.name,g.d.level,g.d.cash,g.d.bank]

func town_motion(dt:float):
	g.camera.size=lerpf(g.camera.size,zoom,1-exp(-dt*9))
	for i in lamps.size():lamps[i].light_energy=2.1+.35*sin(time*5+i)+.15*sin(time*12+i)
	for i in motes.size():
		var bit=motes[i]
		var t:=fmod(time*(.34 if i>=24 else 1.25)+i*.618,1.)
		if i>=24:
			var origin:=Vector3(-11.42,5.74,-8.46) if i%2 or not g.d.town.has("Tavern") else Vector3(8.58,5.74,-.46)
			bit.position=origin+Vector3(.87*t+.11*sin(time*4+i),1.93*t,.04*i-.99)
			bit.scale=Vector3.ONE*(.28+1.36*t)
			bit.transparency=.43+.57*t
		else:
			var origin:=Vector3(-11.3,.48,-6.08) if i<12 else Vector3(0,.68,-.85)
			bit.position=origin+Vector3(.51*sin(i*2.71+time)*t,(1.15 if i<12 else 1.9)*t,.31*cos(time+2*i))
			bit.scale=Vector3.ONE*(1-t)
	for i in birds.size():
		var bird=birds[i]
		var x:=fmod(time*2.23+1.5+i*.46,39.)-18.5
		bird.position=Vector3(x,4.32+.48*sin(time+i),-2.5+.22*x+i*.55)
		for j in 2:bird.get_child(j).rotation.z=(j*2-1)*sin(9*time+i)*.75

func tick(dt:float):
	time+=dt
	town_motion(dt)
	tend_pen(dt)
	if courier.running:
		courier.tick(dt)
		return
	var dir:=Vector2(float(Input.is_key_pressed(KEY_D))-float(Input.is_key_pressed(KEY_A)),float(Input.is_key_pressed(KEY_S))-float(Input.is_key_pressed(KEY_W))).normalized()
	if dir.length()>0:facing=dir
	var before:Vector2=g.pos
	g.travel=g.steer(g.travel,dir*g.record.pace()*(4.72 if Input.is_key_pressed(KEY_SHIFT) else 3.17),dt)
	var next:Vector2=g.pos+g.travel*dt
	next=next.clamp(Vector2(-22,-10.85),Vector2(22,14))
	for p in SPOTS:
		var dif:Vector2=next-p
		var edge:=Vector2(1.22,1.22) if p==SPOTS[8] else Vector2(2.39,1.72)
		if absf(dif.x)<edge.x and absf(dif.y)<edge.y:
			if edge.x-absf(dif.x)<edge.y-absf(dif.y):next.x=p.x+signf(dif.x)*edge.x
			else:next.y=p.y+signf(dif.y)*edge.y
	next=square.slide(next,before)
	square.tick(next,time)
	if is_equal_approx(before.x,next.x):g.travel.x=0.
	if is_equal_approx(before.y,next.y):g.travel.y=0.
	g.pos=next
	view=view.lerp(next-Vector2(0,1.85),minf(1,dt*8))
	g.camera.position=g.xyz(view)+Vector3(0,14,12)
	g.camera.look_at(g.xyz(view))
	g.player.position=g.xyz(next)
	g.audio.walk(next.distance_to(before),0)
	g.player.animate(dt,(next-before)/maxf(.0001,dt),facing)
	near=-1
	var distance:=2.7 if square.counter<0 else next.distance_to(square.STALLS[square.counter]+Vector2.DOWN*.81)
	for i in 9:
		var dis:=minf(next.distance_to(SPOTS[i]),next.distance_to(SPOTS[i]+OFFSET[i]))
		var toward:Vector2=next-(SPOTS[i]+OFFSET[i])
		houses[i][1].animate(dt,Vector2.ZERO,toward if toward.length()<2.7 else Vector2.DOWN)
		houses[i][0].tick(time)
		houses[i][2].visible=show_ui and (dis<3.7 or i==8)
		if dis<distance:
			near=i
			distance=dis
		var behind:bool=next.y<SPOTS[i].y and absf(next.x-SPOTS[i].x)<2.85 and next.y>SPOTS[i].y-6.6
		houses[i][0].visible=i==8 or not behind
		if i==8:houses[i][0].transparency=.72 if behind and toward.y> -3.6 else 0.
	neighbor={}
	for w in walkers:
		walk(w,dt)
		w.tag.visible=show_ui and next.distance_to(w.at)<4.3
		var gap:=next.distance_to(w.at)
		if gap<minf(distance,1.85):
			neighbor=w.person
			distance=gap
	for token in tokens:
		var seed_pos:Vector3=token[1]
		token[0].position=seed_pos+Vector3(.3*sin(seed_pos.y+time),fmod(time*.45+seed_pos.y,3)-seed_pos.y,0)
	if time>message_until:cursor.text="[E]   "+NAMES[near]+"   /   "+PLACES[near] if near>=0 else "Explore the settlement or press M to choose a region."

	if square.counter>=0 and not neighbor and near!=8 and time>message_until:cursor.text="[E]   Market stall   /   "+("Browse wares" if g.d.town.has("Merchant") else "Restore the merchant")
	if neighbor and time>message_until:cursor.text="[E]   Talk to "+neighbor.name+"   •   Rescued in "+neighbor.origin

	courier.idle(dt)
	if courier.near() and time>message_until:cursor.text="[E]   Corin   /   Courier and announcements"

func junction(cell:Vector2i,person:Dictionary)->Vector2:
	return Vector2(LANES[cell.x],ROADS[cell.y])+Vector2((person.seed%11-5)*.18,(person.seed%13-6)*.13)

func walk(w:Dictionary,dt:float):
	var velocity:=Vector2.ZERO
	var toward:Vector2=g.pos-w.at
	if toward.length()<1.55:
		w.face=toward
	elif w.wait>0:
		w.wait-=dt
	elif w.at==w.to:
		# Avoid repeating a circuit around one block. Backtrack only at a dead end.
		var options:Array[Vector2i]=[]
		for step in [Vector2i.UP,Vector2i.DOWN,Vector2i.LEFT,Vector2i.RIGHT]:
			var cell:Vector2i=w.node+step
			if Rect2i(0,0,4,3).has_point(cell):options.append(cell)
		var fresh:=options.filter(func(cell):return not w.recent.has(cell))
		while not fresh:
			w.recent.pop_front()
			fresh=options.filter(func(cell):return not w.recent.has(cell))
		w.recent.append(w.node)
		if w.recent.size()>5:w.recent.pop_front()
		w.node=fresh.pick_random()
		w.to=junction(w.node,w.person)
		w.stops-=1
		if w.stops==0:
			w.wait=randf_range(2.,5.)
			w.stops=randi_range(2,4)
			w.face=Vector2.UP if w.at.y>0 else Vector2.DOWN
	else:
		var previous:Vector2=w.at
		w.at=previous.move_toward(w.to,dt*(1.05+.12*(w.person.seed%5)))
		velocity=(w.at-previous)/maxf(dt,.001)
		w.face=velocity
	w.npc.position=g.xyz(w.at)
	w.npc.animate(dt,velocity,w.face)

const FIRST=["Sella","Tor","Wren","Moss","Nera","Finch","Oren","Kest","Alva","Brin","Rook","Jory"]
const THANKS=["I still hear those wings in the dark. You got me out.","I thought the dunes would bury me. Now I sweep sand off my own doorstep.","I can feel my fingers again. Finally played the lute last night.","I planted a garden here. Nothing in it bites.","For days I heard only bones rattling. Listen to this street now."]
func survivor(token:int,region:int,depth:int,zone:String)->Dictionary:
	var n:=absi(token)
	var role:=9+n%9
	var look:=resident(role)
	look.cut=(n/11)%9
	look.kind=(n/19)%3
	look.torso=(n/29)%4
	look.head=(n/37)%4
	return {"seed":n,"name":FIRST[n%FIRST.size()]+" "+["Reed","Vale","Fenn","Pike","Hart","Ash"][(n/41)%6],"origin":zone+" "+str(depth),"line":THANKS[region],"look":look,"role":role}

func map(greeting:=false):
	g.lodge.tab="World map"
	var frame=g.lodge.frame("The Scorge   /   Select a gate")
	if greeting:
		var host=g.lodge.speaker_row(frame,8,NAMES[8]+"   •   Gatekeeper",100)
		g.lodge.text(host,g.Conversation.town(g,8,LINES[8]),17)
	for i in 5:
		var line=g.lodge.row(frame)
		g.lodge.region_badge(line,i,60)
		var owner:Dictionary=g.record.ruler(i)
		var desc:String=owner.get("name","Unclaimed")
		var rival=g.record.find_hunter(g.d.get("quarry",-1))
		if rival and rival.region==i:desc+="    /    Tracking "+rival.name
		g.lodge.btn(line,"%s     /     Floor %d     •     %s"%[g.REGIONS[i],g.depths[i],desc],g.enter.bind(i),false,true,55)

func talk():
	if courier.near():return courier.board_menu()
	if neighbor:
		var box=g.lodge.frame(neighbor.name+"   /   "+neighbor.origin)
		var speech=g.lodge.speaker_row(box,g.lodge.Speaker.traveler(neighbor),neighbor.name)
		g.lodge.text(speech,g.Conversation.resident(g,neighbor))
		var quarry=g.record.find_hunter(g.d.get("quarry",-1))
		if quarry:
			g.lodge.text(box,"I saw the colors of "+quarry.name+" on the "+g.REGIONS[quarry.region]+" road. "+("They still carry your "+quarry.stolen.back().name+"." if quarry.stolen else g.Feud.tell(quarry)+"."),16,g.GOLD)
		elif g.d.get("dispatch",""):g.lodge.text(box,g.d.dispatch,16,g.GOLD)
		if neighbor.has("gift"):
			if g.record.used()<g.record.capacity():
				g.d.bag.append(neighbor.gift)
				g.lodge.text(box,"You received "+g.record.name_of(neighbor.gift),18,g.MINT)
				neighbor.erase("gift")
				g.checkpoint()
			else:g.lodge.text(box,"Make space in your pack. I kept something for you.")
		return
	if near==8:return map(true)
	if square.counter>=0:
		if g.d.town.has("Merchant"):return g.lodge.open("Trade",g.Conversation.town(g,3,LINES[3]),false,3)
		return g.lodge.open("Town Hall","Restore the merchant to reopen the market stalls.")
	if near<0:return
	var locked:bool=KEYS[near]!="" and not g.d.town.has(KEYS[near])
	var page:String="Town Hall" if locked or near in [4,6] else PLACES[near]
	g.lodge.open(page,"Restore the "+KEYS[near]+" at Town Hall." if locked else g.Conversation.town(g,near,LINES[near]),false,near)

func input(event):
	if courier.running:return courier.input(event)
	if event is InputEventMouseButton and event.pressed:
		if event.button_index==MOUSE_BUTTON_WHEEL_UP:zoom=maxf(7,zoom-1)
		if event.button_index==MOUSE_BUTTON_WHEEL_DOWN:zoom=minf(36,zoom+1)
	if event is InputEventKey and event.pressed and not event.echo:
		match event.keycode:
			KEY_F2:
				show_ui=not show_ui
				for p in panels:p.visible=show_ui
				tick(0)
			KEY_E:talk()
			KEY_M:map()
			KEY_R:g.lodge.open("Chronicle")
			KEY_ESCAPE:g.lodge.home("")
			KEY_I:g.lodge.open("Pack")
			KEY_C:g.lodge.open("Skills")
			KEY_P:g.lodge.open("Party")
			KEY_Q:g.lodge.open("Quests")

func tend_pen(dt:float):
	for pet in pets:
		if pet.at==pet.goal:
			pet.wait-=dt
			if pet.wait<=0.:
				pet.goal=Vector2(randf_range(16.8,17.99),randf_range(-8.41,-6.97))
				pet.wait=randf_range(1.,4.)
		var toward:Vector2=pet.goal-pet.at
		pet.at=pet.at.move_toward(pet.goal,dt*1.23)
		pet.body.animate(dt,pet.at,toward)
