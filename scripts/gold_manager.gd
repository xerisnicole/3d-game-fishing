extends Node

signal gold_changed(new_amount: int)

var gold: int = 1000

func add_gold(amount: int) -> void:
	if amount <= 0:
		return
	
	gold += amount
	gold_changed.emit(gold)
	print("Gold added! Current Balance: ", gold)

func spend_gold(amount: int) -> bool:
	if amount <= 0:
		return false
	
	if gold >= amount:
		gold -= amount
		gold_changed.emit(gold)
		print("Gold spent! Current Balance: ", gold)
		return true
	
	print("Not enough gold!")
	return false
