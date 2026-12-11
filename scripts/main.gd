
extends Node3D

const CarController = preload("res://scripts/car_controller.gd")
const HUD = preload("res://scripts/hud.gd")
const Garage = preload("res://scripts/garage.gd")
const Weather = preload("res://scripts/weather_system.gd")
const Traffic = preload("res://scripts/traffic_ai.gd")

var car: VehicleBody3D
var hud: CanvasLayer
var garage: Control
var weather: Node
var traffic_nodes: Array[Node3D] = []

var paused := false
var camera_mode := 0
var current_car := 0


func _ready() -> void:
    _build_environment()
    _build_road()
    _build_player_car()
    _build_traffic()
    _build_ui()
    _build_weather()

    Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)


func _process(_delta: float) -> void:
    if Input.is_action_just_pressed("ui_cancel"):
        paused = not paused
        get_tree().paused = paused

        if is_instance_valid(hud):
            hud.set_pause(paused)

    if Input.is_action_just_pressed("ui_accept"):
        _switch_camera()


func _build_environment() -> void:
    var world := WorldEnvironment.new()

    var env := Environment.new()
    env.background_mode = Environment.BG_SKY
    env.sky = Sky.new()
    env.sky.sky_material = ProceduralSkyMaterial.new()

    env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
    env.ambient_light_color = Color(0.68, 0.72, 0.78)
    env.ambient_light_energy = 0.75

    env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
    env.tonemap_exposure = 1.0

    world.environment = env
    add_child(world)

    var sun := DirectionalLight3D.new()
    sun.rotation_degrees = Vector3(-48, -25, 0)
    sun.light_energy = 1.25
    sun.shadow_enabled = true

    add_child(sun)


func _build_road() -> void:
    var ground := _box(
        Vector3(0, -0.65, 0),
        Vector3(180, 1, 800),
        Color(0.13, 0.34, 0.16)
    )
    add_child(ground)

    var road := _box(
        Vector3(0, -0.08, 0),
        Vector3(15, 0.18, 800),
        Color(0.12, 0.12, 0.13)
    )
    add_child(road)

    for x in [-7.2, 7.2]:
        var line := _box(
            Vector3(x, 0.02, 0),
            Vector3(0.16, 0.04, 800),
            Color(0.92, 0.92, 0.82)
        )
        add_child(line)

    for z in range(-390, 400, 16):
        add_child(
            _box(
                Vector3(0, 0.025, z),
                Vector3(0.18, 0.04, 7),
                Color(0.9, 0.88, 0.72)
            )
        )

    for z in range(-380, 400, 24):
        for side in [-1, 1]:
            var tree := _make_tree()
            tree.position = Vector3(
                side * randf_range(12, 30),
                0,
                z + randf_range(-5, 5)
            )
            add_child(tree)

    for z in range(-350, 380, 90):
        var building := _box(
            Vector3(-randf_range(30, 55), 7, z),
            Vector3(
                randf_range(12, 22),
                14,
                randf_range(14, 24)
            ),
            Color(0.42, 0.43, 0.46)
        )
        add_child(building)


func _build_player_car() -> void:
    car = VehicleBody3D.new()
    car.name = "PlayerCar"
    car.mass = 1250
    car.linear_damp = 0.08
    car.angular_damp = 0.7
    car.position = Vector3(0, 1.1, 0)

    car.set_script(CarController)
    add_child(car)

    _add_car_body(car, Color(0.65, 0.08, 0.07))

    _add_wheel(car, Vector3(-0.92, -0.25, -1.35), true)
    _add_wheel(car, Vector3(0.92, -0.25, -1.35), true)
    _add_wheel(car, Vector3(-0.92, -0.25, 1.35), false)
    _add_wheel(car, Vector3(0.92, -0.25, 1.35), false)

    var camera := Camera3D.new()
    camera.name = "ChaseCamera"
    camera.position = Vector3(0, 4.2, 8.5)
    camera.rotation_degrees = Vector3(-14, 180, 0)
    camera.current = true
    car.add_child(camera)

    var cockpit := Camera3D.new()
    cockpit.name = "CockpitCamera"
    cockpit.position = Vector3(0, 0.62, -0.25)
    cockpit.rotation_degrees = Vector3(0, 180, 0)
    cockpit.current = false
    car.add_child(cockpit)


