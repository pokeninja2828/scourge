extends RefCounted
const SHEET = preload("res://art/wardens.png")
static func sprite(index: int) -> Texture2D:
	var atlas := AtlasTexture.new()
	atlas.atlas = SHEET
	atlas.region = Rect2((index%3)*512,floori(index/3.0)*512,512,512)
	atlas.filter_clip = true
	return atlas

static func shadow(body: Sprite3D) -> MeshInstance3D:
	var shade := MeshInstance3D.new()
	var circle := CylinderMesh.new()
	circle.top_radius = .53
	circle.bottom_radius = .53
	circle.height = .012
	circle.radial_segments = 20
	shade.mesh = circle
	var m := StandardMaterial3D.new()
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.albedo_color = Color("100c20a8")
	shade.material_override = m
	shade.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	body.add_child(shade)
	shade.position.y = -.72
	shade.scale.z = .78
	return shade

static func slash_mesh() -> MeshInstance3D:
	var mesh := MeshInstance3D.new()
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 20:
		var a := -.98 + .098*i
		var b := a+.098
		var u := Vector3(sin(a),0,cos(a))
		var v := Vector3(sin(b),0,cos(b))
		var x := 1.87-.29*sin(PI*i/20.0)
		var y := 1.87-.29*sin(PI*(i+1)/20.0)
		for point in [u*x,u*1.89,v*y,v*y,u*1.89,v*1.89]:
			tool.add_vertex(point)
	mesh.mesh = tool.commit()
	var mat := StandardMaterial3D.new()
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = Color("ffe6ad")
	mesh.material_override = mat
	mesh.visible = false
	return mesh

const HEROES = preload("res://art/heroes.png")
const GUARDIANS = preload("res://art/guardians.png")
static func hero(job:int, face:int) -> Texture2D:
	return cell(HEROES,job*3+face)

static func guardian(index:int) -> Texture2D:
	return cell(GUARDIANS,index)

static func cell(sheet:Texture2D,index:int) -> Texture2D:
	var atlas := AtlasTexture.new()
	var width := sheet.get_width()/3.0
	atlas.atlas=sheet
	atlas.region=Rect2((index%3)*width,floori(index/3.0)*width,width,width)
	atlas.filter_clip=true
	return atlas

static func prop(index:int)->Texture2D:
	return cell(preload("res://art/props.png"),index)

static func house(index:int)->Texture2D:
	return cell(preload("res://art/houses.png"),index)

static func monster(index:int)->Texture2D:
	return cell(preload("res://art/creatures.png"),index)

static func pet(a:Dictionary)->Texture2D:
	if a.art>=0:return guardian(a.art)
	if a.get("skin",-1)>=0:return monster(a.skin)
	return sprite(a.zone+1)
