extends Panel

@onready var fish_container: VBoxContainer = $SellingContent/SellingColumns/InventoryPanel/InventoryContent/FishList/FishContainer
@onready var selected_fish_container: VBoxContainer = $SellingContent/SellingColumns/SelectedPanel/SelectedContent/SelectedFishList/SelectedFishContainer
@onready var total_gold_label: Label = $SellingContent/SellingColumns/SelectedPanel/SelectedContent/TotalGoldLabel
@onready var sell_selected_button: Button = $SellingContent/SellingColumns/SelectedPanel/SelectedContent/SellSelectedButton
@onready var sell_all_button: Button = $SellingContent/SellingColumns/SelectedPanel/SelectedContent/SellAllButton
@onready var back_button: Button = $SellingContent/SellingColumns/SelectedPanel/SelectedContent/BackButton
@onready var sell_message_label: Label = $"../../SellMessageLabel"
@onready var sell_all_confirmation: Panel = $SellAllConfirmation
@onready var confirmation_label: Label = $SellAllConfirmation/ConfirmationContent/ConfirmationLabel
@onready var confirm_button: Button = $SellAllConfirmation/ConfirmationContent/ConfirmButton
@onready var cancel_button: Button = $SellAllConfirmation/ConfirmationContent/CancelButton
@onready var gold_earned_label: Label = $"../../GoldEarnedLabel"


var inventory
var selected_fish: Dictionary = {}


func _ready() -> void:
	
	inventory = get_tree().get_first_node_in_group("player_inventory")
	
	sell_selected_button.pressed.connect(sell_selected_fish)
	sell_all_button.pressed.connect(sell_all_fish)
	back_button.pressed.connect(go_back)
	
	sell_message_label.modulate.a = 0.0
	gold_earned_label.visible = false
	sell_all_confirmation.visible = false
	
	confirm_button.pressed.connect(confirm_sell_all)
	cancel_button.pressed.connect(cancel_sell_all)
	
func refresh_fish_list() -> void:
	# Remove the old fish rows.
	for child in fish_container.get_children():
		child.queue_free()
	
	# Display all fish in the player's inventory.
	for item in inventory.inventory_items:
		if item["type"] != "fish":
			continue
		
		var fish: FishData = item["data"]
		
		var fish_id = fish.get_instance_id()
		var selected_quantity = selected_fish.get(fish_id, 0)
		var remaining_quantity = item["quantity"] - selected_quantity
		var price = get_fish_price(fish)
		
		# Skip fish with no remaining quantity.
		if remaining_quantity <= 0:
			continue
		
		var fish_row = preload("res://scenes/fish_sell_item.tscn").instantiate()
		fish_container.add_child(fish_row)
		fish_row.pressed.connect(select_fish.bind(fish))
		
		fish_row.get_node("HBoxContainer/QuantityLabel").text = "x" + str(remaining_quantity)
		fish_row.get_node("HBoxContainer/FishNameLabel").text = fish.fish_name
		fish_row.get_node("HBoxContainer/RarityLabel").text = "(" + FishData.FishRarity.keys()[fish.rarity].capitalize() + ")"
		fish_row.get_node("HBoxContainer/PriceLabel").text = "[" + str(price) + " Gold]"
		
		fish_row.get_node("HBoxContainer/QuantityLabel").add_theme_color_override("font_color", Color("#1e1e1e"))
		fish_row.get_node("HBoxContainer/FishNameLabel").add_theme_color_override("font_color", Color("#1e1e1e"))
		fish_row.get_node("HBoxContainer/PriceLabel").add_theme_color_override("font_color", Color("#d49b35"))
		fish_row.get_node("HBoxContainer/RarityLabel").add_theme_color_override("font_color", get_rarity_color(fish))
		
		
