extends Node3D

const COUNTRIES := {
    "Nigeria": ["Port Harcourt", "Lagos", "Abuja"],
    "United States": ["New York", "Los Angeles", "Miami"],
    "United Kingdom": ["London", "Manchester"],
    "France": ["Paris", "Marseille"],
    "United Arab Emirates": ["Dubai", "Abu Dhabi"],
    "South Africa": ["Johannesburg", "Cape Town"],
    "Japan": ["Tokyo", "Osaka"],
    "Brazil": ["Rio de Janeiro", "Sao Paulo"]
}

var selected_gender := "Male"
var selected_outfit := "Streetwear"
var selected_hairstyle := "Short"
var selected_skin_tone := "Deep Brown"
var selected_country := "Nigeria"
var selected_city := "Port Harcourt"

var ui_layer: CanvasLayer
var screen_root: Control
var game_hud: Control
var player: CharacterBody3D
var camera: Camera3D
var car: CharacterBody3D
var in_car := false
var health := 100
var cash := 3000000
var npc_nodes: Array[Node3D] = []
var npc_directions: Array[Vector3] = []
var npc_health: Array[int] = []
var npc_hit_timers: Array[float] = []
var npc_knockback: Array[Vector3] = []
var npc_meshes: Array[MeshInstance3D] = []
var npc_materials: Array[StandardMaterial3D] = []
var npc_health_labels: Array[Label3D] = []
var combat_feedback := ""
var combat_feedback_timer := 0.0
var move_vector := Vector2.ZERO
var action_cooldown := 0.0
var camera_yaw := 0.0
var camera_pitch := -0.22
var is_sprinting := false
var is_crouching := false
var jump_requested := false
var is_aiming := false
var is_blocking := false
var dodge_timer := 0.0
var dodge_cooldown := 0.0
var aim_reticle: Label
var current_move_speed := 0.0
var character_animator: AnimationPlayer
var status_label: Label
var speed_label: Label
var intro_skipped := false
var intro_overlay: Control
var wanted_level := 0
var wanted_timer := 0.0
var police_node: Node3D
var wanted_label: Label
var police_spawn_delay := 0.0
var car_health := 100
var car_shell: MeshInstance3D
var traffic_nodes: Array[Node3D] = []
var traffic_speeds: Array[float] = []
var traffic_health: Array[int] = []
var traffic_colors: Array[Color] = []
var collision_cooldown := 0.0
var interaction_panel: PanelContainer
var interaction_message: Label
var mission_active := false
var mission_reward := 25000
var mission_stage := 0
var mission_target := Vector3.ZERO
var mission_marker: MeshInstance3D
var mission_origin := Vector3.ZERO
var story_mission_id := ""
var story_choice := ""
var story_flags: Dictionary = {}
var gang_nodes: Array[Node3D] = []
var gang_home_positions: Array[Vector3] = []
var gang_phase := 0.0
var gang_warning_timer := 0.0
var gang_encounter_cooldown := 0.0
var gang_encounters_started := 0
var gang_names: Array[String] = []
var gang_roster_size := 25
var gang_quest_progress: Dictionary = {}
var joined_gang := ""
var faction_reputation: Dictionary = {}
var faction_switch_locked := false
var social_contacts: Dictionary = {"Chika": 0, "Tari": 0, "Mimi": 0, "Derek": 0}
var social_last_talk := ""
var social_talk_cooldown := 0.0
var companion_contact := ""
var social_story_flags: Dictionary = {}
var social_messages: Dictionary = {"Chika": [], "Tari": [], "Mimi": [], "Derek": []}
var social_call_history: Array[Dictionary] = []
var faction_missions_completed: Array[String] = []
const SAVE_PATH := "user://afterlife_save.json"
var loaded_player_position := Vector3.ZERO
var has_loaded_position := false
var owned_home := false
var owned_outfits: Array[String] = ["Streetwear"]
var owned_vehicles: Array[String] = ["Starter Sedan"]
var selected_vehicle := "Starter Sedan"
var total_missions_completed := 0
var meals_purchased := 0
var first_aid_purchased := 0
var world_sun: DirectionalLight3D
var world_environment: Environment
var world_clock_minutes := 9.0 * 60.0
var weather_phase := 0.0
var current_weather := "CLEAR"
var weather_label: Label
var npc_pause_timers: Array[float] = []
var npc_walk_speeds: Array[float] = []
var npc_rigs: Array[Dictionary] = []
var player_rig: Dictionary = {}
var player_anim_phase := 0.0
var interior_active := false
var exterior_return_position := Vector3.ZERO
var interior_root: Node3D

var outfit_options := ["Streetwear", "Urban Black", "Sport Casual", "Denim Fit", "Luxury Casual",
    "Hoodie Style", "Classic Tee", "Track Suit", "Smart Casual", "Night Runner"]

func _ready() -> void:
    _build_ui()
    _play_intro()


func _play_intro() -> void:
    intro_skipped = false
    _clear_ui()
    intro_overlay = Control.new()
    intro_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    screen_root.add_child(intro_overlay)

    var black := ColorRect.new()
    black.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    black.color = Color(0.015, 0.018, 0.025, 1.0)
    intro_overlay.add_child(black)

    var sile := Label.new()
    sile.text = "SILE"
    sile.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    sile.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
    sile.add_theme_font_size_override("font_size", 82)
    sile.add_theme_color_override("font_color", Color(0.88, 0.76, 0.48))
    sile.position = Vector2(-1280, 0)
    sile.size = Vector2(1280, 720)
    intro_overlay.add_child(sile)

    var skip := Button.new()
    skip.text = "SKIP INTRO  ›"
    skip.position = Vector2(1080, 24)
    skip.size = Vector2(170, 48)
    skip.add_theme_font_size_override("font_size", 16)
    skip.pressed.connect(_skip_intro)
    intro_overlay.add_child(skip)

    var slide_in := create_tween()
    slide_in.tween_property(sile, "position:x", 0.0, 0.85).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
    await slide_in.finished
    if intro_skipped:
        return
    await get_tree().create_timer(1.15).timeout
    if intro_skipped:
        return
    var slide_out := create_tween()
    slide_out.tween_property(sile, "position:x", 1280.0, 0.65).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
    await slide_out.finished
    if intro_skipped:
        return

    _show_gang_cinematic()
    await get_tree().create_timer(3.6).timeout
    if intro_skipped:
        return
    _show_loading_cinematic()
    await get_tree().create_timer(2.8).timeout
    if intro_skipped:
        return
    _show_title()


func _skip_intro() -> void:
    intro_skipped = true
    _show_title()


func _show_gang_cinematic() -> void:
    for child in intro_overlay.get_children():
        child.queue_free()

    var backdrop := CinematicBackdrop.new()
    backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    intro_overlay.add_child(backdrop)

    var shade := ColorRect.new()
    shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    shade.color = Color(0.01, 0.015, 0.025, 0.30)
    intro_overlay.add_child(shade)

    var eyebrow := Label.new()
    eyebrow.text = "SILE-DEV ORIGINAL"
    eyebrow.position = Vector2(0, 70)
    eyebrow.size = Vector2(1280, 36)
    eyebrow.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    eyebrow.add_theme_font_size_override("font_size", 18)
    eyebrow.add_theme_color_override("font_color", Color(0.82, 0.72, 0.52))
    intro_overlay.add_child(eyebrow)

    var title := Label.new()
    title.text = "AFTERLIFE"
    title.position = Vector2(0, 500)
    title.size = Vector2(1280, 92)
    title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    title.add_theme_font_size_override("font_size", 76)
    title.add_theme_color_override("font_color", Color(0.95, 0.91, 0.82))
    intro_overlay.add_child(title)

    var tagline := Label.new()
    tagline.text = "YOUR CITY. YOUR RULES. YOUR STORY."
    tagline.position = Vector2(0, 590)
    tagline.size = Vector2(1280, 36)
    tagline.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    tagline.add_theme_font_size_override("font_size", 19)
    tagline.add_theme_color_override("font_color", Color(0.84, 0.78, 0.66))
    intro_overlay.add_child(tagline)


func _show_loading_cinematic() -> void:
    for child in intro_overlay.get_children():
        child.queue_free()

    var background := ColorRect.new()
    background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    background.color = Color(0.018, 0.023, 0.032, 1.0)
    intro_overlay.add_child(background)

    var title := Label.new()
    title.text = "AFTERLIFE"
    title.position = Vector2(0, 245)
    title.size = Vector2(1280, 100)
    title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    title.add_theme_font_size_override("font_size", 72)
    title.add_theme_color_override("font_color", Color(0.91, 0.79, 0.52))
    intro_overlay.add_child(title)

    var loading_text := Label.new()
    loading_text.text = "LOADING YOUR WORLD"
    loading_text.position = Vector2(0, 390)
    loading_text.size = Vector2(1280, 35)
    loading_text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    loading_text.add_theme_font_size_override("font_size", 18)
    loading_text.add_theme_color_override("font_color", Color(0.82, 0.84, 0.87))
    intro_overlay.add_child(loading_text)

    var bar_back := ColorRect.new()
    bar_back.position = Vector2(390, 445)
    bar_back.size = Vector2(500, 8)
    bar_back.color = Color(0.20, 0.22, 0.25)
    intro_overlay.add_child(bar_back)

    var bar_fill := ColorRect.new()
    bar_fill.position = Vector2(390, 445)
    bar_fill.size = Vector2(0, 8)
    bar_fill.color = Color(0.83, 0.69, 0.39)
    intro_overlay.add_child(bar_fill)

    var progress_tween := create_tween()
    progress_tween.tween_property(bar_fill, "size:x", 500.0, 2.5).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)


class CinematicBackdrop extends Control:
    func _draw() -> void:
        var w := size.x
        var h := size.y
        draw_rect(Rect2(Vector2.ZERO, size), Color(0.055, 0.075, 0.10))
        draw_rect(Rect2(0, h * 0.58, w, h * 0.42), Color(0.045, 0.05, 0.06))
        # Distant city skyline.
        for i in range(14):
            var bx := float(i) * (w / 14.0)
            var bw := w / 14.0 + 3.0
            var bh := 100.0 + float((i * 37) % 150)
            draw_rect(Rect2(bx, h * 0.58 - bh, bw, bh), Color(0.10, 0.13, 0.16))
            for row in range(3):
                draw_rect(Rect2(bx + 8, h * 0.58 - bh + 18 + row * 24, 5, 7), Color(0.55, 0.42, 0.25, 0.35))
        # Two rival crews shown as dark, non-graphic silhouettes.
        _draw_gang_member(Vector2(w * 0.28, h * 0.63), -1.0, Color(0.08, 0.10, 0.13))
        _draw_gang_member(Vector2(w * 0.42, h * 0.65), -1.0, Color(0.12, 0.13, 0.15))
        _draw_gang_member(Vector2(w * 0.70, h * 0.63), 1.0, Color(0.09, 0.09, 0.11))
        _draw_gang_member(Vector2(w * 0.84, h * 0.65), 1.0, Color(0.13, 0.11, 0.12))
        # Headlights and wet-street reflections.
        draw_circle(Vector2(w * 0.50, h * 0.77), 8, Color(0.95, 0.78, 0.48, 0.8))
        draw_circle(Vector2(w * 0.54, h * 0.77), 8, Color(0.95, 0.78, 0.48, 0.8))
        draw_rect(Rect2(w * 0.15, h * 0.88, w * 0.70, 2), Color(0.70, 0.62, 0.47, 0.18))

    func _draw_gang_member(origin: Vector2, facing: float, tint: Color) -> void:
        draw_circle(origin + Vector2(0, -92), 22, tint)
        draw_rect(Rect2(origin + Vector2(-23, -70), Vector2(46, 88)), tint)
        draw_rect(Rect2(origin + Vector2(-22, 12), Vector2(17, 70)), tint)
        draw_rect(Rect2(origin + Vector2(5, 12), Vector2(17, 70)), tint)
        var shoulder := origin + Vector2(18 * facing, -50)
        var hand := origin + Vector2(76 * facing, -66)
        draw_line(shoulder, hand, tint, 15.0, true)
        draw_line(hand, hand + Vector2(38 * facing, 0), Color(0.025, 0.028, 0.032), 7.0, true)
        draw_line(origin + Vector2(-18 * facing, -48), origin + Vector2(-35 * facing, 5), tint, 13.0, true)

    func _notification(what: int) -> void:
        if what == NOTIFICATION_RESIZED:
            queue_redraw()

func _build_ui() -> void:
    ui_layer = CanvasLayer.new()
    add_child(ui_layer)
    screen_root = Control.new()
    screen_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    ui_layer.add_child(screen_root)

func _clear_ui() -> void:
    for child in screen_root.get_children():
        child.queue_free()

func _make_panel() -> VBoxContainer:
    var panel := VBoxContainer.new()
    panel.set_anchors_preset(Control.PRESET_CENTER)
    panel.position = Vector2(-270, -230)
    panel.size = Vector2(540, 460)
    panel.add_theme_constant_override("separation", 14)
    screen_root.add_child(panel)
    return panel

func _make_title(text_value: String, size_value: int = 38) -> Label:
    var label := Label.new()
    label.text = text_value
    label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    label.add_theme_font_size_override("font_size", size_value)
    label.add_theme_color_override("font_color", Color(0.92, 0.78, 0.42))
    return label

func _make_button(text_value: String, callback: Callable, height_value: int = 54) -> Button:
    var button := Button.new()
    button.text = text_value
    button.custom_minimum_size = Vector2(0, height_value)
    button.add_theme_font_size_override("font_size", 20)
    button.pressed.connect(callback)
    return button

func _show_title() -> void:
    _clear_ui()
    var panel := _make_panel()
    panel.add_child(_make_title("SILE-DEV PRESENTS", 22))
    panel.add_child(_make_title("AFTERLIFE", 58))
    var tagline := Label.new()
    tagline.text = "YOUR CITY. YOUR RULES. YOUR STORY."
    tagline.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    tagline.add_theme_font_size_override("font_size", 17)
    panel.add_child(tagline)
    panel.add_child(_make_button("START NEW GAME", _show_gender))
    if FileAccess.file_exists(SAVE_PATH):
        panel.add_child(_make_button("CONTINUE SAVED GAME", _load_game))
    var note := Label.new()
    note.text = "ANDROID-FIRST • LANDSCAPE • EARLY PLAYABLE BUILD"
    note.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    note.add_theme_font_size_override("font_size", 13)
    panel.add_child(note)

