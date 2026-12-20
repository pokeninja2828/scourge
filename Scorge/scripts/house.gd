extends Node3D
const Kit=preload("res://scripts/gear.gd")
const ROOF=["733847","364978","94493c","416b61","405377","685084","823552","4c655c","523a79"]
const BEAM="452f38"
const WOOD="86503b"
const ROCK="787185"
const EDGE="aaa3a0"
const GOLD="f7bb61"
var shell:MeshInstance3D
var feature:MeshInstance3D
var light:MeshInstance3D
var closed:MeshInstance3D
var index:int
var enabled:=true
var paint:ShaderMaterial
var transparency:=0.:
	set(value):
		if transparency==value:return
		transparency=value
		for node in get_children():node.transparency=value

func build(i:int):
	index=i
	scale=Vector3.ONE*(.078 if i==1 else .057 if i==7 else .068)
	var k:=Kit.new()
	var lit:=Kit.new()
	var moving:=Kit.new()
	var shut:=Kit.new()
	var roof:String=ROOF[i]
	if i==8:
		for j in 4:k.box(0,j*2,0,21-j*4,2,21-j*4,ROCK if j%2 else BEAM)
		for s in [-1,1]:
			k.box(s*8,9,0,3,14,4,ROCK)
			k.box(s*8,16,0,4,2,5,GOLD)
			lit.box(s*8,18,0,2,3,2,"87ffdf")
		moving.box(0,0,0,8,8,8,"8357cd",.785,.45)
		moving.box(0,0,0,6,11,6,"ac97ff",0,.785)
		moving.box(0,0,0,4,4,11,"a5ffef",.785)
	else:
		k.box(0,2,0,39,4,29,ROCK)
		k.box(0,12,0,36,18,26,"e1ad76" if i not in [4,5] else EDGE)
		for x in [-17,-6,6,17]:
			k.box(x,12,0,2,20,28,BEAM)
		for y in [5,18,21]:k.box(0,y,0,38,2,28,BEAM)
		for s in [-1,1]:
			k.box(s*11,11,14,8,10,1.4,BEAM)
			lit.box(s*11,11,14.8,6,8,.7,"ffcd70")
			k.box(s*11,11,15.3,1,9,.6,WOOD)
			k.box(s*11,11,15.3,7,1,.6,WOOD)
			k.box(s*11,6,15,9,1,3,ROCK)
			k.box(s*18,12,0,1.4,16,1.7,BEAM)
		k.box(0,8,14,10,16,2,BEAM)
		for j in 4:k.box(j*2-3,7,15,1.8,14,1,WOOD)
		k.box(2,7,16,1.3,1.3,1,GOLD)
		k.box(0,1,17,13,2,5,EDGE)
		for s in [-1,1]:shut.box(0,8,17,16,2,1,"b47a53",s*.57)
		for j in 9:
			var w:=44-j*4.7
			k.box(0,22+j*1.65,0,w,2,33,roof)
			k.box(0,21+j*1.65,0,w+.3,.86,34,Color(roof).darkened(.22).to_html(false))
			for s in [-1,1]:
				for z in 5:k.box(s*(w*.5-1),23+j*1.65,z*6-12+j%2,2.6,.43,5.6,Color(roof).lightened(.055*((z+j)%3)).to_html(false))
		k.box(0,37,0,4,2,35,BEAM)
		if i in [0,6]:
			var x:=-12 if not i else 3
			k.box(x,36,0,6,21,6,ROCK)
			k.box(x,46,0,8,3,8,BEAM)
			k.box(x,47,0,5,2,5,INK)
		match i:
			0:
				k.box(-13,7,17,15,14,7,ROCK)
				k.box(-13,6,21,11,10,2,INK)
				lit.box(-13,3,22,10,4,2,"f45220")
				for j in 4:moving.box(j*2.2-3,2,0,2,4+j%3,2,"ffbc3d" if j%2 else "ff8032")
			1,4,5:
				k.box(0,34,0,14,19,14,ROCK)
				for j in 5:k.box(0,44+j*2,0,18-3*j,2,18-3*j,roof)
				k.box(0,56,0,1,10,1,GOLD)
				moving.box(5,0,0,10,6,.8,"b13046" if i==1 else roof)
				moving.box(5,0,.6,3,3,.5,GOLD,.785)
				k.box(0,37,7,8,8,2,BEAM,.785)
				lit.box(0,37,8,5,5,1,GOLD,.785)
			2:
				for s in [-1,1]:
					for j in 4:k.box(s*21,4,j*8-6,1.7,8,1.7,WOOD)
					k.box(s*21,5,5,1.6,2,26,WOOD)
				for j in 4:moving.box(6*cos(j*PI/2),6*sin(j*PI/2),0,12,3,1,"f3dbad" if j%2 else WOOD,j*PI/2)
			3,7:
				for j in 10:k.box(j*4-18,16,19,4,1,12,roof if j%2 else "f5d59b",0,.26)
				for s in [-1,1]:k.box(s*18,7,24,1.5,14,1.5,BEAM)
				for j in 3:k.box(10+j*3,4,20,4,8,7,WOOD if j%2 else BEAM)
			6:
				k.box(15,20,19,2,2,12,BEAM)
				moving.box(0,-5,0,9,9,1,BEAM)
				moving.box(0,-5,1,5,5,1,GOLD)
				moving.box(0,-2,1,6,2,1,"fff2d8")
	shell=k.finish(self)
	light=lit.finish(self)
	if not i in [3,7]:feature=moving.finish(self)
	if i!=8:closed=shut.finish(self)
	paint=Kit.material.duplicate()
	shell.material_override=paint

const INK="241a2a"
func restore(open:bool):
	enabled=open
	paint.set_shader_parameter("dye",Vector3.ONE if open else Vector3(.47,.45,.54))
	light.visible=open
	if closed:closed.visible=not open
	if feature:feature.visible=open

func tick(t:float):
	if not feature or not enabled:return
	match index:
		0:
			feature.position=Vector3(-13,3,23)
			feature.scale.y=1+.23*sin(t*10)+.11*cos(t*19)
		1,4,5:
			feature.position=Vector3(0,58,0)
			feature.rotation.y=sin(t*3+index)*.38
		2:
			feature.position=Vector3(0,32,19)
			feature.rotation.z=t*.83
		6:
			feature.position=Vector3(15,19,24)
			feature.rotation.x=.19*sin(t*2)
		8:
			feature.position=Vector3(0,17+sin(t*2),0)
			feature.rotation.y=t
