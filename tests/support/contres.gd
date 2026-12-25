extends "res://tests/support/arsenal.gd"
## Retirer un modèle ou un module sur les socles du témoin économe.
## Même rang et mêmes positions. Le coût local varie selon le modèle.
const ESSAIS := {
	26: [6, [[22,23,34,35,45,6], [1,2,42]], [
		["comete","givre"], ["comete","luciole"], ["comete","comete"],
		["luciole","givre"], ["canon","givre"], ["luciole","luciole"]]],
	28: [10, [[21,22,35,36,45,46,7,8]], [
		["canon"], ["sniper"], ["comete"], ["luciole"], ["railgun"]]],
	29: [10, [[13,14,19,20,43,44,7,8],[9,10,23]], [
		["luciole","canon","M022"], ["luciole","canon",""], ["luciole","canon","M025"]]],
}

func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	var dir := "res://build/eval/" + (args[0] if args else "apres")
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(dir))
	var resultats := []
	for n in ESSAIS:
		var scene = load("res://scenes/niveau_%02d.tscn" % n).instantiate()
		niveau = scene.level
		plateau = scene.carte.layout()
		scene.free()
		numero = ESSAIS[n][0]
		for equipes in ESSAIS[n][2]:
			var resultat := _comparer(ESSAIS[n][1], equipes)
			resultats.append(resultat)
			print(resultat)
	var fichier := FileAccess.open(dir.path_join("contres.json"), FileAccess.WRITE)
	fichier.store_string(JSON.stringify(resultats))
	fichier.close()
	quit(int(erreurs > 0))

func _comparer(lignes: Array, equipes: Array) -> Dictionary:
	var ville := CityState.new(Luma.campaign())
	ville.unlock_all()
	var jeu := Simulation.new(niveau, plateau, Luma.campaign(), GoldWallet.new(50000), ville)
	jeu.life = 10000
	jeu.wave = numero-1
	var bilan := {"n":niveau.number,"v":numero,"equipe":equipes,"degats":0,"soins":0}
	for i in lignes.size():
		var id: String = equipes[i]
		var montage := PackedStringArray(Joueur.MONTAGES[id])
		if niveau.number == 26 and id == "comete":
			montage[1] = "M032"
		if niveau.number == 28 and id in ["canon","sniper"]:
			montage[1] = "M040"
		if niveau.number == 29:
			montage[1] = equipes[2]
		for piece in montage:
			assert(not piece or ville.research.can_fit(id,piece))
		ville.research.equipment[id] = montage
		for j in lignes[i]:
			_poser(jeu,j-1,id,4 if niveau.number == 29 and j == 23 else 5)
	jeu.events.damaged.connect(func(_t,_m,_p,d): bilan.degats += d)
	jeu.events.spawned.connect(func(m):
		m.healed.connect(func(soin,_reduit,_temps): bilan.soins += soin))
	jeu.launch()
	for tick in 28800:
		jeu.step(GameSession.STEP)
		if jeu.state != "wave":
			break
	assert(jeu.state != "wave")
	bilan.pertes = 10000 - jeu.life
	bilan.cout = jeu.tower_spending
	return bilan
