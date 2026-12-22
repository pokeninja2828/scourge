extends RefCounted
const R = preload("res://scripts/record.gd")
const Art = preload("res://scripts/art.gd")
const GOLD = Color("efc388")
const MINT = Color("83e1ce")
const PALE = Color("dbd9df")
const MUTED = Color("acaec4")
const RED = Color("ff927e")
var g
var r
var d: Dictionary
var overlay: Control
var stack: VBoxContainer
var status: Label
var scroll: ScrollContainer
var tab := ""
var field: LineEdit
var job := 0
var kind := 0
var hard := false
var voice_draft:={"voice":0,"pitch":0}
var draft := "Wanderer"
var choice := 0
var scroll_y := 0
var selected := -1
const Wardrobe=preload("res://scripts/wardrobe.gd")
var wardrobe:=Wardrobe.new()
const Speaker=preload("res://scripts/speaker.gd")
const Portrait=preload("res://scripts/portrait.gd")
var torso:=0
var legs:=0
var head:=0
var turn:=0.
var cut:=0
var hair:=0
var tone:=0
var outfitting:=-1
var help_text := ""
const TABS = ["Pack","Skills","Party","Quests","Forge","Storage","Trade","Farm","Town Hall","Chronicle"]
const SUPPLY = ["Health","Mana","Stamina","Smoke bomb","Domination","Food"]
const MATERIAL = ["wood","ore","herbs","parts"]

func attach(game):
	g=game
	r=g.record
	d=r.d

func text(p: Node, words: String, size:=16, color:=PALE) -> Label:
	return g.label(p,words,size,color)

func row(p: Node) -> HBoxContainer:
	var line := HBoxContainer.new()
	line.add_theme_constant_override("separation",8)
	p.add_child(line)
	return line

func gap(p: Node):
	var space := Control.new()
	space.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	p.add_child(space)

func icon(p: Node, texture: Texture2D, size: int):
	var img := TextureRect.new()
	img.texture=texture
	img.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	img.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	img.custom_minimum_size=Vector2(size,size)
	img.mouse_filter=Control.MOUSE_FILTER_IGNORE
	p.add_child(img)
	return img

func btn(p: Node, title: String, fn: Callable, highlight:=false, wide:=false, height:=37) -> Button:
	var b := Button.new()
	b.text=title
	b.custom_minimum_size.y=height
	b.focus_mode=Control.FOCUS_NONE
	if wide:b.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	b.add_theme_font_size_override("font_size",15)
	b.add_theme_color_override("font_color",Color("211921") if highlight else PALE)
	b.add_theme_color_override("font_hover_color",Color.WHITE)
	for state in ["normal","hover","pressed"]:
		var box := StyleBoxFlat.new()
		box.bg_color = (Color("edc083") if highlight else Color("232536")) if state=="normal" else Color("574134")
		box.border_color = GOLD if state!="normal" or highlight else Color("474354")
		box.set_border_width_all(1)
		box.set_content_margin_all(7)
		box.set_corner_radius_all(3)
		b.add_theme_stylebox_override(state,box)
	if fn.is_valid():b.pressed.connect(fn)
	p.add_child(b)
	return b

func backdrop(show_title:bool):
	var art := TextureRect.new()
	art.mouse_filter=Control.MOUSE_FILTER_IGNORE
	art.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	art.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_COVERED
	g.ui.add_child(art)
	art.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	art.texture=preload("res://art/ashgate.webp")
	if not show_title:art.modulate=Color("777784")

func region_badge(parent:Control,region:int,pixels:int):
	var badge:=TextureRect.new()
	badge.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	badge.custom_minimum_size=Vector2.ONE*pixels
	badge.mouse_filter=Control.MOUSE_FILTER_IGNORE
	parent.add_child(badge)
	var studio=Wardrobe.studio(badge,Vector2i(pixels,pixels),Vector3.UP,2.86,false)
	var base:=Node3D.new()
	studio.add_child(base)
	preload("res://scripts/traces.gd").border(base,Vector3.ZERO,region,0,1.)
	badge.texture=studio.get_texture()

func page(show_title:=false):
	g.active=false
	g.clear_scene()
	backdrop(show_title)
	tab=""

func profiles(play_theme:=true):
	g.apply_art(false)
	wardrobe.selected=""
	wardrobe.page=0
	wardrobe.category=0
	g.save_path=""
	if play_theme:g.audio.scene(0)
	page(true)
	var menu = g.panel(Vector2(54,66),490)
	text(menu,"S T O N E H A V E N     /     THE LAST REFUGE",13,GOLD)
	var title:=row(menu)
	text(title,"SCORGE",58)
	gap(title)
	text(title,"v"+g.build_version,20,MINT).size_flags_vertical=Control.SIZE_SHRINK_CENTER
	text(menu,"Choose a character",21)
	for i in 3:
		var save := R.new()
		if save.load_slot(g.path_for(i)):
			var entry = row(menu)
			Wardrobe.preview(entry,save.d,70,70,-.28,false)
			var portrait:=Button.new()
			portrait.flat=true
			entry.get_child(-1).add_child(portrait)
			portrait.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
			portrait.pressed.connect(slot_actions.bind(i))
			var state := "Memorial" if save.d.dead else ("Resume" if save.d.snapshot else "Stonehaven")
			btn(entry,"%s   /   %s   •   Lv %d\n%s   ·   %s"%[save.d.name,R.CLASSES[save.d.job],save.d.level,state,"Hardcore" if save.d.hard else "Regular"],slot_actions.bind(i),false,true,69)
		elif i==0 and g.legacy():
			btn(menu,"Import 0.2 warrior   /   Create a copy",g.select_slot.bind(i),false,true,62)
		else:
			btn(menu,"+    New character    /    Slot %d"%(i+1),create.bind(i),false,true,62)
	text(menu,"F4    •    Auto   /   Daylight   /   Candlelight",14,MUTED)
	btn(menu,"Field guide",guide)

