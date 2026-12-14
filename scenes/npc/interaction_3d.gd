extends Area3D

var interaction_prompt: Label
var npc_dialogue: Control
var player

var player_nearby: bool = false
var dialogue_open: bool = false


func _ready() -> void:
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)
	
	interaction_prompt = get_tree().get_first_node_in_group("interaction_prompt")
	npc_dialogue = get_tree().get_first_node_in_group("npc_dialogue")
	player = get_tree().get_first_node_in_group("player")
	npc_dialogue.dialogue_closed.connect(_on_dialogue_closed)
	interaction_prompt.visible = false
	npc_dialogue.visible = false
	
	
func _process(_delta: float) -> void:
	if player_nearby and not dialogue_open:
		if Input.is_action_just_pressed("interact"):
			open_dialogue()
			
			
func _on_body_entered(body: Node3D) -> void:
	if body.is_in_group("player"):
		player_nearby = true
		interaction_prompt.visible = true
		
		
func _on_body_exited(body: Node3D) -> void:
	if body.is_in_group("player"):
		player_nearby = false
		interaction_prompt.visible = false
		
		
func open_dialogue() -> void:
	dialogue_open = true
	interaction_prompt.visible = false
	npc_dialogue.visible = true
	npc_dialogue.dialogue_panel.visible = true
	npc_dialogue.selling_panel.visible = false
	
	player.dialogue_open = true
	player.velocity = Vector3.ZERO
	player.release_mouse()
	
	player.hotbar_background.visible = false

func _on_dialogue_closed() -> void:
	dialogue_open = false
	
	if player_nearby:
		interaction_prompt.visible = true
