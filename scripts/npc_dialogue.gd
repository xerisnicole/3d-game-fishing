extends Control

signal dialogue_closed

@onready var exit_button: Button = $DialoguePanel/DialogueContent/ExitButton
@onready var sell_fish_button: Button = $DialoguePanel/DialogueContent/SellFishButton
@onready var dialogue_panel: Panel = $DialoguePanel
@onready var selling_panel: Panel = $SellingPanel

var player


func _ready() -> void:
	visible = false
	selling_panel.visible = false
	
	player = get_tree().get_first_node_in_group("player")
	exit_button.pressed.connect(close_dialogue)
	sell_fish_button.pressed.connect(open_selling_menu)
	
	print("NPC Dialogue is running!")
	print("SellingPanel found: ", $SellingPanel)
	print("SellingPanel script: ", $SellingPanel.get_script())
	print("SellingPanel inside tree: ", $SellingPanel.is_inside_tree())
	
func close_dialogue() -> void:
	dialogue_panel.visible = true
	selling_panel.visible = false
	
	visible = false
	player.dialogue_open = false
	player.capture_mouse()
	player.hotbar_background.visible = true
	
	dialogue_closed.emit()
	
func open_selling_menu() -> void:
	dialogue_panel.visible = false
	selling_panel.visible = true

	selling_panel.refresh_fish_list()
	selling_panel.sell_all_confirmation.visible = false
