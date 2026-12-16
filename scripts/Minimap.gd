extends Control

# Minimap: visited rooms are coloured by type, rooms adjacent to visited ones
# appear as dim outlines, corridors between visited rooms are drawn, and the
# current room carries a white frame + dot.

const CELL := 16.0
const GAP := 4.0

var floor_data: Dictionary = {}
var visited: Dictionary = {}
var current_index: int = 0

func update_data(data: Dictionary, visited_map: Dictionary, current: int) -> void:
	floor_data = data
	visited = visited_map
	current_index = current
	queue_redraw()

func _cell_pos(r: Dictionary) -> Vector2:
	return Vector2(float(int(r.get("gx", 0))) * (CELL + GAP), float(int(r.get("gy", 0))) * (CELL + GAP))

func _dir_offset(d: String) -> Vector2:
	if d == "e":
		return Vector2(CELL + GAP, 0)
	if d == "w":
		return Vector2(-(CELL + GAP), 0)
	if d == "s":
		return Vector2(0, CELL + GAP)
	return Vector2(0, -(CELL + GAP))

func _draw() -> void:
	if floor_data.is_empty():
		return
	var rooms: Array = floor_data.get("rooms", [])
	var half := Vector2(CELL / 2.0, CELL / 2.0)

	# 1. corridors
	for r in rooms:
		var idx: int = int(r.get("index", 0))
		if not visited.has(idx):
			continue
		var p := _cell_pos(r)
		var nb: Dictionary = r.get("neighbors", {})
		for d in nb.keys():
			var nidx: int = int(nb[d])
			if nidx < 0:
				continue
			var off := _dir_offset(str(d))
			var known: bool = visited.has(nidx)
			var col := Color(0.55, 0.47, 0.78, 0.9) if known else Color(0.3, 0.26, 0.42, 0.65)
			draw_line(p + half, p + off + half, col, 2.0)

	# 2. rooms next door to explored rooms (dim outlines)
	for r in rooms:
		var idx2: int = int(r.get("index", 0))
		if visited.has(idx2):
			continue
		var adjacent := false
		for r2 in rooms:
			var i2: int = int(r2.get("index", 0))
			if not visited.has(i2):
				continue
			var nb2: Dictionary = r2.get("neighbors", {})
			for d2 in nb2.keys():
				if int(nb2[d2]) == idx2:
					adjacent = true
					break
			if adjacent:
				break
		if not adjacent:
			continue
		var p2 := _cell_pos(r)
		draw_rect(Rect2(p2, Vector2(CELL, CELL)), Color(0.14, 0.12, 0.22, 0.9), true)
		draw_rect(Rect2(p2, Vector2(CELL, CELL)), Color(0.42, 0.36, 0.6, 0.85), false, 1.5)

	# 3. explored rooms
	for r in rooms:
		var idx3: int = int(r.get("index", 0))
		if not visited.has(idx3):
			continue
		var p3 := _cell_pos(r)
		var t: String = str(r.get("type", "combat"))
		var col2 := Color(0.42, 0.36, 0.58)
		if t == "boss":
			col2 = Color(0.9, 0.35, 0.95)
		elif t == "elite":
			col2 = Color(0.95, 0.78, 0.35)
		elif t == "shrine":
			col2 = Color(0.45, 0.9, 0.55)
		elif t == "treasure":
			col2 = Color(0.95, 0.85, 0.45)
		elif t == "start":
			col2 = Color(0.5, 0.8, 1.0)
		draw_rect(Rect2(p3, Vector2(CELL, CELL)), col2, true)
		if idx3 == current_index:
			draw_rect(Rect2(p3 - Vector2(2, 2), Vector2(CELL + 4, CELL + 4)), Color(1, 1, 1, 0.95), false, 2.0)
			draw_circle(p3 + half, 2.5, Color(1, 1, 1, 0.95))
