extends RefCounted
const Figure=preload("res://scripts/figure.gd")
const Kit=preload("res://scripts/gear.gd")
const R=preload("res://scripts/record.gd")
const Art=preload("res://scripts/art.gd")
const GOLD=Color("f0c588")
const TEAL=Color("85dfca")
const MUTED=Color("c3cbe2")
const LABELS=["Weapon","Helm","Chest","Legs"]
const EXPLAIN=["Restores 45 health.","Restores 45 mana.","Restores 45 stamina.","Stuns enemies nearby.","Press 5 near a weakened creature to bind it.","Restores 45 health. Also feeds allies."]
var selected:=""
var angle:=-.25
var model:Figure
var icons:={}
var page:=0
var trying:=false
var category:=0
const FILTERS=["All","Gear","Supplies","Crystals","Locked"]

func change_category(index:int,l):
	category=index
	page=0
	selected=""
	l.open("Pack","",true)

func matches(entry:Dictionary)->bool:
	match category:
		1:return entry.type=="item"
		2:return entry.type=="supply"
		3:return entry.type=="crystal"
		4:return entry.type=="item" and entry.data.locked
	return true

static func studio(parent:Node,res:Vector2i,focus:Vector3,span:float,live:bool)->SubViewport:
	var v:=SubViewport.new()
	v.size=res*2
	v.own_world_3d=true
	v.transparent_bg=true
	v.render_target_update_mode=SubViewport.UPDATE_ALWAYS if live else SubViewport.UPDATE_ONCE
	parent.add_child(v)
	var cam:=Camera3D.new()
	cam.projection=Camera3D.PROJECTION_ORTHOGONAL
	cam.size=span
	v.add_child(cam)
	# Independent subviewports do not inherit the world's key light.
	cam.environment=Environment.new()
	cam.environment.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	cam.environment.ambient_light_color=Color("d4d5eb")
	cam.environment.ambient_light_energy=.58
	var fill:=DirectionalLight3D.new()
	fill.rotation_degrees=Vector3(-38,-32,0)
	fill.light_color=Color("ffe2bf")
	fill.light_energy=.85
	v.add_child(fill)
	cam.position=focus+Vector3(.4,6,40)
	cam.look_at(focus)
	cam.current=true
	return v

static func preview(parent:Control,data:Dictionary,w:int,h:int,turn:float,live:=true)->Figure:
	var tex:=TextureRect.new()
	tex.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	tex.custom_minimum_size=Vector2(w,h)
	tex.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	tex.mouse_filter=Control.MOUSE_FILTER_IGNORE
	parent.add_child(tex)
	var v:=studio(tex,Vector2i(w,h),Vector3(0,1.22,0),maxf(2.97,2.45*h/w),live)
	var hero:=Figure.new()
	v.add_child(hero)
	hero.dress(data)
	hero.rotation.y=turn
	hero.preview=live
	tex.texture=v.get_texture()
	return hero

func symbol(parent:Node,it:Dictionary)->Texture2D:
	var key:=str([it.name,it.get("elem",""),it.get("title",""),it.get("rank",0),it.get("unique",0)])
	if icons.has(key):return icons[key]
	var idx:int=Kit.ITEMS.find(it.name) if it.slot<5 else 13+it.slot-5
	var span:float=11. if it.name in R.RELICS else [21,27,23,23,28,25,16,13,10,10,10,10,10,17,22,14][idx]
	var dy:float=0. if it.name in R.RELICS else [6,6,0,0,3,3,2,0,-1,0,0,0,0,1,2,-1][idx]
	var v:=studio(parent,Vector2i(58,58),Vector3.ZERO,span,false)
	var pivot:=Node3D.new()
	v.add_child(pivot)
	var kit:=Kit.new()
	kit.equip(it)
	kit.finish(pivot,"",Vector3(0,-dy,0))
	pivot.rotation=Vector3(.07,-.33,-.53 if idx<6 else 0.)
	if idx==2:pivot.rotation=Vector3(.08,1.35,-.36)
	if idx==3:pivot.rotation=Vector3(1.13,.14,.54)
	icons[key]=v.get_texture()
	return icons[key]

