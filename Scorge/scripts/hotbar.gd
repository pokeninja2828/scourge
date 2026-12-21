extends Control
var game
const TINT=["ed5659","6d9bff","54d5a6","b098c7","f3c569","f39c62"]
const NAMES=["Life","Mana","Stamina","Smoke","Bind","Food"]
func _draw():
	var font:=ThemeDB.fallback_font
	var gold:=Color("eec988")
	var ink:=Color("10101c")
	for k in 6:
		var px:=Vector2(k*112,0)
		var back:=Rect2(px,Vector2(107,54))
		draw_rect(back,Color("11121ff5"))
		draw_rect(back,Color("94724f") if game.d.items[k] else Color("454051"),false,1)
		draw_rect(back.grow(-4),Color("292837"),false,1)
		var color:=Color(TINT[k]) if game.d.items[k] else Color("49465b")
		var c:=px+Vector2(24,29)
		draw_circle(c,15,ink)
		if k<4:
			draw_rect(Rect2(c+Vector2(-4,-14),Vector2(8,9)),Color("c0cddd"))
			draw_rect(Rect2(c+Vector2(-5,-16),Vector2(10,5)),Color("b18753"))
			draw_circle(c,11,Color("b4b8c3"))
			draw_circle(c,9,color.darkened(.32))
			draw_circle(c+Vector2(-1,-1),7,color)
			draw_circle(c+Vector2(-4,-4),2,Color.WHITE)
		elif k==4:
			draw_arc(c,10,0,TAU,16,color,4)
			draw_colored_polygon(PackedVector2Array([c+Vector2(-6,-9),c+Vector2(0,-16),c+Vector2(6,-9),c+Vector2(0,-4)]),Color("95f7dd"))
		else:
			draw_line(c,c+Vector2(9,9),Color("ffeacc"),5)
			draw_circle(c+Vector2(-3,-3),10,color.darkened(.32))
			draw_circle(c+Vector2(-4,-5),8,color)
			draw_line(c+Vector2(-8,-4),c+Vector2(-3,-9),Color("ffe8a4"),2)
		draw_string(font,px+Vector2(43,22),NAMES[k],HORIZONTAL_ALIGNMENT_LEFT,-1,13,Color("e8e2dd"))
		draw_string(font,px+Vector2(43,42),str(k+1)+"   ×"+str(game.d.items[k]),HORIZONTAL_ALIGNMENT_LEFT,-1,14,gold)
		if game.drink>0 and k!=4 and game.d.items[k]:
			draw_circle(c,15,Color("0b0913df"))
			draw_arc(c,14,-PI*.5,TAU*game.drink/1.2-PI*.5,28,color,2.,true)
			draw_string(font,c-Vector2(11,-5),"%.1f"%game.drink,HORIZONTAL_ALIGNMENT_CENTER,22,12,Color.WHITE)
