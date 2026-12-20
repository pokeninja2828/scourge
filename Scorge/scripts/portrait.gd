extends RefCounted
const Form=preload("res://scripts/form.gd")
const HAIRSTYLES=["Tousled","Crest","Long","High bun","Braid","Curls","Side fringe","Shaved","Twin knots"]
const TORSOS=["Natural","Lean","Powerful","Stocky"]
const LEGS=["Natural","Long","Sturdy","Compact"]
const HEADS=["Natural","Round","Angular","Broad"]
const COLORS=["Chestnut","Raven","Honey","Copper","Silver","Midnight"]
const TONES=["Natural","Bronze","Umber","Pearl"]
const FEATURES=["cut","hair","tone","torso","legs","head"]
const OPTIONS=[HAIRSTYLES,COLORS,TONES,TORSOS,LEGS,HEADS]
const LABELS=["Hair","Color","Skin","Torso","Legs","Head"]

static func face(parent:Node3D,species:int,shape:int,skin:String,hair:String,cut:int,helmet:bool)->Node3D:
	var k:=Form.new()
	var jaw:float=[1.,.92,.75,1.17][shape]*[.9,1.09,.78][species]
	var w:float=[4.54,4.87,4.34,4.92][shape]
	var h:float=[1.,.93,1.07,.94][shape]
	var shade:=Color(skin).darkened(.21).to_html(false)
	var ink:="291d2a"
	k.loft(Vector3.ZERO,[[-4.4*h,0.,0.],[-3.64*h,3.15*jaw,3.18],[-1.28,w*.97,4.04],[.96,w,4.14],[3.26*h,w*.82,3.6],[4.4*h,0.,0.]],skin,12)
	k.oval(Vector3(0,-1.32,3.97),Vector3(.94 if species==1 else .56,.71,.63),shade)
	k.bone(Vector3(-1.1,-2.43,3.64),Vector3(1.1,-2.43,3.64),.15,.16,ink)
	if species==1:k.oval(Vector3(0,-2.85,2.44),Vector3(3.13,1.56,1.4),skin)
	for s in [-1,1]:
		var ear:=Vector3(s*(w-.25),-.16,-.5)
		k.oval(ear,Vector3(.88,1.24,1.21),skin)
		if species!=0:
			var tip:=Vector3(s*(8.1 if species==2 else 6.4),2.2 if species==2 else .86,-1.7)
			k.bone(ear,tip,1.43,.06,skin)
			k.bone(ear+Vector3.BACK*.93,tip+Vector3.BACK*.13,.57,.01,shade)
		if species==1:
			k.bone(Vector3(s*1.86,-2.96,3.61),Vector3(s*2.24,-1.2,4.25),.56,.08,"ffefbc")
			k.oval(Vector3(s*1.92,.76,3.66),Vector3(1.58,.72,.65),shade)
		k.bone(Vector3(s*.87,.56,4.2),Vector3(s*3.21,1.06,3.24),.32 if species==1 else .22,.16,ink)
	k.finish(parent)
	k=Form.new()
	for s in [-1,1]:
		k.oval(Vector3(s*1.97,0,3.83),Vector3(.86,.92,.44),ink)
		k.oval(Vector3(s*1.97,.04,4.17),Vector3(.49,.68,.17),["674638","c66321","178884"][species])
		k.oval(Vector3(s*1.97-.17,.35,4.36),Vector3(.22,.23,.13),"fff6da")
	var eyes:=k.finish(parent,"",Vector3(0,-.44,0))
	if not helmet and cut!=7:locks(parent,hair,cut,w)
	return eyes

static func locks(parent:Node3D,hair:String,cut:int,w:float):
	var k:=Form.new()
	var shine:=Color(hair).lightened(.16).to_html(false)
	var deep:=Color(hair).darkened(.23).to_html(false)
	k.oval(Vector3(0,2.97,-.32),Vector3(w+1.,2.48,4.98),hair)
	k.oval(Vector3(0,.22,-2.66),Vector3(w+.18,4.04,2.55),deep)
	for s in [-1,1]:
		k.oval(Vector3(s*(w-.24),1.63,1.08),Vector3(.99,2.16,2.84),hair)
		if cut==8:k.oval(Vector3(4.12*s,4.65,-1),Vector3.ONE*2.35,hair)
	if cut==1:
		for i in 6:k.bone(Vector3(0,3,3-i*1.22),Vector3(0,8-i*.35,1-i*1.32),1.91,.19,hair if i%2 else shine)
	elif cut==3:
		k.oval(Vector3(0,5,-2.5),Vector3(2.5,.87,2.6),"d19b54")
		k.oval(Vector3(0,6.76,-2.8),Vector3(3.2,2.46,3.01),hair)
	elif cut==4:
		for i in 8:k.oval(Vector3(.55*(1 if i%2 else -1),2.2-i*1.46,-4.31-.43*i),Vector3.ONE*(1.92-i*.095),hair if i%2 else shine)
		k.oval(Vector3(0,-8.65,-7.75),Vector3.ONE*1.15,"efa746")
	elif cut==5:
		for i in 13:k.oval(Vector3(cos(i*2.4)*4.05,3.51+sin(i*3.8),sin(i*2.4)*3.48),Vector3.ONE*1.97,shine if i%4==0 else hair)
	if cut==2:
		for i in 7:k.bone(Vector3(i*1.28-3.84,2,-3.13),Vector3(i*1.53-4.6,-8.21+absf(3-i),-6.1),1.89,.91,shine if i%3==0 else hair)
	for i in 6:
		var x:=i*1.43-3.57
		var shift:=2.61 if cut==6 else .4
		var end:=.03+absf(x)*.36 if cut==6 else 1.33+.44*sin(i*4.7)
		if cut in [1,3,4,8]:end+=.94
		k.sweep([Vector3(x*.78,4.36,1.19),Vector3(x,3.5,3.05-absf(x)*.18),Vector3(x-shift*.49,lerpf(3.5,end,.55),4.22-absf(x)*.19),Vector3(x-shift,end,4.8-absf(x)*.21)],[1.46,1.39,1.04,.05],shine if i%3==0 else hair,8,.7)
	k.finish(parent)