func refresh_selected_fish_list() -> void:
	# Remove the old selected fish rows.
	for child in selected_fish_container.get_children():
		child.queue_free()
		
	# Display fish that have been selected.
	for item in inventory.inventory_items:
		if item["type"] != "fish":
			continue
		
		var fish: FishData = item["data"]
		var fish_id = fish.get_instance_id()
		var selected_quantity = selected_fish.get(fish_id, 0)
		var price = get_fish_price(fish)
		
		# Don't display fish with zero selected quantity.
		if selected_quantity <= 0:
			continue
		
		var fish_row = preload("res://scenes/fish_sell_item.tscn").instantiate()
		selected_fish_container.add_child(fish_row)
		fish_row.pressed.connect(deselect_fish.bind(fish))
		
		fish_row.get_node("HBoxContainer/QuantityLabel").text = "x" + str(selected_quantity)
		fish_row.get_node("HBoxContainer/FishNameLabel").text = fish.fish_name
		fish_row.get_node("HBoxContainer/RarityLabel").text = "(" + FishData.FishRarity.keys()[fish.rarity].capitalize() + ")"
		fish_row.get_node("HBoxContainer/PriceLabel").text = "[" + str(price) + " Gold]"
		
		fish_row.get_node("HBoxContainer/QuantityLabel").add_theme_color_override("font_color", Color("#1e1e1e"))
		fish_row.get_node("HBoxContainer/FishNameLabel").add_theme_color_override("font_color", Color("#1e1e1e"))
		fish_row.get_node("HBoxContainer/PriceLabel").add_theme_color_override("font_color", Color("#d49b35"))
		fish_row.get_node("HBoxContainer/RarityLabel").add_theme_color_override("font_color", get_rarity_color(fish))
		
	refresh_total_gold()


func select_fish(fish: FishData) -> void:
	var fish_id = fish.get_instance_id()
	
	# Find how many of this fish the player owns.
	var owned_quantity = 0
	
	for item in inventory.inventory_items:
		if item["type"] == "fish" and item["data"] == fish:
			owned_quantity = item["quantity"]
			break
		
	# Find how many have already been selected.
	var current_selected = selected_fish.get(fish_id, 0)
	
	# Don't allow selecting more than the player owns.
	if current_selected >= owned_quantity:
		return
	
	selected_fish[fish_id] = current_selected + 1
	refresh_fish_list()
	refresh_selected_fish_list()
	
	print("Selected ", fish.fish_name, ": ", selected_fish[fish_id])

func deselect_fish(fish: FishData) -> void:
	var fish_id = fish.get_instance_id()
	var current_selected = selected_fish.get(fish_id, 0)
	
	if current_selected <= 0:
		return
	
	selected_fish[fish_id] = current_selected - 1
	
	if selected_fish[fish_id] <= 0:
		selected_fish.erase(fish_id)
	
	refresh_fish_list()
	refresh_selected_fish_list()

func sell_selected_fish() -> void:
	if selected_fish.is_empty():
		show_sell_message("Select a fish to sell!")
		return
	
	var total_gold = 0
	
	 # Go through the player's inventory.
	for item in inventory.inventory_items:
		if item["type"] != "fish":
			continue
	
		var fish: FishData = item["data"]
		var fish_id = fish.get_instance_id()
		var selected_quantity = selected_fish.get(fish_id, 0)
		
		if selected_quantity <= 0:
			continue
		
		# Calculate the gold earned.
		total_gold += get_fish_price(fish) * selected_quantity
		
		# Remove the selected quantity from inventory.
		item["quantity"] -= selected_quantity
		
	# Remove fish that have no quantity left.
	for i in range(inventory.inventory_items.size() - 1, -1, -1):
		var item = inventory.inventory_items[i]
		
		if item["type"] == "fish" and item["quantity"] <= 0:
			inventory.inventory_items.remove_at(i)
		
	# Give the player their gold.
	if total_gold > 0:
		GoldManager.add_gold(total_gold)
	
	# Clear the selected basket.
	selected_fish.clear()
	
	# Refresh the inventory and selling UI.
	inventory.refresh_inventory()
	refresh_fish_list()
	refresh_selected_fish_list()
	
	print("Sold selected fish! Earned ", total_gold, " Gold.")
	
	var npc_dialogue = get_tree().get_first_node_in_group("npc_dialogue")
	npc_dialogue.close_dialogue()
	show_gold_earned(total_gold)
	show_sell_message("Selling fish successful!")

func sell_all_fish() -> void:
	var total_gold = 0

	for item in inventory.inventory_items:
		if item["type"] != "fish":
			continue
	
		var fish: FishData = item["data"]
		total_gold += get_fish_price(fish) * item["quantity"]
	
	if total_gold <= 0:
		show_sell_message("You don't have fish in your inventory!")
		return
	
	confirmation_label.text = "Continue selling all fish?\nYou will get: " + str(total_gold) + " Gold"
	
	sell_all_confirmation.visible = true