func _show_gender() -> void:
    _clear_ui()
    var panel := _make_panel()
    panel.add_child(_make_title("CREATE YOUR CHARACTER"))
    panel.add_child(_make_button("MALE", func(): selected_gender = "Male"; _show_outfits()))
    panel.add_child(_make_button("FEMALE", func(): selected_gender = "Female"; _show_outfits()))
    panel.add_child(_make_button("BACK", _show_title, 42))

func _show_outfits() -> void:
    _clear_ui()
    outfit_options.shuffle()
    var panel := _make_panel()
    panel.add_child(_make_title("CHOOSE YOUR OUTFIT"))
    var hint := Label.new()
    hint.text = selected_gender + " • Choose one of these starting styles"
    hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    panel.add_child(hint)
    for i in range(5):
        var outfit := outfit_options[i]
        panel.add_child(_make_button(outfit, func(): selected_outfit = outfit; _show_country(), 48))
    panel.add_child(_make_button("BACK", _show_gender, 40))

func _show_country() -> void:
    _clear_ui()
    var panel := _make_panel()
    panel.add_child(_make_title("CHOOSE YOUR COUNTRY"))
    for country in COUNTRIES.keys():
        panel.add_child(_make_button(country, func(): selected_country = country; _show_city(), 44))
    panel.add_child(_make_button("BACK", _show_outfits, 40))

func _show_city() -> void:
    _clear_ui()
    var panel := _make_panel()
    panel.add_child(_make_title("CHOOSE YOUR CITY"))
    panel.add_child(_make_title(selected_country, 22))
    for city_name in COUNTRIES[selected_country]:
        panel.add_child(_make_button(city_name, func(): selected_city = city_name; _start_game(), 48))
    panel.add_child(_make_button("BACK", _show_country, 40))

func _start_game() -> void:
    _clear_ui()
    _create_world()
    if has_loaded_position and is_instance_valid(player):
        player.global_position = loaded_player_position
        has_loaded_position = false
    if mission_active:
        _create_mission_marker()
    _create_hud()

func _create_world() -> void:
    var world_env := WorldEnvironment.new()
    var env := Environment.new()
    world_environment = env
    env.background_mode = Environment.BG_SKY
    env.sky = Sky.new()
    var sky_mat := ProceduralSkyMaterial.new()
    sky_mat.sky_top_color = Color(0.12, 0.22, 0.36)
    sky_mat.sky_horizon_color = Color(0.72, 0.66, 0.52)
    env.sky.sky_material = sky_mat
    env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
    env.ambient_light_color = Color(0.65, 0.68, 0.74)
    env.ambient_light_energy = 0.72
    # Lightweight atmosphere and filmic colour response for the v2.1 visual pass.
    env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
    env.tonemap_exposure = 1.0
    env.fog_enabled = true
    env.fog_light_color = Color(0.57, 0.62, 0.66)
    env.fog_density = 0.0018
    env.fog_sky_affect = 0.35
    world_env.environment = env
    add_child(world_env)

    world_sun = DirectionalLight3D.new()
    world_sun.rotation_degrees = Vector3(-48, -30, 0)
    world_sun.light_energy = 1.15
    world_sun.shadow_enabled = true
    world_sun.directional_shadow_max_distance = 90.0
    world_sun.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
    add_child(world_sun)

    _add_box("Ground", Vector3(0, -0.6, 0), Vector3(180, 1, 180), Color(0.20, 0.28, 0.20))
    _add_box("Main Road", Vector3(0, -0.05, 0), Vector3(14, 0.12, 180), Color(0.10, 0.11, 0.12))
    _add_box("Cross Road", Vector3(0, -0.04, 0), Vector3(180, 0.12, 14), Color(0.10, 0.11, 0.12))
    # Raised, lighter pavement edges give the main junction clearer street definition.
    _add_box("West Sidewalk", Vector3(-8.0, 0.02, 0), Vector3(2.0, 0.22, 180), Color(0.43, 0.43, 0.39))
    _add_box("East Sidewalk", Vector3(8.0, 0.02, 0), Vector3(2.0, 0.22, 180), Color(0.43, 0.43, 0.39))
    _add_box("North Sidewalk", Vector3(0, 0.02, -8.0), Vector3(180, 0.22, 2.0), Color(0.43, 0.43, 0.39))
    _add_box("South Sidewalk", Vector3(0, 0.02, 8.0), Vector3(180, 0.22, 2.0), Color(0.43, 0.43, 0.39))
    for z in range(-80, 81, 12):
        _add_box("Road Marking", Vector3(0, 0.025, z), Vector3(0.25, 0.03, 5), Color(0.88, 0.82, 0.57))
    for x in range(-80, 81, 12):
        _add_box("Road Marking", Vector3(x, 0.025, 0), Vector3(5, 0.03, 0.25), Color(0.88, 0.82, 0.57))

    # Low-poly city blocks; keep draw calls and geometry modest for entry-level phones.
    for x in range(-70, 71, 18):
        for z in range(-70, 71, 18):
            if abs(x) < 12 or abs(z) < 12:
                continue
            var h := randf_range(5.0, 17.0)
            var w := randf_range(7.0, 12.0)
            var d := randf_range(7.0, 12.0)
            var building_color := [Color(0.58,0.48,0.37), Color(0.42,0.48,0.52), Color(0.68,0.62,0.50), Color(0.34,0.38,0.42)].pick_random()
            _add_box("Building", Vector3(x, h * 0.5, z), Vector3(w, h, d), building_color)
            if randf() > 0.45:
                _add_box("Shop awning", Vector3(x, 2.2, z + d * 0.52), Vector3(w * 0.8, 0.35, 1.0), Color(0.72, 0.24, 0.13))

    # Recognisable neighbourhood storefronts and street furniture (lightweight blockout props).
    var shop_names := ["MINI MART", "PHARMACY", "PHONE HUB", "SILE ADS", "FOOD SPOT", "AUTO PARTS"]
    for i in range(shop_names.size()):
        var sx := -31.0 + float(i) * 12.0
        var sz := -15.5 if i % 2 == 0 else 15.5
        _add_box("Shopfront", Vector3(sx, 2.1, sz), Vector3(7.0, 4.2, 1.0), Color(0.28, 0.30, 0.32))
        var sign_label := Label3D.new()
        sign_label.name = "ShopSign_" + str(i)
        sign_label.text = shop_names[i]
        sign_label.font_size = 30
        sign_label.modulate = Color(1.0, 0.82, 0.42)
        sign_label.position = Vector3(sx, 3.0, sz + (0.58 if sz < 0 else -0.58))
        sign_label.rotation.y = 0.0 if sz < 0 else PI
        add_child(sign_label)

    # Street trees
    for i in range(24):
        var side := -1.0 if i % 2 == 0 else 1.0
        var zpos := -65.0 + float(i) * 5.5
        _add_tree(Vector3(side * 10.5, 0, zpos))

    player = CharacterBody3D.new()
    player.name = "Player"
    add_child(player)
    var player_cloth := Color(0.12, 0.14, 0.18) if selected_outfit == "Urban Black" else Color(0.25, 0.42, 0.60)
    player_rig = _build_humanoid_visual(player, player_cloth, 1.0, true)
    var collision := CollisionShape3D.new()
    var shape := CapsuleShape3D.new()
    shape.radius = 0.45
    shape.height = 1.9
    collision.shape = shape
    collision.position.y = 0.95
    player.add_child(collision)
    player.position = Vector3(0, 0, 8)
    character_animator = AnimationPlayer.new()
    character_animator.name = "CharacterAnimationPlayer"
    player.add_child(character_animator)

    camera = Camera3D.new()
    camera.current = true
    camera.fov = 70
    add_child(camera)

    _create_car()
    _create_traffic(10)
    _create_crowd(36)
    _create_police_unit()
    _create_gang_territory()
    _create_port_harbour_expansion()
    _update_camera()


func _create_port_harbour_expansion() -> void:
    # Expanded, fictionalised Port Harcourt-inspired districts. These are game
    # locations, not a claim to reproduce exact real street layouts.
    var district_data := [
        {"name": "OLD GRA", "center": Vector3(-112, 0, -58), "color": Color(0.68, 0.59, 0.45), "kind": "residential"},
        {"name": "MARKET DISTRICT", "center": Vector3(112, 0, -58), "color": Color(0.62, 0.43, 0.29), "kind": "market"},
        {"name": "WATERFRONT", "center": Vector3(-112, 0, 72), "color": Color(0.42, 0.54, 0.58), "kind": "waterfront"},
        {"name": "INDUSTRIAL LAYOUT", "center": Vector3(112, 0, 72), "color": Color(0.48, 0.49, 0.46), "kind": "industrial"}
    ]
    _add_box("Expansion Ground", Vector3(0, -0.58, 0), Vector3(330, 0.18, 330), Color(0.20, 0.28, 0.20))
    # Four connecting arterial roads extend the playable blockout.
    for road_x in [-112.0, 112.0]:
        _add_box("District Avenue", Vector3(road_x, -0.035, 0), Vector3(10, 0.10, 300), Color(0.105, 0.11, 0.12))
        for rz in range(-140, 141, 16):
            _add_box("Avenue Marking", Vector3(road_x, 0.025, float(rz)), Vector3(0.18, 0.025, 5.0), Color(0.86, 0.78, 0.56))
    for road_z in [-58.0, 72.0]:
        _add_box("District Cross Street", Vector3(0, -0.03, road_z), Vector3(300, 0.10, 9), Color(0.105, 0.11, 0.12))

    for district in district_data:
        var center: Vector3 = district["center"]
        var district_name: String = district["name"]
        var base_color: Color = district["color"]
        # District entrance sign.
        var sign_post := MeshInstance3D.new()
        var sign_mesh := BoxMesh.new()
        sign_mesh.size = Vector3(12, 2.2, 0.35)
        sign_post.mesh = sign_mesh
        sign_post.position = center + Vector3(0, 5.0, -23)
        sign_post.material_override = _mat(Color(0.075, 0.085, 0.095))
        add_child(sign_post)
        var sign_text := Label3D.new()
        sign_text.text = district_name
        sign_text.font_size = 34
        sign_text.modulate = Color(0.96, 0.78, 0.42)
        sign_text.position = center + Vector3(0, 5.0, -22.78)
        add_child(sign_text)

        for ix in range(3):
            for iz in range(2):
                var bx := center.x + float(ix - 1) * 19.0
                var bz := center.z + float(iz) * 20.0
                var height := randf_range(5.0, 11.0)
                var width := randf_range(9.0, 13.0)
                _add_box(district_name + " Building", Vector3(bx, height * 0.5, bz), Vector3(width, height, 10), base_color)
                _add_box("Facade Band", Vector3(bx, 2.0, bz + 5.12), Vector3(width * 0.88, 0.35, 0.25), Color(0.20, 0.22, 0.23))

        if district["kind"] == "market":
            for stall_index in range(5):
                var stall_x := center.x - 24.0 + float(stall_index) * 12.0
                _add_box("Market Stall Counter", Vector3(stall_x, 0.75, center.z + 39), Vector3(7, 1.5, 4), Color(0.38, 0.25, 0.16))
                _add_box("Market Stall Canopy", Vector3(stall_x, 2.6, center.z + 39), Vector3(8, 0.35, 5), [Color(0.62, 0.18, 0.12), Color(0.16, 0.34, 0.27), Color(0.78, 0.62, 0.28)].pick_random())
        elif district["kind"] == "waterfront":
            _add_box("Waterfront Promenade", center + Vector3(0, 0.1, 37), Vector3(62, 0.25, 8), Color(0.48, 0.48, 0.43))
            _add_box("Water View", center + Vector3(0, -0.25, 57), Vector3(70, 0.12, 22), Color(0.12, 0.31, 0.39))
        elif district["kind"] == "industrial":
            for tank_index in range(3):
                var tank := MeshInstance3D.new()
                var tank_mesh := CylinderMesh.new()
                tank_mesh.top_radius = 3.0
                tank_mesh.bottom_radius = 3.5
                tank_mesh.height = 7.0
                tank.mesh = tank_mesh
                tank.position = center + Vector3(-18.0 + float(tank_index) * 18.0, 3.5, 39)
                tank.material_override = _mat(Color(0.48, 0.52, 0.52))
                add_child(tank)

    # Streetlights along the new avenues; simple geometry keeps the scene light.
    for road_x in [-112.0, 112.0]:
        for lamp_z in range(-132, 133, 44):
            _add_box("Streetlight Pole", Vector3(road_x + 7.0, 3.2, float(lamp_z)), Vector3(0.18, 6.4, 0.18), Color(0.16, 0.17, 0.18))
            _add_box("Streetlight Head", Vector3(road_x + 7.8, 6.35, float(lamp_z)), Vector3(1.8, 0.18, 0.45), Color(0.83, 0.76, 0.55))


func _create_gang_territory() -> void:
    # Four fictionalized factions for Port Harcourt. The three requested names
    # are used as story-world labels, not as guides to real-world organizations.
    var factions := [
        {"name": "Viking", "color": Color(0.18, 0.34, 0.62), "home": Vector3(23, 0, -14)},
        {"name": "Iceland", "color": Color(0.58, 0.72, 0.82), "home": Vector3(-25, 0, -18)},
        {"name": "Black Axe", "color": Color(0.12, 0.12, 0.14), "home": Vector3(27, 0, 24)},
        {"name": "Night Owls", "color": Color(0.48, 0.20, 0.52), "home": Vector3(-28, 0, 22)}
    ]
    if selected_country != "Nigeria":
        factions = _regional_fictional_factions(selected_country)
    for faction_index in range(factions.size()):
        var faction: Dictionary = factions[faction_index]
        var faction_name: String = faction["name"]
        var faction_color: Color = faction["color"]
        var home: Vector3 = faction["home"]
        gang_names.append(faction_name)
        gang_quest_progress[faction_name] = 0
        var territory := MeshInstance3D.new()
        territory.name = faction_name.replace(" ", "") + "Territory"
        var ring := CylinderMesh.new()
        ring.top_radius = 8.0
        ring.bottom_radius = 8.0
        ring.height = 0.06
        territory.mesh = ring
        territory.position = home + Vector3(0, 0.03, 0)
        territory.material_override = _mat(Color(faction_color.r, faction_color.g, faction_color.b, 0.20))
        add_child(territory)
        var sign := Label3D.new()
        sign.text = faction_name.to_upper() + " DISTRICT\n25-MEMBER ROSTER"
        sign.font_size = 24
        sign.modulate = faction_color.lightened(0.35)
        sign.position = home + Vector3(0, 3.0, 0)
        add_child(sign)
        # Five nearby active NPCs per faction; the full 25-member roster is
        # represented in faction data and can be streamed in as the player moves.
        for i in range(5):
            var member := Node3D.new()
            member.name = faction_name.replace(" ", "") + "Member_%d" % i
            var torso := MeshInstance3D.new()
            var torso_mesh := CapsuleMesh.new()
            torso_mesh.radius = 0.36
            torso_mesh.height = 1.12
            torso.mesh = torso_mesh
            torso.position.y = 1.0
            torso.material_override = _mat(faction_color.darkened(0.25))
            member.add_child(torso)
            var head := MeshInstance3D.new()
            var head_mesh := SphereMesh.new()
            head_mesh.radius = 0.22
            head.mesh = head_mesh
            head.position.y = 1.80
            head.material_override = _mat(Color(0.48, 0.32, 0.24))
            member.add_child(head)
            var marker := MeshInstance3D.new()
            var marker_mesh := BoxMesh.new()
            marker_mesh.size = Vector3(0.42, 0.10, 0.42)
            marker.mesh = marker_mesh
            marker.position.y = 1.48
            marker.material_override = _mat(faction_color)
            member.add_child(marker)
            var offset := Vector3(float(i % 3) * 2.2 - 2.2, 0, float(i / 3) * 2.8 - 2.0)
            var member_home := home + offset
            member.position = member_home
            member.set_meta("faction", faction_name)
            add_child(member)
            gang_nodes.append(member)
            gang_home_positions.append(member_home)

