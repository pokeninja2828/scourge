extends Control

# The cast sheet follows Haven.NAMES, Corin, Encampment.PEOPLE, and the ledger.
# Creature cells follow Beast.NAMES. A survivor keeps their identity on rescue.
const CORIN=9
const CAMP=10
const LEDGER=15
const RESCUED=16
const BEAST=25
const CAST=preload("res://art/voices.webp")
const PEOPLE=preload("res://art/travelers.webp")
const MONSTERS=preload("res://art/bestiary.webp")
const BRASS=Color("9d774e")
const LINING=Color("15131c")
const LIGHT=Color("e0c99d")
var face_id:int

static func traveler(person:Dictionary)->int:
	var look:Dictionary=person.look
	var shade:int=look.get("hair",0)
	var column:=0 if shade in [0,3] else 1 if shade in [2,4] else 2
	return RESCUED+3*int(look.kind)+column

static func mount(parent:Control,id:int,pixels:=120)->Control:
	var image:=new()
	image.name="SpeakerPortrait"
	image.face_id=id
	image.custom_minimum_size=Vector2.ONE*pixels
	image.size_flags_vertical=Control.SIZE_SHRINK_CENTER
	image.size_flags_horizontal=Control.SIZE_SHRINK_CENTER
	image.mouse_filter=Control.MOUSE_FILTER_IGNORE
	image.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	parent.add_child(image)
	return image

func _draw():
	paint(self,face_id,Vector2.ZERO,size.x)

static func paint(canvas:CanvasItem,id:int,origin:Vector2,width:float,accent:=BRASS):
	var sheet:Texture2D=CAST
	var columns:=4
	var index:=id
	if id>=BEAST:
		sheet=MONSTERS
		columns=5
		index-=BEAST
	elif id>=RESCUED:
		sheet=PEOPLE
		columns=3
		index-=RESCUED
	var cell:=sheet.get_size()/columns
	var source:=Rect2(Vector2(index%columns,index/columns)*cell,cell)
	var frame:=Rect2(origin.round(),Vector2.ONE*width)
	canvas.draw_rect(frame,LINING)
	canvas.draw_rect(frame.grow(-1),accent,false,2)
	canvas.draw_texture_rect_region(sheet,frame.grow(-5),source)
	canvas.draw_rect(frame.grow(-5),Color("85532d"),false,1)
	for x in [0,1]:
		for y in [0,1]:
			var p:=frame.position+Vector2(x,y)*width
			var a:=Vector2(1-2*x,0)
			var b:=Vector2(0,1-2*y)
			canvas.draw_colored_polygon(PackedVector2Array([p,p+a*15,p+(a+b)*7,p+b*15]),BRASS)
			canvas.draw_line(p+a*14+b,p+b,LIGHT,2)
			canvas.draw_rect(Rect2(p+(a+b)*4-Vector2.ONE*2,Vector2.ONE*4),LINING)
