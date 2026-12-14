extends Area3D

@onready var jerome_panel: Panel = $"../../../../../UI/NPCDialogue/JeromePanel"
@onready var boat_docking_spawns: Node = $"../../../../../BoatDockingSpawns"
@onready var yes_button: Button = $"../../../../../UI/NPCDialogue/JeromePanel/JeromeContent/HBoxContainer/YesButton"
@onready var no_button: Button = $"../../../../../UI/NPCDialogue/JeromePanel/JeromeContent/HBoxContainer/NoButton"
@onready var jerome_dialogue_text: Label = $"../../../../../UI/NPCDialogue/JeromePanel/JeromeContent/JeromeDialogueText"
@onready var npc_dialogue: Control = $"../../../../../UI/NPCDialogue"
@onready var gold_earned_label: Label = $"../../../../../UI/GoldEarnedLabel"

var player
var interaction_prompt: Label

var player_nearby: bool = false
var dialogue_open: bool = false


func _ready() -> void:
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)

	player = get_tree().get_first_node_in_group("player")
	interaction_prompt = get_tree().get_first_node_in_group("interaction_prompt")

	jerome_panel.visible = false
	yes_button.pressed.connect(_on_yes_pressed)
	no_button.pressed.connect(_on_no_pressed)

func _process(_delta: float) -> void:
	if player_nearby and not dialogue_open:
		if Input.is_action_just_pressed("interact"):
			open_jerome_dialogue()


func _on_body_entered(body: Node3D) -> void:
	if body.is_in_group("player"):
		player_nearby = true
		interaction_prompt.visible = true
	

func _on_body_exited(body: Node3D) -> void:
	if body.is_in_group("player"):
		player_nearby = false
		interaction_prompt.visible = false
	

func open_jerome_dialogue() -> void:
	dialogue_open = true
	interaction_prompt.visible = false
	
	npc_dialogue.visible = true
	
	npc_dialogue.dialogue_panel.visible = false
	npc_dialogue.selling_panel.visible = false
	
	jerome_panel.visible = true
	
	player.dialogue_open = true
	player.velocity = Vector3.ZERO
	player.release_mouse()
	player.hotbar_background.visible = false
	
	if boat_docking_spawns.travel_unlocked:
		jerome_dialogue_text.text = "You've already unlocked the small island! Have fun exploring and fishing!"
		jerome_dialogue_text.add_theme_font_size_override("font_size", 20)
		yes_button.visible = false
		no_button.visible = true
		no_button.text = "Exit"
	
	else:
		jerome_dialogue_text.text = "Would you like to pay 800 Gold to travel to the small island?"
		
		yes_button.visible = true
		no_button.visible = true
		no_button.text = "No"


func _on_yes_pressed() -> void:
	var gold_manager = get_node("/root/GoldManager")
	
	if gold_manager.spend_gold(800):
		show_gold_spent(800)
		boat_docking_spawns.travel_unlocked = true
		
		jerome_dialogue_text.text = "Thank you! Enjoy your trip!"
		
		yes_button.visible = false
		no_button.visible = true
		no_button.text = "Exit"
		
	else:
		jerome_dialogue_text.text = "You don't have enough Gold! Please come back when you have 800 Gold."
		jerome_dialogue_text.add_theme_font_size_override("font_size", 20)
		
		yes_button.visible = false
		no_button.text = "Exit"

func _on_no_pressed() -> void:
	close_jerome_dialogue()

func close_jerome_dialogue() -> void:
	jerome_panel.visible = false
	npc_dialogue.visible = false
	
	dialogue_open = false
	
	player.dialogue_open = false
	player.capture_mouse()
	player.hotbar_background.visible = true

func show_gold_spent(amount: int) -> void:
	gold_earned_label.text = "-" + str(amount)
	gold_earned_label.add_theme_color_override("font_color", Color.RED)
	gold_earned_label.visible = true
	gold_earned_label.modulate.a = 1.0
	gold_earned_label.scale = Vector2(0.7, 0.7)
	
	var original_position = gold_earned_label.position
	var tween = create_tween().set_parallel(true)
	
	tween.tween_property(gold_earned_label, "scale", Vector2.ONE, 0.2).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_property(gold_earned_label, "position:y", original_position.y - 35, 1.0).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	tween.tween_property(gold_earned_label, "modulate:a", 0.0, 1.0)
	
	tween.chain().tween_callback(_hide_gold_spent)

func _hide_gold_spent() -> void:
	gold_earned_label.visible = false
	gold_earned_label.position = Vector2(gold_earned_label.position.x, gold_earned_label.position.y + 35)
