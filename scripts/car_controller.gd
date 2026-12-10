extends VehicleBody3D

@export var engine_force_max := 1900.0
@export var brake_force := 75.0
@export var max_steering := 0.42
@export var steering_speed := 2.6
@export var top_speed_kmh := 190.0
@export var assist_enabled := true
var steering_target := 0.0
var headlights_on := false
var odometer := 0.0
var damage := 0.0
var gear := 1
var rpm := 900.0

func _physics_process(delta: float) -> void:
    var throttle := Input.get_action_strength("accelerate")
    var brake := Input.get_action_strength("brake")
    var left := Input.get_action_strength("steer_left")
    var right := Input.get_action_strength("steer_right")
    steering_target = clamp(right - left, -1.0, 1.0) * max_steering
    steering = move_toward(steering, steering_target, steering_speed * delta)
    var speed_kmh := linear_velocity.length() * 3.6
    engine_force = throttle * engine_force_max * (1.0 if speed_kmh < top_speed_kmh else 0.0)
    brake = brake * brake_force
    if Input.is_action_pressed("handbrake"):
        brake = brake_force * 1.8
    self.brake = brake
    if assist_enabled and speed_kmh > 100.0:
        steering *= 0.92
    odometer += linear_velocity.length() * delta / 1000.0
    rpm = clamp(900.0 + throttle * 5500.0 + abs(steering) * 300.0, 800.0, 6500.0)
    gear = clamp(int(speed_kmh / 38.0) + 1, 1, 6)
    if global_position.y < -10:
        global_position = Vector3(0, 2, 0)
        linear_velocity = Vector3.ZERO

func apply_damage(amount: float) -> void:
    damage = clamp(damage + amount, 0.0, 100.0)
    engine_force_max = lerp(1900.0, 700.0, damage / 100.0)
