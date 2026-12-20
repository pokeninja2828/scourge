extends RefCounted
# Transient visual state only. Simulation time stops with the expedition.
const Form=preload("res://scripts/form.gd")
const DRY=[4,5,9,12,13,14,15,17,18]
var fallen:=[]
var drops:=[]
var last_hit:=-1.

func clear():
	fallen.clear()
	drops.clear()
	last_hit=-1.

func bleed(g,point:Vector2,kind:int):
	if kind in DRY or not g.d.blood or g.clock-last_hit<.16:return
	last_hit=g.clock
	for j in 3:
		var p=g.block(g.xyz(point,.64),Vector3(.045,.06,.044),Color("8e2f3d"))
		var dir:=Vector2.RIGHT.rotated(j*2.13+g.clock)
		drops.append([p,dir,.0])

func down(g,e:Dictionary):
	var b=e.body
	var rig=b.torso.get_parent()
	b.modulate=Color.WHITE
	e.tag.visible=false
	var pool=null
	if not b.kind in DRY:
		var k:=Form.new()
		k.oval(Vector3.ZERO,Vector3(.39,.009,.28),"632336")
		k.oval(Vector3(-.19,0,.17),Vector3(.18,.009,.17),"632336")
		pool=k.finish(b,"",Vector3(.14,.052,0))
		pool.visible=g.d.blood
		pool.scale=Vector3.ONE*.02
	fallen.append({"body":b,"rig":rig,"t":0.,"pool":pool,"at":e.pos,"scale":rig.scale,"height":b.torso.position.y})
	if fallen.size()>10:fallen.pop_front().body.queue_free()

func tick(g,dt:float):
	for drop in drops.duplicate():
		drop[2]+=dt
		var t:float=drop[2]
		drop[0].position+=g.xyz(drop[1]*dt*.92,(.83-13.*t)*dt)
		if t>.36 or not g.d.blood:
			drop[0].queue_free()
			drops.erase(drop)
	for f in fallen.duplicate():
		f.t+=dt
		var b=f.body
		b.visible=g.pos.distance_to(f.at)<4.5 and g.clear_path(g.pos,f.at)
		var t:=smoothstep(0.,.48,f.t)
		var shrink:=1.-.999*smoothstep(10.,12.,f.t)
		var low:bool=b.kind in [5,8,10,11,20,21,22,23,24]
		f.rig.rotation.z=(.72 if low else 1.46)*t*b.side
		f.rig.scale=f.scale*shrink
		f.rig.position=Vector3(sin(f.rig.rotation.z)*f.height*f.scale.y,.19*t,0)*shrink
		b.modulate=Color.WHITE.lerp(Color("86747a"),t)
		if f.pool:
			f.pool.visible=g.d.blood
			f.pool.scale=Vector3.ONE*maxf(.01,smoothstep(.15,1.25,f.t)*shrink)
		if f.t>=12.:
			b.queue_free()
			fallen.erase(f)
