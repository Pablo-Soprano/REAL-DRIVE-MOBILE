extends VehicleBody3D

var cruise_speed := 11.0
var origin_z := 0.0

func _ready() -> void:
    origin_z = position.z

func _physics_process(_delta: float) -> void:
    engine_force = 350.0
    if global_position.z > 45.0:
        global_position.z = -360.0
        linear_velocity = Vector3(0,0,-cruise_speed)
