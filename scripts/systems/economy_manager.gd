class_name EconomyManager
extends Node
## Money: starting balance, construction spending and sale income (via
## EventBus.item_sold). MVP scope: no loans, maintenance or price swings.

@export var starting_money: int = 10000

var money: int = 0


func _ready() -> void:
	money = starting_money
	EventBus.item_sold.connect(_on_item_sold)


## Deduct a cost if affordable; otherwise report why and return false.
func try_spend(amount: int, what: String) -> bool:
	if amount <= 0:
		return true
	if money < amount:
		EventBus.build_rejected.emit("Not enough money for %s ($%d)" % [what, amount])
		return false
	money -= amount
	return true


func _on_item_sold(item_id: StringName, amount: int) -> void:
	var item := GameDB.get_item(item_id)
	if item != null:
		money += amount * item.base_price
