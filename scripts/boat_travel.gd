extends Node

@onready var home_boat_area: Area3D = $Boat/HomeBoatArea
@onready var island_boat_area: Area3D = $Boat2/IslandBoatArea
@onready var home_dock_spawn: Marker3D = $HomeDockSpawn
@onready var island_dock_spawn: Marker3D = $IslandDockSpawn
@onready var boat_interaction_prompt: Label = $"../UI/BoatInteractionPrompt"


var player

var player_nearby: bool = false
var current_destination: Marker3D = null
var travel_unlocked: bool = false

func _ready() -> void:
	player = get_tree().get_first_node_in_group("player")
	
	home_boat_area.body_entered.connect(_on_home_boat_entered)
	home_boat_area.body_exited.connect(_on_home_boat_exited)
	
	island_boat_area.body_entered.connect(_on_island_boat_entered)
	island_boat_area.body_exited.connect(_on_island_boat_exited)
	
	boat_interaction_prompt.visible = false

func _on_home_boat_entered(body: Node3D) -> void:
	if body.is_in_group("player"):
		player_nearby = true
		current_destination = island_dock_spawn
		
		if travel_unlocked:
			boat_interaction_prompt.text = "F - To Travel"
		else:
			boat_interaction_prompt.text = "Please pay 800 Gold to Jerome to unlock boat travel!"
		
		boat_interaction_prompt.visible = true

func _on_home_boat_exited(body: Node3D) -> void:
	if body.is_in_group("player"):
		player_nearby = false
		current_destination = null
		boat_interaction_prompt.visible = false
	

func _on_island_boat_entered(body: Node3D) -> void:
	if body.is_in_group("player"):
		player_nearby = true
		current_destination = home_dock_spawn
		
		if travel_unlocked:
			boat_interaction_prompt.text = "F - To Travel"
			boat_interaction_prompt.visible = true
		else:
			boat_interaction_prompt.visible = false
	
	
func _on_island_boat_exited(body: Node3D) -> void:
	if body.is_in_group("player"):
		player_nearby = false
		current_destination = null
		boat_interaction_prompt.visible = false
		

func _process(_delta: float) -> void:
	if player_nearby and Input.is_action_just_pressed("interact"):
		if current_destination != null:
			travel_to_destination()

func travel_to_destination() -> void:
	player.velocity = Vector3.ZERO
	player.global_position = current_destination.global_position
	player.global_rotation.y = current_destination.global_rotation.y
	player.look_rotation.y = current_destination.global_rotation.y
