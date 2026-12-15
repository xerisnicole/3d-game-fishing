# ProtoController v1.0 by Brackeys
# CC0 License
# Intended for rapid prototyping of first-person games.
# Happy prototyping!

extends CharacterBody3D

## Can we move around?
@export var can_move : bool = true
## Are we affected by gravity?
@export var has_gravity : bool = true
## Can we press to jump?
@export var can_jump : bool = true
## Can we hold to run?
@export var can_sprint : bool = false
## Can we press to enter freefly mode (noclip)?
@export var can_freefly : bool = false

@export_group("Speeds")
@export var look_speed : float = 0.002

@export var base_speed : float = 5.5
@export var jump_velocity : float = 8.0
@export var sprint_speed : float = 8.0
@export var freefly_speed : float = 25.0

@export_group("Movement Physics")
@export var ground_acceleration : float = 20.0
@export var ground_deceleration : float = 25.0

@export var air_acceleration : float = 6.5
@export var air_deceleration : float = 8.0

@export var gravity_multiplier : float = 2.5

@export_group("Input Actions")
## Name of Input Action to move Left.
@export var input_left : String = "ui_left"
## Name of Input Action to move Right.
@export var input_right : String = "ui_right"
## Name of Input Action to move Forward.
@export var input_forward : String = "ui_up"
## Name of Input Action to move Backward.
@export var input_back : String = "ui_down"
## Name of Input Action to Jump.
@export var input_jump : String = "ui_accept"
## Name of Input Action to Sprint.
@export var input_sprint : String = "sprint"
## Name of Input Action to toggle freefly mode.
@export var input_freefly : String = "freefly"

var mouse_captured : bool = false
var look_rotation : Vector2
var move_speed : float = 0.0
var freeflying : bool = false
var inventory_open : bool = false
var fishingStarted : bool = false
var dialogue_open: bool = false

## IMPORTANT REFERENCES
@onready var head: Node3D = $Head
@onready var collider: CollisionShape3D = $Collider
@onready var inventory: Panel = $"../UI/Inventory"
@onready var fishing_rod: Node3D = $Head/Camera3D/FishingRod
@onready var hotbar: HBoxContainer = %Hotbar
@onready var hotbar_background: Panel = $"../UI/HotbarBackground"



func _ready() -> void:
	check_input_mappings()
	look_rotation.y = rotation.y
	look_rotation.x = head.rotation.x

func _unhandled_input(event: InputEvent) -> void:
	if Input.is_action_just_pressed("fish"):
		var fishing_minigame = get_tree().current_scene.get_node_or_null("UI/FishingMiniGame")
		
		if fishing_minigame != null and fishing_minigame.visible:
			return
			
		var catch_display = get_tree().get_first_node_in_group("catch_display")
		
		if catch_display != null and catch_display.catch_display_open:
			print("Fishing blocked: Catch display is open!")
			return
		
		if hotbar.fishing_rod_equipped and hotbar.selected_slot == 1:
			if not fishingStarted:
				fishingStarted = true
				set_physics_process(false)
				fishing_rod.start_fishing()
			else:
				fishingStarted = false
				set_physics_process(true)
				fishing_rod.stop_fishing()
	
	# Mouse capturing
	if not dialogue_open and not inventory_open:
		if Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
			capture_mouse()

	if Input.is_key_pressed(KEY_ESCAPE):
		release_mouse()
	
	# Look around
	if mouse_captured and event is InputEventMouseMotion:
		rotate_look(event.relative)
	
	# Toggle freefly mode
	if can_freefly and Input.is_action_just_pressed(input_freefly):
		if not freeflying:
			enable_freefly()
		else:
			disable_freefly()

func _process(delta: float) -> void:
	if Input.is_action_just_pressed("inventory"):
		toggle_inventory()

