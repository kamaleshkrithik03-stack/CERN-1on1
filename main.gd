extends Node3D

const RING_LENGTH := 26659.0 # im so used to python GDscripts is def different
const VISUAL_SCALE := 0.01
const SEGMENT_SPACING := 400.0 #idk corrding to scaling 60 seems ok

@export var ring_path: Path3D
@export var visuals_parent: Node3D
@export var segment_scene: PackedScene
@export var particle_mesh: Node3D
@export var sim_time_scale := 0.05

var distance_m := 0.0
var energy_gev := 450.0 #gigaelectronvolts if ur wondering

func _ready() -> void:
	_clear_visuals()
	_populate_segments()

func _physics_process(delta: float) -> void:
	energy_gev = minf(energy_gev + 150.0 * sim_time_scale * delta, 6800.0)
	var beta := _calc_beta(energy_gev)
	var speed_mps := 299792458.0 * beta
	distance_m = fposmod(distance_m + speed_mps * sim_time_scale * delta, RING_LENGTH)

	if ring_path and ring_path.curve and particle_mesh:
		var visual_dist := distance_m * VISUAL_SCALE
		var xform := ring_path.curve.sample_baked_with_rotation(visual_dist, true, true)
		particle_mesh.global_position = ring_path.to_global(xform.origin)

func _clear_visuals() -> void:
	if not visuals_parent:
		return
	for child in visuals_parent.get_children():
		child.queue_free()

func _populate_segments() -> void:
	if not ring_path or not ring_path.curve or not visuals_parent or not segment_scene:
		return
	var count := int(RING_LENGTH / SEGMENT_SPACING)
	for i in range(count):
		var seg := segment_scene.instantiate() as Node3D
		visuals_parent.add_child(seg)
		seg.scale = Vector3.ONE
		var visual_dist := float(i) * SEGMENT_SPACING * VISUAL_SCALE
		var xform := ring_path.curve.sample_baked_with_rotation(visual_dist, true, true)
		seg.global_position = ring_path.to_global(xform.origin)
		# Orient along the ring tangent without scaling the segment up
		var tangent := (ring_path.to_global(xform.origin + xform.basis.z) - seg.global_position).normalized()
		if tangent.length() > 0.001:
			seg.look_at(seg.global_position + tangent, Vector3.UP)

func _calc_beta(e_gev: float) -> float:
	var m_gev := 0.938272
	var gamma := maxf(e_gev / m_gev, 1.0)
	return sqrt(maxf(1.0 - 1.0 / (gamma * gamma), 0.0))
