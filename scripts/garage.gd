extends Control

signal car_selected(index: int)

var car_names := [
    "SPORT SEDAN", "EXECUTIVE SEDAN", "GRAND TOURER",
    "RALLY COUPE", "OFFROAD SUV", "TRACK COUPE"
]

func _ready() -> void:
    var panel := Panel.new()
    panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
    panel.offset_left = -260
    panel.offset_right = 260
    panel.offset_top = -190
    panel.offset_bottom = 190
    add_child(panel)
    var title := Label.new()
    title.text = "REAL DRIVE MOBILE  |  GARAGE"
    title.position = Vector2(24, 18)
    title.add_theme_font_size_override("font_size", 22)
    panel.add_child(title)
    for i in range(car_names.size()):
        var b := Button.new()
        b.text = car_names[i]
        b.position = Vector2(24 + (i % 2) * 225, 72 + int(i / 2) * 78)
        b.size = Vector2(205, 58)
        b.pressed.connect(func(): car_selected.emit(i); visible = false)
        panel.add_child(b)
    var close := Button.new()
    close.text = "DRIVE"
    close.position = Vector2(180, 315)
    close.size = Vector2(80, 42)
    close.pressed.connect(func(): visible = false)
    panel.add_child(close)
    var note := Label.new()
    note.text = "Original placeholder vehicles. Add licensed GLB/GLTF assets in assets/cars."
    note.position = Vector2(22, 318)
    note.add_theme_font_size_override("font_size", 11)
    panel.add_child(note)