func slot_signature(path:String)->Array:
	var stamps:=[]
	for suffix in ["",".bak",".tmp"]:
		stamps.append(FileAccess.get_sha256(path+suffix) if FileAccess.file_exists(path+suffix) else "-")
	return stamps

func slot_actions(index:int,confirm:=false):
	var save:=R.new()
	var path:String=g.path_for(index)
	if not save.load_slot(path):
		profiles()
		return
	page(true)
	var menu=g.panel(Vector2(54,90),490)
	text(menu,"STONEHAVEN    /    SLOT %d"%(index+1),15,GOLD)
	text(menu,save.d.name,32)
	text(menu,"%s    •    Lv %d    •    %s"%[R.CLASSES[save.d.job],save.d.level,"Hardcore" if save.d.hard else "Regular"],18,MINT)
	if confirm:
		text(menu,"Are you sure?",26,RED)
		text(menu,"Permanently delete this character, their gear, companions and world? This cannot be undone.",18)
		btn(menu,"Cancel",slot_actions.bind(index))
		btn(menu,"Delete permanently",erase_slot.bind(index,slot_signature(path)))
	else:
		Wardrobe.preview(menu,save.d,150,160,-.28,false)
		btn(menu,"View memorial" if save.d.dead else "Load",g.select_slot.bind(index))
		btn(menu,"Delete",slot_actions.bind(index,true))
		btn(menu,"Back",profiles)

func erase_slot(index:int,expected:Array):
	if index not in range(3):return
	var path:String=g.path_for(index)
	var ok:=slot_signature(path)==expected
	if ok:
		# Prevent automatic imports of older versions after an intentional deletion.
		var marker:=FileAccess.open(path+".archived",FileAccess.WRITE)
		ok=marker!=null
		if ok:
			marker.store_line("deleted")
			marker.close()
	for suffix in [".tmp",".bak",""]:
		if ok and FileAccess.file_exists(path+suffix):
			ok=DirAccess.remove_absolute(path+suffix)==OK
	profiles()
	if not ok:
		var box=g.panel(Vector2(562,90),405)
		text(box,"Deletion stopped. The save changed or could not be removed.",18,RED)

func voice_controls(box:Control,settings:Dictionary,save:bool):
	var group:=row(box)
	text(group,"Voice",16,GOLD)
	var choice:=OptionButton.new()
	choice.add_item("Male")
	choice.add_item("Female")
	choice.select(settings.get("voice",0))
	group.add_child(choice)
	var value:=text(group,"Pitch %+d"%settings.get("pitch",0),15,MUTED)
	value.custom_minimum_size.x=75
	var slider:=HSlider.new()
	slider.min_value=-6
	slider.max_value=6
	slider.step=1
	slider.value=settings.get("pitch",0)
	slider.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	slider.custom_minimum_size=Vector2(124,36)
	slider.tooltip_text="Voice pitch in semitones"
	group.add_child(slider)
	var preview:=func():
		g.audio.voice(settings,0)
		if save:g.checkpoint()
	choice.item_selected.connect(func(i):settings.voice=i;preview.call())
	slider.drag_started.connect(func():slider.set_meta("dragging",true))
	slider.value_changed.connect(func(v):
		settings.pitch=int(v)
		value.text="Pitch %+d"%int(v)
		if not slider.get_meta("dragging",false):preview.call())
	slider.drag_ended.connect(func(changed):
		slider.set_meta("dragging",false)
		if changed:preview.call())
	btn(group,"Preview",preview,false,false,36)

func create(index: int):
	if is_instance_valid(field):draft=field.text
	page()
	var box = g.panel(Vector2(55,42),550)
	text(box,"CREATE A CHARACTER    /    %02d"%(index+1),14,GOLD)
	var card := row(box)
	var sample:=R.new()
	sample.fresh("Preview",job,kind,hard)
	sample.d.merge({"cut":cut,"hair":hair,"tone":tone,"torso":torso,"legs":legs,"head":head},true)
	var dressing=g.panel(Vector2(648,42),436)
	text(dressing,"APPEARANCE",15,GOLD)
	var stage:=row(dressing)
	gap(stage)
	var model=Wardrobe.preview(stage,sample.d,284,250,-.34+turn)
	gap(stage)
	var rotation:=row(dressing)
	btn(rotation,"‹   Rotate",func():turn-=PI/4;model.rotation.y=turn-.34,false,true,32)
	btn(rotation,"Rotate   ›",func():turn+=PI/4;model.rotation.y=turn-.34,false,true,32)
	for i in Portrait.FEATURES.size():
		var line:=row(dressing)
		text(line,Portrait.LABELS[i],16,MUTED).custom_minimum_size.x=88
		btn(line," ‹ ",cycle.bind(index,i,-1),false,false,35)
		btn(line,Portrait.OPTIONS[i][get(Portrait.FEATURES[i])],cycle.bind(index,i),false,true,35)
		btn(line," › ",cycle.bind(index,i),false,false,35)
	var col := VBoxContainer.new()
	col.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	card.add_child(col)
	text(col,R.CLASSES[job],32)
	text(col,["Close combat  •  Cleaving sword","Ranged  •  Piercing arrows","Magic  •  Explosive spells"][job],15,MINT)
	field=LineEdit.new()
	field.max_length=18
	field.text=draft
	field.placeholder_text="Character name"
	field.custom_minimum_size.y=42
	col.add_child(field)
	for group in 3:
		text(box,["Class","Species","Mode"][group],16,GOLD)
		var options := row(box)
		var names: Array = [R.CLASSES,R.PEOPLE,["Regular","Hardcore"]][group]
		for i in names.size():
			btn(options,names[i],set_option.bind(index,group,i),[job,kind,int(hard)][group]==i,true,42)
		if group==1:text(box,["Balanced, with more stamina","High health and physical strength","Larger mana pool and fast casting"][kind],15,MUTED)
	text(box,"One life. Death leaves a memorial." if hard else "Skills, town and bank survive death.",15,RED if hard else MINT)
	voice_controls(box,voice_draft,false)
	var actions := row(box)
	btn(actions,"Back",profiles,false,true)
	btn(actions,"Enter Stonehaven",begin.bind(index),true,true,48)

