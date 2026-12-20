extends RefCounted
const Form=preload("res://scripts/form.gd")
const Feud=preload("res://scripts/feud.gd")

# A split pennant with the same dyes and tally marks on the hunter and the trail.
static func pennant(k,style:int,seed_id:int):
	var dye:String=Feud.COLORS[style]
	var cloth:=Color(dye).darkened(.53).to_html(false)
	k.bone(Vector3.DOWN*7,Vector3.UP*7,.33,.22,"835142")
	k.bone(Vector3.UP*7,Vector3.UP*9,.73,.02,"ffc668")
	k.box(3,6,0,7,.48,.5,"deb472")
	for i in 3:
		var h:float=6+((seed_id>>(2*i))%4)
		k.box(1.4+1.95*i,5.8-h*.5,0,1.98,h,.28,cloth)
		k.box(1.4+1.95*i,6.1-h,0,2,.54,.36,dye)
	k.box(3.35,3,0,2.94,2.94,.36,dye,.785)
	k.box(3.35,3,0,1.74,1.74,.43,"331d33",.785)
	for i in 1+seed_id%3:k.box(1.1+i*.73,5.36,0,.39,1,.44,"fff2bd")

static func dress(b,look:Dictionary,role:String,sigil:int):
	var k:=Form.new()
	var dye:String=Feud.COLORS[sigil]
	var s:int=b.side
	for i in 3:
		var p:=Vector3(s*(4+i),4-i*1.1,0)
		k.loft(p,[[-1,2.6,3.9],[-.45,2.8,4],[.7,2.1,3.5],[1,0,0]],"393047" if i==1 else "685675",7)
		k.bone(p+Vector3.BACK*3.82,p+Vector3.BACK*4.36,.88,.42,dye,6)
	for i in 2+look.seed%3:
		var foot:=Vector3(s*5.,4,-2+i*1.4)
		k.bone(foot,foot+Vector3(s*3.,2+i%2,-1),1.,.09,"ffda86" if role=="Overlord" else "d6bfab")
	# A broken iron aureole marks a reigning rival, even from behind.
	if role=="Overlord":
		for j in 18:
			if j in [3,8,16]:continue
			var a:=TAU*(j-9)/22.
			var radial:=Vector3(sin(a),cos(a),0)
			var center:=Vector3(0,4.3,-2.9)
			var p:=center+radial*9.1
			k.box(p.x,p.y,p.z,2.56,.84,.82,"a86c38",-a)
			k.box(p.x,p.y,p.z+.42,2.31,.22,.24,dye,-a)
			if j%2==1:k.bone(p,p+radial*3.52,.64,.01,"ffdf9c",5)
	elif role=="Hunter":
		for j in 3:
			var p:=Vector3(s*(4.1+j),4.-j,3.65)
			k.bone(p,p+Vector3(s*1.55,-3.36+j*.6,.56),.61,.02,"dcc598")
	b.piece(k,b.torso)
	var flag:=Form.new()
	pennant(flag,sigil,look.seed)
	b.flag=b.piece(flag,b.torso,Vector3(-s*5.,7,-3))
	b.flag.scale=Vector3(-s,1,1)*(.93 if role=="Overlord" else .72)

static func occupation(g,owner:Dictionary):
	Feud.prepare(owner)
	var look=g.Beast.identity(owner,owner.region,owner.id)
	for place in [g.Layout.START,g.Layout.CAMP,g.Layout.EXIT]:
		var spot:=Vector2(place)+Vector2(-2.45,1.95)
		if not g.tiles.has(Vector2i(spot.round())):continue
		var post:=Form.new()
		post.loft(Vector3.ZERO,[[-7,2,2],[-6,2,2],[-5,.7,.7]],"695465",6)
		pennant(post,owner.art_id,look.seed)
		for i in 3:
			var x:=1.3+2*i
			post.bone(Vector3(x,6.,0),Vector3(x,8.+int(i==1),0),.8,.01,"ffcf67")
		var m=post.finish(g.dungeon,"",g.xyz(spot,.98))
		m.scale=Vector3.ONE*.14
		m.rotation.y=-.42
