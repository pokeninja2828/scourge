extends RefCounted
# This stage never enters an expedition. Its actor positions and supplies live only here.
const Form=preload("res://scripts/form.gd")
const ORIGIN:=Vector2(100,100)
const TARGET:=Vector2(100,100)
const GATE:=Vector2(105,100)
const LESSONS=[
	["Read your bars","Red is health. At zero you die. Blue mana fuels spells and charged arrows. Green stamina powers sprinting, rolls and bow shots. A flash warns you when you’re short. Try a loaned life potion now.","Press 1   /   Heal"],
	["Your six quick slots","1 restores health, 2 restores mana, 3 restores stamina. 4 throws smoke to stun foes, 5 attempts domination, 6 eats food for health. A timer shows when supplies are ready again. Try a smoke bomb.","Press 4   /   Smoke"],
	["What you carry","Press I to inspect your kit. Weapons follow your class. Your helm, chest and legs reduce damage. The three style slots change your headwear, back and waist. Check the green and red changes before equipping a find.","Press I   /   Inspect kit"],
	["Five accessory slots","Each active companion takes one of your five accessory slots. Equip rings or rare accessories in the rest. Cosmetics have separate slots. You can take two creatures with you. P opens party orders. The farm keeps the others safe.","Continue   •   E"],
	["The price of a run","XP raises your level this life. Skill points survive regular deaths. Gold buys supplies, forging and town repairs. The minimap tracks exploration. Press M on real floors for the full map and perk bar.","Continue   •   E"],
	["Meet Pip","Follow me east with D or WASD. Hold Shift to sprint. Space rolls through trouble on a real floor. See the practice creature? Walk up until you’re within striking distance.","Walk east"],
	["Leave it standing","Click to attack. In a dungeon, aim with the mouse, hold for a stronger attack, or press T to lock on. This practice strike stops at 1 HP. Later, unlock Mercy Hit and right-click to do the same.","Click   /   Strike"],
	["Domination","Now press 5. This training ring always succeeds. In the wild, low health, frost and stun improve the odds. Look at the target panel before spending a ring. A failed attempt destroys it too.","Press 5   /   Bind"],
	["The way home","That blue diamond means Pip is on our side. Eliminate or bind every enemy for perk credit at the gold stairs. If a hunter escapes, you get a partial clear instead. Follow me east to the mint crystal.","Walk east"],
	["Extraction","Stairs go deeper. An active camp or defeated guardian offers a crystal home. Weapon crystals are different. The smith sockets those for elemental effects. Press E here and confirm your return.","Observe crystal   •   E"],
	["The crystal answers","The crystal glows with otherworldly light. Pip will stay here with me. Your training supplies stay here too.","Return to Stonehaven   •   E"]]
var g
var lesson:=0
var d:={"items":[1,1,1,1,1,1]}
var drink:=0.
var at:=ORIGIN+Vector2(-5,0)
var escort:=ORIGIN+Vector2(-3.8,-.65)
var pip_at:=TARGET
var pip
var marker:Label3D
var crystal
var kit:Control
var belt
var bars:=[]
var time:=0.
var upper
var smoke:=0.
var cloud:MeshInstance3D
var cooldown:=0.
var joined:=false