func _physics_process(delta: float) -> void:
	if dialogue_open:
		velocity = Vector3.ZERO
		return
	
	# Handle freefly mode
	if can_freefly and freeflying:
		var input_dir := Input.get_vector(input_left, input_right, input_forward, input_back)
		var motion := (head.global_basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
		motion *= freefly_speed * delta
		move_and_collide(motion)
		return
	
	# Apply gravity
	if has_gravity and not is_on_floor():
		velocity += get_gravity() * gravity_multiplier * delta
	
	# Jumping
	if can_jump and not inventory_open:
		if Input.is_action_just_pressed(input_jump) and is_on_floor():
			velocity.y = jump_velocity
	
	# Determine movement speed
	if can_sprint and Input.is_action_pressed(input_sprint):
		move_speed = sprint_speed
	else:
		move_speed = base_speed
	
	# Handle movement
	if can_move and not inventory_open:
		var input_dir := Input.get_vector(input_left, input_right, input_forward, input_back)
		var move_dir := (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
	
		var acceleration = ground_acceleration
		var deceleration = ground_deceleration
	
		# Reduce control while airborne
		if not is_on_floor():
			acceleration = air_acceleration
			deceleration = air_deceleration
	
		if move_dir != Vector3.ZERO:
			velocity.x = move_toward(
				velocity.x,
				move_dir.x * move_speed,
				acceleration * delta
			)
		
			velocity.z = move_toward(
				velocity.z,
				move_dir.z * move_speed,
				acceleration * delta
			)
		else:
			velocity.x = move_toward(velocity.x, 0.0, deceleration * delta)
			velocity.z = move_toward(velocity.z, 0.0, deceleration * delta)
		
	else:
		velocity.x = 0.0
		velocity.z = 0.0
	
	# Move character
	move_and_slide()


## Rotate us to look around.
## Base of controller rotates around y (left/right). Head rotates around x (up/down).
## Modifies look_rotation based on rot_input, then resets basis and rotates by look_rotation.
func rotate_look(rot_input : Vector2):
	look_rotation.x -= rot_input.y * look_speed
	look_rotation.x = clamp(look_rotation.x, deg_to_rad(-85), deg_to_rad(85))
	look_rotation.y -= rot_input.x * look_speed
	transform.basis = Basis()
	rotate_y(look_rotation.y)
	head.transform.basis = Basis()
	head.rotate_x(look_rotation.x)


func enable_freefly():
	collider.disabled = true
	freeflying = true
	velocity = Vector3.ZERO

func disable_freefly():
	collider.disabled = false
	freeflying = false


func capture_mouse():
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
	mouse_captured = true


func release_mouse():
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	mouse_captured = false


## Checks if some Input Actions haven't been created.
## Disables functionality accordingly.
func check_input_mappings():
	if can_move and not InputMap.has_action(input_left):
		push_error("Movement disabled. No InputAction found for input_left: " + input_left)
		can_move = false
	if can_move and not InputMap.has_action(input_right):
		push_error("Movement disabled. No InputAction found for input_right: " + input_right)
		can_move = false
	if can_move and not InputMap.has_action(input_forward):
		push_error("Movement disabled. No InputAction found for input_forward: " + input_forward)
		can_move = false
	if can_move and not InputMap.has_action(input_back):
		push_error("Movement disabled. No InputAction found for input_back: " + input_back)
		can_move = false
	if can_jump and not InputMap.has_action(input_jump):
		push_error("Jumping disabled. No InputAction found for input_jump: " + input_jump)
		can_jump = false
	if can_sprint and not InputMap.has_action(input_sprint):
		push_error("Sprinting disabled. No InputAction found for input_sprint: " + input_sprint)
		can_sprint = false
	if can_freefly and not InputMap.has_action(input_freefly):
		push_error("Freefly disabled. No InputAction found for input_freefly: " + input_freefly)
		can_freefly = false
		

func toggle_inventory():
	inventory_open = !inventory_open
	inventory.visible = inventory_open

	if inventory_open:
		# Play the opening sound.
		inventory.play_open_sound()

		velocity = Vector3.ZERO
		release_mouse()
	else:
		# Play the closing sound.
		inventory.play_close_sound()

		capture_mouse()
