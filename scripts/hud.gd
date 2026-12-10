extends CanvasLayer

signal camera_pressed
signal reset_pressed
signal weather_pressed
signal headlights_pressed

var speed_label: Label
var info_label: Label
var pause_panel: Panel
var pause_label: Label
var held := {}

func _ready() -> void:
    var root := Control.new()
    root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    add_child(root)
    speed_label = Label.new()
    speed_label.position = Vector2(24, 20)
    speed_label.add_theme_font_size_override("font_size", 30)
    root.add_child(speed_label)
    info_label = Label.new()
    info_label.position = Vector2(24, 60)
    info_label.add_theme_font_size_override("font_size", 18)
    root.add_child(info_label)
    _button(root, "◀", Vector2(35, -125), Vector2(82, 82), "steer_left")
    _button(root, "▶", Vector2(130, -125), Vector2(82, 82), "steer_right")
    _button(root, "BRAKE", Vector2(-215, -125), Vector2(92, 82), "brake")
    _button(root, "GAS", Vector2(-110, -125), Vector2(92, 82), "accelerate")
    _action_button(root, "CAM", Vector2(-115, 24), camera_pressed)
    _action_button(root, "RESET", Vector2(-115, 75), reset_pressed)
    _action_button(root, "RAIN", Vector2(-115, 126), weather_pressed)
    _action_button(root, "LIGHTS", Vector2(-115, 177), headlights_pressed)
    var hand := Button.new()
    hand.text = "HANDBRAKE"
    hand.anchor_left = 1
    hand.anchor_right = 1
    hand.anchor_top = 1
    hand.anchor_bottom = 1
    hand.offset_left = -220
    hand.offset_right = -25
    hand.offset_top = -225
    hand.offset_bottom = -175
    hand.button_down.connect(func(): Input.action_press("handbrake"))
    hand.button_up.connect(func(): Input.action_release("handbrake"))
    root.add_child(hand)

func _process(_delta: float) -> void:
    var car = get_parent().get_node_or_null("PlayerCar")
    if car:
        var speed := int(car.linear_velocity.length() * 3.6)
        speed_label.text = "%03d km/h" % speed
        info_label.text = "GEAR %d   RPM %d   DAMAGE %d%%" % [car.gear, int(car.rpm), int(car.damage)]

func _button(parent: Control, text_value: String, offset: Vector2, size_value: Vector2, action: String) -> void:
    var b := Button.new()
    b.text = text_value
    b.anchor_left = 0 if offset.x >= 0 else 1
    b.anchor_right = b.anchor_left
    b.anchor_top = 1
    b.anchor_bottom = 1
    b.offset_left = offset.x
    b.offset_right = offset.x + size_value.x
    b.offset_top = offset.y
    b.offset_bottom = offset.y + size_value.y
    b.button_down.connect(func(): Input.action_press(action))
    b.button_up.connect(func(): Input.action_release(action))
    parent.add_child(b)

func _action_button(parent: Control, text_value: String, offset: Vector2, signal_ref: Signal) -> void:
    var b := Button.new()
    b.text = text_value
    b.anchor_left = 1
    b.anchor_right = 1
    b.anchor_top = 0
    b.anchor_bottom = 0
    b.offset_left = offset.x
    b.offset_right = offset.x + 90
    b.offset_top = offset.y
    b.offset_bottom = offset.y + 42
    b.pressed.connect(func(): signal_ref.emit())
    parent.add_child(b)

func set_pause(value: bool) -> void:
    if value:
        get_tree().paused = true
    else:
        get_tree().paused = false