func build(game,c):
	g=game
	g.audio.scene(1)
	g.haven.view=at+Vector2(2,1.15)
	g.camera.size=11.4
	g.player.position=g.xyz(at)
	c.guide.position=g.xyz(escort)
	var k:=Form.new()
	for x in range(-8,9):
		for z in range(-3,4):
			k.box(x,-.13,z,.986,.25,.986,["353146","423d56","39384f","494458"][absi(7*x+z*11+x*z)%4])
			if abs(z)==3 or abs(x)==8:
				k.box(x,.35,z,.99,.7,1.,"29253a")
				k.box(x,.73,z,.985,.13,.98,"6e6273")
				if z==-3 and x%3==0:
					k.spindle(x,z,[[.79,.44],[1.13,.35],[2.3,.31],[2.54,.44]],"55495b",8)
					k.spindle(x,z,[[2.53,.33],[2.72,.29],[3.31,.01]],"ffad56",6)
					g.lantern(Vector2i(100+x,97),Color("ffb567"))
			elif abs(z)==2:
				k.box(x,.008,z,.81,.017,.034,"b98e58")
			elif z==0 and x in [-3,-2,2,3]:
				for s in [-1,1]:k.box(x,.015,s*.14,.06,.023,.39,"ffcb77",0,-s*.6)
	for x in [-5,0,5]:
		for j in 24:
			var a:=j*TAU/24
			k.box(x+cos(a),.017,sin(a),.127,.027,.133,"55e8ce" if x==5 else "bb8b55")
	k.spindle(5,0,[[0,.68],[.25,.54],[.38,.32],[.98,.21],[1.11,.41]],"877382")
	k.finish(g.dungeon,"drill19",g.xyz(ORIGIN))
	var fog:=Form.new()
	for j in 9:
		var a:=TAU*j/9
		fog.oval(Vector3(.8*cos(a),.33*sin(3*a),.8*sin(a)),Vector3(.5,.39,.46),"a6a5bc")
	cloud=fog.finish(g.dungeon,"mist19",g.xyz(at))
	cloud.hide()
	var gem:=Form.new()
	gem.spindle(0,0,[[-.72,.01],[.16,.46],[.78,.01]],"5bffe4",6)
	gem.spindle(0,0,[[-.13,.44],[.04,.49]],"fcdb84",6)
	crystal=gem.finish(g.dungeon,"drill-gem19",g.xyz(GATE,1.91))
	g.Art.halo(g.dungeon,g.xyz(GATE,1.95),3.4,g.MINT)
	g.lantern(Vector2i(GATE),g.MINT)
	pip=g.Beast.new()
	g.dungeon.add_child(pip)
	pip.build({"kind":11,"seed":323,"stage":0,"path":-1})
	pip.scale=Vector3.ONE*.89
	marker=g.tag(pip,g.GOLD)
	marker.position.y=2.23
	marker.text="Pip   /   30 HP"
	upper=g.panel(Vector2(21,20),256)
	g.label(upper,"PRACTICE   /   Loaned kit",16,g.GOLD)
	for j in 3:
		g.label(upper,["Health","Mana","Stamina"][j],14)
		var bar=g.meter(upper,[Color("d65854"),Color("748eed"),Color("69c6ad")][j],100)
		bar.value=[42,75,100][j]
		bars.append(bar)
	belt=preload("res://scripts/hotbar.gd").new()
	belt.game=self
	g.ui.add_child(belt)
	belt.mouse_filter=Control.MOUSE_FILTER_IGNORE
	belt.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	belt.offset_left=-333
	belt.offset_right=333
	belt.offset_top=-292
	belt.offset_bottom=-238
	kit=g.panel(Vector2(968,20),290).get_parent()
	var col=kit.get_child(0)
	g.label(col,"PACK   /   Your equipment",16,g.GOLD)
	for i in [0,1,2,3,5,6,7]:
		var it:Dictionary=g.record.equipped(i)
		g.label(col,g.R.SLOTS[i]+"   •   "+(it.name if it else "Empty"),15)
	g.label(col,"Accessory slots   •   %d / 5"%g.record.ring_count(),15,g.MINT)
	g.label(col,"Pack   •   %d / %d   •   %d G"%[g.record.used(),g.record.capacity(),g.d.cash],15)
	kit.hide()
	set_lesson(0)
	tick(0.)

func set_lesson(n:int):
	lesson=n
	var c=g.haven.courier
	c.header.text="CORIN    /    Practice hall    •    "+LESSONS[n][0]
	c.copy.text=LESSONS[n][1]
	c.next_button.text=LESSONS[n][2]
	c.next_button.disabled=n in [5,8]
	if n==10:
		c.copy.text+=" I’ll see you by the board." if g.d.get("courier_complete",false) else " You earned five real domination rings. They’ll be in your Pack."
	kit.visible=n==3
	belt.queue_redraw()

