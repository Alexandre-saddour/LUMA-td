class_name MatchEvents
extends RefCounted
## Événements synchrones d’une seule partie.

signal built(tower: TowerState)
signal upgraded(tower: TowerState)
signal sold(tower: TowerState, amount: int)
signal launched(number: int)
signal spawned(mob: MobState)
signal charged(mob: MobState)
signal fired(tower: TowerState, target: MobState)
signal exploded(projectile: Projectile)
signal killed(mob: MobState)
signal robbed(mob: MobState)
signal leaked(mob: MobState)
signal cleared(number: int, reward: int)
signal finished(won: bool)