func _regional_fictional_factions(country: String) -> Array:
    # Names use broad local naming styles (crew/clique, bande, combo, etc.),
    # while remaining invented for AFTERLIFE rather than copying real groups.
    var palettes := {
        "United States": ["Southside Kings", "East Borough Crew", "Northline Clique", "Harbor Street Family"],
        "United Kingdom": ["East End Crew", "Northside Circle", "Riverside Boys", "South Borough Set"],
        "France": ["Bande du Port", "Les Ombres", "Cercle du Nord", "La Ligne Noire"],
        "United Arab Emirates": ["Desert Circle", "Harbor Falcons", "Dune Syndicate", "Golden District Crew"],
        "South Africa": ["Cape Flats Crew", "Jozi South Circle", "Harbour Kings", "Highveld Clique"],
        "Japan": ["Kuro Street Circle", "Neon District Crew", "East Gate Renmei", "Night Market Union"],
        "Brazil": ["Combo da Praia", "Bonde do Norte", "Rua Nova Crew", "Círculo da Baía"]
    }
    var names: Array = palettes.get(country, palettes["United States"])
    var colors := [Color(0.2,0.35,0.7), Color(0.65,0.2,0.18), Color(0.18,0.18,0.2), Color(0.45,0.2,0.55)]
    var homes := [Vector3(23,0,-14), Vector3(-25,0,-18), Vector3(27,0,24), Vector3(-28,0,22)]
    var result: Array = []
    for i in range(4):
        result.append({"name": names[i], "color": colors[i], "home": homes[i]})
    return result

func _update_gang_territory(delta: float) -> void:
    gang_phase += delta
    gang_encounter_cooldown = maxf(0.0, gang_encounter_cooldown - delta)
    var nearest_rival_distance := 999.0
    var nearest_rival_name := ""
    for i in range(gang_nodes.size()):
        var member := gang_nodes[i]
        if not is_instance_valid(member):
            continue
        var home := gang_home_positions[i]
        var player_distance := player.global_position.distance_to(member.global_position) if player != null else 999.0
        var faction_name := str(member.get_meta("faction", "Unknown"))
        var player_is_threatening := player != null and player_distance < 13.0 and (is_aiming or wanted_level >= 2)
        if faction_name != joined_gang and player_distance < nearest_rival_distance:
            nearest_rival_distance = player_distance
            nearest_rival_name = faction_name
        if player_is_threatening and faction_name != joined_gang:
            # Defensive AI: nearby rival crew members close distance cautiously,
            # then hold their ground. This is a non-weapon prototype behaviour.
            var to_player := player.global_position - member.global_position
            to_player.y = 0.0
            if player_distance > 4.2:
                member.position += to_player.normalized() * delta * 1.35
            member.look_at(Vector3(player.global_position.x, member.global_position.y, player.global_position.z), Vector3.UP)
            if player_distance < 7.0 and combat_feedback_timer <= 0.0:
                combat_feedback = "%s CREW: YOU'RE NOT WELCOME HERE" % faction_name.to_upper()
                combat_feedback_timer = 1.2
        else:
            # Calm patrol around the member's assigned home position.
            var patrol_target := home + Vector3(sin(gang_phase * 0.55 + float(i)) * 1.1, 0.0, cos(gang_phase * 0.45 + float(i)) * 1.1)
            member.position = member.position.move_toward(patrol_target, delta * 1.0)
            if player != null and player_distance < 5.0 and faction_name != joined_gang:
                gang_warning_timer = maxf(gang_warning_timer, 1.5)
    # A joined player entering a rival's turf receives a clear warning. The
    # encounter is a non-graphic standoff prototype; no real-world tactics are modeled.
    if joined_gang != "" and nearest_rival_distance < 9.0 and gang_encounter_cooldown <= 0.0:
        gang_encounters_started += 1
        gang_encounter_cooldown = 8.0
        combat_feedback = "%s TERRITORY: RIVAL CREW SPOTTED" % nearest_rival_name.to_upper()
        combat_feedback_timer = 2.0
    if gang_warning_timer > 0.0:
        gang_warning_timer = maxf(0.0, gang_warning_timer - delta)
        if gang_warning_timer > 0.0 and combat_feedback_timer <= 0.0:
            combat_feedback = "RIVAL GANG TERRITORY — MOVE AWAY"
            combat_feedback_timer = 1.0


func _create_police_unit() -> void:
    police_node = Node3D.new()
    police_node.name = "PoliceOfficer"
    police_node.visible = false
    add_child(police_node)
    var torso := MeshInstance3D.new()
    var torso_mesh := CapsuleMesh.new()
    torso_mesh.radius = 0.42
    torso_mesh.height = 1.25
    torso.mesh = torso_mesh
    torso.position.y = 1.05
    torso.material_override = _mat(Color(0.035, 0.075, 0.18))
    police_node.add_child(torso)
    var head := MeshInstance3D.new()
    var head_mesh := SphereMesh.new()
    head_mesh.radius = 0.24
    head_mesh.height = 0.48
    head.mesh = head_mesh
    head.position.y = 1.92
    head.material_override = _mat(Color(0.48, 0.31, 0.22))
    police_node.add_child(head)
    var badge := MeshInstance3D.new()
    var badge_mesh := BoxMesh.new()
    badge_mesh.size = Vector3(0.16, 0.18, 0.04)
    badge.mesh = badge_mesh
    badge.position = Vector3(0.18, 1.25, -0.39)
    badge.material_override = _mat(Color(0.85, 0.68, 0.20))
    police_node.add_child(badge)

func _raise_wanted_level(amount: int) -> void:
    wanted_level = clampi(maxi(wanted_level, amount), 0, 5)
    wanted_timer = maxf(wanted_timer, 30.0 + float(wanted_level) * 8.0)
    police_spawn_delay = 2.0
    if police_node != null:
        police_node.visible = true
        police_node.position = player.global_position + Vector3(22, 0, 18)
    combat_feedback = "POLICE ALERT  •  WANTED LEVEL %d" % wanted_level
    combat_feedback_timer = 2.2

func _update_police(delta: float) -> void:
    if wanted_level <= 0 or police_node == null or player == null:
        return
    police_spawn_delay = maxf(0.0, police_spawn_delay - delta)
    if police_spawn_delay <= 0.0:
        police_node.visible = true
        var to_player := player.global_position - police_node.global_position
        to_player.y = 0.0
        if to_player.length() > 2.4:
            police_node.position += to_player.normalized() * (2.5 + float(wanted_level) * 0.45) * delta
            police_node.look_at(Vector3(player.global_position.x, police_node.global_position.y, player.global_position.z), Vector3.UP)
        else:
            health = maxi(0, health - 1)
            wanted_timer = maxf(wanted_timer, 8.0)
            combat_feedback = "POLICE HAVE CAUGHT YOU"
            combat_feedback_timer = 2.0
            wanted_level = 0
            wanted_timer = 0.0
            police_node.visible = false
            player.global_position = Vector3(0, 0, 8)
            player.velocity = Vector3.ZERO
            cash = maxi(0, cash - 500)
            return
    wanted_timer -= delta
    if wanted_timer <= 0.0 and police_node.global_position.distance_to(player.global_position) > 24.0:
        wanted_level = 0
        police_node.visible = false
        combat_feedback = "YOU LOST THE POLICE"
        combat_feedback_timer = 2.0

func _add_box(object_name: String, pos: Vector3, size: Vector3, color: Color) -> void:
    var mesh_instance := MeshInstance3D.new()
    mesh_instance.name = object_name
    var box := BoxMesh.new()
    box.size = size
    mesh_instance.mesh = box
    mesh_instance.position = pos
    mesh_instance.material_override = _mat(color)
    add_child(mesh_instance)
    if object_name == "Ground" or object_name == "Main Road" or object_name == "Cross Road" or object_name.find("Sidewalk") >= 0:
        var body := StaticBody3D.new()
        body.position = pos
        var collision := CollisionShape3D.new()
        var shape := BoxShape3D.new()
        shape.size = size
        collision.shape = shape
        body.add_child(collision)
        add_child(body)

func _add_tree(pos: Vector3) -> void:
    var trunk := MeshInstance3D.new()
    var trunk_mesh := CylinderMesh.new()
    trunk_mesh.top_radius = 0.18
    trunk_mesh.bottom_radius = 0.25
    trunk_mesh.height = 2.4
    trunk.mesh = trunk_mesh
    trunk.position = pos + Vector3(0, 1.2, 0)
    trunk.material_override = _mat(Color(0.28, 0.17, 0.10))
    add_child(trunk)
    var leaves := MeshInstance3D.new()
    var crown := SphereMesh.new()
    crown.radius = 1.35
    crown.height = 2.2
    leaves.mesh = crown
    leaves.position = pos + Vector3(0, 3.0, 0)
    leaves.material_override = _mat(Color(0.12, 0.32, 0.16))
    add_child(leaves)

func _create_car() -> void:
    car = CharacterBody3D.new()
    car.name = "Starter Sedan"
    add_child(car)
    car_shell = MeshInstance3D.new()
    var shell_mesh := BoxMesh.new()
    shell_mesh.size = Vector3(2.1, 0.75, 4.0)
    car_shell.mesh = shell_mesh
    car_shell.position.y = 0.8
    car_shell.material_override = _mat(Color(0.62, 0.10, 0.08))
    car.add_child(car_shell)
    var cabin := MeshInstance3D.new()
    var cabin_mesh := BoxMesh.new()
    cabin_mesh.size = Vector3(1.65, 0.75, 1.9)
    cabin.mesh = cabin_mesh
    cabin.position = Vector3(0, 1.45, -0.25)
    cabin.material_override = _mat(Color(0.12, 0.18, 0.22))
    car.add_child(cabin)
    car.position = Vector3(4, 0, 8)
    car_health = 100

func _create_traffic(count: int) -> void:
    traffic_nodes.clear()
    traffic_speeds.clear()
    traffic_health.clear()
    traffic_colors.clear()
    var palette := [Color(0.12, 0.16, 0.22), Color(0.68, 0.66, 0.58), Color(0.12, 0.34, 0.25), Color(0.48, 0.12, 0.10), Color(0.72, 0.72, 0.70)]
    for i in range(count):
        var traffic_car := Node3D.new()
        traffic_car.name = "TrafficVehicle_%02d" % i
        add_child(traffic_car)
        var paint: Color = palette[i % palette.size()]
        var body_mesh := MeshInstance3D.new()
        var body_box := BoxMesh.new()
        body_box.size = Vector3(1.8, 0.62, 3.5)
        body_mesh.mesh = body_box
        body_mesh.position.y = 0.62
        body_mesh.material_override = _mat(paint)
        traffic_car.add_child(body_mesh)
        var cabin_mesh := MeshInstance3D.new()
        var cabin_box := BoxMesh.new()
        cabin_box.size = Vector3(1.48, 0.62, 1.55)
        cabin_mesh.mesh = cabin_box
        cabin_mesh.position = Vector3(0, 1.18, -0.18)
        cabin_mesh.material_override = _mat(Color(0.10, 0.15, 0.19))
        traffic_car.add_child(cabin_mesh)
        for side in [-1.0, 1.0]:
            var headlamp := MeshInstance3D.new()
            var lamp_box := BoxMesh.new()
            lamp_box.size = Vector3(0.34, 0.16, 0.08)
            headlamp.mesh = lamp_box
            headlamp.position = Vector3(side * 0.55, 0.62, -1.78)
            headlamp.material_override = _mat(Color(1.0, 0.88, 0.55))
            traffic_car.add_child(headlamp)
        var lane := -3.0 if i % 2 == 0 else 3.0
        traffic_car.position = Vector3(lane, 0, -68.0 + float(i) * 23.0)
        traffic_car.rotation.y = 0.0 if i % 2 == 0 else PI
        traffic_nodes.append(traffic_car)
        traffic_speeds.append(5.0 + float(i % 3) * 1.2)
        traffic_health.append(100)
        traffic_colors.append(paint)

func _update_traffic(delta: float) -> void:
    for i in range(traffic_nodes.size()):
        var vehicle := traffic_nodes[i]
        if not is_instance_valid(vehicle):
            continue
        var direction := 1.0 if i % 2 == 0 else -1.0
        vehicle.position.z += direction * traffic_speeds[i] * delta
        if vehicle.position.z > 82.0:
            vehicle.position.z = -82.0
        elif vehicle.position.z < -82.0:
            vehicle.position.z = 82.0
        if in_car and car != null and collision_cooldown <= 0.0:
            if vehicle.global_position.distance_to(car.global_position) < 2.8 and car.velocity.length() > 2.0:
                _damage_player_car(18)
                collision_cooldown = 1.1
                vehicle.position.z += direction * 5.0
                combat_feedback = "VEHICLE COLLISION  •  CAR DAMAGE"
                combat_feedback_timer = 1.5