func card(p:Node,width:int)->VBoxContainer:
	var shell:=PanelContainer.new()
	var box:=StyleBoxFlat.new()
	box.bg_color=Color("181b29")
	box.border_color=Color("3c3e50")
	box.set_border_width_all(1)
	box.set_content_margin_all(12)
	box.set_corner_radius_all(6)
	shell.add_theme_stylebox_override("panel",box)
	shell.custom_minimum_size.x=width
	p.add_child(shell)
	var col:=VBoxContainer.new()
	col.add_theme_constant_override("separation",7)
	shell.add_child(col)
	return col

func pick(key:String,l):
	trying=false
	selected=key
	l.open("Pack","",true)

func rotate(delta:float):
	angle+=delta
	model.rotation.y=angle

func try_on(l,it,button):
	trying=not trying
	if trying:
		var sample:Dictionary=l.d.duplicate()
		sample.hide=false
		sample.gear=l.d.gear.filter(func(piece):return piece.slot!=it.slot or it.slot==4)
		sample.gear.append(it)
		if not it.slot:sample.job=it.job
		model.dress(sample)
		button.text="Stop preview"
	else:
		model.dress(l.d)
		button.text="Try on"

func toggle(l):
	l.d.hide=not l.d.get("hide",false)
	l.refresh()

func flip(delta:int,l):
	page+=delta
	l.open("Pack","",true)

func slot(l,parent,entry:Dictionary,caption:="",size:=60):
	var b:=Button.new()
	parent.add_child(b)
	b.custom_minimum_size=Vector2(size,size)
	b.focus_mode=Control.FOCUS_NONE
	b.disabled=entry.is_empty()
	for state in ["normal","hover","pressed","disabled"]:
		var box:=StyleBoxFlat.new()
		var marked:bool=entry.get("key","")==selected and selected!=""
		box.bg_color=Color("333646") if state=="hover" else Color("3f342e") if marked else Color("10131f") if b.disabled else Color("252839")
		box.border_color=GOLD if marked else TEAL if state=="hover" else Color("4b536d") if b.disabled else Color("737f9e")
		box.set_border_width_all(2 if marked else 1)
		box.set_corner_radius_all(2)
		box.anti_aliasing=false
		b.add_theme_stylebox_override(state,box)
	if not entry:
		b.text=caption
		b.add_theme_color_override("font_disabled_color",Color("b5bfd8"))
		b.add_theme_font_size_override("font_size",12)
		return
	b.tooltip_text=entry.title
	if entry.type=="item":
		b.tooltip_text+="\n"+l.info(entry.data)
		if not entry.worn:
			for change in comparison(l.r,entry.data):b.tooltip_text+="\n"+change[0]
	elif entry.type=="supply":b.tooltip_text+="\n"+EXPLAIN[entry.data]
	elif entry.type=="crystal":b.tooltip_text+="\nQuality %d   •   Socket at the forge"%entry.data.quality
	b.pressed.connect(pick.bind(entry.key,l))
	var art:Texture2D
	var count:=""
	match entry.type:
		"item":
			art=symbol(l.overlay,entry.data)
			if entry.data.locked:count="L"
			elif entry.data.rank:count="+%d"%entry.data.rank
		"ally":
			var a:Dictionary=entry.data
			var v:=studio(l.overlay,Vector2i(64,64),Vector3.UP*.9,2.45,false)
			var critter=l.g.Beast.new()
			v.add_child(critter)
			critter.build(l.g.Beast.identity(a,a.zone,a.id,a.get("art",-1) in range(5)),"",true)
			critter.rotation.y=-.4
			art=v.get_texture()
		"crystal":count="Q%d"%entry.data.quality
		"supply":count="×%d"%entry.count
	if art:
		var pic=l.icon(b,art,size-8)
		pic.position=Vector2(4,4)
		pic.size=Vector2.ONE*(size-8)
		pic.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	else:b.draw.connect(draw_symbol.bind(b,entry))
	if count:
		var tag=l.text(b,count,14,GOLD)
		tag.add_theme_constant_override("outline_size",4)
		tag.add_theme_color_override("font_outline_color",Color("090c17"))
		tag.position=Vector2(size-8-tag.get_minimum_size().x,size-21)