func finished()->bool:
	return lesson==10 and joined and at.distance_to(GATE)<1.62

func input(event):
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode==KEY_1 and lesson==0:advance()
		elif event.keycode==KEY_4 and lesson==1:advance()
		elif event.keycode==KEY_I and lesson==2:advance()
		elif event.keycode==KEY_5 and lesson==7:advance()
	elif event is InputEventMouseButton and event.button_index==MOUSE_BUTTON_LEFT and event.pressed and lesson==6:advance()

func advance():
	match lesson:
		0:
			bars[0].value=87
			d.items[0]=0
			g.player.drink=.62
			drink=1.2
		1:
			d.items[3]=0
			smoke=1.
			drink=1.2
			g.audio.cue("tumble")
		5,8:return
		6:
			g.player.strike(false,0)
			g.player.attack=g.player.duration
			g.audio.swing(g.Figure.Kit.ITEMS.find(g.player.style),false,0,g.d)
			cooldown=.38
			marker.text="Pip   /   1 HP"
			pip.modulate=Color(1.9,.62,.55)
		7:
			d.items[4]=0
			marker.text="◆   Pip"
			marker.modulate=Color("69c6ff")
			joined=true
			g.audio.cue("gain")
		10:
			g.haven.courier.complete()
			return
	set_lesson(lesson+1)

func tick(dt:float):
	time+=dt
	if smoke>0:
		smoke=maxf(0.,smoke-dt)
		cloud.visible=smoke>0
		cloud.scale=Vector3.ONE*(1.72-smoke)
		cloud.position.y=1.6-smoke
		cloud.transparency=1.-smoke*.76
	var c=g.haven.courier
	var prev:=at
	var old:=escort
	if lesson in [5,8]:
		var goal:=TARGET if lesson==5 else GATE
		var dir:Vector2=g.move_input().rotated(g.yaw)
		var sprint:bool=Input.is_key_pressed(KEY_SHIFT) and bars[2].value>1 and dir!=Vector2.ZERO
		bars[2].value+=dt*(-18. if sprint else 5.)
		at=(at+dir*dt*(4.72 if sprint else 3.17)).clamp(Vector2(92.8,97.85),Vector2(goal.x-.76,102.15))
		if at.distance_to(goal)<1.62:set_lesson(lesson+1)
		g.audio.walk(prev.distance_to(at),1)
	if lesson>=5:
		var waypoint:=TARGET if lesson<8 else GATE
		escort=escort.move_toward(Vector2(minf(at.x+1.84,waypoint.x-.45),98.54),dt*3.9)
	var motion:Vector2=(at-prev)/maxf(dt,.001)
	g.player.position=g.xyz(at)
	g.player.animate(dt,motion,motion if motion.length()>.01 else Vector2(1,.31))
	c.guide.position=g.xyz(escort)
	c.guide.animate(dt,(escort-old)/maxf(dt,.001),at-escort)
	if joined:pip_at=pip_at.move_toward(at+Vector2(-1.2,.57),dt*4.3)
	pip.animate(dt,pip_at,at-pip_at)
	cooldown=maxf(0.,cooldown-dt)
	if cooldown==0:pip.modulate=Color.WHITE
	crystal.rotation.y+=dt*1.46
	crystal.position.y=1.91+.1*sin(time*3)
	if drink>0:
		drink=maxf(0.,drink-dt)
		belt.queue_redraw()
	var dest:=at+Vector2(1.4,1.52)
	g.haven.view=g.haven.view.lerp(dest,1.-exp(-dt*9.))
	g.camera.position=g.xyz(g.haven.view)+Vector3(0,12,14)
	g.camera.look_at(g.xyz(g.haven.view))