func _damage_player_car(amount: int) -> void:
    car_health = maxi(0, car_health - amount)
    if car_shell != null:
        var damage_ratio := float(100 - car_health) / 100.0
        car_shell.material_override = _mat(Color(0.62 - damage_ratio * 0.25, 0.10, 0.08))
    if car_health <= 0:
        if car != null:
            car.velocity = Vector3.ZERO
        combat_feedback = "VEHICLE DISABLED  •  EXIT TO CONTINUE"
    else:
        combat_feedback = "VEHICLE CONDITION  •  %d%%" % car_health
    combat_feedback_timer = 1.6

func _repair_player_car() -> void:
    if car == null or not in_car:
        return
    if car_health >= 100:
        combat_feedback = "VEHICLE ALREADY REPAIRED"
    else:
        car_health = 100
        if car_shell != null:
            car_shell.material_override = _mat(Color(0.62, 0.10, 0.08))
        combat_feedback = "VEHICLE REPAIRED"
    combat_feedback_timer = 1.6

func _create_crowd(count: int) -> void:
    npc_nodes.clear()
    npc_directions.clear()
    npc_health.clear()
    npc_hit_timers.clear()
    npc_knockback.clear()
    npc_meshes.clear()
    npc_materials.clear()
    npc_health_labels.clear()
    npc_pause_timers.clear()
    npc_walk_speeds.clear()
    npc_rigs.clear()
    for i in range(count):
        var npc := Node3D.new()
        npc.name = "Resident_%02d" % i
        var npc_color := [Color(0.55,0.28,0.18), Color(0.12,0.25,0.48), Color(0.24,0.38,0.22), Color(0.42,0.18,0.30), Color(0.72,0.55,0.32)].pick_random()
        var rig := _build_humanoid_visual(npc, npc_color, 0.86, false)
        var mesh: MeshInstance3D = rig["torso"]
        var npc_material := mesh.material_override as StandardMaterial3D
        var hp_label := Label3D.new()
        hp_label.text = "100 HP"
        hp_label.position = Vector3(0, 2.0, 0)
        hp_label.font_size = 28
        hp_label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
        hp_label.modulate = Color(0.55, 1.0, 0.62)
        hp_label.visible = false
        npc.add_child(hp_label)
        npc.position = Vector3(randf_range(-45,45), 0, randf_range(-45,45))
        add_child(npc)
        npc_nodes.append(npc)
        npc_meshes.append(mesh)
        npc_materials.append(npc_material)
        npc_health_labels.append(hp_label)
        npc_health.append(100)
        npc_hit_timers.append(0.0)
        npc_knockback.append(Vector3.ZERO)
        var direction := Vector3(randf_range(-1,1), 0, randf_range(-1,1)).normalized()
        npc_directions.append(direction)
        npc_pause_timers.append(randf_range(0.0, 3.0))
        npc_walk_speeds.append(randf_range(0.65, 1.25))
        npc_rigs.append(rig)

func _build_humanoid_visual(parent: Node3D, clothing_color: Color, scale_factor: float, is_player: bool) -> Dictionary:
    # Lightweight articulated character made from separate mesh parts.
    # This is a procedural placeholder rig, not a scanned or production human model.
    var rig: Dictionary = {}
    var skin_palette := {
        "Deep Brown": Color(0.27, 0.15, 0.10),
        "Warm Brown": Color(0.42, 0.25, 0.17),
        "Medium Brown": Color(0.55, 0.35, 0.25),
        "Light Brown": Color(0.68, 0.48, 0.36)
    }
    var skin := _mat(skin_palette.get(selected_skin_tone, Color(0.27, 0.15, 0.10)))
    var clothes := _mat(clothing_color)
    var dark := _mat(Color(0.075, 0.08, 0.09))
    var torso_mesh := CapsuleMesh.new()
    var body_width := 0.92 if selected_gender == "Female" and is_player else 1.0
    torso_mesh.radius = 0.34 * scale_factor * body_width
    torso_mesh.height = 0.88 * scale_factor
    var torso := MeshInstance3D.new()
    torso.name = "Torso"
    torso.mesh = torso_mesh
    torso.position.y = 1.12 * scale_factor
    torso.material_override = clothes
    parent.add_child(torso)
    rig["torso"] = torso

    var head_mesh := SphereMesh.new()
    head_mesh.radius = 0.19 * scale_factor
    head_mesh.height = 0.38 * scale_factor
    var head := MeshInstance3D.new()
    head.name = "Head"
    head.mesh = head_mesh
    head.position.y = 1.78 * scale_factor
    head.material_override = skin
    parent.add_child(head)
    rig["head"] = head

    var hair_mesh := SphereMesh.new()
    hair_mesh.radius = 0.195 * scale_factor
    hair_mesh.height = 0.16 * scale_factor
    if is_player and selected_hairstyle == "Afro":
        hair_mesh.radius = 0.235 * scale_factor
        hair_mesh.height = 0.24 * scale_factor
    elif is_player and selected_hairstyle == "Long":
        hair_mesh.radius = 0.205 * scale_factor
        hair_mesh.height = 0.29 * scale_factor
    elif is_player and selected_hairstyle == "Fade":
        hair_mesh.radius = 0.185 * scale_factor
        hair_mesh.height = 0.11 * scale_factor
    var hair := MeshInstance3D.new()
    hair.name = "Hair"
    hair.mesh = hair_mesh
    hair.position = Vector3(0, 1.91 * scale_factor, 0)
    hair.material_override = dark
    parent.add_child(hair)
    rig["hair"] = hair
    rig["head"] = head
    rig["skin_material"] = skin
    rig["clothes_material"] = clothes
    rig["torso"] = torso

    var arm_pivots: Array[Node3D] = []
    for side in [-1.0, 1.0]:
        var arm_pivot := Node3D.new()
        arm_pivot.name = "ArmPivot"
        arm_pivot.position = Vector3(side * 0.39 * scale_factor, 1.48 * scale_factor, 0)
        parent.add_child(arm_pivot)
        var arm_mesh := CapsuleMesh.new()
        arm_mesh.radius = 0.105 * scale_factor
        arm_mesh.height = 0.68 * scale_factor
        var arm := MeshInstance3D.new()
        arm.mesh = arm_mesh
        arm.position.y = -0.30 * scale_factor
        arm.material_override = clothes
        arm_pivot.add_child(arm)
        var hand_mesh := SphereMesh.new()
        hand_mesh.radius = 0.095 * scale_factor
        var hand := MeshInstance3D.new()
        hand.mesh = hand_mesh
        hand.position.y = -0.66 * scale_factor
        hand.material_override = skin
        arm_pivot.add_child(hand)
        arm_pivots.append(arm_pivot)

    var leg_pivots: Array[Node3D] = []
    for side in [-1.0, 1.0]:
        var leg_pivot := Node3D.new()
        leg_pivot.name = "LegPivot"
        leg_pivot.position = Vector3(side * 0.17 * scale_factor, 0.76 * scale_factor, 0)
        parent.add_child(leg_pivot)
        var leg_mesh := CapsuleMesh.new()
        leg_mesh.radius = 0.13 * scale_factor
        leg_mesh.height = 0.72 * scale_factor
        var leg := MeshInstance3D.new()
        leg.mesh = leg_mesh
        leg.position.y = -0.31 * scale_factor
        leg.material_override = dark
        leg_pivot.add_child(leg)
        var shoe_mesh := BoxMesh.new()
        shoe_mesh.size = Vector3(0.22, 0.12, 0.34) * scale_factor
        var shoe := MeshInstance3D.new()
        shoe.mesh = shoe_mesh
        shoe.position = Vector3(0, -0.65 * scale_factor, -0.07 * scale_factor)
        shoe.material_override = dark
        leg_pivot.add_child(shoe)
        leg_pivots.append(leg_pivot)

    rig["arms"] = arm_pivots
    rig["legs"] = leg_pivots
    rig["scale"] = scale_factor
    return rig

func _apply_crouch_pose(rig: Dictionary, crouched: bool) -> void:
    if rig.is_empty():
        return
    var torso: Node3D = rig.get("torso")
    var head: Node3D = rig.get("head")
    if torso != null:
        torso.position.y = (0.88 if crouched else 1.12) * float(rig.get("scale", 1.0))
        torso.scale.y = 0.78 if crouched else 1.0
    if head != null:
        head.position.y = (1.52 if crouched else 1.78) * float(rig.get("scale", 1.0))
    var arms: Array = rig.get("arms", [])
    var legs: Array = rig.get("legs", [])
    for arm in arms:
        arm.rotation.x = -0.38 if crouched else 0.0
    for leg in legs:
        leg.rotation.x = 0.48 if crouched else 0.0

func _animate_humanoid(rig: Dictionary, phase: float, amount: float, attacking: bool = false) -> void:
    if rig.is_empty():
        return
    var arms: Array = rig["arms"]
    var legs: Array = rig["legs"]
    for i in range(2):
        var swing := sin(phase + (PI if i == 1 else 0.0)) * amount
        var arm_node: Node3D = arms[i]
        var leg_node: Node3D = legs[i]
        arm_node.rotation.x = -swing * 0.72
        leg_node.rotation.x = swing * 0.82
    if attacking:
        var lead_arm: Node3D = arms[0]
        lead_arm.rotation.x = -1.25
        lead_arm.rotation.z = -0.25

func _create_hud() -> void:
    _clear_ui()
    game_hud = Control.new()
    game_hud.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    screen_root.add_child(game_hud)

    var top := HBoxContainer.new()
    top.position = Vector2(18, 14)
    top.size = Vector2(900, 48)
    game_hud.add_child(top)
    status_label = Label.new()
    status_label.text = "%s  |  %s  |  HP %d  |  ₦%s" % [selected_city, selected_country, health, _format_cash(cash)]
    status_label.add_theme_font_size_override("font_size", 19)
    status_label.add_theme_color_override("font_color", Color.WHITE)
    top.add_child(status_label)
    wanted_label = Label.new()
    wanted_label.text = "WANTED  ☆☆☆☆☆"
    wanted_label.position = Vector2(930, 14)
    wanted_label.size = Vector2(330, 42)
    wanted_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
    wanted_label.add_theme_font_size_override("font_size", 21)
    wanted_label.add_theme_color_override("font_color", Color(1.0, 0.78, 0.25))
    game_hud.add_child(wanted_label)

    # Landscape virtual joystick: left thumb moves, right thumb looks around.
    var joystick := VirtualJoystick.new()
    joystick.name = "MovementJoystick"
    joystick.anchor_left = 0.035
    joystick.anchor_top = 0.655
    joystick.anchor_right = 0.035
    joystick.anchor_bottom = 0.655
    joystick.offset_right = 205
    joystick.offset_bottom = 205
    joystick.changed.connect(func(value: Vector2): move_vector = value)
    game_hud.add_child(joystick)

    var camera_hint := Label.new()
    camera_hint.text = "DRAG TO LOOK"
    camera_hint.anchor_left = 0.56
    camera_hint.anchor_top = 0.72
    camera_hint.anchor_right = 0.78
    camera_hint.anchor_bottom = 0.78
    camera_hint.add_theme_font_size_override("font_size", 14)
    camera_hint.add_theme_color_override("font_color", Color(1, 1, 1, 0.58))
    game_hud.add_child(camera_hint)

    var actions := VBoxContainer.new()
    actions.anchor_left = 1.0
    actions.anchor_top = 1.0
    actions.anchor_right = 1.0
    actions.anchor_bottom = 1.0
    actions.position = Vector2(-220, -210)
    actions.size = Vector2(200, 190)
    actions.add_theme_constant_override("separation", 8)
    game_hud.add_child(actions)
    actions.add_child(_make_button("ATTACK / FIRE", _do_action, 48))
    actions.add_child(_make_button("AIM: OFF", _toggle_aim, 44))
    aim_reticle = Label.new()
    aim_reticle.text = "+"
    aim_reticle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    aim_reticle.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
    aim_reticle.anchor_left = 0.5
    aim_reticle.anchor_top = 0.5
    aim_reticle.anchor_right = 0.5
    aim_reticle.anchor_bottom = 0.5
    aim_reticle.position = Vector2(-18, -28)
    aim_reticle.size = Vector2(36, 56)
    aim_reticle.add_theme_font_size_override("font_size", 34)
    aim_reticle.add_theme_color_override("font_color", Color(1.0, 0.82, 0.28, 0.95))
    aim_reticle.visible = false
    game_hud.add_child(aim_reticle)
    var sprint_button := Button.new()
    sprint_button.text = "HOLD TO SPRINT"
    sprint_button.custom_minimum_size = Vector2(0, 48)
    sprint_button.button_down.connect(func(): is_sprinting = true)
    sprint_button.button_up.connect(func(): is_sprinting = false)
    actions.add_child(sprint_button)
    actions.add_child(_make_button("JUMP", _request_jump, 42))
    actions.add_child(_make_button("CROUCH: OFF", _toggle_crouch, 42))
    actions.add_child(_make_button("DODGE", _request_dodge, 42))
    actions.add_child(_make_button("BLOCK: OFF", _toggle_block, 42))
    actions.add_child(_make_button("ENTER / EXIT CAR", _toggle_car, 48))
    actions.add_child(_make_button("REPAIR CAR", _repair_player_car, 42))
    actions.add_child(_make_button("STORY MISSIONS", _show_story_board, 44))
    actions.add_child(_make_button("PHONE / CONTACTS", _show_contacts, 44))
    actions.add_child(_make_button("INTERACT", _interact_nearby, 44))
    actions.add_child(_make_button("MENU", _show_pause, 44))

    weather_label = Label.new()
    weather_label.anchor_left = 0.5
    weather_label.anchor_right = 0.5
    weather_label.position = Vector2(-115, 18)
    weather_label.size = Vector2(230, 34)
    weather_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    weather_label.add_theme_font_size_override("font_size", 17)
    weather_label.add_theme_color_override("font_color", Color(0.92, 0.9, 0.82))
    game_hud.add_child(weather_label)

    speed_label = Label.new()
    speed_label.anchor_left = 1.0
    speed_label.anchor_right = 1.0
    speed_label.position = Vector2(-190, 18)
    speed_label.size = Vector2(170, 40)
    speed_label.text = "ON FOOT"
    speed_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
    speed_label.add_theme_font_size_override("font_size", 20)
    game_hud.add_child(speed_label)

func _add_hold_button(parent: Control, text_value: String, dir: Vector2) -> void:
    var button := Button.new()
    button.text = text_value
    button.custom_minimum_size = Vector2(78, 72)
    button.add_theme_font_size_override("font_size", 27)
    button.button_down.connect(func(): move_vector = dir)
    button.button_up.connect(func(): if move_vector == dir: move_vector = Vector2.ZERO)
    parent.add_child(button)

