extends RefCounted
## The survey compresses the waterfront. Street pins and the player use the same grid.
const PLAN := preload("res://data/maps/tingen_world.json")

static func position_on_map(world_point: Vector2) -> Vector2:
	var plan: Dictionary = PLAN.data
	var rows: Array = plan.survey_rows
	var column := (world_point.x - 240.0) / float(plan.pitch[0])
	for i in range(1,rows.size()):
		if world_point.y <= float(rows[i].y) or i == rows.size()-1:
			var a: Dictionary = rows[i-1]
			var b: Dictionary = rows[i]
			var weight := clampf(inverse_lerp(float(a.y),float(b.y),world_point.y),0,1)
			return Vector2(lerpf(_longitude(a,column),_longitude(b,column),weight),lerpf(_latitude(a,column),_latitude(b,column),weight)).clamp(Vector2(0.01,0.01),Vector2(0.99,0.99))
	return Vector2.ZERO

static func _latitude(row: Dictionary,column: float) -> float:
	if not row.has("latitudes"):
		return row.lat
	var a := clampi(floori(column),0,row.latitudes.size()-2)
	return lerpf(row.latitudes[a],row.latitudes[a+1],column-a)

static func _longitude(row: Dictionary,column: float) -> float:
	if not row.has("columns"):
		return lerpf(row.west,row.east,column/5.0)
	var a := clampi(floori(column),0,row.columns.size()-2)
	return lerpf(row.columns[a],row.columns[a+1],column-a)

static func landmark_point(landmark: Dictionary) -> Vector2:
	var anchor: Dictionary = landmark.anchor
	var block: Dictionary = PLAN.data.blocks[anchor.block]
	return position_on_map(Vector2(block.origin[0]+anchor.point[0],block.origin[1]+anchor.point[1]))
