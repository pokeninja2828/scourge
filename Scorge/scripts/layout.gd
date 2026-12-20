extends RefCounted

const SIZE = 31
const START = Vector2i(5,5)
const EXIT = Vector2i(25,25)
const CAMP = Vector2i(15,15)

static func generate(rng: RandomNumberGenerator, region: int, boss: bool,version:=6) -> Dictionary:
	if version>=5:
		var base:=realms(rng,region,boss)
		if version>=6 and not boss:expand(base,rng,region)
		return base
	var tiles := {}
	if boss:
		for x in range(3,28):
			for y in range(3,28):
				if x in [10,20] and y in [10,20]:
					continue
				tiles[Vector2i(x,y)] = true
		return tiles
	# A randomized spanning tree links nine rooms, then extra links create loops.
	var rooms: Array[Vector2i] = []
	for y in 3:
		for x in 3:
			var center := START + Vector2i(x,y)*10
			if x + y*3 not in [0,4,8]:
				center += Vector2i(rng.randi_range(-1,1),rng.randi_range(-1,1))
			rooms.append(center)
			var width := 4 if region == 4 else rng.randi_range(2,3)
			var height := 2 if region == 3 else rng.randi_range(2,3)
			for dx in range(-width,width+1):
				for dy in range(-height,height+1):
					var cell := center + Vector2i(dx,dy)
					if cell.x > 0 and cell.x < SIZE-1 and cell.y > 0 and cell.y < SIZE-1:
						tiles[cell] = true
	var visited := [0]
	var edges := []
	for i in 9:
		if i % 3 < 2:
			edges.append(Vector2i(i,i+1))
		if i < 6:
			edges.append(Vector2i(i,i+3))
	while visited.size() < 9:
		var options := []
		for edge: Vector2i in edges:
			if visited.has(edge.x) != visited.has(edge.y):
				options.append(edge)
		var chosen: Vector2i = options[rng.randi_range(0,options.size()-1)]
		visited.append(chosen.y if visited.has(chosen.x) else chosen.x)
		connect_rooms(tiles,rooms[chosen.x],rooms[chosen.y],rng)
		edges.erase(chosen)
	for edge: Vector2i in edges:
		if rng.randf() < [0.4,0.55,0.45,0.18,0.8][region]:
			connect_rooms(tiles,rooms[edge.x],rooms[edge.y],rng)
	return tiles

static func connect_rooms(tiles: Dictionary, a: Vector2i, b: Vector2i, rng: RandomNumberGenerator):
	var horizontal := rng.randf() < 0.5
	while a != b:
		tiles[a] = true
		tiles[a+Vector2i.ONE] = true
		tiles[a+Vector2i.RIGHT] = true
		tiles[a+Vector2i.DOWN] = true
		if (horizontal and a.x != b.x) or a.y == b.y:
			a.x += signi(b.x-a.x)
		else:
			a.y += signi(b.y-a.y)

static func room(tiles:Dictionary,center:Vector2i,w:int,h:int,shape:int):
	for x in range(-w,w+1):
		for y in range(-h,h+1):
			var p:=center+Vector2i(x,y)
			if p.x<1 or p.y<1 or p.x>29 or p.y>29:continue
			match shape:
				0:
					if abs(x)+abs(y)>maxi(w,h)+1:continue
				1:
					if abs(x)>1 and abs(y)>1:continue
				2:
					if Vector2(x/float(w),y/float(h)).length()>1.08:continue
				3:
					if abs(x)==w and abs(y)==h:continue
			tiles[p]=true

