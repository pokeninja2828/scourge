extends RefCounted
# All static stonework, plants and inlays share two surfaces per floor.
const PALETTES = [
	["3b384f","252338","594c71","bd84ff","82fff3"],
	["8b573b","5b3937","dfaa68","ffc04e","71dbaa"],
	["4c6888","273954","7fa6bf","8dfaff","efffff"],
	["426150","242d36","637949","edab52","afff83"],
	["544e60","292631","7a707a","cd5775","90f9be"]]
const NAMES=[
	["Amethyst Rift","Cinder Veins","Glowcap Grotto"],
	["Sunken Court","Jade Oasis","Red Mesa"],
	["Snowline","Aurora Reach","Blue Glacier"],
	["Old Growth","Amber Grove","Moon Marsh"],
	["Graveyard","Ash Chapel","Hollow Spires"]]
const EXTRA=[
	[["583638","281e2c","914c39","ff672d","ffce68"],["274b55","132432","367575","49ebdb","98ffbf"]],
	[["667054","303e47","b0a461","4ff4c7","b7ff88"],["a64c31","50253a","c87549","ff845c","ffc393"]],
	[["466487","1d2546","7374bb","79ffcb","c382ff"],["397c98","0d3452","6ec6de","7adfff","e2ffff"]],
	[["795138","392039","a45635","ff8935","ffdb61"],["2d4859","19263b","544479","e285ff","80ffff"]],
	[["604443","2d1b22","aa8357","ff7836","ffcf79"],["363f64","161d34","616794","828cff","bed6ff"]]]
static func palette(index:int,look:int)->Array:
	return PALETTES[index] if not look else EXTRA[index][look-1]

var variant:=0
var stone := SurfaceTool.new()
var fire := SurfaceTool.new()
var rng := RandomNumberGenerator.new()
var floor_col: Color
var dark: Color
var rim: Color
var accent: Color
var shine: Color
var zone: int
var lamps: Array[Vector3] = []

func triangle(a: Vector3,b: Vector3,c: Vector3,col: Color,lit: bool):
	var tool := fire if lit else stone
	tool.set_color(col)
	tool.set_normal((c-a).cross(b-a).normalized())
	tool.add_vertex(a)
	tool.add_vertex(b)
	tool.add_vertex(c)

# Tapered polygonal prisms. Flat sides keep the stone and metal silhouettes crisp.
func prism(p: Vector3, radius: float, h: float, top: float, col: Color, sides := 6, turn := 0.0, lit := false, stretch := Vector2.ONE, lean := Vector3.ZERO):
	var peak := p + Vector3.UP*h + lean
	for k in sides:
		var a := turn+TAU*k/sides
		var b := turn+TAU*(k+1)/sides
		var va := Vector3(cos(a)*stretch.x,0,sin(a)*stretch.y)
		var vb := Vector3(cos(b)*stretch.x,0,sin(b)*stretch.y)
		var u := p+va*radius
		var v := p+vb*radius
		var w := peak+vb*top
		var z := peak+va*top
		var shade := col.darkened((k%3)*.045)
		triangle(u,v,w,shade,lit)
		if top>0:
			triangle(u,w,z,shade,lit)
			triangle(peak,z,w,col.lightened(.045),lit)

func slab(p: Vector3, half: float, h: float, col: Color, bevel: float):
	var lower: Array[Vector3] = []
	var upper: Array[Vector3] = []
	var center := p+Vector3.UP*h
	for k in 4:
		var v := Vector2.RIGHT.rotated(PI*.5*k)
		var n := Vector2(-v.y,v.x)
		var cut := rng.randf_range(.05,.18)*half
		for side in [-1,1]:
			var q := v*half+n*(half-cut)*float(side)
			var off := Vector3(q.x,0,q.y)
			lower.append(p+off)
			upper.append(center+off*(1.0-bevel))
	for k in 8:
		var j := (k+1)%8
		triangle(lower[k],lower[j],upper[j],col.darkened(.18),false)
		triangle(lower[k],upper[j],upper[k],col.darkened(.18),false)
		triangle(center,upper[k],upper[j],col,false)