func draw_symbol(b,e):
	var c:Vector2=b.size*.5
	if e.type=="crystal":
		var color:=Color(R.COLORS[e.data.elem])
		b.draw_colored_polygon(PackedVector2Array([c+Vector2(0,-20),c+Vector2(13,0),c+Vector2(0,17),c+Vector2(-13,0)]),color.darkened(.25))
		b.draw_colored_polygon(PackedVector2Array([c+Vector2(0,-20),c+Vector2(-13,0),c+Vector2(0,6)]),color.lightened(.36))
		return
	var k:int=e.data
	var tint:=Color(["ee6057","79a7ff","55cc99","aa90e7","ffce66","c06135"][k])
	if k<4:
		b.draw_rect(Rect2(c+Vector2(-5,-15),Vector2(10,11)),Color("c7d1e5"))
		b.draw_rect(Rect2(c+Vector2(-6,-18),Vector2(12,5)),GOLD)
		b.draw_circle(c,13,Color("d7e2f6"))
		b.draw_circle(c,11,tint.darkened(.28))
		b.draw_circle(c-Vector2(1,1),9,tint)
		b.draw_circle(c-Vector2(5,5),2.8,Color.WHITE)
	elif k==4:
		b.draw_arc(c,12,0,TAU,20,GOLD,5)
		b.draw_circle(c+Vector2.UP*13,6,TEAL)
	else:
		b.draw_line(c,c+Vector2(11,11),Color("ffeacc"),6)
		b.draw_circle(c-Vector2(4,4),12,tint)
		b.draw_circle(c-Vector2(6,6),8,GOLD)

func gear(l,it:Dictionary,worn:bool)->Dictionary:
	if not it:return {}
	return {"key":"g"+str(it.id),"data":it,"title":l.r.name_of(it),"type":"item","worn":worn}

