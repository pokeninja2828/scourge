extends RefCounted
const Form=preload("res://scripts/form.gd")
const POSTS=[Vector2(-3,-2.25),Vector2(3,-2.25),Vector2(-3,2.05),Vector2(3,2.05),Vector2(0,4)]
const ROLE=["Blacksmith","Merchant","Storage","Healer","Guard"]
const PEOPLE=["Darra","Silas","Nim","Vera","Olan"]
const TALK=["Hold it near the coals. I can still see an edge in there.","I brought what I could carry. The way back was worse.","That chest opens in Stonehaven too. Leave something for tomorrow.","Sit down. Keep watch while I tend your wounds.","The mint stones mark our boundary. When monsters breach the line, we run for the stairs."]
const TARGET=["Forge","Trade","Storage","",""]

static func furnish(g):
	var center:=Vector2(15,15)
	for side in [-1,1]:
		for i in range(-9,10):
			for axis in [Vector2(i*.5,side*4.5),Vector2(side*4.5,i*.5)]:
				g.block(g.xyz(center+axis,.035),Vector3.ONE*(.15 if i%3==0 else .072),g.MINT,true)
	for i in POSTS.size():
		var at:Vector2=center+POSTS[i]
		var role:int=[0,3,7,6,4][i]
		var f=g.make_figure(at,g.haven.resident(role),role)
		f.scale=Vector3.ONE*.86
		var label=g.tag(f.label_anchor,g.GOLD)
		label.text=ROLE[i]
		label.position.y=.56
		label.font_size=36
		label.render_priority=8
		label.no_depth_test=true
		g.staff.append({"pos":at,"actor":f,"index":i})
		if i==4:continue
		var fixture:=Form.new()
		var accent:String=["ad4832","317b7a","475682","436c54"][i]
		fixture.box(0,.025,0,2.79,.036,2.37,accent)
		for s in [-1,1]:
			fixture.box(s*1.23,.05,0,.06,.02,2.32,"ffca72")
			fixture.box(s*1.18,1.04,-.79,.1,2.1,.11,"804933")
			fixture.box(s*1.18,1.59,-.63,.19,.32,.19,"ffc457")
		if i<2:
			for n in 9:
				var x:float=(n-4)*.33
				var fabric:String=accent if n%2==0 else "efd29d"
				fixture.box(x,2.18,-.85,.34,.09,1.19,fabric,0,.16)
				fixture.box(x,1.98,-.27,.34,.29,.08,fabric)
		match i:
			0:
				fixture.box(-.82,.29,.33,.69,.57,.68,"432d3b")
				fixture.box(-.82,.61,.33,.66,.1,.64,"ff6819")
				for j in 4:fixture.oval(Vector3(-.99+.12*j,.71,.36),Vector3(.09,.18,.13),"ffd65e")
				fixture.box(.76,.26,.36,.36,.52,.47,"513f48")
				fixture.box(.76,.55,.36,.82,.22,.52,"a1b6cf")
			1:
				fixture.box(0,.34,.71,2.16,.67,.51,"875333")
				for j in 6:
					var x:float=j*.32-.8
					fixture.oval(Vector3(x,.82,.71),Vector3(.13,.16,.13),["ff617a","779dee","71edbe"][j%3])
					fixture.box(x,.99,.71,.08,.13,.08,"ffcf88")
			2:
				for s in [-1,1]:
					fixture.box(s*.82,.36,.22,.75,.66,.74,"74412b")
					fixture.box(s*.82,.58,.22,.78,.09,.76,"eeac50")
					fixture.box(s*.82,.49,.61,.16,.22,.06,"ffd465")
			3:
				fixture.box(.85,.27,.07,.74,.31,1.78,"e5ceae")
				fixture.box(.85,.45,.35,.76,.09,.99,accent)
				fixture.box(-.95,1.25,-.75,.91,.97,.09,"f5e8cd")
				for j in 2:fixture.box(-.95,1.25,-.66,.64 if j else .19,.19 if j else .64,.045,"c23948")
		fixture.finish(g.dungeon,"",g.xyz(at))
		g.lantern(Vector2i(at.round()),Color("ff934c") if not i else Color("ffcb85"))

static func talk(g,post:Dictionary):
	var i:int=post.index
	g.camp_open=true
	g.lodge.tab="Camp"
	var box=g.lodge.frame("Expedition camp")
	var speech=g.lodge.speaker_row(box,g.lodge.Speaker.CAMP+i,PEOPLE[i]+"   •   "+ROLE[i],154)
	var options=[TALK[i]]+g.Conversation.CAMP[i]
	if i==4:options.insert(1,g.Conversation.WATCH[g.region])
	var line=g.lodge.text(speech,g.Conversation.next_line(g.d,"camp"+str(i),options),18)
	line.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	if TARGET[i]:g.lodge.btn(box,"Open "+TARGET[i],g.lodge.open.bind(TARGET[i]),true)
	if i==3:
		if not g.shrine_used.has(9):g.lodge.btn(box,"Restore health, mana and stamina",g.camp_heal,true)
		else:g.lodge.text(speech,"I used my last dressing. Take care out there.")
	if i==4:g.lodge.btn(box,"Train skills",g.lodge.open.bind("Skills"),true)
	g.lodge.btn(box,"Back to camp",g.lodge.close)