func _interact_nearby() -> void:
    if player == null or in_car:
        _show_interaction_message("Get out of the vehicle to interact.")
        return
    var nearest_faction := ""
    var nearest_faction_distance := 9999.0
    for member in gang_nodes:
        if is_instance_valid(member):
            var faction_distance := player.global_position.distance_to(member.global_position)
            if faction_distance < nearest_faction_distance:
                nearest_faction_distance = faction_distance
                nearest_faction = str(member.get_meta("faction", ""))
    if nearest_faction != "" and nearest_faction_distance < 4.5:
        _show_faction_menu(nearest_faction)
        return
    var nearest_npc: Node3D = null
    var nearest_distance := 9999.0
    for npc in npc_nodes:
        if is_instance_valid(npc) and npc.get_child_count() > 0:
            var distance := player.global_position.distance_to(npc.global_position)
            if distance < nearest_distance:
                nearest_distance = distance
                nearest_npc = npc
    if nearest_npc != null and nearest_distance < 4.0:
        _talk_to_contact(nearest_npc)
        return
    var shop_positions: Array[Vector3] = []
    for i in range(6):
        var sx := -31.0 + float(i) * 12.0
        var sz := -15.5 if i % 2 == 0 else 15.5
        shop_positions.append(Vector3(sx, 0, sz))
    var names := ["MINI MART", "PHARMACY", "PHONE HUB", "SILE ADS", "FOOD SPOT", "AUTO PARTS"]
    for i in range(shop_positions.size()):
        if player.global_position.distance_to(shop_positions[i]) < 9.0:
            _show_shop_menu(names[i])
            return
    # Lifestyle locations are placed in the first Port Harcourt blockout district.
    if interior_active:
        _exit_interior()
        return
    if player.global_position.distance_to(Vector3(42, 0, 42)) < 10.0:
        _show_lifestyle_menu("WARDROBE")
        return
    if player.global_position.distance_to(Vector3(-42, 0, 42)) < 10.0:
        _show_lifestyle_menu("PROPERTY")
        return
    if player.global_position.distance_to(Vector3(42, 0, -42)) < 10.0:
        _show_lifestyle_menu("GARAGE")
        return
    if player.global_position.distance_to(Vector3(-42, 0, -42)) < 10.0:
        _show_lifestyle_menu("PROFILE")
        return
    if not mission_active:
        _show_story_board()
    else:
        _show_interaction_message("A story mission is already active. Follow the gold marker to your next objective.")

func _show_lifestyle_menu(kind: String) -> void:
    _clear_interaction_panel()
    interaction_panel = PanelContainer.new()
    interaction_panel.position = Vector2(350, 145)
    interaction_panel.size = Vector2(580, 430)
    game_hud.add_child(interaction_panel)
    var scroll := ScrollContainer.new()
    scroll.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    interaction_panel.add_child(scroll)
    var box := VBoxContainer.new()
    box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    box.add_theme_constant_override("separation", 7)
    scroll.add_child(box)
    var title := Label.new()
    title.text = kind + " — AFTERLIFE LIFESTYLE"
    title.add_theme_font_size_override("font_size", 24)
    box.add_child(title)
    if kind == "WARDROBE":
        var appearance := Label.new()
        appearance.text = "APPEARANCE  |  %s  |  Hair: %s  |  Skin: %s" % [selected_gender, selected_hairstyle, selected_skin_tone]
        appearance.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
        box.add_child(appearance)
        box.add_child(_make_button("HAIRSTYLE: SHORT", func(): _set_hairstyle("Short"), 34))
        box.add_child(_make_button("HAIRSTYLE: FADE", func(): _set_hairstyle("Fade"), 34))
        box.add_child(_make_button("HAIRSTYLE: AFRO", func(): _set_hairstyle("Afro"), 34))
        box.add_child(_make_button("HAIRSTYLE: LONG", func(): _set_hairstyle("Long"), 34))
        box.add_child(_make_button("SKIN TONE: DEEP BROWN", func(): _set_skin_tone("Deep Brown"), 32))
        box.add_child(_make_button("SKIN TONE: WARM BROWN", func(): _set_skin_tone("Warm Brown"), 32))
        box.add_child(_make_button("SKIN TONE: MEDIUM BROWN", func(): _set_skin_tone("Medium Brown"), 32))
        box.add_child(_make_button("SKIN TONE: LIGHT BROWN", func(): _set_skin_tone("Light Brown"), 32))
        var choices := ["Urban Black", "Sport Casual", "Denim Fit", "Luxury Casual", "Hoodie Style", "Classic Tee", "Track Suit", "Smart Casual", "Night Runner"]
        for outfit in choices:
            var price := 2500 if owned_outfits.has(outfit) else 12000
            box.add_child(_make_button(("WEAR " if owned_outfits.has(outfit) else "BUY ") + outfit.to_upper() + " — ₦" + _format_cash(price), func(): _choose_outfit(outfit, price), 38))
    elif kind == "PROPERTY":
        var status := Label.new()
        status.text = "Starter apartment: " + ("OWNED" if owned_home else "NOT OWNED") + "\nA personal home provides a safe place to rest and a future story save point."
        box.add_child(status)
        if not owned_home:
            box.add_child(_make_button("BUY STARTER APARTMENT — ₦750,000", func(): _buy_home(), 46))
        else:
            box.add_child(_make_button("REST AT HOME (+25 HEALTH)", func(): _rest_at_home(), 46))
    elif kind == "GARAGE":
        box.add_child(_make_button("SELECT STARTER SEDAN", func(): _select_vehicle("Starter Sedan"), 40))
        box.add_child(_make_button("BUY SPORT COUPE — ₦1,200,000", func(): _buy_vehicle("Sport Coupe", 1200000), 40))
        box.add_child(_make_button("BUY LUXURY SUV — ₦2,500,000", func(): _buy_vehicle("Luxury SUV", 2500000), 40))
        var selected := Label.new()
        selected.text = "Selected vehicle: " + selected_vehicle + "\nOwned vehicles: " + str(owned_vehicles.size())
        box.add_child(selected)
    else:
        var stats := Label.new()
        stats.text = "CHARACTER PROFILE\nGender: %s\nHair: %s\nSkin tone: %s\nCity: %s\nOutfit: %s\nFaction: %s\nCash: ₦%s\nHealth: %d/100\nMissions completed: %d\nOwned outfits: %d\nOwned vehicles: %d\nAchievements: First Steps%s" % [selected_gender, selected_hairstyle, selected_skin_tone, selected_city, selected_outfit, joined_gang if joined_gang != "" else "Independent", _format_cash(cash), health, total_missions_completed, owned_outfits.size(), owned_vehicles.size(), " • Homeowner" if owned_home else ""]
        stats.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
        box.add_child(stats)
    box.add_child(_make_button("CLOSE", _clear_interaction_panel, 40))

func _set_hairstyle(style: String) -> void:
    selected_hairstyle = style
    if not player_rig.is_empty() and is_instance_valid(player_rig.get("hair")):
        var hair: MeshInstance3D = player_rig["hair"]
        var mesh := SphereMesh.new()
        mesh.radius = 0.195
        mesh.height = 0.16
        if style == "Afro":
            mesh.radius = 0.235
            mesh.height = 0.24
        elif style == "Long":
            mesh.radius = 0.205
            mesh.height = 0.29
        elif style == "Fade":
            mesh.radius = 0.185
            mesh.height = 0.11
        hair.mesh = mesh
        hair.position.y = 1.91 if style != "Long" else 1.86
    _show_interaction_message("HAIRSTYLE UPDATED: " + style.to_upper())

func _set_skin_tone(tone: String) -> void:
    selected_skin_tone = tone
    var palette := {
        "Deep Brown": Color(0.27, 0.15, 0.10),
        "Warm Brown": Color(0.42, 0.25, 0.17),
        "Medium Brown": Color(0.55, 0.35, 0.25),
        "Light Brown": Color(0.68, 0.48, 0.36)
    }
    if not player_rig.is_empty():
        var skin_material: StandardMaterial3D = player_rig.get("skin_material")
        if is_instance_valid(skin_material):
            skin_material.albedo_color = palette.get(tone, Color(0.27, 0.15, 0.10))
    _show_interaction_message("SKIN TONE UPDATED")

func _choose_outfit(outfit: String, price: int) -> void:
    if owned_outfits.has(outfit):
        selected_outfit = outfit
        _show_interaction_message("OUTFIT EQUIPPED: " + outfit)
    elif cash >= price:
        cash -= price
        owned_outfits.append(outfit)
        selected_outfit = outfit
        _show_interaction_message("NEW OUTFIT PURCHASED AND EQUIPPED: " + outfit)
    else:
        _show_interaction_message("NOT ENOUGH CASH FOR THIS OUTFIT.")

func _buy_home() -> void:
    if cash < 750000:
        _show_interaction_message("You need ₦750,000 to purchase this apartment.")
        return
    cash -= 750000
    owned_home = true
    _show_interaction_message("APARTMENT PURCHASED. Your new home is now available.")

func _rest_at_home() -> void:
    if not owned_home:
        return
    health = mini(100, health + 25)
    _show_interaction_message("You rested at home. Health restored to %d/100." % health)

func _buy_vehicle(vehicle_name: String, price: int) -> void:
    if owned_vehicles.has(vehicle_name):
        _select_vehicle(vehicle_name)
    elif cash >= price:
        cash -= price
        owned_vehicles.append(vehicle_name)
        selected_vehicle = vehicle_name
        _show_interaction_message(vehicle_name.to_upper() + " PURCHASED. Vehicle selection saved in your profile.")
    else:
        _show_interaction_message("NOT ENOUGH CASH TO PURCHASE THIS VEHICLE.")

func _select_vehicle(vehicle_name: String) -> void:
    if owned_vehicles.has(vehicle_name):
        selected_vehicle = vehicle_name
        _show_interaction_message("SELECTED VEHICLE: " + vehicle_name)

func _show_faction_menu(faction: String) -> void:
    _clear_interaction_panel()
    interaction_panel = PanelContainer.new()
    interaction_panel.position = Vector2(350, 190)
    interaction_panel.size = Vector2(580, 340)
    game_hud.add_child(interaction_panel)
    var progress := int(gang_quest_progress.get(faction, 0))
    var box := VBoxContainer.new()
    box.add_theme_constant_override("separation", 8)
    interaction_panel.add_child(box)
    var title := Label.new()
    title.text = faction.to_upper() + " — CREW CONTACT"
    title.add_theme_font_size_override("font_size", 24)
    box.add_child(title)
    var rep := int(faction_reputation.get(faction, 0))
    var details := Label.new()
    details.text = "Roster capacity: 25 members\nActive nearby: 5 (prototype)\nCrew quest progress: %d/3\nReputation: %d\nMembership: %s" % [progress, rep, "JOINED" if joined_gang == faction else "NOT JOINED"]
    box.add_child(details)
    if joined_gang == "" or joined_gang == faction:
        box.add_child(_make_button("ADVANCE CREW STORY QUEST", func(): _advance_faction_quest(faction), 48))
    elif not faction_switch_locked:
        box.add_child(_make_button("LEAVE CURRENT CREW & SWITCH", func(): _switch_faction(faction), 48))
    else:
        var locked := Label.new()
        locked.text = "Crew switch unavailable during this story chapter."
        box.add_child(locked)
    box.add_child(_make_button("CLOSE", _clear_interaction_panel, 40))

func _advance_faction_quest(faction: String) -> void:
    var progress := int(gang_quest_progress.get(faction, 0))
    var quest_titles := ["Earn trust: deliver supplies to a contact.", "Prove reliability: help a local resident and return.", "Final story chapter: attend a midnight crew gathering."]
    if progress < 3:
        gang_quest_progress[faction] = progress + 1
        faction_reputation[faction] = int(faction_reputation.get(faction, 0)) + 10
        if progress == 2:
            joined_gang = faction
            _show_interaction_message("MIDNIGHT GATHERING — STORY SCENE\n\nA cinematic, non-graphic scene under the moonlight. Your character makes a personal choice and accepts the consequences.\n\nYOU JOINED: " + faction.to_upper() + "\nReputation: " + str(faction_reputation[faction]))
        else:
            _show_interaction_message("CREW QUEST %d/3\n\n%s\n\n+10 REPUTATION\nQuest stage advanced in this prototype." % [progress + 1, quest_titles[progress]])
    else:
        _show_interaction_message("You are already a member of " + faction + ". More faction missions will unlock as the story expands.")

func _switch_faction(new_faction: String) -> void:
    if faction_switch_locked or joined_gang == "" or new_faction == joined_gang:
        return
    var old_faction := joined_gang
    faction_reputation[old_faction] = maxi(0, int(faction_reputation.get(old_faction, 0)) - 25)
    faction_reputation[new_faction] = int(faction_reputation.get(new_faction, 0))
    joined_gang = ""
    gang_quest_progress[new_faction] = 0
    _show_interaction_message("CREW LEFT: %s\n\nYour reputation with that crew has dropped by 25. You must earn trust with %s from the beginning. Your previous crew may remember your decision in a later story update." % [old_faction.to_upper(), new_faction.to_upper()])

const STORY_MISSIONS := {
    "first_run": {"title": "THE FIRST RUN", "brief": "A shop owner asks you to collect a sealed package and deliver it safely.", "reward": 25000, "target": Vector3(0, 0, -32), "return_offset": Vector3(0, 0, 8)},
    "old_connections": {"title": "OLD CONNECTIONS", "brief": "Meet a mechanic in the Market District and hear why a familiar vehicle has been abandoned.", "reward": 35000, "target": Vector3(28, 0, 30), "return_offset": Vector3(-12, 0, 0)},
    "waterfront_call": {"title": "THE WATERFRONT CALL", "brief": "Go to the waterfront meeting point. Listen to both sides before deciding who deserves your help.", "reward": 45000, "target": Vector3(-34, 0, -28), "return_offset": Vector3(10, 0, 8)},
    "district_pressure": {"title": "DISTRICT PRESSURE", "brief": "Check on a local trader in the Industrial Layout and bring back their response.", "reward": 55000, "target": Vector3(38, 0, -36), "return_offset": Vector3(-8, 0, 12)},
    "loyalty_test": {"title": "A QUESTION OF LOYALTY", "brief": "A contact asks where your loyalties lie. Reach the meeting point and make your own decision.", "reward": 70000, "target": Vector3(-38, 0, 36), "return_offset": Vector3(12, 0, -8)}
}