func draw(l):
	trying=false
	icons.clear()
	var d:Dictionary=l.d
	var r=l.r
	var equipped:=[]
	for i in 4:equipped.append(gear(l,r.equipped(i),true))
	for it in d.gear:
		if it.slot==4:equipped.append(gear(l,it,true))
	for a in d.members:equipped.append({"key":"a"+str(a.id),"title":a.name,"type":"ally","data":a})
	while equipped.size()<9:equipped.append({})
	for i in range(5,8):equipped.append(gear(l,r.equipped(i),true))
	var bag:=[]
	for it in d.bag:bag.append(gear(l,it,false))
	for gem in d.crystals:bag.append({"key":"c"+str(gem.id),"type":"crystal","title":gem.elem+" crystal","data":gem})
	for k in 6:
		for n in ceili(d.items[k]/6.0):
			bag.append({"key":"s%d.%d"%[k,n],"title":l.SUPPLY[k],"type":"supply","data":k,"count":mini(6,d.items[k]-6*n)})
	if category:bag=bag.filter(matches)
	var current:Dictionary=bag.front() if category and bag else equipped[0]
	for e in equipped+bag:
		if e and e.key==selected:current=e
	selected=current.key
	var body=l.row(l.stack)
	var left:=card(body,302)
	var heading=l.text(left,d.name+"   •   "+R.PEOPLE[d.kind]+" "+R.CLASSES[d.job],16,GOLD)
	heading.clip_text=true
	heading.tooltip_text=heading.text
	var outfit=l.row(left)
	var side:=VBoxContainer.new()
	outfit.add_child(side)
	for i in [1,2,3,0]:slot(l,side,equipped[i],LABELS[i],51)
	var stage:=VBoxContainer.new()
	outfit.add_child(stage)
	model=preview(stage,d,164,220,angle)
	var cosmetics:=VBoxContainer.new()
	outfit.add_child(cosmetics)
	l.text(cosmetics,"LOOK",13,TEAL)
	for n in 3:slot(l,cosmetics,equipped[9+n],["Head","Back","Waist"][n],49)
	var controls=l.row(left)
	l.btn(controls,"◀",rotate.bind(-PI/4),false,true,29)
	l.btn(controls,"Show armor" if d.get("hide",false) else "Hide armor",toggle.bind(l),false,true,29)
	l.btn(controls,"▶",rotate.bind(PI/4),false,true,29)
	l.text(left,"ACCESSORIES  %d / 5     PARTY  %d / 2"%[r.ring_count(),d.members.size()],13,MUTED)
	var sockets=l.row(left)
	for i in 5:slot(l,sockets,equipped[4+i],str(i+1),49)
	l.text(left,"%d attack    •    %d armor    •    %d HP"%[r.damage(),r.armor(),r.limits()[0]],14,TEAL)
	var mid:=card(body,410)
	var top=l.row(mid)
	var filter:=OptionButton.new()
	filter.focus_mode=Control.FOCUS_NONE
	filter.add_theme_font_size_override("font_size",14)
	for title in FILTERS:filter.add_item(title)
	filter.select(category)
	filter.item_selected.connect(change_category.bind(l))
	top.add_child(filter)
	l.text(top,"%d / %d"%[r.used(),r.capacity()],14,GOLD)
	if d.get("bones",0)>0:l.text(top,"H • Bone ×%d"%d.bones,13,TEAL)
	l.gap(top)
	var cell_count:=maxi(30 if category else r.capacity(),bag.size())
	var pages:=ceili(cell_count/30.0)
	page=clampi(page,0,pages-1)
	if pages>1:
		l.btn(top,"<",flip.bind(-1,l),false,false,28).disabled=page==0
		l.text(top,"%d/%d"%[page+1,pages],13)
		l.btn(top,">",flip.bind(1,l),false,false,28).disabled=page==pages-1
	l.btn(top,"Sort",l.sort_gear,false,false,28)
	var grid:=GridContainer.new()
	grid.columns=6
	mid.add_child(grid)
	for n in range(30*page,mini(cell_count,30*(page+1))):
		slot(l,grid,bag[n] if n<bag.size() else {})
	l.text(mid,"No matching items" if category and not bag else l.resources(),14,MUTED)
	var right:=card(body,262)
	l.text(right,"ITEM DETAILS",13,MUTED)
	describe(l,right,current)
	spacer(right)
	l.btn(right,"Craft supplies",recipes.bind(l),false,true,35)

func spacer(p):
	var space:=Control.new()
	space.size_flags_vertical=Control.SIZE_EXPAND_FILL
	p.add_child(space)

func paragraph(l,p,s:String,color:=Color("e0e1eb"),size:=15):
	var label=l.text(p,s,size,color)
	label.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART

# Calculate from the same rules as an actual swap without mutating the save.
func comparison(r,it:Dictionary)->Array:
	if it.slot>=5 or (it.slot==0 and it.job!=r.d.job) or (it.slot==4 and r.ring_count()>=5):return []
	var draft:=R.new()
	draft.d=r.d.duplicate()
	draft.d.gear=r.d.gear.filter(func(piece):return it.slot==4 or piece.slot!=it.slot)
	draft.d.gear.append(it)
	var old:Array=[r.damage(),r.armor()]+r.limits()
	var updated:=[draft.damage(),draft.armor()]+draft.limits()
	var changes:=[]
	for i in old.size():
		var change:int=updated[i]-old[i]
		if change:changes.append(["%+d %s"%[change,["attack","armor","max HP","max MP","max stamina"][i]],change>0])
	if it.name=="Haste ring":changes.append(["+%d%% attack speed"%r.value(it),true])
	if it.name=="Warding ring" and not r.rings("Warding ring"):changes.append(["Reduces hunter encounters",true])
	return changes