func cycle(index:int,key:int,step:=1):
	var prop:String=Portrait.FEATURES[key]
	set(prop,posmod(int(get(prop))+step,Portrait.OPTIONS[key].size()))
	create(index)

func set_option(index: int,group: int,value: int):
	if group==0:job=value
	if group==1:
		kind=value
		tone=0
		hair=kind
		cut=kind
	if group==2:hard=value==1
	create(index)

func begin(index: int):
	g.slot=index
	g.save_path=g.path_for(index)
	r.fresh(field.text.strip_edges() if field.text.strip_edges() else "Wanderer",job,kind,hard)
	d=r.d
	d.merge(voice_draft,true)
	d.merge({"cut":cut,"hair":hair,"tone":tone,"torso":torso,"legs":legs,"head":head},true)
	g.sync_in()
	g.haven.slot=-1
	g.town()
	g.haven.courier.start()

func home(message: String):
	if g.active or d.snapshot:return
	page()
	d=r.d
	var menu = g.panel(Vector2(44,34),492)
	text(menu,"S T O N E H A V E N     /     THE LAST REFUGE",13,GOLD)
	var top := row(menu)
	Wardrobe.preview(top,d,84,84,-.28)
	var stat := VBoxContainer.new()
	top.add_child(stat)
	text(stat,d.name+"   /   Lv "+str(d.level),24)
	text(stat,R.PEOPLE[d.kind]+" "+R.CLASSES[d.job]+("   •   HARDCORE" if d.hard else ""),15,GOLD)
	text(stat,"%d carried   •   %d banked   •   %d skill points"%[d.cash,d.bank,d.points],15,MINT)
	text(menu,"Where will you descend?",22)
	for i in 5:
		var entry := row(menu)
		region_badge(entry,i,47)
		var owner_data:Dictionary=r.ruler(i)
		var owner: String = "   /   "+owner_data.name if owner_data else ""
		btn(entry,"%s   ·   Floor %d%s"%[g.REGIONS[i],d.depths[i],owner],g.enter.bind(i),false,true,46)
	var line := row(menu)
	for name in ["Pack","Skills","Party","Quests"]:
		btn(line,name,open.bind(name),false,true)
	line=row(menu)
	btn(line,"Town services",open.bind("Town Hall"),true,true)
	btn(line,"Field guide",guide,false,true)
	btn(line,"Characters",profiles,false,true)
	btn(menu,"Walk through Stonehaven",g.town,true,true)

func guide():
	page()
	var col = g.panel(Vector2(50,45),630)
	text(col,"Field guide",37,GOLD)
	for info in [
		"An unknown sorcerer fused five worlds. Stonehaven endures.",
		"WASD moves. Shift sprints. Space rolls. T locks on.",
		"Aim at the ground. Click to strike, hold and release to charge.",
		"Edge to rotate. Scroll to zoom. Tap Space to break grips.",
		"1 Health   2 Mana   3 Stamina   4 Smoke   5 Bind   6 Food",
		"Weaken enemies, then press 5 nearby. Each attempt costs a ring.",
		"M Map   I Pack   C Skills   P Party   Q Quests   Esc Pause",
		"Gold stairs descend. Clear all foes to build your perk meter.",
		"E extracts at crystals. H consumes a rare Homeward Bone.",
		"Every tenth floor has a guardian. Defeat or bind it to leave.",
		"Learn Mercy Hit (right click) and Wayfinder (G) in Skills.",
		"Death resets all depths. A hunter may steal your weapon.",
		"Esc → Save & quit resumes at the entrance. Combat costs 5% HP."
	]:
		text(col,info,16)
	btn(col,"Return",profiles if not d or d.dead or not g.save_path else g.town,true)

func close():
	if is_instance_valid(overlay):
		g.ui.remove_child(overlay)
		overlay.queue_free()
	overlay=null
	wardrobe.icons.clear()
	tab=""
	g.frozen=false
	g.holding=false
	g.camp_open=false
	if g.active:
		g.refresh()
	else:
		g.town()

func frame(heading: String, allow_exit:=true):
	if is_instance_valid(overlay):
		g.ui.remove_child(overlay)
		overlay.queue_free()
	g.frozen=true
	if g.active and is_instance_valid(g.note):g.note.text=""
	g.holding=false
	g.quick_draw=false
	g.charge=0.
	g.queued=-1
	g.roll_buffer=0.
	overlay=ColorRect.new()
	overlay.color=Color("060711c5")
	g.ui.add_child(overlay)
	overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var center := CenterContainer.new()
	overlay.add_child(center)
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var inner = g.panel(Vector2.ZERO,1060 if heading=="Pack" else 920)
	inner.get_parent().reparent(center,false)
	var top := row(inner)
	text(top,heading,27,GOLD)
	gap(top)
	text(top,"%d gold   /   %d banked"%[d.cash,d.bank],15)
	if allow_exit:btn(top,"Close   ×",close)
	return inner

