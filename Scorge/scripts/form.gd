extends "res://scripts/gear.gd"
# Cross sections run from sole to crown. Each row contains height, x and z radii.
func facet(a:Vector3,b:Vector3,c:Vector3,d:Vector3,col:Color):
	var normal:=(c-a).cross(b-a).normalized()
	if normal.is_zero_approx():normal=(d-a).cross(c-a).normalized()
	var value:=.80+.27*normal.y+.12*normal.z-.08*normal.x
	tool.set_color(Color(col.r*value,col.g*value,col.b*value))
	tool.set_normal(normal)
	for v in [a,b,c,a,c,d]:tool.add_vertex(v)

func loft(center:Vector3,rows:Array,hex:String,sides:=8,axes:=Basis.IDENTITY):
	var prev:=PackedVector3Array()
	var col:=Color(hex)
	for row in rows:
		var ring:=PackedVector3Array()
		for j in sides:
			var angle:=TAU*j/sides
			ring.append(center+axes*Vector3(sin(angle)*row[1],row[0],cos(angle)*row[2]))
		if prev:
			for j in sides:facet(prev[j-1],ring[j-1],ring[j],prev[j],col)
		prev=ring

func oval(at:Vector3,r:Vector3,hex:String,basis:=Basis.IDENTITY,n:=8):
	loft(at,[[-r.y,0.,0.],[-r.y*.66,r.x*.76,r.z*.76],[0.,r.x,r.z],[r.y*.66,r.x*.76,r.z*.76],[r.y,0.,0.]],hex,n,basis)

func bone(a:Vector3,b:Vector3,ra:float,rb:float,hex:String,sides:=7):
	var length:=b.distance_to(a)
	if length<.001:return
	loft(a,[[0.,0.,0.],[.01,ra,ra],[length,rb,rb],[length+.01,0.,0.]],hex,sides,Basis(Quaternion(Vector3.UP,a.direction_to(b))))

func box(x:float,y:float,z:float,w:float,h:float,b:float,hex:String,turn:=0.,tilt:=0.):
	# Small stitching, brows and metal edges retain their crisp silhouettes.
	if minf(minf(w,b),h)<.68:
		super.box(x,y,z,w,h,b,hex,turn,tilt)
		return
	var axes:=Basis(Vector3.BACK,turn)*Basis(Vector3.RIGHT,tilt)
	loft(Vector3(x,y,z),[[-h*.5,0.,0.],[-h*.43,w*.37,b*.37],[-h*.18,w*.52,b*.52],[h*.24,w*.5,b*.5],[h*.5,0.,0.]],hex,8,axes)