func _show_story_board() -> void:
    if mission_active:
        _show_interaction_message("ACTIVE MISSION: %s\n\nFollow the gold marker. Complete the current objective before choosing another chapter." % str(STORY_MISSIONS.get(story_mission_id, {}).get("title", "STORY MISSION")))
        return
    _clear_interaction_panel()
    interaction_panel = PanelContainer.new()
    interaction_panel.position = Vector2(300, 105)
    interaction_panel.size = Vector2(680, 510)
    game_hud.add_child(interaction_panel)
    var scroll := ScrollContainer.new()
    scroll.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    interaction_panel.add_child(scroll)
    var box := VBoxContainer.new()
    box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    box.add_theme_constant_override("separation", 7)
    scroll.add_child(box)
    var heading := Label.new()
    heading.text = "AFTERLIFE — STORY CHAPTERS"
    heading.add_theme_font_size_override("font_size", 25)
    box.add_child(heading)
    var intro := Label.new()
    intro.text = "Offline story campaign • Port Harcourt chapter • Choose an available job"
    intro.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    box.add_child(intro)
    var ids := ["first_run", "old_connections", "waterfront_call", "district_pressure", "loyalty_test"]
    for mission_id in ids:
        var info: Dictionary = STORY_MISSIONS[mission_id]
        var completed := story_flags.get("completed_" + mission_id, false)
        var button_text := ("✓ " if completed else "▶ ") + str(info["title"]) + "  |  ₦" + _format_cash(int(info["reward"]))
        box.add_child(_make_button(button_text, func(): _start_story_mission(mission_id), 46))
        var detail := Label.new()
        detail.text = str(info["brief"])
        detail.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
        detail.add_theme_font_size_override("font_size", 14)
        box.add_child(detail)
    var choice_label := Label.new()
    choice_label.text = "Previous story decision: " + (story_choice if story_choice != "" else "Not decided yet")
    box.add_child(choice_label)
    box.add_child(_make_button("STORY CHOICE: HELP THE COMMUNITY", func(): _set_story_choice("Community"), 40))
    box.add_child(_make_button("STORY CHOICE: PROTECT YOUR OWN INTERESTS", func(): _set_story_choice("Self-interest"), 40))
    box.add_child(_make_button("CLOSE", _clear_interaction_panel, 40))

func _set_story_choice(choice: String) -> void:
    story_choice = choice
    story_flags["last_choice"] = choice
    _show_interaction_message("DECISION RECORDED: %s\n\nFuture chapters can respond to this choice." % choice)

func _start_story_mission(mission_id: String) -> void:
    if not STORY_MISSIONS.has(mission_id) or mission_active:
        return
    var info: Dictionary = STORY_MISSIONS[mission_id]
    story_mission_id = mission_id
    mission_active = true
    mission_stage = 1
    mission_reward = int(info["reward"])
    mission_origin = player.global_position
    mission_target = info["target"]
    _create_mission_marker()
    _clear_interaction_panel()
    _show_interaction_message("MISSION STARTED: %s\n\n%s\n\nFollow the gold marker. Reward: ₦%s" % [str(info["title"]), str(info["brief"]), _format_cash(mission_reward)])

func _create_mission_marker() -> void:
    if is_instance_valid(mission_marker):
        mission_marker.queue_free()
    mission_marker = MeshInstance3D.new()
    var marker_mesh := CylinderMesh.new()
    marker_mesh.top_radius = 0.65
    marker_mesh.bottom_radius = 0.65
    marker_mesh.height = 0.12
    mission_marker.mesh = marker_mesh
    var marker_material := StandardMaterial3D.new()
    marker_material.albedo_color = Color(1.0, 0.68, 0.08)
    marker_material.emission_enabled = true
    marker_material.emission = Color(1.0, 0.48, 0.02)
    mission_marker.material_override = marker_material
    add_child(mission_marker)
    mission_marker.global_position = mission_target + Vector3(0, 0.18, 0)

func _update_story_mission() -> void:
    if not mission_active or player == null:
        return
    if is_instance_valid(mission_marker):
        mission_marker.global_position.y = 0.18 + sin(Time.get_ticks_msec() * 0.004) * 0.12
    if player.global_position.distance_to(mission_target) < 3.0:
        if mission_stage == 1:
            mission_stage = 2
            mission_target = mission_origin + Vector3(0, 0, 8)
            _create_mission_marker()
            _show_interaction_message("PACKAGE COLLECTED\n\nTake it back to the business owner to complete the delivery.")
        elif mission_stage == 2:
            mission_active = false
            mission_stage = 0
            cash += mission_reward
            if is_instance_valid(mission_marker):
                mission_marker.queue_free()
            mission_marker = null
            var finished_info: Dictionary = STORY_MISSIONS.get(story_mission_id, {"title": "STORY MISSION"})
            story_flags["completed_" + story_mission_id] = true
            total_missions_completed += 1
            _show_interaction_message("MISSION COMPLETE: %s\n\nObjective completed. Reward received: ₦%s\n\nOpen STORY MISSIONS to continue the campaign." % [str(finished_info.get("title", "STORY MISSION")), _format_cash(mission_reward)])

func _show_shop_menu(shop_name: String) -> void:
    _clear_interaction_panel()
    interaction_panel = PanelContainer.new()
    interaction_panel.position = Vector2(390, 205)
    interaction_panel.size = Vector2(500, 300)
    game_hud.add_child(interaction_panel)
    var box := VBoxContainer.new()
    interaction_panel.add_child(box)
    var title := Label.new()
    title.text = shop_name
    title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    title.add_theme_font_size_override("font_size", 28)
    box.add_child(title)
    var desc := Label.new()
    desc.text = "Choose a service or step inside. Interior scenes are lightweight offline prototypes."
    desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    box.add_child(desc)
    box.add_child(_make_button("ENTER " + shop_name, func(): _enter_interior(shop_name), 46))
    if shop_name == "FOOD SPOT":
        box.add_child(_make_button("BUY MEAL — ₦2,000", func(): _buy_item(2000, "Meal purchased"), 46))
    elif shop_name == "PHARMACY":
        box.add_child(_make_button("BUY FIRST-AID — ₦5,000", func(): _buy_item(5000, "First-aid purchased"), 46))
    elif shop_name == "AUTO PARTS":
        box.add_child(_make_button("CAR SERVICE — ₦10,000", func(): _buy_item(10000, "Car service paid"), 46))
    else:
        box.add_child(_make_button("BUY SUPPLIES — ₦3,000", func(): _buy_item(3000, "Supplies purchased"), 46))
    box.add_child(_make_button("CLOSE", _clear_interaction_panel, 42))


func _enter_interior(place_name: String) -> void:
    if player == null or interior_active:
        return
    _clear_interaction_panel()
    exterior_return_position = player.global_position
    interior_active = true
    interior_root = Node3D.new()
    interior_root.name = "Interior_" + place_name.replace(" ", "_")
    add_child(interior_root)
    var floor_color := Color(0.30, 0.29, 0.26)
    _add_interior_box("InteriorFloor", Vector3(300, -0.2, 300), Vector3(18, 0.4, 14), floor_color)
    _add_interior_box("BackWall", Vector3(300, 2.5, 293), Vector3(18, 5, 0.4), Color(0.42, 0.39, 0.34))
    _add_interior_box("LeftWall", Vector3(291, 2.5, 300), Vector3(0.4, 5, 14), Color(0.36, 0.37, 0.38))
    _add_interior_box("RightWall", Vector3(309, 2.5, 300), Vector3(0.4, 5, 14), Color(0.36, 0.37, 0.38))
    _add_interior_box("Counter", Vector3(300, 0.65, 296), Vector3(7, 1.3, 1.0), Color(0.22, 0.17, 0.12))
    _add_interior_box("ShelfLeft", Vector3(294, 1.4, 298), Vector3(1.0, 2.8, 4.0), Color(0.25, 0.31, 0.28))
    _add_interior_box("ShelfRight", Vector3(306, 1.4, 298), Vector3(1.0, 2.8, 4.0), Color(0.25, 0.31, 0.28))
    var sign := Label3D.new()
    sign.text = place_name + "\nAFTERLIFE"
    sign.font_size = 32
    sign.position = Vector3(300, 3.1, 292.7)
    interior_root.add_child(sign)
    player.global_position = Vector3(300, 0.2, 305)
    player.velocity = Vector3.ZERO
    _show_interaction_message("ENTERED: " + place_name + "\n\nExplore the interior. Tap INTERACT to return outside.")

func _add_interior_box(node_name: String, pos: Vector3, dimensions: Vector3, tint: Color) -> void:
    var mesh_node := MeshInstance3D.new()
    mesh_node.name = node_name
    var box_mesh := BoxMesh.new()
    box_mesh.size = dimensions
    mesh_node.mesh = box_mesh
    mesh_node.material_override = _mat(tint)
    mesh_node.position = pos
    interior_root.add_child(mesh_node)

func _exit_interior() -> void:
    if not interior_active:
        return
    if is_instance_valid(interior_root):
        interior_root.queue_free()
    interior_root = null
    interior_active = false
    player.global_position = exterior_return_position
    player.velocity = Vector3.ZERO
    _show_interaction_message("You have exited the building.")

func _buy_item(price: int, message: String) -> void:
    if cash < price:
        _show_interaction_message("NOT ENOUGH CASH. You need ₦%s." % _format_cash(price))
        return
    cash -= price
    if message == "First-aid purchased":
        health = mini(100, health + 25)
    elif message == "Car service paid":
        car_health = 100
    _clear_interaction_panel()
    _show_interaction_message(message + "\n\nRemaining cash: ₦" + _format_cash(cash))

func _show_contacts() -> void:
    _clear_ui()
    var panel := _make_panel()
    panel.add_child(_make_title("PHONE — CONTACTS", 34))
    panel.add_child(_make_title("Your offline social circle", 17))
    for contact_name in social_contacts.keys():
        var trust := int(social_contacts[contact_name])
        panel.add_child(_make_title("%s   |   Relationship: %d / 100" % [str(contact_name), trust], 17))
        panel.add_child(_make_button("CALL " + str(contact_name).to_upper(), _start_social_call.bind(str(contact_name))))
        panel.add_child(_make_button("OPEN CHAT WITH " + str(contact_name).to_upper(), _show_chat.bind(str(contact_name))))
        if trust >= 25:
            panel.add_child(_make_button("INVITE %s TO HANG OUT" % str(contact_name).to_upper(), _invite_companion.bind(str(contact_name))))
        if trust >= 60:
            panel.add_child(_make_button("PERSONAL STORY: %s" % str(contact_name).to_upper(), _start_social_story.bind(str(contact_name))))
    if companion_contact != "":
        panel.add_child(_make_button("END HANGOUT WITH " + companion_contact.to_upper(), _end_hangout))
    panel.add_child(_make_button("RECENT CALLS", _show_call_history))
    panel.add_child(_make_button("BACK TO GAME", _create_hud))

func _show_chat(contact_name: String) -> void:
    _clear_ui()
    var panel := _make_panel()
    panel.add_child(_make_title("MESSAGES — " + contact_name.to_upper(), 30))
    var messages: Array = social_messages.get(contact_name, [])
    if messages.is_empty():
        panel.add_child(_make_title("No messages yet. Start a conversation.", 16))
    else:
        for entry in messages:
            panel.add_child(_make_title(str(entry.get("from", "?")) + ": " + str(entry.get("text", "")), 16))
    panel.add_child(_make_button("HEY, HOW ARE YOU?", _send_social_message.bind(contact_name, "Hey, how are you?")))
    panel.add_child(_make_button("WE SHOULD HANG OUT", _send_social_message.bind(contact_name, "We should hang out sometime.")))
    panel.add_child(_make_button("TELL ME ABOUT YOUR DAY", _send_social_message.bind(contact_name, "Tell me about your day.")))
    panel.add_child(_make_button("BACK TO CONTACTS", _show_contacts))

func _start_social_call(contact_name: String) -> void:
    var trust := int(social_contacts.get(contact_name, 0))
    var opening := "Hey, it's %s. What's happening?" % contact_name
    if trust >= 60:
        opening = "I'm glad you called. I've been meaning to talk to you."
    elif trust >= 25:
        opening = "Hey! Good to hear from you. How's the city treating you?"
    social_call_history.push_front({"contact": contact_name, "result": "Connected", "time": int(world_clock_minutes)})
    while social_call_history.size() > 10:
        social_call_history.pop_back()
    _clear_ui()
    var panel := _make_panel()
    panel.add_child(_make_title("CALL CONNECTED", 30))
    panel.add_child(_make_title(contact_name.to_upper(), 22))
    panel.add_child(_make_title(opening, 18))
    panel.add_child(_make_button("ASK HOW THEY ARE", _finish_social_call.bind(contact_name, "I've been checking in. Hope you're doing well.")))
    panel.add_child(_make_button("TALK ABOUT HANGING OUT", _finish_social_call.bind(contact_name, "We should spend some time together soon.")))
    panel.add_child(_make_button("ASK ABOUT THE CITY", _finish_social_call.bind(contact_name, "Anything interesting happening around Port Harcourt?")))
    panel.add_child(_make_button("END CALL", _finish_social_call.bind(contact_name, "Talk later.")))

func _finish_social_call(contact_name: String, player_line: String) -> void:
    var replies := ["I'll let you know. Stay safe out there.", "That sounds good. We'll figure something out.", "There's always something happening. Take care of yourself."]
    var reply_index := posmod(player_line.length() + contact_name.length(), replies.size())
    var messages: Array = social_messages.get(contact_name, [])
    messages.append({"from": "YOU (CALL)", "text": player_line})
    messages.append({"from": contact_name.to_upper() + " (CALL)", "text": replies[reply_index]})
    while messages.size() > 12:
        messages.pop_front()
    social_messages[contact_name] = messages
    social_contacts[contact_name] = mini(100, int(social_contacts.get(contact_name, 0)) + 3)
    _clear_ui()
    var panel := _make_panel()
    panel.add_child(_make_title("CALL ENDED", 30))
    panel.add_child(_make_title("You spoke with %s. Relationship +3." % contact_name, 18))
    panel.add_child(_make_button("BACK TO CONTACTS", _show_contacts))
    panel.add_child(_make_button("BACK TO GAME", _create_hud))