func speaker_row(box:Control,id:int,who:String,pixels:=154)->VBoxContainer:
	var strip:=row(box)
	strip.add_theme_constant_override("separation",16)
	Speaker.mount(strip,id,pixels)
	var lines:=VBoxContainer.new()
	lines.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	lines.size_flags_vertical=Control.SIZE_SHRINK_CENTER
	lines.add_theme_constant_override("separation",8)
	strip.add_child(lines)
	text(lines,who,20,GOLD)
	return lines

func open(which: String, message:="", keep:=false, speaker:=-1):
	if g.active:
		if which in ["Town Hall","Chronicle","Farm"]:return
		if which in ["Storage","Trade","Forge"] and not (g.camp_open and (g.protected(g.pos) or g.at_crystal())):return
	var previous := scroll.scroll_vertical if keep and is_instance_valid(scroll) and tab==which else 0
	tab=which
	var inner = frame(which)
	var tabs := row(inner)
	for t in TABS:
		if g.active and t in ["Farm","Town Hall","Chronicle"]:continue
		if g.active and (not g.camp_open or g.camp_alarm) and t in ["Forge","Storage","Trade"]:continue
		btn(tabs,t,open.bind(t),t==which,true)
	if speaker>=0:
		var speech:=speaker_row(inner,speaker,g.haven.NAMES[speaker]+"   •   "+g.haven.PLACES[speaker],106)
		status=text(speech,message,17)
		status.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	else:
		status=text(inner,message if message else "%s   /   %s   •   Lv %d   •   %d skill points   •   %d / %d slots"%[d.name,R.CLASSES[d.job],d.level,d.points,r.used(),r.capacity()],15,MINT)
	scroll=ScrollContainer.new()
	scroll.custom_minimum_size=Vector2(1015,432) if which=="Pack" else Vector2(875,340 if speaker>=0 else 405)
	inner.add_child(scroll)
	stack=VBoxContainer.new()
	stack.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	stack.add_theme_constant_override("separation",7)
	scroll.add_child(stack)
	match which:
		"Pack":wardrobe.draw(self)
		"Craft":recipes()
		"Skills":skills()
		"Party","Farm":party(which=="Farm")
		"Quests":quests()
		"Storage":storage()
		"Town Hall":buildings()
		"Forge":smith()
		"Trade":trade()
		"Chronicle":chronicle()
	scroll.set_deferred("scroll_vertical",previous)
	var foot := row(inner)
	if g.camp_open and g.post_nearby():btn(foot,"Back to conversation",g.interact,true,true,43)
	btn(foot,"Return to expedition" if g.active else "Return to town",close,false,true,43)

func refresh(message := ""):
	if not g.active and d.town.has("Bank"):
		d.bank+=d.cash
		d.cash=0
	g.sync_in()
	g.checkpoint()
	open(tab,message,true)

func section(title: String):
	text(stack,title,19,GOLD)

func entry(title: String, desc := "") -> HBoxContainer:
	var line := row(stack)
	var area := VBoxContainer.new()
	area.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	line.add_child(area)
	text(area,title,16)
	if desc:text(area,desc,13,MUTED)
	return line

func info(it: Dictionary) -> String:
	if it.name in R.RELICS:return "Rare accessory   •   "+R.RELICS[it.name]+" One per type."
	if it.slot>=5:return R.SLOTS[it.slot]+"   •   Cosmetic only"
	var desc: String = R.CLASSES[it.job] if it.slot==0 else R.SLOTS[it.slot]
	desc+="   •   %d power   •   F%d"%[r.value(it),it.depth]
	if it.traits:desc+="   •   "+", ".join(it.traits)
	if it.get("taken_from",""):desc+="   •   Won from "+it.taken_from
	if it.unique:desc+="   •   Undying +%d HP"%(it.unique*8)
	return desc

func recipes():
	section("Supplies   /   "+resources())
	for k in 6:
		var line := entry("%s  × %d"%[SUPPLY[k],d.items[k]])
		if k!=4:btn(line,"Craft   •   3 G + 1 "+("parts" if k==3 else "herb")+"   /   %d%%"%min(100,65+8*r.skill("Alchemy")),craft.bind(k))
	btn(stack,"Back to pack",open.bind("Pack"))

func sort_gear():
	d.bag.sort_custom(func(a,b):return a.slot<b.slot if a.slot!=b.slot else r.value(a)>r.value(b))
	refresh()

func resources() -> String:
	return "%d wood   %d ore   %d herbs   %d parts"%d.mats

func lock(it):
	it.locked=not it.locked
	refresh()

func swap(it,wear: bool):
	if wear:
		if it.slot==0 and it.job!=d.job:return refresh("This requires a "+R.CLASSES[it.job]+".")
		if it.name in R.RELICS and r.wears(it.name):return refresh("Already equipped.")
		if it.slot==4 and r.ring_count()>=5:return refresh("Free an accessory slot first.")
		d.bag.erase(it)
		var old: Dictionary = r.equipped(it.slot)
		if old and it.slot!=4:
			d.gear.erase(old)
			d.bag.append(old)
		d.gear.append(it)
	else:
		if r.used()>=r.capacity():return refresh("Pack full.")
		d.gear.erase(it)
		d.bag.append(it)
	refresh()

func craft(k):
	var m := 3 if k==3 else 2
	if r.used()>=r.capacity() and d.items[k]%6==0:return refresh("Pack full.")
	if d.mats[m]<1 or not r.pay(3):return refresh("You lack ingredients or gold.")
	d.mats[m]-=1
	if randf()<.65+.08*r.skill("Alchemy"):
		d.items[k]+=1
		refresh("Crafted "+SUPPLY[k]+".")
	else:refresh("Crafting failed. Materials and gold spent.")

