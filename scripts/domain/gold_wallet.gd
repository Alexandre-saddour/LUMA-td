class_name GoldWallet
extends RefCounted
## Solde partagé entre les tours, les améliorations, les skins et la ville.

var balance: int

func _init(initial: int) -> void:
	balance = maxi(0, initial)

func credit(amount: int) -> void:
	if amount > 0:
		balance += amount

func spend(cost: int) -> bool:
	if cost < 0 or cost > balance:
		return false
	balance -= cost
	return true
