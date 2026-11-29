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
	distance_m = fposmod(distance_m + speed_mps * )
