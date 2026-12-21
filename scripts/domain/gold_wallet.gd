class_name GoldWallet
extends RefCounted
## Solde partagé entre les tours, les améliorations, les skins et la ville.

var balance: int
var admin := false
## L’or disponible pour un achat ordinaire ou un vol ne comprend pas la dette.
var available: int:
	get:
		return maxi(0, balance)

func _init(initial: int) -> void:
	balance = maxi(0, initial)

func credit(amount: int) -> void:
	if amount > 0:
		balance += amount

## Le tarif effectif sert aussi à l’affichage et au calcul des reventes.
func price(cost: int) -> int:
	return 0 if admin and cost > 0 else cost

func can_afford(cost: int) -> bool:
	return cost >= 0 and available >= price(cost)

func spend(cost: int) -> bool:
	return withdraw(price(cost))

## Un retrait direct, comme le vol du Chapardeur, reste indépendant des achats.
func withdraw(amount: int) -> bool:
	if amount < 0 or amount > available:
		return false
	balance -= amount
	return true