static func realms(rng:RandomNumberGenerator,region:int,boss:bool)->Dictionary:
	var tiles:={}
	if boss:
		room(tiles,CAMP,12,12,[0,3,2,1,4][region])
		for end in [START,EXIT]:
			room(tiles,end,2,2,4)
			for n in 11:room(tiles,Vector2i(Vector2(end).lerp(Vector2(CAMP),n/10.0).round()),2,2,2)
		if region==3:room(tiles,CAMP,8,8,2)
		for dir in [Vector2i(1,1),Vector2i(1,-1),Vector2i(-1,1),Vector2i(-1,-1)]:
			tiles.erase(CAMP+dir*(4+region%3))
		return tiles
	var points:=[]
	for j in 3:
		for i in 3:
			var center:=START+Vector2i(i,j)*10
			if i!=j:
				center+=Vector2i(rng.randi_range(-2,2),rng.randi_range(-2,2))
			points.append(center)
			var w:=rng.randi_range(3,5)
			var h:=rng.randi_range(3,4)
			match region:
				0:
					room(tiles,center,w,h,2)
					for k in 3:
						var off:=Vector2i(rng.randi_range(-2,2),rng.randi_range(-2,2))
						room(tiles,center+off,2,2,0)
				1:
					room(tiles,center,w,h,3)
					for x in [-2,2]:
						for y in [-2,2]:tiles.erase(center+Vector2i(x,y))
				2:
					room(tiles,center,4,4,0)
					if rng.randf()<.5:room(tiles,center,5,5,1)
				3:
					room(tiles,center,w,3,2)
					room(tiles,center+Vector2i(1,2),2,2,2)
				4:
					room(tiles,center,w,h,4)
					if i!=j:room(tiles,center,5,5,1)
	room(tiles,START,2,2,4)
	room(tiles,CAMP,2,2,4)
	room(tiles,EXIT,2,2,4)
	var edges:=[]
	for i in 9:
		if i%3<2:edges.append(Vector2i(i,i+1))
		if i<6:edges.append(Vector2i(i,i+3))
	var reached:=[0]
	while reached.size()<9:
		var valid:=edges.filter(func(e):return reached.has(e.x)!=reached.has(e.y))
		var edge:Vector2i=valid[rng.randi_range(0,valid.size()-1)]
		reached.append(edge.y if reached.has(edge.x) else edge.x)
		passage(tiles,points[edge.x],points[edge.y],region,rng)
		edges.erase(edge)
	for edge in edges:
		if rng.randf()<[.28,.55,.21,.22,.79][region]:passage(tiles,points[edge.x],points[edge.y],region,rng)
	return tiles

static func passage(tiles:Dictionary,a:Vector2i,b:Vector2i,region:int,rng:RandomNumberGenerator):
	if region in [1,4]:
		connect_rooms(tiles,a,b,rng)
		return
	var bend:Vector2=Vector2(b-a).normalized().orthogonal()*rng.randf_range(-1,1)
	var steps:=ceili(a.distance_to(b)*3)
	for i in steps+1:
		var t:=float(i)/steps
		var p:=Vector2(a).lerp(Vector2(b),t)
		if region!=2:p+=bend*sin(t*PI*(2 if region==3 else 1))*(2.4 if region==3 else 1.7)
		var cell:=Vector2i(p.round()).clamp(Vector2i(1,1),Vector2i(28,28))
		for off in [Vector2i.ZERO,Vector2i.RIGHT,Vector2i.DOWN,Vector2i.ONE]:tiles[cell+off]=true

static func expand(tiles:Dictionary,rng:RandomNumberGenerator,region:int):
	# A bent outer gallery joins multiple inner chambers. Vary its cross-links by seed.
	var last:=nearest(tiles,Vector2i(25,5))
	var finish:=nearest(tiles,Vector2i(5,25))
	for anchor in [Vector2i(35,5),Vector2i(35,15),Vector2i(35,25),Vector2i(35,35),Vector2i(25,35),Vector2i(15,35),Vector2i(5,35)]:
		var center:Vector2i=anchor+Vector2i(rng.randi_range(-1,1),rng.randi_range(-1,1))
		var shape:Dictionary={}
		room(shape,CAMP,rng.randi_range(2,4),rng.randi_range(2,4),(region+rng.randi_range(0,3))%5)
		for p in shape:tiles[center+p-CAMP]=true
		var bend:=Vector2i((last+center)/2)+Vector2i(rng.randi_range(-3,3),rng.randi_range(-3,3))
		connect_rooms(tiles,last,bend,rng)
		connect_rooms(tiles,bend,center,rng)
		if rng.randf()<.32:connect_rooms(tiles,center,nearest(tiles,anchor.min(Vector2i(25,25))),rng)
		last=center
	connect_rooms(tiles,last,finish,rng)

static func nearest(tiles:Dictionary,p:Vector2i)->Vector2i:
	var answer:=START
	for cell:Vector2i in tiles:
		if cell.distance_squared_to(p)<answer.distance_squared_to(p):answer=cell
	return answer