func band(p: Vector3,r: float,width: float,col: Color,steps := 36):
	for k in steps:
		var a := Vector3.RIGHT.rotated(Vector3.DOWN,k*TAU/steps)
		var b := Vector3.RIGHT.rotated(Vector3.DOWN,(k+1)*TAU/steps)
		triangle(p+a*r,p+b*r,p+b*(r+width),col,true)
		triangle(p+a*r,p+b*(r+width),p+a*(r+width),col,true)

func shard(p: Vector3,h: float,col: Color,lean: Vector3):
	prism(p,h*.16,h*.72,h*.13,col.darkened(.18),5,.3,false,Vector2.ONE,lean)
	prism(p+lean+Vector3.UP*h*.72,h*.13,h*.28,0,col,5,.3,true,Vector2.ONE,lean*.35)

func pine(p: Vector3,h: float,snow: bool):
	prism(p,.12,h*.67,.08,Color("553b37"))
	for j in 3:
		var y := p+Vector3.UP*h*(.20+.19*j)
		var radius := (.37-j*.065)*h
		prism(y,radius,h*.45,0,Color("285260") if snow else Color("284d3d").lightened(.045*j),7,j*.5)
		if snow:
			prism(y+Vector3.UP*h*.08,radius*.87,h*.40,0,Color("c8eff8"),7,j*.5)

func landmark(p:Vector3):
	var h:=rng.randf_range(.92,1.62)
	match zone*3+variant:
		1,5: # Layered basalt vents and mesa stacks
			for j in 5:
				var size:=.45-j*.049
				prism(p+Vector3.UP*h*j*.19,size,.21*h,size*.94,accent if j==2 else rim.darkened(.12*(j%3)),6,.4,j==2)
			if zone==0:prism(p+Vector3.UP*h,.18,.04,.16,shine,6,0,true)
		2,11:
			for j in 4:
				var stem:=p+Vector3.RIGHT.rotated(Vector3.UP,j*1.57)*.26
				var height:=h*(.33+.17*j)
				prism(stem,.074,height,.044,rim)
				var cap:=stem+Vector3.UP*height
				prism(cap,.31,.08,.33,shine,8,0,true)
				prism(cap+Vector3.UP*.08,.34,.23,.08,accent,8)
		4:
			for j in 4:prism(p+Vector3.UP*j*.34,.17,.39,.13,Color("8a5e36"),6)
			for j in 8:
				var arm:=Vector3.RIGHT.rotated(Vector3.UP,j*TAU/8)
				prism(p+Vector3.UP*1.4,.21,.16,0,Color("46b887"),5,0,false,Vector2.ONE,arm*.93)
		7,13,14:
			prism(p,.41,.18,.34,rim,4,PI/4)
			prism(p+Vector3.UP*.18,.29,h,.22,dark,6)
			for j in 3:prism(p+Vector3.UP*(.26+j*h*.37),.3-j*.02,.055,.3-j*.02,accent,6,0,true)
			var tip:=p+Vector3.UP*(h+.2)
			if zone==2:shard(tip,.59,shine,Vector3.ZERO)
			elif variant==2:prism(tip,.4,.69,0,rim,6)
			else:
				for s in [-1,1]:prism(tip+Vector3.RIGHT*s*.15,.08,.46,.07,shine,5,0,true)
		8:
			for j in 5:
				var arm:=Vector3.RIGHT.rotated(Vector3.UP,j*TAU/5)
				shard(p+arm*.22,h*(1.2 if j==0 else .77),shine if j%2 else accent,arm*.36)
		10:
			prism(p,.17,h,.09,Color("593239"))
			for j in 5:
				var v:=Vector3.RIGHT.rotated(Vector3.UP,j*TAU/5)
				var leaf:=p+Vector3.UP*(h*.68+j*.1)+v*.35
				prism(leaf,.45,.43,.3,accent if j%2 else rim,7)
				prism(leaf+Vector3.UP*.43,.31,.27,0,shine if j==4 else accent,7)