func reset_blessing(key):
	var price:int=10+d.total*2+15*d.get("resets",0)
	if not r.pay(price):return refresh("Not enough gold.")
	d.resets=d.get("resets",0)+1
	var ranks:int=d.perks[key]
	d.perks.erase(key)
	d.pending={"picks":[],"left":ranks}
	g.roll_perks()
	g.checkpoint()
	g.show_perks()

func skills():
	section("Life level %d   •   XP %d / %d   •   %d attributes available"%[d.level,d.xp,r.need(),d.unspent])
	var line := row(stack)
	for k in 3:
		btn(line,"+ %s  %d"%[["Health","Mana","Stamina"][k],r.limits()[k]],allocate.bind(k),false,true).disabled=d.unspent==0
	section("Perks   •   %d / %d full clears to next choice"%[d.clears,r.threshold()])
	for key in d.perks:
		var perk_line:=entry("%s   /   Rank %d"%[key,d.perks[key]],R.PERKS[key])
		btn(perk_line,"Reset   %d G"%(10+d.total*2+15*d.get("resets",0)),reset_blessing.bind(key))
	section("Permanent skills   •   %d / 40 XP"%d.sxp)
	var can: bool = not g.active or g.camp_open
	if not can:text(stack,"Spend skill points in Stonehaven or a camp.",14,MINT)
	for key in R.SKILLS:
		var need: String = R.SKILLS[key][1]
		line=entry(r.skill_key(key)+"   "+str(r.skill(key)),R.SKILLS[key][0]+("   /   Requires "+need if need else ""))
		btn(line,"Learn   •   %d SP"%(1+r.skill(key)),train.bind(key)).disabled=(key in ["Mercy Hit","Wayfinder"] and r.skill(key)>0) or not can or d.points<=r.skill(key) or (need!="" and not r.skill(need))
	if d.spent and can:btn(stack,"Undo latest rank   /   %s   •   %d G"%[d.spent.back()[0],10*d.spent.size()],refund)

func allocate(k):
	if d.unspent>0:
		d.unspent-=1
		d.stats[k]+=1
		d[["hp","mp","sp"][k]]+=8
	refresh()

func train(key):
	r.learn(key)
	refresh()

func refund():
	if not r.pay(10*d.spent.size()):return refresh("Not enough gold.")
	var rank: Array=d.spent.pop_back()
	d.skills[rank[0]]-=1
	d.points+=rank[1]
	refresh()

func party(at_farm):
	if at_farm and not d.town.has("Farm"):return section("Restore the farm at Town Hall first.")
	section("Bound companions   /   %d of 5 shared slots"%r.ring_count())
	if not d.members:text(stack,"Weaken a creature and press 5 near it. Failed attempts destroy the ring.",16)
	for a in d.members:
		var line := entry(a.name+"   /   "+a.title,"%d / %d HP    Loyalty %d    %s"%[a.hp,a.max,a.loyalty,a.trait])
		btn(line,"View",inspect_beast.bind(a))
		btn(line,"Feed",feed.bind(a))
		btn(line,"Gear",outfit.bind(a))
		if at_farm:btn(line,"Deposit",transfer_pet.bind(a,true))
		else:
			for cmd in ["Follow","Attack","Defend","Find","Retreat","Ranged"]:
				btn(line,cmd,order.bind(a,cmd),a.cmd==cmd)
		if outfitting==a.id:
			for key in ["weapon","ring"]:
				if a.get(key,{}):btn(stack,"Remove "+r.name_of(a[key]),pet_swap.bind(a,key,{}))
				else:text(stack,"Empty "+key+" slot",15,MUTED)
			for it in d.bag:
				if it.slot in [0,4] and it.name not in R.RELICS:
					btn(stack,"Give "+r.name_of(it),pet_swap.bind(a,"ring" if it.slot==4 else "weapon",it))
	if at_farm:
		section("Farm   /   %d of %d"%[d.farm.size(),8+2*d.town.Farm])
		btn(stack,"Collect %d gold"%d.farm_gold,collect)
		for a in d.farm:
			var line := entry(a.name+"  /  "+a.title,g.Beast.describe(a)+"    +%d training"%a.training)
			btn(line,"View",inspect_beast.bind(a))
			btn(line,"Train  15 G",pet_train.bind(a))
			btn(line,"Recruit",transfer_pet.bind(a,false))

func outfit(a):
	outfitting=-1 if outfitting==a.id else a.id
	refresh("Weapons add attack. Rings reduce incoming damage. Equipment travels with the creature.")

func pet_swap(a,key,it):
	if not it and r.used()>=r.capacity():return refresh("Pack full.")
	if it:d.bag.erase(it)
	if a.get(key,{}):d.bag.append(a[key])
	a[key]=it
	refresh()

func order(a,cmd):
	if a.cmd!=cmd:
		if (a.title=="Mad" and cmd=="Retreat") or (a.title=="Coward" and cmd=="Attack"):
			a.loyalty=maxi(0,a.loyalty-8)
		else:a.loyalty=mini(100,a.loyalty+1)
	a.cmd=cmd
	refresh()

func feed(a):
	if not d.items[5]:return refresh("You need food.")
	d.items[5]-=1
	a.hp=mini(a.hp+40,a.max)
	a.loyalty=mini(100,a.loyalty+5)
	refresh()

func collect():
	d.cash+=d.farm_gold
	d.farm_gold=0
	refresh()

func pet_train(a):
	if not r.pay(15):return refresh("Not enough gold.")
	a.training+=1
	var look=g.Beast.identity(a,a.zone,a.id,a.get("art",-1) in range(5))
	if a.training%3==0:g.Beast.grow(look,look.seed%3)
	refresh()

