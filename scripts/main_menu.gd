extends Control

@onready var player = get_tree().get_first_node_in_group("player")
@onready var gameplay_ui = get_parent().get_node_or_null("UI")

@onready var play_button: Button = $MenuUI/MenuButtons/PlayButton
@onready var exit_button: Button = $MenuUI/MenuButtons/ExitButton
@onready var menu_music: AudioStreamPlayer = $MenuMusic

@onready var settings_button: Button = $MenuUI/MenuButtons/SettingsButton
@onready var settings_panel: Panel = $MenuUI/SettingsPanel
@onready var menu_buttons: Control = $MenuUI/MenuButtons
@onready var settings_back_button: Button = $MenuUI/SettingsPanel/BackButton

@onready var controls_button: Button = $MenuUI/MenuButtons/ControlsButton
@onready var controls_panel: Panel = $MenuUI/ControlsPanel
@onready var controls_back_button: Button = $MenuUI/ControlsPanel/BackButton

@onready var menu_background: ColorRect = $MenuBackground
@onready var menu_world: SubViewportContainer = $MenuWorld
@onready var game_title: Label = $MenuUI/GameTitle

@onready var escape_panel: Panel = $MenuUI/EscapePanel
@onready var resume_button: Button = $MenuUI/EscapePanel/MenuButtons/ResumeButton
@onready var escape_settings_button: Button = $MenuUI/EscapePanel/MenuButtons/SettingsButton
@onready var escape_controls_button: Button = $MenuUI/EscapePanel/MenuButtons/ControlsButton
@onready var escape_quit_button: Button = $MenuUI/EscapePanel/MenuButtons/QuitButton
@onready var menu_ui: Control = $MenuUI


var game_started: bool = false
var settings_from_pause: bool = false
var controls_from_pause: bool = false

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	visible = true
	
	if gameplay_ui != null:
		gameplay_ui.visible = false
	
	player.velocity = Vector3.ZERO
	player.set_process(false)
	player.set_physics_process(false)
	player.set_process_unhandled_input(false)
	player.release_mouse()
	
	play_button.pressed.connect(_on_play_pressed)
	exit_button.pressed.connect(_on_exit_pressed)
	
	menu_music.play()
	
	settings_button.pressed.connect(_on_settings_pressed)
	settings_back_button.pressed.connect(_on_settings_back_pressed)
	controls_button.pressed.connect(_on_controls_pressed)
	controls_back_button.pressed.connect(_on_controls_back_pressed)
	
	resume_button.pressed.connect(_resume_game)
	escape_settings_button.pressed.connect(_on_escape_settings_pressed)
	escape_controls_button.pressed.connect(_on_escape_controls_pressed)
	escape_quit_button.pressed.connect(_on_exit_pressed)
	
	
func _on_play_pressed() -> void:
	game_started = true
	var tween = create_tween()
	tween.tween_property(menu_music, "volume_db", -40.0, 2.0)
	tween.tween_callback(menu_music.stop)
	
	menu_background.visible = false
	menu_world.visible = false
	
	menu_world.mouse_filter = Control.MOUSE_FILTER_IGNORE
	
	game_title.visible = false
	menu_buttons.visible = false
	
	menu_ui.mouse_filter = Control.MOUSE_FILTER_IGNORE
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	
	if gameplay_ui != null:
		gameplay_ui.visible = true
	
	# Restore player controls.
	player.set_process(true)
	player.set_physics_process(true)
	player.set_process_unhandled_input(true)
	
	player.capture_mouse()


func _on_exit_pressed() -> void:
	get_tree().quit()

func _on_settings_pressed() -> void:
	settings_from_pause = false
	menu_buttons.visible = false
	settings_panel.visible = true


func _on_settings_back_pressed() -> void:
	settings_panel.visible = false
	
	if settings_from_pause:
		escape_panel.visible = true
	else:
		menu_buttons.visible = true

func _on_controls_pressed() -> void:
	controls_from_pause = false
	menu_buttons.visible = false
	controls_panel.visible = true

func _on_controls_back_pressed() -> void:
	controls_panel.visible = false
	
	if controls_from_pause:
		escape_panel.visible = true
	else:
		menu_buttons.visible = true

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel") and not event.is_echo():
		if game_started:
			get_viewport().set_input_as_handled()
			_toggle_escape_menu()

func _toggle_escape_menu() -> void:
	if get_tree().paused:
		_resume_game()
	else:
		_pause_game()
	
	
func _pause_game() -> void:
	get_tree().paused = true
	escape_panel.visible = true
	player.release_mouse()


func _resume_game() -> void:
	escape_panel.visible = false
	get_tree().paused = false
	player.capture_mouse()

func _on_escape_settings_pressed() -> void:
	settings_from_pause = true
	escape_panel.visible = false
	settings_panel.visible = true

func _on_escape_controls_pressed() -> void:
	controls_from_pause = true
	escape_panel.visible = false
	controls_panel.visible = true
