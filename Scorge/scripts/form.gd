extends "res://scripts/gear.gd"
# Cross sections run from sole to crown. Each row contains height, x and z radii.
func loft(center:Vector3,rows:Array,hex:String,sides:=8,axes:=Basis.IDENTITY):
	# Blend normals around each ring, retaining crisp changes between sections.
	var col:=Color(hex)
	var ring:=PackedVector3Array()
	var rays:=PackedVector3Array()
	var count:=sides+2 if sides>=7 and sides<12 else sides
	for j in count:
		var angle:=TAU*j/count
		rays.append(Vector3(sin(angle),0,cos(angle)))
	for row in rows:
		for r in rays:ring.append(center+axes*(Vector3.UP*row[0]+r*Vector3(row[1],0,row[2])))
	for level in range(1,rows.size()):
		var off:=level*count
		var ns:=PackedVector3Array()
		for i in count:
			var a:=off+i
			var b:=off+(i+1)%count
			var n:=(ring[b]-ring[a-count]).cross(ring[a]-ring[a-count])
			if n.is_zero_approx():n=(ring[b-count]-ring[a-count]).cross(ring[b]-ring[a-count])
			ns.append(n.normalized())
		for i in count:
			var a:=off+i
			var b:=off+(i+1)%count
			var n:=ns[i]
			var l:=(n*.31+ns[i-1]*.69).normalized().lerp(n,.42).normalized()
			var r:=(n*.31+ns[(i+1)%count]*.69).normalized().lerp(n,.42).normalized()
			var cl:=finish_color(col,l)
			var cr:=finish_color(col,r)
			var points:=[]
			if ring[a]!=ring[b]:points.append_array([a-count,a,b])
			if ring[a-count]!=ring[b-count]:points.append_array([a-count,b,b-count])
			for j in points:
				var left:bool=j==a or j==a-count
				tool.set_color(cl if left else cr)
				tool.set_normal(l if left else r)
				tool.add_vertex(ring[j])

func oval(at:Vector3,r:Vector3,hex:String,basis:=Basis.IDENTITY,n:=8):
	loft(at,[[-r.y,0.,0.],[-r.y*.86,r.x*.51,r.z*.51],[-r.y*.50,r.x*.87,r.z*.87],[0.,r.x,r.z],[r.y*.50,r.x*.87,r.z*.87],[r.y*.86,r.x*.51,r.z*.51],[r.y,0.,0.]],hex,n,basis)

func bone(a:Vector3,b:Vector3,ra:float,rb:float,hex:String,sides:=7):
	var length:=b.distance_to(a)
	if length<.001:return
	loft(a,[[0.,0.,0.],[.01,ra,ra],[length,rb,rb],[length+.01,0.,0.]],hex,sides,Basis(Quaternion(Vector3.UP,a.direction_to(b))))

func box(x:float,y:float,z:float,w:float,h:float,b:float,hex:String,turn:=0.,tilt:=0.):
	# Small stitching, brows and metal edges retain their crisp silhouettes.
	if minf(minf(w,b),h)<.68 or minf(w,b)<.9 or w>h*2.5:
		super.box(x,y,z,w,h,b,hex,turn,tilt)
		return
	var axes:=Basis(Vector3.BACK,turn)*Basis(Vector3.RIGHT,tilt)
	loft(Vector3(x,y,z),[[-h*.5,0.,0.],[-h*.43,w*.37,b*.37],[-h*.18,w*.52,b*.52],[h*.24,w*.5,b*.5],[h*.5,0.,0.]],hex,8,axes)