func _show_call_history() -> void:
    _clear_ui()
    var panel := _make_panel()
    panel.add_child(_make_title("RECENT CALLS", 30))
    if social_call_history.is_empty():
        panel.add_child(_make_title("No calls yet.", 17))
    else:
        for entry in social_call_history:
            panel.add_child(_make_title("%s — %s" % [str(entry.get("contact", "Unknown")), str(entry.get("result", "Connected"))], 17))
    panel.add_child(_make_button("BACK TO CONTACTS", _show_contacts))

func _send_social_message(contact_name: String, message_text: String) -> void:
    var messages: Array = social_messages.get(contact_name, [])
    messages.append({"from": "YOU", "text": message_text})
    var replies := ["I'm good. How have you been?", "That sounds good. Let us plan something.", "It's been a long day, but I'm alright. Thanks for asking."]
    var reply_index := posmod(messages.size() + contact_name.length(), replies.size())
    messages.append({"from": contact_name.to_upper(), "text": replies[reply_index]})
    while messages.size() > 12:
        messages.pop_front()
    social_messages[contact_name] = messages
    social_contacts[contact_name] = mini(100, int(social_contacts.get(contact_name, 0)) + 2)
    _show_chat(contact_name)

func _invite_companion(contact_name: String) -> void:
    if int(social_contacts.get(contact_name, 0)) < 25:
        _show_interaction_message("You need a stronger friendship before inviting %s." % contact_name)
        return
    companion_contact = contact_name
    _show_interaction_message("%s agreed to hang out. They will follow you around the city. Open PHONE / CONTACTS to end the hangout." % contact_name)
    _create_hud()

func _end_hangout() -> void:
    var old_contact := companion_contact
    companion_contact = ""
    _show_interaction_message(old_contact + " headed off. You can invite them again from your contacts.")

func _start_social_story(contact_name: String) -> void:
    var key := contact_name.to_lower() + "_story"
    if bool(social_story_flags.get(key, false)):
        _show_interaction_message("PERSONAL STORY — %s

You have already shared this moment. Your friendship continues to grow through future updates." % contact_name)
        return
    social_story_flags[key] = true
    cash += 15000
    social_contacts[contact_name] = mini(100, int(social_contacts.get(contact_name, 0)) + 5)
    _show_interaction_message("PERSONAL STORY — %s

You spend the evening talking about hopes, family and life in Port Harcourt. A new memory brings you closer.

+5 RELATIONSHIP
+₦15,000" % contact_name)

func _talk_to_contact(npc: Node3D) -> void:
    var contact_names: Array[String] = ["Chika", "Tari", "Mimi", "Derek"]
    var contact_name := contact_names[posmod(npc_nodes.find(npc), contact_names.size())]
    if social_talk_cooldown > 0.0 and social_last_talk == contact_name:
        _show_interaction_message("%s: We just spoke. Catch me later." % contact_name)
        return
    social_last_talk = contact_name
    social_talk_cooldown = 20.0
    var trust := mini(100, int(social_contacts.get(contact_name, 0)) + 5)
    social_contacts[contact_name] = trust
    var dialogue := "Good to see you. The city has been busy today."
    if trust >= 25:
        dialogue = "You're becoming a familiar face. Let me know if you need a hand."
    if trust >= 60:
        dialogue = "You're a real friend. You can count on me."
    _show_interaction_message("%s: %s\n\nRelationship increased to %d / 100." % [contact_name, dialogue, trust])

func _show_interaction_message(message: String) -> void:
    _clear_interaction_panel()
    if game_hud == null:
        return
    interaction_panel = PanelContainer.new()
    interaction_panel.position = Vector2(390, 220)
    interaction_panel.size = Vector2(500, 220)
    game_hud.add_child(interaction_panel)
    var box := VBoxContainer.new()
    interaction_panel.add_child(box)
    interaction_message = Label.new()
    interaction_message.text = message
    interaction_message.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    box.add_child(interaction_message)
    box.add_child(_make_button("CLOSE", _clear_interaction_panel, 42))

func _clear_interaction_panel() -> void:
    if is_instance_valid(interaction_panel):
        interaction_panel.queue_free()
    interaction_panel = null

func _show_pause() -> void:
    _clear_ui()
    var panel := _make_panel()
    panel.add_child(_make_title("PAUSED"))
    panel.add_child(_make_button("RESUME", _create_hud))
    panel.add_child(_make_button("SAVE GAME", _save_game))
    panel.add_child(_make_button("RETURN TO TITLE", _show_title))

func _save_game() -> void:
    var player_position := Vector3.ZERO
    if is_instance_valid(player):
        player_position = player.global_position
    var data := {
        "version": 1,
        "gender": selected_gender,
        "outfit": selected_outfit,
        "hairstyle": selected_hairstyle,
        "skin_tone": selected_skin_tone,
        "country": selected_country,
        "city": selected_city,
        "health": health,
        "cash": cash,
        "joined_gang": joined_gang,
        "faction_reputation": faction_reputation,
        "faction_quests": gang_quest_progress,
        "completed_faction_missions": faction_missions_completed,
        "mission_active": mission_active,
        "mission_stage": mission_stage,
        "story_mission_id": story_mission_id,
        "story_choice": story_choice,
        "story_flags": story_flags,
        "social_contacts": social_contacts,
        "companion_contact": companion_contact,
        "social_story_flags": social_story_flags,
        "social_messages": social_messages,
        "social_call_history": social_call_history,
        "player_position": [player_position.x, player_position.y, player_position.z],
        "car_health": car_health,
        "owned_home": owned_home,
        "owned_outfits": owned_outfits,
        "owned_vehicles": owned_vehicles,
        "selected_vehicle": selected_vehicle,
        "total_missions_completed": total_missions_completed,
        "world_clock_minutes": world_clock_minutes,
        "current_weather": current_weather
    }
    var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
    if file == null:
        _show_interaction_message("SAVE FAILED — STORAGE UNAVAILABLE")
        return
    file.store_string(JSON.stringify(data))
    file.close()
    _clear_ui()
    if screen_root != null and is_instance_valid(screen_root):
        var panel := _make_panel()
        panel.add_child(_make_title("GAME SAVED", 34))
        panel.add_child(_make_title("Stored locally on this device", 16))
        panel.add_child(_make_button("BACK TO GAME", _create_hud))
        panel.add_child(_make_button("MAIN MENU", _show_title))

func _load_game() -> void:
    if not FileAccess.file_exists(SAVE_PATH):
        _show_title()
        return
    var file := FileAccess.open(SAVE_PATH, FileAccess.READ)
    if file == null:
        _show_title()
        return
    var parsed = JSON.parse_string(file.get_as_text())
    file.close()
    if typeof(parsed) != TYPE_DICTIONARY:
        _show_title()
        return
    var data: Dictionary = parsed
    selected_gender = str(data.get("gender", "Male"))
    selected_outfit = str(data.get("outfit", "Streetwear"))
    selected_hairstyle = str(data.get("hairstyle", "Short"))
    selected_skin_tone = str(data.get("skin_tone", "Deep Brown"))
    selected_country = str(data.get("country", "Nigeria"))
    selected_city = str(data.get("city", "Port Harcourt"))
    health = clampi(int(data.get("health", 100)), 0, 100)
    cash = maxi(0, int(data.get("cash", 3000000)))
    joined_gang = str(data.get("joined_gang", ""))
    faction_reputation = data.get("faction_reputation", {})
    gang_quest_progress = data.get("faction_quests", {})
    faction_missions_completed = data.get("completed_faction_missions", [])
    mission_active = bool(data.get("mission_active", false))
    mission_stage = clampi(int(data.get("mission_stage", 0)), 0, 2)
    story_mission_id = str(data.get("story_mission_id", ""))
    story_choice = str(data.get("story_choice", ""))
    story_flags = data.get("story_flags", {})
    companion_contact = str(data.get("companion_contact", ""))
    social_story_flags = data.get("social_story_flags", {})
    var saved_calls = data.get("social_call_history", [])
    if typeof(saved_calls) == TYPE_ARRAY:
        social_call_history.clear()
        for call_entry in saved_calls:
            if typeof(call_entry) == TYPE_DICTIONARY:
                social_call_history.append(call_entry)
    var saved_messages = data.get("social_messages", {})
    if typeof(saved_messages) == TYPE_DICTIONARY:
        for message_contact in saved_messages.keys():
            social_messages[str(message_contact)] = saved_messages[message_contact]
    var saved_contacts = data.get("social_contacts", {})
    if typeof(saved_contacts) == TYPE_DICTIONARY:
        for contact_key in saved_contacts.keys():
            social_contacts[str(contact_key)] = clampi(int(saved_contacts[contact_key]), 0, 100)
    car_health = clampi(int(data.get("car_health", 100)), 0, 100)
    owned_home = bool(data.get("owned_home", false))
    owned_outfits = []
    for outfit in data.get("owned_outfits", ["Streetwear"]):
        owned_outfits.append(str(outfit))
    owned_vehicles = []
    for vehicle_name in data.get("owned_vehicles", ["Starter Sedan"]):
        owned_vehicles.append(str(vehicle_name))
    selected_vehicle = str(data.get("selected_vehicle", "Starter Sedan"))
    total_missions_completed = maxi(0, int(data.get("total_missions_completed", 0)))
    world_clock_minutes = fposmod(float(data.get("world_clock_minutes", 540.0)), 1440.0)
    current_weather = str(data.get("current_weather", "CLEAR"))
    var pos = data.get("player_position", [0.0, 0.0, 0.0])
    if pos is Array and pos.size() == 3:
        loaded_player_position = Vector3(float(pos[0]), float(pos[1]), float(pos[2]))
        has_loaded_position = true
    _start_game()
    if mission_active and STORY_MISSIONS.has(story_mission_id):
        var info: Dictionary = STORY_MISSIONS[story_mission_id]
        mission_reward = int(info.get("reward", 25000))
        mission_origin = player.global_position
        mission_target = info.get("target", Vector3(0, 0, -32)) if mission_stage == 1 else player.global_position + Vector3(0, 0, 8)
        _create_mission_marker()

func _toggle_car() -> void:
    if player == null or car == null:
        return
    if not in_car and player.global_position.distance_to(car.global_position) < 6.0:
        if car_health <= 0:
            combat_feedback = "VEHICLE DISABLED  •  REPAIR IT FIRST"
            combat_feedback_timer = 1.8
            return
        in_car = true
        player.visible = false
        speed_label.text = "DRIVING"
    elif in_car:
        in_car = false
        player.visible = true
        player.global_position = car.global_position + Vector3(2.5, 0, 0)
        speed_label.text = "ON FOOT"

func _toggle_aim() -> void:
    is_aiming = not is_aiming
    if aim_reticle != null:
        aim_reticle.visible = is_aiming
    # Update the button label without rebuilding the gameplay HUD.
    if game_hud != null:
        for node in game_hud.find_children("Button", "Button", true, false):
            if node.text.begins_with("AIM:"):
                node.text = "AIM: ON" if is_aiming else "AIM: OFF"
                break

func _request_jump() -> void:
    if player == null or in_car:
        return
    if player.is_on_floor():
        jump_requested = true
        is_crouching = false

func _toggle_crouch() -> void:
    if in_car:
        return
    is_crouching = not is_crouching
    if game_hud != null:
        for node in game_hud.find_children("Button", "Button", true, false):
            if node.text.begins_with("CROUCH:"):
                node.text = "CROUCH: ON" if is_crouching else "CROUCH: OFF"
                break

func _request_dodge() -> void:
    if player == null or in_car or dodge_cooldown > 0.0:
        return
    var direction := Vector3(move_vector.x, 0.0, move_vector.y)
    if direction.length() < 0.1:
        direction = -player.global_transform.basis.z
    direction.y = 0.0
    direction = direction.normalized()
    player.velocity.x = direction.x * 8.5
    player.velocity.z = direction.z * 8.5
    dodge_timer = 0.28
    dodge_cooldown = 1.1
    is_blocking = false
    _play_character_animation("dodge")
    combat_feedback = "DODGE"
    combat_feedback_timer = 0.7
    _refresh_combat_buttons()

func _toggle_block() -> void:
    if in_car or player == null:
        return
    is_blocking = not is_blocking
    if is_blocking:
        is_aiming = false
        is_sprinting = false
    _refresh_combat_buttons()
    combat_feedback = "GUARD UP" if is_blocking else "GUARD DOWN"
    combat_feedback_timer = 0.8

func _refresh_combat_buttons() -> void:
    if game_hud == null:
        return
    for node in game_hud.find_children("Button", "Button", true, false):
        if node.text.begins_with("BLOCK:"):
            node.text = "BLOCK: ON" if is_blocking else "BLOCK: OFF"

func _do_action() -> void:
    if action_cooldown > 0.0 or player == null or in_car:
        return
    action_cooldown = 0.48 if is_aiming else 0.62
    _play_character_animation("attack")
    var nearest_index := -1
    var nearest_dist := 2.8 if not is_aiming else 18.0
    var forward := -player.global_transform.basis.z
    for i in range(npc_nodes.size()):
        var npc := npc_nodes[i]
        if not is_instance_valid(npc) or npc_health[i] <= 0:
            continue
        var to_npc := npc.global_position - player.global_position
        var dist := to_npc.length()
        var flat_direction := Vector3(to_npc.x, 0.0, to_npc.z).normalized()
        var in_front := flat_direction.dot(forward) > (0.72 if is_aiming else -0.1)
        if dist < nearest_dist and in_front:
            nearest_dist = dist
            nearest_index = i
    if nearest_index >= 0:
        var target: Node3D = npc_nodes[nearest_index]
        var damage := 34 if is_aiming else 40
        npc_health[nearest_index] = maxi(0, npc_health[nearest_index] - damage)
        _raise_wanted_level(1)
        npc_hit_timers[nearest_index] = 0.42
        npc_meshes[nearest_index].material_override = _mat(Color(0.95, 0.22, 0.16))
        var push := target.global_position - player.global_position
        push.y = 0.0
        if push.length() > 0.01:
            npc_knockback[nearest_index] = push.normalized() * (5.5 if is_aiming else 3.4)
        var hp_label := npc_health_labels[nearest_index]
        hp_label.text = "%d HP" % npc_health[nearest_index]
        hp_label.visible = true
        if npc_health[nearest_index] <= 0:
            combat_feedback = "TARGET DOWN"
            target.queue_free()
        else:
            combat_feedback = "HIT  •  %d DAMAGE" % damage
        combat_feedback_timer = 1.5
    else:
        combat_feedback = "NO TARGET IN RANGE"
        combat_feedback_timer = 1.0

func _process(delta: float) -> void:
    social_talk_cooldown = maxf(0.0, social_talk_cooldown - delta)
    if action_cooldown > 0:
        action_cooldown -= delta
    dodge_cooldown = maxf(0.0, dodge_cooldown - delta)
    dodge_timer = maxf(0.0, dodge_timer - delta)
    if player == null:
        return
    if combat_feedback_timer > 0.0:
        combat_feedback_timer = maxf(0.0, combat_feedback_timer - delta)
    _update_world_cycle(delta)
    _update_police(delta)
    _update_gang_territory(delta)
    _update_story_mission()
    for i in range(npc_nodes.size()):
        var npc := npc_nodes[i]
        if not is_instance_valid(npc) or npc_health[i] <= 0:
            continue
        var dir := npc_directions[i]
        if npc_hit_timers[i] > 0.0:
            npc_hit_timers[i] = maxf(0.0, npc_hit_timers[i] - delta)
            npc.position += npc_knockback[i] * delta
            npc_knockback[i] = npc_knockback[i].move_toward(Vector3.ZERO, 13.0 * delta)
            npc.rotation.z = lerp(npc.rotation.z, 0.18, minf(1.0, 12.0 * delta))
        else:
            npc_pause_timers[i] = maxf(0.0, npc_pause_timers[i] - delta)
            var npc_to_player := player.global_position - npc.global_position
            npc_to_player.y = 0.0
            var player_nearby := npc_to_player.length() < 8.0
            var player_looks_dangerous := is_aiming or wanted_level > 0
            if player_nearby and player_looks_dangerous:
                # Civilians create space when the player visibly threatens them.
                var flee_direction := -npc_to_player.normalized()
                npc.position += flee_direction * delta * 2.1
                npc.rotation.y = lerp_angle(npc.rotation.y, atan2(-flee_direction.x, -flee_direction.z), minf(1.0, 5.0 * delta))
                npc_pause_timers[i] = 0.25
            elif companion_contact != "" and i == ( posmod(["Chika", "Tari", "Mimi", "Derek"].find(companion_contact), maxi(1, npc_nodes.size())) ):
                var follow_offset := player.global_position + player.global_basis * Vector3(1.8, 0.0, 2.0)
                var follow_direction := follow_offset - npc.global_position
                follow_direction.y = 0.0
                if follow_direction.length() > 2.2:
                    npc.position += follow_direction.normalized() * delta * 3.2
                    npc.rotation.y = lerp_angle(npc.rotation.y, atan2(-follow_direction.x, -follow_direction.z), minf(1.0, 5.0 * delta))
                else:
                    npc_pause_timers[i] = 0.15
            elif npc_pause_timers[i] <= 0.0:
                npc.position += dir * delta * npc_walk_speeds[i]
                if randf() < 0.004:
                    npc_directions[i] = Vector3(randf_range(-1, 1), 0, randf_range(-1, 1)).normalized()
                if randf() < 0.0018:
                    npc_pause_timers[i] = randf_range(1.5, 4.0)
                npc.rotation.y = lerp_angle(npc.rotation.y, atan2(-dir.x, -dir.z), minf(1.0, 3.5 * delta))
            npc.rotation.z = lerp(npc.rotation.z, 0.0, minf(1.0, 7.0 * delta))
            _animate_humanoid(npc_rigs[i], Time.get_ticks_msec() * 0.004 + float(i), 0.42 if npc_pause_timers[i] <= 0.0 else 0.04)
            npc_meshes[i].material_override = npc_materials[i]
            if abs(npc.position.x) > 55 or abs(npc.position.z) > 55:
                npc_directions[i] = -dir
    if collision_cooldown > 0.0:
        collision_cooldown = maxf(0.0, collision_cooldown - delta)
    _update_traffic(delta)
    if in_car:
        var drive := _get_move_input()
        var drive_direction := Vector3(drive.x, 0, drive.y).rotated(Vector3.UP, camera_yaw)
        var max_car_speed := 0.0 if car_health <= 0 else 18.0
        var acceleration := 13.0 if drive.length() > 0.1 else 6.5
        car.velocity.x = move_toward(car.velocity.x, drive_direction.x * max_car_speed, acceleration * delta)
        car.velocity.z = move_toward(car.velocity.z, drive_direction.z * max_car_speed, acceleration * delta)
        if Vector2(car.velocity.x, car.velocity.z).length() > 0.8:
            var heading := atan2(-car.velocity.x, -car.velocity.z)
            car.rotation.y = lerp_angle(car.rotation.y, heading, minf(1.0, 4.5 * delta))
        car.move_and_slide()
        # Basic off-road slowdown keeps the prototype car within the drivable city block.
        if abs(car.position.x) > 7.0 and abs(car.position.z) < 78.0:
            car.velocity *= 0.96
        speed_label.text = "SPEED %d  |  CAR %d%%" % [int(car.velocity.length() * 3.6), car_health]
    else:
        var input_dir := _get_move_input()
        var direction := Vector3(input_dir.x, 0, input_dir.y).rotated(Vector3.UP, camera_yaw)
        var top_speed := 2.0 if is_crouching else (7.0 if is_sprinting and input_dir.length() > 0.1 else 4.2)
        var target_x := direction.x * top_speed
        var target_z := direction.z * top_speed
        var acceleration := 22.0 if input_dir.length() > 0.1 else 28.0
        player.velocity.x = move_toward(player.velocity.x, target_x, acceleration * delta)
        player.velocity.z = move_toward(player.velocity.z, target_z, acceleration * delta)
        if not player.is_on_floor():
            player.velocity.y -= 9.8 * delta
        else:
            player.velocity.y = 0.0
            if jump_requested:
                player.velocity.y = 5.2
                jump_requested = false
        if is_crouching:
            player.velocity.x = move_toward(player.velocity.x, target_x, 12.0 * delta)
            player.velocity.z = move_toward(player.velocity.z, target_z, 12.0 * delta)
        if direction.length() > 0.1:
            var target_rotation := atan2(-direction.x, -direction.z)
            player.rotation.y = lerp_angle(player.rotation.y, target_rotation, min(1.0, 11.0 * delta))
            _play_character_animation("crouch_walk" if is_crouching else ("run" if is_sprinting else "walk"))
        else:
            _play_character_animation("crouch" if is_crouching else "idle")
        player.move_and_slide()
        current_move_speed = Vector2(player.velocity.x, player.velocity.z).length()
        if current_move_speed > 0.15:
            player_anim_phase += delta * (10.5 if is_sprinting else 7.0)
            _animate_humanoid(player_rig, player_anim_phase, clampf(current_move_speed / 4.2, 0.0, 1.4))
            if is_crouching:
                _apply_crouch_pose(player_rig, true)
            else:
                _apply_crouch_pose(player_rig, false)
        else:
            _animate_humanoid(player_rig, player_anim_phase, 0.06)
            _apply_crouch_pose(player_rig, is_crouching)
    _update_camera()
    if status_label != null:
        var base_status := "%s  |  HP %d  |  ₦%s" % [selected_city, health, _format_cash(cash)]
        if mission_active:
            base_status += "  |  MISSION %s" % ("PICKUP" if mission_stage == 1 else "DELIVER")
        status_label.text = combat_feedback if combat_feedback_timer > 0.0 else base_status
    if wanted_label != null:
        var stars := "★".repeat(wanted_level) + "☆".repeat(5 - wanted_level)
        wanted_label.text = "WANTED  " + stars

func _update_world_cycle(delta: float) -> void:
    # A compressed 24-minute day: one in-game hour passes every real minute.
    world_clock_minutes = fposmod(world_clock_minutes + delta, 1440.0)
    var hour := world_clock_minutes / 60.0
    var daylight := clampf((sin((hour - 6.0) / 12.0 * PI) + 0.12) / 1.12, 0.08, 1.0)
    if is_instance_valid(world_sun):
        world_sun.light_energy = lerpf(0.12, 1.15, daylight)
        world_sun.rotation_degrees.x = lerpf(12.0, -65.0, daylight)
    if world_environment != null:
        world_environment.ambient_light_energy = lerpf(0.22, 0.72, daylight)
    weather_phase += delta
    if weather_phase >= 180.0:
        weather_phase = 0.0
        current_weather = "CLOUDY" if current_weather == "CLEAR" else ("LIGHT RAIN" if current_weather == "CLOUDY" else "CLEAR")
    if weather_label != null:
        var period := "NIGHT" if hour < 6.0 or hour >= 19.0 else ("EVENING" if hour >= 17.0 else ("AFTERNOON" if hour >= 12.0 else "MORNING"))
        var clock_hour := int(floor(hour)) % 12
        if clock_hour == 0:
            clock_hour = 12
        var minute := int(floor(fposmod(world_clock_minutes, 60.0)))
        weather_label.text = "%02d:%02d %s  |  %s" % [clock_hour, minute, "PM" if hour >= 12.0 else "AM", current_weather]


func _get_move_input() -> Vector2:
    var v := move_vector
    if Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT):
        v.x -= 1
    if Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT):
        v.x += 1
    if Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP):
        v.y -= 1
    if Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN):
        v.y += 1
    return v.normalized()

