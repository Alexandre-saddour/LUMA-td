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
signal imprisoned(tower: TowerState, target: MobState)
signal exploded(projectile: Projectile)
signal detonation(kind: String, point: Vector2, radius: float)
signal boosted(source: TowerState, ally: TowerState)
signal inverted(mob: MobState, damage: int)
signal scored(sniper: TowerState)
signal killed(mob: MobState)
signal robbed(mob: MobState)
signal leaked(mob: MobState)
signal cleared(number: int, reward: int)
signal finished(won: bool)
