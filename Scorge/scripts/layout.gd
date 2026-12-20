extends RefCounted

const SIZE = 31
const START = Vector2i(5,5)
const EXIT = Vector2i(25,25)
const CAMP = Vector2i(15,15)

static func generate(rng: RandomNumberGenerator, region: int, boss: bool) -> Dictionary:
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
