extends Control
var g
const INK=Color("100f1c")
func _process(_dt):
	if g.active and not g.frozen:queue_redraw()

func point(at:Vector2,y:float)->Vector2:
	return g.camera.unproject_position(g.xyz(at,y)).round()

func caption(p:Vector2,words:String,size_px:int,tint:Color):
	var font:=ThemeDB.fallback_font
	p.x-=roundf(font.get_string_size(words,HORIZONTAL_ALIGNMENT_LEFT,-1,size_px).x*.5)
	draw_string_outline(font,p,words,0,-1,size_px,5,INK)
	draw_string(font,p,words,0,-1,size_px,tint)

func _draw():
	if not g.active:return
	var zoom:=smoothstep(10.,22.,g.camera.size)
	for e in g.enemies:
		if not e.body.visible:continue
		var p:=point(e.pos,1.68*e.scale)+Vector2.UP*10
		var boss:bool=e.guardian or e.id!=0
		if boss:p.y-=14.
		var w:=90 if boss else 42
		var color:=Color("ffbc52") if boss else Color("ff6458")
		if e.id and e.has("art_id"):color=Color(g.Feud.COLORS[e.art_id])
		draw_rect(Rect2(p.x-w*.5-2,p.y-2,w+4,9),INK)
		draw_rect(Rect2(p.x-w*.5,p.y,w,5),Color("552934"))
		draw_rect(Rect2(p.x-w*.5,p.y,ceilf(w*float(e.hp)/e.max),5),color)
		caption(p+Vector2(0,-5),("Lv %d"%e.rank)+("  "+e.name if boss else ""),13,color.lightened(.45))
		if boss:
			var detail:String="FLEEING TO STAIRS" if e.flee>0 else g.R.ARTS[e.art_id] if e.has("art_id") else "Guardian"
			caption(p+Vector2(0,-22),detail,13,Color("ffe185"))
		if e==g.locked:
			draw_arc(point(e.pos,.6),23.,0.,TAU,40,INK,5.)
			draw_arc(point(e.pos,.6),23.,0.,TAU,40,Color("fff593"),2.)
		if e.get("prep",0.)>0:
			draw_line(point(e.pos,.1),point(e.pos+e.line*5.,.1),Color("ff9834bf"),4.)
	for p in g.pets.values():
		var pt:=point(p.pos,1.8)
		for radius in [11,8,3]:
			draw_colored_polygon(PackedVector2Array([pt+Vector2.UP*radius,pt+Vector2.RIGHT*radius*.77,pt+Vector2.DOWN*radius,pt+Vector2.LEFT*radius*.77]),INK if radius==11 else Color("299cff") if radius==8 else Color.WHITE)
	if zoom>.15:
		for site in g.sites:
			if g.clear_path(g.pos,site.pos):caption(point(site.pos,1.8),["+","△","!"][site.kind],20,Color("9bffed"))
		for shot in g.shots:
			draw_line(point(shot.pos-shot.dir*.65,.91),point(shot.pos,.91),Color("fff5ba"),3.)
		for m in g.trap_plates:
			if g.clear_path(g.pos,m.cell):caption(point(m.cell,.35),"▲",16,Color("ff922e"))
	if g.grip>0:caption(point(g.pos,2.4),"Tap SPACE × %d"%g.grip,21,Color("ffdc68"))
	elif g.silence>0:caption(point(g.pos,2.4),"Silenced  %.1f"%g.silence,18,Color("ed9aff"))
	if g.rival_time>0 and g.banner_time<=0:
		var mid:=Vector2(size.x*.5,101)
		if g.rival_intro.get("low",false):mid.y=size.y-183
		var tint:=Color(g.rival_intro.color)
		var half:=minf(size.x*.24,300.)*smoothstep(0.,.26,4.21-g.rival_time)
		draw_rect(Rect2(mid.x-half,mid.y-25,half*2,65),Color("0c0c17eb"))
		draw_line(mid-Vector2(half,25),mid+Vector2(half,-25),tint,2.)
		for s in [-1,1]:
			var jewel:=mid+Vector2(s*half,7)
			draw_colored_polygon(PackedVector2Array([jewel+Vector2.UP*14,jewel+Vector2.RIGHT*7,jewel+Vector2.DOWN*14,jewel+Vector2.LEFT*7]),tint)
			draw_circle(jewel,3.7,INK)
		if g.rival_time<4.02:
			caption(mid,g.rival_intro.title,19,tint)
			caption(mid+Vector2(0,24),g.rival_intro.quote,15,Color("fff0cf"))
	if g.banner_time>0:
		var pulse:=.74+.26*sin(g.clock*9.)
		var mid:=Vector2(size.x*.5,99)
		draw_rect(Rect2(mid-Vector2(212,34),Vector2(424,48)),Color("100e1dde"))
		caption(mid,g.banner,22,Color("ff7768" if "FAILED" in g.banner else "ffde88")*pulse)
