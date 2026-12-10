extends Node

var rainy := false
var rain_particles: GPUParticles3D
var world: WorldEnvironment

func _ready() -> void:
    world = get_parent().get_node_or_null("WorldEnvironment")
    rain_particles = GPUParticles3D.new()
    rain_particles.amount = 450
    rain_particles.lifetime = 1.2
    rain_particles.emitting = false
    var mesh := BoxMesh.new()
    mesh.size = Vector3(0.025, 0.7, 0.025)
    var draw := MeshInstance3D.new()
    draw.mesh = mesh
    var mat := StandardMaterial3D.new()
    mat.albedo_color = Color(0.65, 0.75, 0.9, 0.55)
    mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
    draw.material_override = mat
    rain_particles.draw_pass_1 = mesh
    rain_particles.position = Vector3(0, 12, 0)
    rain_particles.visibility_aabb = AABB(Vector3(-35,-15,-35), Vector3(70,35,70))
    get_parent().add_child(rain_particles)

func toggle_rain() -> void:
    rainy = not rainy
    rain_particles.emitting = rainy
    if world and world.environment:
        world.environment.ambient_light_energy = 0.42 if rainy else 0.75