func _add_car_body(parent: Node3D, color: Color) -> void:
    var model_resource = null

    if ResourceLoader.exists("res://assets/cars/realistic_modern_sedan.glb"):
        model_resource = load("res://assets/cars/realistic_modern_sedan.glb")

    if model_resource is PackedScene:
        var model: Node3D = model_resource.instantiate()
        model.name = "CC0_Realistic_Modern_Sedan"
        model.scale = Vector3.ONE * 2.3
        model.rotation_degrees.y = 180.0
        model.position = Vector3(0, -0.18, 0)
        parent.add_child(model)

    else:
        var mat := StandardMaterial3D.new()
        mat.albedo_color = color
        mat.metallic = 0.72
        mat.roughness = 0.24

        var shell := MeshInstance3D.new()
        var mesh := BoxMesh.new()
        mesh.size = Vector3(1.9, 0.62, 4.1)
        shell.mesh = mesh
        shell.material_override = mat
        shell.position = Vector3(0, 0.05, 0)
        parent.add_child(shell)

        var cabin := MeshInstance3D.new()
        var cab := BoxMesh.new()
        cab.size = Vector3(1.55, 0.65, 1.85)
        cabin.mesh = cab

        var glass := StandardMaterial3D.new()
        glass.albedo_color = Color(0.055, 0.09, 0.12, 0.88)
        glass.metallic = 0.35
        glass.roughness = 0.12

        cabin.material_override = glass
        cabin.position = Vector3(0, 0.62, 0.15)
        parent.add_child(cabin)


func _add_wheel(parent: VehicleBody3D, pos: Vector3, front: bool) -> void:
    var wheel := VehicleWheel3D.new()

    wheel.position = pos
    wheel.use_as_steering = front
    wheel.use_as_traction = not front

    wheel.wheel_radius = 0.36
    wheel.wheel_rest_length = 0.18
    wheel.suspension_travel = 0.22
    wheel.suspension_stiffness = 28.0
    wheel.damping_compression = 0.4
    wheel.damping_relaxation = 0.55
    wheel.wheel_friction_slip = 3.2

    parent.add_child(wheel)

    var visual := MeshInstance3D.new()
    var cylinder := CylinderMesh.new()

    cylinder.top_radius = 0.35
    cylinder.bottom_radius = 0.35
    cylinder.height = 0.22

    visual.mesh = cylinder
    visual.rotation_degrees.z = 90

    var rubber := StandardMaterial3D.new()
    rubber.albedo_color = Color(0.025, 0.025, 0.028)

    visual.material_override = rubber
    wheel.add_child(visual)


func _build_traffic() -> void:
    var positions := [-3.5, 3.5, -1.8, 1.8, 0.0]

    var colors := [
        Color(0.12, 0.2, 0.55),
        Color(0.65, 0.65, 0.68),
        Color(0.08, 0.08, 0.09),
        Color(0.7, 0.55, 0.08),
        Color(0.1, 0.4, 0.25)
    ]

    for i in range(5):
        var traffic := VehicleBody3D.new()

        traffic.name = "Traffic_%d" % i
        traffic.position = Vector3(
            positions[i],
            0.9,
            -45.0 - i * 65.0
        )
        traffic.mass = 1100
        traffic.set_script(Traffic)

        add_child(traffic)
        _add_car_body(traffic, colors[i])

        for p in [
            Vector3(-0.85, -0.2, -1.2),
            Vector3(0.85, -0.2, -1.2),
            Vector3(-0.85, -0.2, 1.2),
            Vector3(0.85, -0.2, 1.2)
        ]:
            _add_wheel(
                traffic,
                p,
                abs(p.z) > 0.5 and p.z < 0
            )

        traffic_nodes.append(traffic)


