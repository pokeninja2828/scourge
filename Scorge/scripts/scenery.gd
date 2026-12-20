extends RefCounted
# All static stonework, plants and inlays share two surfaces per floor.
const PALETTES = [
	["3b384f","252338","594c71","bd84ff","82fff3"],
	["8b573b","5b3937","dfaa68","ffc04e","71dbaa"],
	["4c6888","273954","7fa6bf","8dfaff","efffff"],
	["426150","242d36","637949","edab52","afff83"],
	["544e60","292631","7a707a","cd5775","90f9be"]]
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

func prop(p: Vector3,kind: int):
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
	var flame := Color("ff8036") if zone!=4 else shine
	prism(p+Vector3.UP*.92,.24,.51,0,flame,6,.2,true,Vector2.ONE,Vector3(.08,0,0))
	prism(p+Vector3.UP*.94,.19,.30,0,Color("ffdf7e"),6,.4,true,Vector2.ONE,Vector3(-.19,0,.08))
	lamps.append(p+Vector3.UP*1.2)

func build(root: Node3D,tiles: Dictionary,walls: Dictionary,index: int):
	zone = index
	rng.seed = hash(tiles.keys())+index
	floor_col = Color(PALETTES[zone][0])
	dark = Color(PALETTES[zone][1])
	rim = Color(PALETTES[zone][2])
	accent = Color(PALETTES[zone][3])
	shine = Color(PALETTES[zone][4])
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
		slab(p+Vector3.UP*.08,.47,h-.15,dark.lightened(.065),.04)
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
			patina.set_shader_parameter("zone",zone)
			model.material_override=patina
		root.add_child(model)
	for point in lamps:
		var lamp := OmniLight3D.new()
		lamp.light_color = Color("ffa25e") if zone!=4 else shine
		lamp.light_energy = 1.4
		lamp.omni_range = 3.85
		lamp.position = point
		root.add_child(lamp)
