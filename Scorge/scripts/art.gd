extends RefCounted
# Small original pixel silhouettes on a 64 px canvas.
const HERO = [
"......gggg......",
".....gssssg.....",
"....gshhhssg....",
"....gsggggsg....",
"....gddddddg....",
"....gdwddwdg....",
".....gddddg...w.",
"....rrggggr..ww.",
"...rsrrrrrr..ws.",
"..gssgsssgsg.ws.",
"..ghsgsghgsg.ws.",
"..gddgsssggdggg.",
"..rddggbggdd.g..",
".rrrgsdddsgr....",
".rrrggdddggr....",
"..r.bbg.gbb.....",
"...gddg.gddg....",
"...gggg.gggg...."]
const BEAST = [
"..g.........g...",
"..gg..ggg..gg...",
"..ghggsssgghg...",
"...gsshhsssg....",
"..gsssssssssg...",
".gssgdddddgssg..",
".gsgdwwdwwdgsg..",
".gsgdddddddgsg..",
"..ggdhddhdggg...",
"..gsgsssssgrg...",
".gssgggrgggssg..",
".gshgsrrrsgshg..",
".gssggsssggssg..",
".gddgddgddgddg..",
"..gggddgddggg...",
"...gggg.gggg...."]
static func sprite(monster: bool, tint: Color) -> Texture2D:
	var image := Image.create(64,64,false,Image.FORMAT_RGBA8)
	var colors := {"g":Color("181622"),"s":tint,"h":tint.lightened(.42),"d":Color("292532"),"b":Color("e9b357"),"r":Color("b43f3f"),"w":Color("ffdb73") if monster else Color("fff5d3")}
	var rows: Array = BEAST if monster else HERO
	for y in rows.size():
		for x in rows[y].length():
			var key: String = rows[y][x]
			if colors.has(key):
				image.fill_rect(Rect2i(8+x*3,64-(rows.size()-y)*3,3,3),colors[key])
	return ImageTexture.create_from_image(image)