func prop(p: Vector3,kind: int):
	if variant:
		landmark(p)
		return
	match zone:
		0:
			for j in 5:
				var arm := Vector3.RIGHT.rotated(Vector3.UP,TAU*j/5)
				shard(p+arm*.16,1.03 if j==0 else rng.randf_range(.38,.85),accent if j%3 else shine,arm*.18)
		1:
			if kind%2==0:
				prism(p,.36,.16,.34,rim,4,.785)
				prism(p+Vector3.UP*.16,.26,.84,.19,dark,4,.785)
				prism(p+Vector3.UP*.93,.27,.08,.27,accent,4,.785,true)
				prism(p+Vector3.UP*1.01,.25,.36,0,rim,4,.785)
			else:
				for j in 9:
					var v := Vector3.RIGHT.rotated(Vector3.UP,TAU*j/9)
					prism(p,.12,rng.randf_range(.3,.9),0,Color("67b29c"),5,0,false,Vector2.ONE,v*.42)
		2:
			if kind%2:
				pine(p,1.55,true)
			else:
				for j in 3:
					shard(p+Vector3.RIGHT*(j-1)*.21,.9-j*.12,shine,Vector3.RIGHT*(j-1)*.15)
		3:
			if kind%3:
				pine(p,1.45,false)
			else:
				for j in 4:
					var stem := p+Vector3.RIGHT.rotated(Vector3.UP,j*1.57)*.22
					var h := .25+j*.08
					prism(stem,.055,h,.04,Color("ffe5b9"))
					prism(stem+Vector3.UP*h,.2,.16,.06,Color("dc5639"),7)
					prism(stem+Vector3.UP*(h+.15),.065,.035,.025,accent,6,0,true)
		4:
			prism(p,.36,.18,.31,rim,4,.785)
			prism(p+Vector3.UP*.18,.15,.94,.14,rim,4,.785)
			prism(p+Vector3.UP*.72,.15,.19,.15,rim,4,.785,false,Vector2(3.2,1))
			prism(p+Vector3.UP*1.12,.14,.18,0,shine,4,.785,true)

func brazier(p: Vector3):
	var brass := Color("b98449")
	prism(p,.28,.14,.25,brass)
	prism(p+Vector3.UP*.14,.18,.51,.12,dark)
	prism(p+Vector3.UP*.65,.14,.19,.34,brass)
	prism(p+Vector3.UP*.84,.35,.08,.34,dark)
	for j in 4:
		var tip:=Vector3.RIGHT.rotated(Vector3.UP,j*PI*.5)*.32
		prism(p+tip+Vector3.UP*.82,.067,.45,0,brass,5)
	var flame := Color("ff8036") if zone!=4 else shine
	prism(p+Vector3.UP*.92,.24,.51,0,flame,6,.2,true,Vector2.ONE,Vector3(.08,0,0))
	prism(p+Vector3.UP*.94,.19,.30,0,Color("ffdf7e"),6,.4,true,Vector2.ONE,Vector3(-.19,0,.08))
	for j in 7:
		var a:=j*TAU/7.
		prism(p+Vector3(.163*cos(a),.92,.163*sin(a)),.096,.19+.19*absf(sin(a*2.)),0,flame,5,a,true,Vector2.ONE,Vector3(.06*cos(a),0,.06*sin(a)))
	lamps.append(p+Vector3.UP*1.2)

