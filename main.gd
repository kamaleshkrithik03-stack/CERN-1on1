extends Node3D
const RING_LENGTH := 26659 # im so used to python GDscripts is def different
const SEGMENT_SPACING := 60 #idk corrding to scaling 60 seems ok

@export var ring_path: Path3D
@export var visuals_parent: Node3D
@export var segment_scene: PackedScene
@export var particle_mesh: Node3D
@export var sim_time_scale:= 0.05

var distance_m := 0
var energy_gev := 450 #gigaelectronvolts if ur wondering
func _ready() -> void:
	_populate_segments()

func _physics_process(delta: float) -> void:
	energy_gev = minf(energy_gev + 150 * sim_time_scale * delta, 6800)
	var beta := _calc_beta(energy_gev)
	var speed_mps = 299792458 * beta
	distance_m = fposmod(distance_m + speed_mps * sim_time_scale * delta, RING_LENGTH)
	
	if ring_path and ring_path.curve and particle_mesh:
		var xform := ring_path.curve.sample_baked_with_rotation(distance_m, true, true)
		particle_mesh.global_transform = ring_path.global_transform * xform
func _populate_segments() -> void:
	if not ring_path or not ring_path.curve or not visuals_parent or not segment_scene:
		return
	var count := int(RING_LENGTH / SEGMENT_SPACING)
	for i in range(count):
		var seg := segment_scene.instantiate() as Node3D
		visuals_parent.add_child(seg)
		var xform := ring_path.curve.sample_baked_with_rotation(i * SEGMENT_SPACING, true, true)
		seg.global_transform = ring_path.global_transform * xform
func _calc_beta(e_gev: float) -> float:
	var m_gev := 0.938272
	var gamma := maxf(e_gev / m_gev, 1)
	return sqrt(maxf(1 - 1 / (gamma * gamma), 0))