func _build_ui() -> void:
    hud = CanvasLayer.new()
    hud.set_script(HUD)
    add_child(hud)

    garage = Control.new()
    garage.set_script(Garage)
    garage.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    add_child(garage)

    garage.car_selected.connect(_on_car_selected)

    hud.camera_pressed.connect(_switch_camera)
    hud.reset_pressed.connect(_reset_car)
    hud.weather_pressed.connect(_toggle_weather)
    hud.headlights_pressed.connect(_toggle_lights)


func _build_weather() -> void:
    weather = Weather.new()
    add_child(weather)


func _switch_camera() -> void:
    if not is_instance_valid(car):
        return

    camera_mode = (camera_mode + 1) % 2

    var chase := car.get_node_or_null("ChaseCamera")
    var cockpit := car.get_node_or_null("CockpitCamera")

    if chase is Camera3D:
        chase.current = camera_mode == 0

    if cockpit is Camera3D:
        cockpit.current = camera_mode == 1


func _reset_car() -> void:
    if not is_instance_valid(car):
        return

    car.global_position = Vector3(0, 1.1, 0)
    car.rotation = Vector3.ZERO
    car.linear_velocity = Vector3.ZERO
    car.angular_velocity = Vector3.ZERO


func _toggle_weather() -> void:
    if is_instance_valid(weather):
        if weather.has_method("toggle_rain"):
            weather.call("toggle_rain")
        else:
            push_warning("Weather script has no toggle_rain() method.")


func _toggle_lights() -> void:
    if not is_instance_valid(car):
        return

    var lights := car.get_node_or_null("Headlights")

    if lights:
        lights.queue_free()

    else:
        var group := Node3D.new()
        group.name = "Headlights"
        car.add_child(group)

        for x in [-0.6, 0.6]:
            var light := SpotLight3D.new()

            light.position = Vector3(x, 0.1, -2.0)
            light.rotation_degrees = Vector3(-4, 180, 0)
            light.light_energy = 2.8
            light.spot_range = 35

            group.add_child(light)


func _on_car_selected(index: int) -> void:
    current_car = index

    var colors := [
        Color(0.65, 0.08, 0.07),
        Color(0.08, 0.12, 0.18),
        Color(0.72, 0.72, 0.74),
        Color(0.08, 0.28, 0.16),
        Color(0.65, 0.48, 0.12),
        Color(0.12, 0.12, 0.13)
    ]

    if not is_instance_valid(car):
        return

    var body := car.get_node_or_null("CC0_Realistic_Modern_Sedan")

    if body == null:
        body = car.get_child(0) if car.get_child_count() > 0 else null

    if body is MeshInstance3D:
        var material := StandardMaterial3D.new()
        material.albedo_color = colors[index % colors.size()]
        material.metallic = 0.72
        material.roughness = 0.24
        body.material_override = material


func _box(pos: Vector3, size: Vector3, color: Color) -> MeshInstance3D:
    var m := MeshInstance3D.new()
    var mesh := BoxMesh.new()

    mesh.size = size
    m.mesh = mesh

    var mat := StandardMaterial3D.new()
    mat.albedo_color = color
    mat.roughness = 0.82

    m.material_override = mat
    m.position = pos

    return m


func _make_tree() -> Node3D:
    var root := Node3D.new()

    var trunk := MeshInstance3D.new()
    var tm := CylinderMesh.new()

    tm.top_radius = 0.18
    tm.bottom_radius = 0.28
    tm.height = 2.2

    trunk.mesh = tm
    trunk.position.y = 1.1

    var bark := StandardMaterial3D.new()
    bark.albedo_color = Color(0.24, 0.13, 0.07)

    trunk.material_override = bark
    root.add_child(trunk)

    var crown := MeshInstance3D.new()
    crown.mesh = SphereMesh.new()
    crown.scale = Vector3(1.3, 1.8, 1.3)
    crown.position.y = 3.0

    var leaf := StandardMaterial3D.new()
    leaf.albedo_color = Color(0.08, randf_range(0.22, 0.36), 0.1)

    crown.material_override = leaf
    root.add_child(crown)

    return root