func _update_camera() -> void:
    if camera == null or player == null:
        return
    var target := car.global_position if in_car and car != null else player.global_position
    var follow_distance := 7.0 if in_car else (3.9 if is_aiming else 5.8)
    var follow_height := 3.0 if in_car else (2.15 if is_aiming else 2.6)
    var offset := Vector3(sin(camera_yaw) * follow_distance, follow_height, cos(camera_yaw) * follow_distance)
    var desired_position := target + offset
    # Prevent the follow camera from passing through nearby walls or buildings.
    var space := get_world_3d().direct_space_state
    var query := PhysicsRayQueryParameters3D.create(target + Vector3(0, 1.5, 0), desired_position)
    if player != null:
        query.exclude = [player.get_rid()]
    var obstruction := space.intersect_ray(query)
    if not obstruction.is_empty():
        desired_position = obstruction.position + (target - obstruction.position).normalized() * 0.22
    camera.fov = lerp(camera.fov, 56.0 if is_aiming else 70.0, 1.0 - exp(-8.0 * get_process_delta_time()))
    camera.global_position = camera.global_position.lerp(desired_position, 1.0 - exp(-9.0 * get_process_delta_time()))
    var look_target := target + Vector3(0, 1.25, 0)
    look_target.y += camera_pitch * 4.0
    camera.look_at(look_target, Vector3.UP)

var camera_touch_id := -1

func _input(event: InputEvent) -> void:
    # Reserve the left side for movement and the open right-middle area for camera look.
    var viewport_size := get_viewport_rect().size
    if event is InputEventScreenTouch:
        if event.pressed:
            var in_look_zone := event.position.x > viewport_size.x * 0.50 and event.position.y < viewport_size.y * 0.70 and event.position.y > viewport_size.y * 0.12
            if in_look_zone and camera_touch_id == -1:
                camera_touch_id = event.index
        elif event.index == camera_touch_id:
            camera_touch_id = -1
    elif event is InputEventScreenDrag:
        if event.index == camera_touch_id:
            camera_yaw -= event.relative.x * 0.006
            camera_pitch = clamp(camera_pitch - event.relative.y * 0.0015, -0.38, 0.08)
    elif event is InputEventMouseMotion and Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT):
        camera_yaw -= event.relative.x * 0.006
        camera_pitch = clamp(camera_pitch - event.relative.y * 0.0015, -0.38, 0.08)

func _play_character_animation(animation_name: String) -> void:
    # Procedural limb animation currently drives the lightweight placeholder rig.
    if animation_name == "dodge":
        return
    if animation_name == "attack":
        _animate_humanoid(player_rig, player_anim_phase, 0.0, true)
    if character_animator != null and character_animator.has_animation(animation_name):
        if character_animator.current_animation != animation_name:
            character_animator.play(animation_name, 0.18)

func _mat(color: Color) -> StandardMaterial3D:
    var material := StandardMaterial3D.new()
    material.albedo_color = color
    material.roughness = 0.9
    return material

func _format_cash(amount: int) -> String:
    return "%s" % amount


# Custom touch joystick. Drawn in code to avoid external asset dependencies.
class VirtualJoystick extends Control:
    signal changed(value: Vector2)

    var finger_id := -1
    var active := false
    var knob_vector := Vector2.ZERO
    var radius := 78.0

    func _ready() -> void:
        custom_minimum_size = Vector2(205, 205)
        mouse_filter = Control.MOUSE_FILTER_STOP
        queue_redraw()

    func _gui_input(event: InputEvent) -> void:
        if event is InputEventScreenTouch:
            if event.pressed and finger_id == -1:
                finger_id = event.index
                active = true
                _update_stick(event.position)
                accept_event()
            elif not event.pressed and event.index == finger_id:
                finger_id = -1
                active = false
                knob_vector = Vector2.ZERO
                changed.emit(Vector2.ZERO)
                queue_redraw()
                accept_event()
        elif event is InputEventScreenDrag and event.index == finger_id:
            _update_stick(event.position)
            accept_event()
        elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
            if event.pressed:
                active = true
                _update_stick(event.position)
            else:
                active = false
                knob_vector = Vector2.ZERO
                changed.emit(Vector2.ZERO)
                queue_redraw()
        elif event is InputEventMouseMotion and active and finger_id == -1:
            _update_stick(event.position)

    func _update_stick(global_position: Vector2) -> void:
        var local_pos := global_position - global_position_of_control()
        var center := size * 0.5
        var offset := local_pos - center
        if offset.length() > radius:
            offset = offset.normalized() * radius
        knob_vector = Vector2(offset.x / radius, offset.y / radius)
        changed.emit(Vector2(knob_vector.x, knob_vector.y))
        queue_redraw()

    func global_position_of_control() -> Vector2:
        return get_global_transform_with_canvas().origin

    func _draw() -> void:
        var center := size * 0.5
        draw_circle(center, radius + 13.0, Color(0.02, 0.025, 0.035, 0.34))
        draw_arc(center, radius, 0.0, TAU, 64, Color(0.88, 0.78, 0.55, 0.72), 3.0, true)
        draw_circle(center, radius - 3.0, Color(0.10, 0.12, 0.15, 0.25))
        var knob_center := center + knob_vector * radius
        draw_circle(knob_center, 31.0, Color(0.86, 0.78, 0.61, 0.68))
        draw_arc(knob_center, 31.0, 0.0, TAU, 48, Color(1.0, 0.94, 0.80, 0.9), 2.0, true)
