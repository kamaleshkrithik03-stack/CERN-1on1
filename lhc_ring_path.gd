@tool
extends Path3D
const LENGTH := 2665.9 #ik i promised 1-on-1 but my GPU is cooked
@export var rebuild_ring := false : set = _set_rebuild_ring 
func _set_rebuild_ring(value: bool) -> void:
	if not value:
		return
	rebuild_ring = false
	build_lhc_ring()
func build_lhc_ring() -> void:
	var c := Curve3D.new()
	c.bake_interval = 0.5
	var octants := 8
	var arc_points := 6
	
	var segments := 64
	for i in range(segments):
		var angle := (TAU * float(i)) / float(segments)
		var pos := Vector3(cos(angle), 0, sin(angle))
		var tangent := Vector3(-sin(angle), 0, cos(angle)) * (TAU / float(segments)) * 0.35
		c.add_point(pos, -tangent, tangent)
	c.closed = true
	curve = c
	var actual_len := curve.get_baked_length()
	if actual_len > 0:
		var scale_factor := LENGTH / actual_len
		scale = Vector3(scale_factor, 1, scale_factor)
	print("scaled ring length: ", curve.get_baked_length() * scale.x, "m")
	