func transfer_pet(a,store):
	if store:
		if d.farm.size()>=8+2*d.town.Farm:return refresh("Farm full.")
		d.members.erase(a)
		d.farm.append(a)
		a.hp=a.max
	else:
		if d.members.size()>=2:return refresh("Two companions already active.")
		if r.ring_count()>=5:return refresh("Free an accessory slot first.")
		d.farm.erase(a)
		d.members.append(a)
	refresh()

func claim():
	d.cash+=d.milestones*50
	d.points+=d.milestones*2
	d.milestones=0
	refresh("Milestone rewards collected.")

func quests():
	if not g.active and d.get("milestones",0):btn(stack,"Achievement board   •   Collect %d G and %d skill points"%[50*d.milestones,2*d.milestones],claim,true)
	section("Contracts   /   %d of 3   •   Reputation %d"%[d.quests.size(),d.reputation])
	for q in d.quests:
		var line := entry("%s   %d / %d"%[R.TASKS[q.kind],q.done,q.target],"%d gold and 25 skill XP"%q.reward)
		btn(line,"Claim" if q.done>=q.target else "Abandon",resolve.bind(q)).disabled=g.active and q.done>=q.target
	if g.active:return
	section("Available in Stonehaven")
	for q in d.offers:
		var line := entry(R.TASKS[q.kind]+"   × "+str(q.target),str(q.reward)+" gold")
		btn(line,"Accept",accept.bind(q)).disabled=d.quests.size()>=3
	btn(stack,"Refresh contracts   /   6 G",roll_quests)

func roll_quests():
	if r.pay(6):r.offers()
	refresh()

func accept(q):
	d.quests.append(q)
	d.offers.erase(q)
	refresh()

func resolve(q):
	if q.done>=q.target:
		d.cash+=q.reward
		d.reputation+=1
		r.gain(0,25)
	d.quests.erase(q)
	r.offers()
	refresh()

func storage():
	text(stack,"Click gear to move it between your pack and the stash. Remove worn gear first.",15,MUTED)
	wardrobe.transfers(self)
	section("Materials")
	for i in 4:
		var line := entry("%s   •   %d carried   /   %d safe"%[MATERIAL[i],d.mats[i],d.safe[i]])
		btn(line,"Store all",move_mats.bind(i,true))
		btn(line,"Take all",move_mats.bind(i,false))

func transfer(it,store):
	if store and d.stash.size()<r.capacity(true):
		d.bag.erase(it)
		d.stash.append(it)
	elif not store and r.used()<r.capacity():
		d.stash.erase(it)
		d.bag.append(it)
	else:return refresh("No free space.")
	refresh()

func move_mats(k,store):
	if store:
		d.safe[k]+=d.mats[k]
		d.mats[k]=0
	else:
		d.mats[k]+=d.safe[k]
		d.safe[k]=0
	refresh()

func buildings():
	section("Training yard   /   Switch class   •   Bring a weapon or pay 10 G for a starter")
	var choices:=row(stack)
	for job_id in 3:
		btn(choices,R.CLASSES[job_id],change_job.bind(job_id),job_id==d.job,true).disabled=job_id==d.job
	section("Rebuild Stonehaven   /   "+resources())
	for i in 5:
		var key: String = R.HOUSES[i]
		var level: int = d.town.get(key,0)
		var line := entry(key+("    Rank "+str(level) if level else ""),["Protect all gold on arrival","Purchase and sell goods","Safe keeping, training and floor rewards","Read the world chronicle","Unlock the cloak stylist"][i])
		if not level or key in ["Merchant","Farm"]:btn(line,"%d G   •   %d wood   •   %d ore"%[(20+5*i)*(level+1),2+level,1+level],build.bind(i))
		else:text(line,"Open",15,MINT)
	if d.town.has("Tavern"):
		var appearance:=row(stack)
		var sample:=d.duplicate(true)
		sample.hide=true
		Wardrobe.preview(appearance,sample,178,178,-.36)
		var shapes:=VBoxContainer.new()
		shapes.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		appearance.add_child(shapes)
		for j in 3:
			var pair:=row(shapes)
			for i in [j,j+3]:
				var key:String=Portrait.FEATURES[i]
				btn(pair,Portrait.LABELS[i]+"   /   "+Portrait.OPTIONS[i][d.get(key,0)]+"   ›",restyle.bind(key),false,true)
		voice_controls(stack,d,true)
		var line := entry("Stylist   /   equipment finish")
		for j in 4:btn(line,["Original","Ruby","Jade","Azure"][j],tint.bind(j),d.tint==j)

func change_job(id:int):
	var old:Dictionary=r.equipped(0)
	var next:Dictionary={}
	for it in d.bag:
		if it.slot==0 and it.job==id:
			next=it
			break
	if not next:
		if r.used()>=r.capacity():return refresh("Make space for your current weapon first.")
		if not r.pay(10):return refresh("Bring a matching weapon or pay 10 gold for a starter.")
		d.job=id
		next=r.item(1,0,true)
	else:d.bag.erase(next)
	d.job=id
	d.gear.erase(old)
	d.bag.append(old)
	d.gear.append(next)
	refresh("Equipped "+r.name_of(next))

func restyle(key):
	d[key]=(d.get(key,0)+1)%Portrait.OPTIONS[Portrait.FEATURES.find(key)].size()
	refresh("Look updated. Open Pack to inspect.")

func tint(j):
	d.tint=j
	refresh()

func build(i):
	var key: String=R.HOUSES[i]
	var n: int=d.town.get(key,0)+1
	if d.mats[0]<1+n or d.mats[1]<n or not r.pay((20+5*i)*n):return refresh("Need more carried wood, ore or gold.")
	d.town[key]=n
	d.mats[0]-=1+n
	d.mats[1]-=n
	if key=="Bank":
		d.bank+=d.cash
		d.cash=0
	r.log_event("Restored "+key+" in Stonehaven.")
	refresh(key+" restored.")

