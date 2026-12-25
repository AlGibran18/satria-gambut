# environment/vfx/water_jet_3d.gd - Pancaran air nozzle yang mengenai petak sasaran, lengkap dengan kabut dan cipratan.
class_name WaterJet3D
extends Node3D

const FLIGHT_TIME: float = 0.34
const FALLBACK_DISTANCE: float = 5.0
const GRAVITY: float = 6.0

var stream: GPUParticles3D
var mist: GPUParticles3D
var splash: GPUParticles3D
var aim_target: Vector3 = Vector3.ZERO
var has_aim: bool = false

func _ready() -> void:
	stream = _emitter("Stream", 170, FLIGHT_TIME, Vector2(0.034, 0.70), preload("res://environment/vfx/water_streak.tres"))
	var stream_process: ParticleProcessMaterial = stream.process_material as ParticleProcessMaterial
	stream_process.particle_flag_align_y = true
	stream_process.spread = 1.6
	stream_process.scale_min = 0.6
	stream_process.scale_max = 1.25
	mist = _emitter("Mist", 26, FLIGHT_TIME, Vector2(0.26, 0.26), preload("res://environment/vfx/water_mist.tres"))
	var mist_process: ParticleProcessMaterial = mist.process_material as ParticleProcessMaterial
	mist_process.spread = 3.2
	mist_process.color = Color(1.0, 1.0, 1.0, 0.13)
	splash = _emitter("Splash", 44, 0.55, Vector2(0.62, 0.62), preload("res://environment/vfx/water_mist.tres"))
	splash.top_level = true
	var splash_process: ParticleProcessMaterial = splash.process_material as ParticleProcessMaterial
	splash_process.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_SPHERE
	splash_process.emission_sphere_radius = 0.28
	splash_process.direction = Vector3.UP
	splash_process.spread = 62.0
	splash_process.initial_velocity_min = 0.9
	splash_process.initial_velocity_max = 2.6
	splash_process.gravity = Vector3.DOWN * 5.0
	splash_process.color = Color(1.0, 1.0, 1.0, 0.42)
	EventBus.graphics_quality_changed.connect(_apply_quality)
	_apply_quality(int(GameState.current_graphics_quality))

func set_aim(world_target: Vector3, valid: bool) -> void:
	aim_target = world_target
	has_aim = valid

func set_spraying(spraying: bool) -> void:
	if spraying:
		_track_target()
	stream.emitting = spraying
	mist.emitting = spraying
	splash.emitting = spraying and has_aim

func _track_target() -> void:
	var target: Vector3 = aim_target if has_aim else global_position - global_basis.z.normalized() * FALLBACK_DISTANCE
	var launch: Vector3 = (target - global_position) / FLIGHT_TIME + Vector3.UP * GRAVITY * FLIGHT_TIME * 0.5
	var speed: float = launch.length()
	if speed < 0.5:
		return
	var direction: Vector3 = (global_basis.orthonormalized().inverse() * launch).normalized()
	for emitter: GPUParticles3D in [stream, mist]:
		var process: ParticleProcessMaterial = emitter.process_material as ParticleProcessMaterial
		process.direction = direction
		process.initial_velocity_min = speed * 0.97
		process.initial_velocity_max = speed * 1.03
	splash.global_position = target + Vector3.UP * 0.05

func _emitter(emitter_name: String, count: int, life: float, card_size: Vector2, material: Material) -> GPUParticles3D:
	var emitter: GPUParticles3D = GPUParticles3D.new()
	emitter.name = emitter_name
	emitter.amount = count
	emitter.lifetime = life
	emitter.emitting = false
	emitter.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	emitter.visibility_aabb = AABB(Vector3(-10.0, -6.0, -10.0), Vector3(20.0, 12.0, 20.0))
	var process: ParticleProcessMaterial = ParticleProcessMaterial.new()
	process.gravity = Vector3.DOWN * GRAVITY
	emitter.process_material = process
	var card: QuadMesh = QuadMesh.new()
	card.size = card_size
	card.material = material
	emitter.draw_pass_1 = card
	add_child(emitter)
	return emitter

func _apply_quality(quality: int) -> void:
	var ratios: Array[float] = [0.45, 0.75, 1.0, 1.0]
	var ratio: float = ratios[clampi(quality, 0, 3)]
	for emitter: GPUParticles3D in [stream, mist, splash]:
		emitter.amount_ratio = ratio
