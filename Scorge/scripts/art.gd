extends RefCounted
const SHEET = preload("res://art/wardens.png")
static func sprite(index: int) -> Texture2D:
	var atlas := AtlasTexture.new()
	atlas.atlas = SHEET
	atlas.region = Rect2((index%3)*512,floori(index/3.0)*512,512,512)
	atlas.filter_clip = true
	return atlas

static func shadow(body: Node3D) -> MeshInstance3D:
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

# Depth-tested amber and spectral light around existing lamp positions.
static func halo(parent:Node3D,p:Vector3,size:float,hue:Color):
	var plane:=QuadMesh.new()
	plane.size=Vector2.ONE*size
	var node:=MeshInstance3D.new()
	var mat:=ShaderMaterial.new()
	mat.shader=preload("res://art/lamplight.gdshader")
	mat.set_shader_parameter("hue",Vector3(hue.r,hue.g,hue.b))
	node.mesh=plane
	node.material_override=mat
	node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	node.position=p
	parent.add_child(node)
