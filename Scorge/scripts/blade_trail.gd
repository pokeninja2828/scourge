extends MeshInstance3D
# History is sampled from the blade itself, in the figure's local space.
var samples:=[]
var surface:=ImmediateMesh.new()
var tint:=Color.WHITE
var life:=.12

func _init():
	mesh=surface
	cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var mat:=StandardMaterial3D.new()
	mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.vertex_color_use_as_albedo=true
	mat.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.cull_mode=BaseMaterial3D.CULL_DISABLED
	material_override=mat

func update_edge(dt:float,blade:Transform3D,length:float,cutting:bool):
	if not cutting and not samples:return
	for s in samples:s[2]+=dt
	while samples and samples[0][2]>life:samples.pop_front()
	if cutting:samples.append([blade*(Vector3.UP*length*.39),blade*(Vector3.UP*length),0.])
	surface.clear_surfaces()
	if samples.size()<2:return
	surface.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
	for s in samples:
		var power:=1.-float(s[2])/life
		surface.surface_set_color(Color(tint,0.))
		surface.surface_add_vertex(s[0])
		surface.surface_set_color(Color(tint,.68*power))
		surface.surface_add_vertex(s[1])
	surface.surface_end()
	surface.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
	for s in samples:
		var power:=1.-float(s[2])/life
		surface.surface_set_color(Color(tint,.32*power))
		surface.surface_add_vertex(s[0].lerp(s[1],.91))
		surface.surface_set_color(Color(tint.lightened(.6),power))
		surface.surface_add_vertex(s[1])
	surface.surface_end()
