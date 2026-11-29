extends Node3D

const RING_LENGTH := 26659.0 # im so used to python GDscripts is def different
const VISUAL_SCALE := 0.01
const SEGMENT_SPACING := 400.0 #idk corrding to scaling 60 seems ok

@export var ring_path: Path3D
@export var visuals_parent: Node3D
@export var segment_scene: PackedScene
@export var particle_mesh: Node3D
@export var camera: Camera3D
@export var sim_time_scale := 0.05
@export var cam_move_speed := 80.0

var distance_m := 0.0
var energy_gev := 450.0 #gigaelectronvolts if ur wondering

func _ready() -> void:
	_clear_visuals()
	_populate_segments()

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_C and camera:
			print("Camera pos: ", camera.global_position)
		elif event.keycode == KEY_F:
			focus_ring_center()

func _physics_process(delta: float) -> void:
	energy_gev = minf(energy_gev + 150.0 * sim_time_scale * delta, 6800.0)
	var beta := _calc_beta(energy_gev)
	var speed_mps := 299792458.0 * beta
	distance_m = fposmod(distance_m + speed_mps * sim_time_scale * delta, RING_LENGTH)

	if ring_path and ring_path.curve and particle_mesh:
		var frac := distance_m / RING_LENGTH
		var curve_dist := frac * ring_path.curve.get_baked_length()
		var xform := ring_path.curve.sample_baked_with_rotation(curve_dist, true, true)
		particle_mesh.global_position = ring_path.to_global(xform.origin)

	_move_camera_runtime(delta)

func _move_camera_runtime(delta: float) -> void:
	if not camera:
		return
	var move_dir := Vector3.ZERO
	if Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT):
		move_dir.x -= 1.0
	if Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT):
		move_dir.x += 1.0
	if Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP):
		move_dir.z -= 1.0
	if Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN):
		move_dir.z += 1.0
	if Input.is_key_pressed(KEY_Q):
		move_dir.y -= 1.0
	if Input.is_key_pressed(KEY_E):
		move_dir.y += 1.0

	if move_dir != Vector3.ZERO:
		var speed := cam_move_speed * (2.5 if Input.is_key_pressed(KEY_SHIFT) else 1.0)
		camera.global_position += move_dir.normalized() * speed * delta

func set_camera_xyz(x: float, y: float, z: float) -> void:
	if camera:
		camera.global_position = Vector3(x, y, z)

func focus_ring_center() -> void:
	if not camera:
		return
	var center := ring_path.global_position if ring_path else Vector3.ZERO
	camera.look_at(center, Vector3.UP)

func _clear_visuals() -> void:
	if not visuals_parent:
		return
	for child in visuals_parent.get_children():
		child.queue_free()

func _populate_segments() -> void:
	if not ring_path or not ring_path.curve or not visuals_parent or not segment_scene:
		push_warning("missing export in main.gd: ring_path=%s, visuals_parent=%s, segment_scene=%s" % [ring_path, visuals_parent, segment_scene])
		return
	var count := int(RING_LENGTH / SEGMENT_SPACING)
	var baked_len := ring_path.curve.get_baked_length()
	for i in range(count):
		var seg := segment_scene.instantiate() as Node3D
		visuals_parent.add_child(seg)
		seg.scale = Vector3.ONE * 15
		var frac := fposmod((float(i) * SEGMENT_SPACING) / RING_LENGTH, 1.0)
		var curve_dist := frac * baked_len
		var xform := ring_path.curve.sample_baked_with_rotation(curve_dist, true, true)
		seg.global_position = ring_path.to_global(xform.origin)
		var tangent := (ring_path.to_global(xform.origin + xform.basis.z) - seg.global_position).normalized()
		if tangent.length() > 0.001:
			seg.look_at(seg.global_position + tangent, Vector3.UP)

	if camera and visuals_parent.get_child_count() > 0:
		var first_seg := visuals_parent.get_child(0) as Node3D
		if first_seg:
			camera.look_at(first_seg.global_position, Vector3.UP)

	print("Spawned %d segments evenly around ring (%d meshes per segment)" % [count, _count_meshes(segment_scene.instantiate())])

func _count_meshes(node: Node) -> int:
	var c := 0
	if node is MeshInstance3D and (node as MeshInstance3D).mesh != null:
		c += 1
	for child in node.get_children():
		c += _count_meshes(child)
	if node.get_parent() == null:
		node.queue_free()
	return c

func _calc_beta(e_gev: float) -> float:
	var m_gev := 0.938272
	var gamma := maxf(e_gev / m_gev, 1.0)
	return sqrt(maxf(1.0 - 1.0 / (gamma * gamma), 0.0))