func build(root: Node3D,tiles: Dictionary,walls: Dictionary,index: int,look:=0,show_dais:=true):
	variant=look
	var colors:=palette(index,look)
	zone = index
	rng.seed = hash(tiles.keys())+index
	floor_col = Color(colors[0])
	dark = Color(colors[1])
	rim = Color(colors[2])
	accent = Color(colors[3])
	shine = Color(colors[4])
	stone.begin(Mesh.PRIMITIVE_TRIANGLES)
	fire.begin(Mesh.PRIMITIVE_TRIANGLES)
	for cell: Vector2i in tiles:
		var p := Vector3(cell.x,0,cell.y)
		var tile := floor_col.darkened(rng.randf_range(0,.14))
		slab(p-Vector3.UP*.18,.507,.15,tile.darkened(.42),0)
		slab(p-Vector3.UP*.03,.499,.03,tile,.046)
		for j in rng.randi_range(1,4):
			var q := p+Vector3(rng.randf_range(-.39,.39),.002,rng.randf_range(-.39,.39))
			prism(q,rng.randf_range(.027,.078),.008,.026,tile.lerp(rim,.35) if j%2 else tile.darkened(.19),4,.35,false,Vector2(1.5,.7))
		if cell.x % 10 == 5 and cell.y % 10 == 5:
			band(p+Vector3.UP*.018,1.18,.026,rim.darkened(.47),16)
			for n in 8:
				prism(p+Vector3.UP*.019+Vector3.RIGHT.rotated(Vector3.UP,TAU*n/8)*1.18,.082,.008,.061,rim,4)
	var count := 0
	for cell: Vector2i in walls:
		var p := Vector3(cell.x,0,cell.y)
		var h := rng.randf_range(.72,.93)
		slab(p-Vector3.UP*.33,.505,.41,dark,.04)
		var course:float=(h-.15)*.5
		for row in 2:
			var face:=dark.lightened(.045+.044*float((cell.x+cell.y+row)&1))
			slab(p+Vector3.UP*(.08+course*row),.47,course-.013,face,.034)
		slab(p+Vector3.UP*(h-.07),.49,.15,rim.darkened(.17),.095)
		if count%13==1 and lamps.size()<18:
			brazier(p+Vector3.UP*(h+.08))
		elif rng.randf()<.21:
			prop(p+Vector3.UP*(h+.08),count)
		else:
			for j in 3:
				var rock := p+Vector3(rng.randf_range(-.29,.29),h+.08,rng.randf_range(-.29,.29))
				prism(rock,.11,.07,.07,rim.darkened(.28),5,j*.5)
		count += 1
	if show_dais:
		var center := Vector3(15,0,15)
		for i in 4:
			prism(center+Vector3.UP*.16*i,.83-i*.138,.16,.78-i*.138,rim if i%2==0 else dark,8,PI/8)
		band(center+Vector3.UP*.035,1.42,.044,Color("3d998a"))
		for i in 8:
			prism(center+Vector3.UP*.04+Vector3.RIGHT.rotated(Vector3.UP,i*PI/4)*1.44,.095,.035,.06,Color("78eed3"),4,0,true)
	for side in [-1,1]:
		brazier(Vector3(25+side,0,25))
	for tool in [stone,fire]:
		var material := StandardMaterial3D.new()
		material.vertex_color_use_as_albedo = true
		material.cull_mode = BaseMaterial3D.CULL_DISABLED
		if tool == fire:
			material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		var model := MeshInstance3D.new()
		model.name = "Inlays" if tool==fire else "Masonry"
		model.mesh = tool.commit()
		model.material_override = material
		if tool==stone:
			var patina:=ShaderMaterial.new()
			patina.shader=preload("res://art/stone.gdshader")
			# Static light pools stay visible even when a large floor exceeds the light budget.
			var pools:=Image.create(176,176,false,Image.FORMAT_R8)
			for source in lamps:
				var origin:=Vector2i(roundi(source.x*4),roundi(source.z*4))
				for x in range(maxi(0,origin.x-14),mini(176,origin.x+15)):
					for y in range(maxi(0,origin.y-14),mini(176,origin.y+15)):
						var dist:=Vector2i(x,y).distance_squared_to(origin)
						var energy:=maxf(pools.get_pixel(x,y).r,exp(-dist*.023))
						pools.set_pixel(x,y,Color(energy,0,0))
			patina.set_shader_parameter("pools",ImageTexture.create_from_image(pools))
			patina.set_shader_parameter("zone",zone)
			patina.set_shader_parameter("look",variant)
			patina.set_shader_parameter("glint",accent)
			model.material_override=patina
		root.add_child(model)
	for point in lamps:
		var lamp := OmniLight3D.new()
		lamp.light_color = Color("ff8a37") if zone!=4 else shine
		lamp.light_energy = 2.7
		preload("res://scripts/art.gd").halo(root,point+Vector3.UP*.14,3.28,lamp.light_color)
		lamp.omni_range = 3.85
		lamp.position = point
		root.add_child(lamp)
