extends Label


func _ready() -> void:
	text = "Gold: " + str(GoldManager.gold)
	GoldManager.gold_changed.connect(_on_gold_changed)
	
	
	
func _on_gold_changed(new_amount: int) -> void:
	text = "Gold: " + str(new_amount)
						