func describe(l,p,e):
	var it=e.data
	paragraph(l,p,e.title,GOLD,20)
	match e.type:
		"item":
			paragraph(l,p,l.info(it))
			var wrong:bool=it.slot==0 and it.job!=l.d.job
			var duplicate:bool=it.name in R.RELICS and l.r.wears(it.name)
			var full:bool=it.slot==4 and l.r.ring_count()>=5
			if not e.worn:
				if duplicate:paragraph(l,p,"Already equipped",l.RED)
				elif wrong or full:paragraph(l,p,"Requires "+R.CLASSES[it.job] if wrong else "Free an accessory slot first",l.RED)
				else:
					for change in comparison(l.r,it):
						paragraph(l,p,change[0],TEAL if change[1] else l.RED)
			if it.slot==0:paragraph(l,p,"Speed upgrades   %d\nSocket   %s"%[it.speed,it.elem if it.elem else "Empty"],MUTED)
			if e.worn:
				l.text(p,"Equipped",15,TEAL)
				if it.slot:l.btn(p,"Remove",l.swap.bind(it,false),true)
			else:
				var actions=l.row(p)
				l.btn(actions,"Equip",l.swap.bind(it,true),true,true).disabled=wrong or full or duplicate
				var check=l.btn(actions,"Try on",Callable(),false,true)
				check.pressed.connect(try_on.bind(l,it,check))
				l.btn(p,"Unlock" if it.locked else "Lock",l.lock.bind(it))
			if it.slot<5 and it.name not in R.RELICS and (not l.g.active or l.g.camp_open):l.btn(p,"Inspect at forge",forge.bind(l,it))
		"ally":
			paragraph(l,p,"%d / %d HP   •   %s"%[it.hp,it.max,it.cmd])
			l.btn(p,"Party orders",l.open.bind("Party"),true)
		"supply":
			paragraph(l,p,EXPLAIN[it])
			paragraph(l,p,"Quick key   "+str(it+1),TEAL)
			if it!=4:l.btn(p,"Craft one",l.craft.bind(it))
		"crystal":
			paragraph(l,p,"Quality %d   •   Socket at a forge."%it.quality)
			if not l.g.active or l.g.camp_open:l.btn(p,"Open forge",l.open.bind("Forge"),true)

func forge(l,it):
	l.selected=it.id
	l.open("Forge")

func recipes(l):
	l.open("Craft")

func transfers(l):
	icons.clear()
	var line=l.row(l.stack)
	for store in [true,false]:
		var items:Array=l.d.bag if store else l.d.stash
		var total:int=l.r.capacity(not store)
		var column:=card(line,421)
		l.text(column,("Backpack gear" if store else "Protected stash")+"   •   %d / %d"%[l.r.used() if store else items.size(),total],16,GOLD)
		var grid:=GridContainer.new()
		grid.columns=6
		column.add_child(grid)
		for i in maxi(total,items.size()):
			if i>=items.size():
				slot(l,grid,{},"",54)
				continue
			var it:Dictionary=items[i]
			var b=l.btn(grid,"",l.transfer.bind(it,store),false,false,54)
			b.custom_minimum_size.x=54
			b.tooltip_text=("Store " if store else "Take ")+l.r.name_of(it)+"\n"+l.info(it)
			var pic=l.icon(b,symbol(l.overlay,it),46)
			pic.position=Vector2(4,4)
			pic.size=Vector2.ONE*46
			pic.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST

static func portrait(parent:Control,data:Dictionary):
	var hero:=preview(parent,data,86,86,-.24,false)
	var view:=hero.get_viewport()
	var cam:=view.get_camera_3d()
	cam.size=1.28
	cam.position.y+=.57
