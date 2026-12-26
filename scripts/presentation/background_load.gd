extends RefCounted
## Une requête de ResourceLoader doit être rendue une seule fois.
## Le retrait d'un niveau laisse le décodage se terminer en arrière-plan.
## Si l'application se ferme avant la prochaine trame, seule la sortie de
## la racine attend le résultat, avant la destruction des chargeurs.
static func finish(tree: SceneTree, path: String) -> Resource:
	var release := func(): ResourceLoader.load_threaded_get(path)
	tree.root.tree_exiting.connect(release, CONNECT_ONE_SHOT)
	while ResourceLoader.load_threaded_get_status(path) == ResourceLoader.THREAD_LOAD_IN_PROGRESS:
		await tree.process_frame
	tree.root.tree_exiting.disconnect(release)
	return ResourceLoader.load_threaded_get(path)