func smith():
	section("Blacksmith   /   choose a piece")
	for it in d.gear+d.bag:
		if it.slot>=5 or it.name in R.RELICS:continue
		var line := entry(r.name_of(it),info(it))
		btn(line,"Inspect",inspect_item.bind(it),selected==it.id)
		if selected!=it.id:continue
		line=row(stack)
		btn(line,"Strengthen   %d G"%(12+it.rank*8),alter.bind(it,"strength"))
		btn(line,"Reforge   %d G"%(10+it.rolls*7),alter.bind(it,"title"))
		if it.slot==0:
			btn(line,"Hone speed   %d G"%(12+it.rank*8),alter.bind(it,"speed"))
			if it.elem:btn(line,"Remove crystal   8 G",alter.bind(it,"remove"))
		if d.bag.has(it) and not it.locked:btn(line,"Salvage",alter.bind(it,"salvage"))
		if it.slot==0:
			text(stack,"Forging history   •   "+(" | ".join(it.history) if it.history else "No attempts"),14,MUTED).autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
			for gem in d.crystals:
				btn(stack,"%s   Q%d   •   %d%% success   •   18 G"%[gem.elem,gem.quality,roundi(100*r.forge_rate(it,gem))],socket.bind(it,gem))

func inspect_item(it):
	selected=it.id if selected!=it.id else -1
	refresh()

func socket(it,gem):
	refresh(r.forge(it,gem,randf()))

func alter(it,what):
	match what:
		"strength","speed":
			if not r.pay(12+it.rank*8):return refresh("Not enough gold.")
			it.rank+=1
			if what=="speed":it.speed+=1
			else:it.bonus+=3 if it.slot==0 else 1
		"title":
			if not r.pay(10+it.rolls*7):return refresh("Not enough gold.")
			if it.title=="Cursed":it.traits=[]
			it.title=R.TITLES.pick_random()
			it.rolls+=1
		"remove":
			if not r.pay(8):return refresh("Not enough gold.")
			it.history.append("Removed "+it.elem)
			it.elem=""
			it.attempts+=1
		"salvage":
			d.bag.erase(it)
			d.mats[1]+=2
			d.cash+=4+it.rank
			if it.unique:d.crystals.append({"elem":R.ELEMS.pick_random(),"quality":3,"id":r.serial()})
	refresh("Equipment service complete.")

func trade():
	if not g.camp_open and not d.town.has("Merchant"):return section("Restore the merchant at Town Hall or visit a camp.")
	section("Supplies")
	for k in 6:
		var cost := maxi(3,[10,8,8,12,28,6][k]+d.level-d.town.get("Merchant",0))
		btn(entry(SUPPLY[k]+"   × "+str(d.items[k])),"Buy   %d G"%cost,purchase.bind(k,cost))
	section("Equipment")
	for it in d.bag:
		if not it.locked:btn(entry(r.name_of(it),info(it)),"Sell  %d G"%(it.depth+6),sell.bind(it))
	for it in d.buyback:btn(entry(r.name_of(it)),"Buy back   %d G"%(it.depth+9),buyback.bind(it))

func purchase(k,cost):
	if r.used()>=r.capacity() and d.items[k]%6==0:return refresh("Pack full.")
	if not r.pay(cost):return refresh("Not enough gold.")
	d.items[k]+=1
	refresh()

func sell(it):
	d.cash+=it.depth+6
	d.bag.erase(it)
	d.buyback.append(it)
	refresh()

func buyback(it):
	if r.used()<r.capacity() and r.pay(it.depth+9):
		d.buyback.erase(it)
		d.bag.append(it)
	refresh()

const Feud=preload("res://scripts/feud.gd")

func mark_rival(id:int):
	d.quarry=-1 if d.get("quarry",-1)==id else id
	refresh("Trail marked. Hunters are easier to find on new floors." if d.quarry!=-1 else "Trail released.")

func chronicle():
	var controls:=row(stack)
	text(controls,"The hunt   /   Active rivals   "+str(d.rivals.size()),20,GOLD)
	gap(controls)
	btn(controls,"Field journal   %d / 25"%d.get("journal",{}).size(),journal.bind(0))
	if d.get("dispatch",""):text(stack,d.dispatch,15,GOLD)
	if not d.rivals:text(stack,"Travel through a gate to pick up the first trail.",16,MINT)
	for z in 5:
		var local:Array=d.rivals.filter(func(h):return h.region==z)
		if not local:continue
		section(g.REGIONS[z])
		for rank in ["Overlord","Guard","Hunter"]:
			for h in local:
				if h.role!=rank:continue
				Feud.prepare(h)
				var look=g.Beast.identity(h,h.region,h.id)
				var line:=row(stack)
				beast_icon(line,look,h.role,78,h.art_id)
				var col:=VBoxContainer.new()
				line.add_child(col)
				col.size_flags_horizontal=Control.SIZE_EXPAND_FILL
				text(col,h.name+"   /   "+rank+"   ·   "+h.title,17,Color(Feud.COLORS[h.art_id]))
				text(col,"%s   ·   %s   ·   Strength %d"%[g.Beast.NAMES[look.kind],R.ARTS[h.art_id],h.strength],14)
				text(col,("Stolen   /   "+h.stolen.back().name if h.stolen else "Met  %d    /    Killed you  %d    /    Escaped  %d"%[h.meetings,h.wins,h.escapes]),14,MINT)
				var marked:bool=d.get("quarry",-1)==h.id
				if rank!="Overlord":btn(line,"Tracking" if marked else "Track",mark_rival.bind(h.id),marked)
				else:text(line,"Gate battle",14,GOLD)
				btn(line,"View",inspect_beast.bind(h))
	if d.get("legends",[]):
		section("Settled feuds")
		for h in d.legends:
			var line:=entry(h.name+"   /   "+h.outcome,h.memory.back())
			btn(line,"View",inspect_beast.bind(h))
	section("Library")
	if not d.town.has("Library"):return text(stack,"Restore the Library to unlock the chronicle.",15)
	for l in d.history:text(stack,l,15,MUTED)