func go_back() -> void:
	var npc_dialogue = get_tree().get_first_node_in_group("npc_dialogue")
	
	selected_fish.clear()
	
	refresh_fish_list()
	refresh_selected_fish_list()
	
	visible = false
	npc_dialogue.get_node("DialoguePanel").visible = true

func get_fish_price(fish: FishData) -> int:
	match fish.rarity:
		FishData.FishRarity.COMMON:
			return 5
		FishData.FishRarity.UNCOMMON:
			return 10
		FishData.FishRarity.RARE:
			return 25
		FishData.FishRarity.EPIC:
			return 50
		FishData.FishRarity.LEGENDARY:
			return 100
	
	return 0

func refresh_total_gold() -> void:
	var total = 0
	
	for item in inventory.inventory_items:
		if item["type"] != "fish":
			continue
		
		var fish: FishData = item["data"]
		var fish_id = fish.get_instance_id()
		var selected_quantity = selected_fish.get(fish_id, 0)
		
		total += get_fish_price(fish) * selected_quantity
		
	total_gold_label.text = "Total: " + str(total) + " Gold"

func get_rarity_color(fish: FishData) -> Color:
	match fish.rarity:
		FishData.FishRarity.COMMON:
			return Color("#555555")
		FishData.FishRarity.UNCOMMON:
			return Color("#45a66b")
		FishData.FishRarity.RARE:
			return Color("#3995d6")
		FishData.FishRarity.EPIC:
			return Color("#a65bd6")
		FishData.FishRarity.LEGENDARY:
			return Color("#e5a52e")
	
	return Color("#1e1e1e")

func show_sell_message(message: String) -> void:
	sell_message_label.text = message
	sell_message_label.visible = true
	sell_message_label.modulate.a = 1.0
	
	# Change color depending on the message.
	if message == "Selling fish successful!" or message == "All your fish are sold!":
		sell_message_label.add_theme_color_override("font_color", Color("#8FAF87"))
	else:
		sell_message_label.remove_theme_color_override("font_color")
	
	var tween = create_tween()
	tween.tween_interval(2.0)
	tween.tween_property(sell_message_label, "modulate:a", 0.0, 0.5)
	
	await tween.finished
	sell_message_label.visible = false

func confirm_sell_all() -> void:
	sell_all_confirmation.visible = false
	
	var total_gold = 0
	
	# Calculate the total value of all fish.
	for item in inventory.inventory_items:
		if item["type"] != "fish":
			continue
	
		var fish: FishData = item["data"]
		total_gold += get_fish_price(fish) * item["quantity"]
	
	# Remove all fish from inventory.
	for i in range(inventory.inventory_items.size() - 1, -1, -1):
		if inventory.inventory_items[i]["type"] == "fish":
			inventory.inventory_items.remove_at(i)
	
	# Give the player their gold.
	GoldManager.add_gold(total_gold)
	
	# Clear the selected basket.
	selected_fish.clear()
	
	# Refresh inventory.
	inventory.refresh_inventory()
	refresh_fish_list()
	refresh_selected_fish_list()
	
	print("Sold all fish! Earned ", total_gold, " Gold.")
	
	var npc_dialogue = get_tree().get_first_node_in_group("npc_dialogue")
	npc_dialogue.close_dialogue()
	show_gold_earned(total_gold)
	show_sell_message("All your fish are sold!")

func cancel_sell_all() -> void:
	sell_all_confirmation.visible = false

func show_gold_earned(amount: int) -> void:
	gold_earned_label.text = "+" + str(amount)
	gold_earned_label.visible = true
	gold_earned_label.remove_theme_color_override("font_color")
	
	gold_earned_label.modulate.a = 1.0
	gold_earned_label.scale = Vector2(0.7, 0.7)
	
	var original_position = gold_earned_label.position
	
	# Create the pop-up and floating animation.
	var tween = create_tween().set_parallel(true)
	
	tween.tween_property(
		gold_earned_label,
		"scale",
		Vector2(1.0, 1.0),
		0.2).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	
	tween.tween_property(
		gold_earned_label,
		"position",
		original_position + Vector2(0, -35),
		1.0).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	
	tween.tween_property(
		gold_earned_label,
		"modulate:a",
		0.0,
		1.0)
	
	await tween.finished
	
	gold_earned_label.visible = false
	gold_earned_label.position = original_position
