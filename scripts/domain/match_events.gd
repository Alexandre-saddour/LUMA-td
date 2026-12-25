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
## Une munition qui repart de sa victime garde l'arme et sa propre trajectoire.
signal relayed(tower: TowerState, origin: MobState, target: MobState, rail: TowerState.RailShot)
## Positions au sol figées au déclenchement. Origine absente pour un impact local.
signal module_triggered(tower: TowerState, id: String, point: Vector2, origin: Vector2, radius: float)
signal imprisoned(tower: TowerState, target: MobState)
signal exploded(projectile: Projectile)
signal detonation(kind: String, point: Vector2, radius: float)
signal boosted(source: TowerState, ally: TowerState)
signal inverted(mob: MobState, damage: int)
signal scored(sniper: TowerState)
## Dégâts après protections, avant et après plafonnement aux PV restants.
signal damaged(source: TowerState, mob: MobState, amount: int, effective: int)
signal killed(mob: MobState)
signal robbed(mob: MobState)
signal leaked(mob: MobState)
signal cleared(number: int, reward: int)
signal finished(won: bool)