func inspect_beast(a:Dictionary):
	var ally:bool=not a.has("role")
	var look=g.Beast.identity(a,a.get("zone",a.get("region",0)),a.id,a.get("art",-1) in range(5))
	var panel=frame(a.name+"   /   "+a.title)
	var line=row(panel)
	var image=icon(line,null,360)
	var view=Wardrobe.studio(image,Vector2i(360,360),Vector3.UP*1.04,3.1,true)
	var model=g.Beast.new()
	view.add_child(model)
	model.build(look,a.get("role",""),ally,a.get("art_id",-1))
	model.display=true
	model.rotation.y=-.48
	image.texture=view.get_texture()
	var detail_scroll:=ScrollContainer.new()
	detail_scroll.custom_minimum_size=Vector2(479,360)
	line.add_child(detail_scroll)
	var stats=wardrobe.card(detail_scroll,450)
	text(stats,g.Beast.NAMES[look.kind],25,GOLD)
	text(stats,a.get("role","Companion")+"   •   "+g.Beast.MARKS[look.seed%8],18,MINT)
	text(stats,model.build_name+" build   •   %d%% size"%roundi(model.frame_scale*100),16,MUTED)
	var speaker:Dictionary=a.get("former",a)
	if speaker.get("last_words",""):
		var quote=speaker_row(stats,Speaker.BEAST+look.kind,speaker.get("spoke_at","Last encounter"),106)
		var words=text(quote,"“"+speaker.last_words+"”",15)
		words.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	if look.stage:
		text(stats,g.Beast.PATHS[look.path]+"   /   Stage %d of 4"%look.stage,18)
		text(stats,g.Beast.ability(look),15,MINT)
	else:text(stats,"No mutation yet")
	if look.has("scar"):text(stats,"Battle injury   •   "+g.Beast.SCARS[look.scar],16,RED)
	if ally:
		text(stats,"Loyalty %d   •   Training %d"%[a.loyalty,a.training])
		if a.has("former"):
			text(stats,"Former "+a.former.role+"   /   "+R.ARTS[a.former.art_id],15,GOLD)
			text(stats,a.former.memory.back(),14,MINT)
		if a.get("weapon",{}):model.trophy(a.weapon)
	else:
		Feud.prepare(a)
		var signature:int=r.signature(a)
		text(stats,Feud.STYLES[signature]+"   /   "+a.origin,14,MUTED)
		text(stats,Feud.tell(a),14,GOLD)
		var foe=r.find_hunter(a.get("enemy",-1))
		if foe:text(stats,"Contested by "+foe.name,14,RED)
		for element in a.resist:
			text(stats,"%s resistance   %d%%"%[element,roundi(a.resist[element]*100)],13,MINT)
		text(stats,"Signature   •   "+R.ARTS[signature],16,GOLD)
		text(stats,R.TELLS[signature],15,MINT)
		text(stats,"Strength %d   •   Encounters logged %d"%[a.strength,a.meetings])
		if a.stolen:
			model.trophy(a.stolen.back())
			text(stats,"Carrying "+a.stolen.back().name)
		if a.memory:
			var book:=ScrollContainer.new()
			book.custom_minimum_size=Vector2(0,78)
			panel.add_child(book)
			var events:=VBoxContainer.new()
			book.add_child(events)
			for i in range(a.memory.size()-1,-1,-1):text(events,a.memory[i],15,MUTED if i<a.memory.size()-1 else MINT)
	btn(panel,"Back to "+tab,open.bind(tab),true,true)

func beast_icon(parent,look:Dictionary,rank:String,size_px:int,sigil:=-1):
	var badge=icon(parent,null,size_px)
	var view=Wardrobe.studio(badge,Vector2i(size_px,size_px),Vector3.UP*.95,2.8,false)
	var model=g.Beast.new()
	view.add_child(model)
	model.build(look,rank,false,sigil)
	model.rotation.y=-.46
	badge.texture=view.get_texture()

func journal(first:int):
	var notes:Dictionary=d.get("journal",{})
	var box=frame("Field journal   /   %d of 25 species"%notes.size())
	if notes.is_empty():text(box,"Sight a creature in the dungeon to record its likeness.")
	var species:=notes.keys()
	for i in range(first,mini(first+4,species.size())):
		var k:int=species[i]
		var data:Dictionary=notes[k]
		var line:=row(box)
		beast_icon(line,data.look,"",92)
		var card:=VBoxContainer.new()
		line.add_child(card)
		text(card,g.Beast.NAMES[k]+"   /   Highest level "+str(data.peak),18,Color(g.Beast.TRIM[k]))
		text(card,"Seen  %d    •    Slain  %d    •    Bound  %d"%[data.seen,data.slain,data.bound],15)
		var advice:="Keep a roll in reserve for the last step of its approach."
		if k in [0,2,4]:advice="Wait for the dive, then roll across its path."
		if k in [3,7,23]:advice="Break sight before the spell seals your attacks."
		if k in [19,20]:advice="Watch for the charge line. Step sideways."
		if k in [21,22,23]:advice="Tap dodge repeatedly to break its grip."
		text(card,advice,15,MINT)
	var nav:=row(box)
	if first>0:btn(nav,"Previous",journal.bind(first-4))
	btn(nav,"Back to Rivals",open.bind("Chronicle"),true,true)
	if first+4<species.size():btn(nav,"Next",journal.bind(first+4))
