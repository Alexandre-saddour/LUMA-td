extends RefCounted
## Fiches des succès. Les identifiants sont aussi les clés de sauvegarde.

const MODULE_COUNT := len(preload("research_catalog.gd").MODULES)
const TIERS := ["bronze", "argent", "or"]

const CATEGORIES: Dictionary[String, String] = {
	"campagne": "Campagne",
	"combat": "Combat et tactique",
	"arsenal": "Arsenal et spécialisations",
	"archipel": "Archipel",
	"science": "Science et atelier",
	"collection": "Collection et économie",
}

const CATALOG: Dictionary[String, Dictionary] = {
	# --- Campagne (13) ---
	"premiere_victoire": {
		"name": "Premier rempart",
		"desc": "Remporter une première victoire sur n’importe quelle carte.",
		"category": "campagne", "tier": "bronze", "goal": 1, "hidden": false,
	},
	"boss_roi": {
		"name": "Chute du Roi",
		"desc": "Vaincre le Roi Pom dans la Lune de nacre.",
		"category": "campagne", "tier": "bronze", "goal": 1, "hidden": false,
	},
	"boss_mycelios": {
		"name": "Fin de la charge",
		"desc": "Vaincre Mycélios dans la Nuit des lucioles.",
		"category": "campagne", "tier": "bronze", "goal": 1, "hidden": false,
	},
	"boss_sirocco": {
		"name": "Tempête apaisée",
		"desc": "Vaincre Sirocco dans le Désert solaire.",
		"category": "campagne", "tier": "argent", "goal": 1, "hidden": false,
	},
	"boss_floe": {
		"name": "Dégel polaire",
		"desc": "Vaincre l’Amirale Floé sur la Banquise céleste.",
		"category": "campagne", "tier": "argent", "goal": 1, "hidden": false,
	},
	"boss_azalee": {
		"name": "Saison close",
		"desc": "Vaincre Dame Azalée dans les Jardins du couchant.",
		"category": "campagne", "tier": "argent", "goal": 1, "hidden": false,
	},
	"boss_umbro": {
		"name": "Maître de l’éclipse",
		"desc": "Vaincre Umbro à La dernière porte.",
		"category": "campagne", "tier": "or", "goal": 1, "hidden": false,
	},
	"tous_les_boss": {
		"name": "Chasseur de souverains",
		"desc": "Vaincre les six boss de la campagne.",
		"category": "campagne", "tier": "or", "goal": 6, "hidden": false,
	},
	"biome_parfait": {
		"name": "Constellation parfaite",
		"desc": "Obtenir 3 étoiles sur les 5 cartes d’un même biome.",
		"category": "campagne", "tier": "argent", "goal": 5, "hidden": false,
	},
	"campagne_terminee": {
		"name": "Gardien de la Citadelle",
		"desc": "Remporter la victoire sur les 30 cartes de la campagne.",
		"category": "campagne", "tier": "or", "goal": 30, "hidden": false,
	},
	"etoiles_30": {
		"name": "Ciel naissant",
		"desc": "Cumuler 30 étoiles sur l’atlas de la campagne.",
		"category": "campagne", "tier": "bronze", "goal": 30, "hidden": false,
	},
	"etoiles_60": {
		"name": "Voûte étoilée",
		"desc": "Cumuler 60 étoiles sur l’atlas de la campagne.",
		"category": "campagne", "tier": "argent", "goal": 60, "hidden": false,
	},
	"etoiles_90": {
		"name": "Perfection astrale",
		"desc": "Obtenir les 90 étoiles de la campagne.",
		"category": "campagne", "tier": "or", "goal": 90, "hidden": false,
	},

	# --- Combat et tactique (22) ---
	"sans_faute": {
		"name": "Serre intacte",
		"desc": "Terminer une carte complète avec tous ses cœurs (3 étoiles).",
		"category": "combat", "tier": "bronze", "goal": 1, "hidden": false,
	},
	"sur_le_fil": {
		"name": "Sur le fil",
		"desc": "Remporter une carte complète avec un seul cœur restant.",
		"category": "combat", "tier": "argent", "goal": 1, "hidden": true,
	},
	"sans_vente": {
		"name": "Plan infaillible",
		"desc": "Remporter une carte complète sans vendre une seule tour.",
		"category": "combat", "tier": "argent", "goal": 1, "hidden": false,
	},
	"quatre_horizons": {
		"name": "Quatre horizons",
		"desc": "Obtenir 3 étoiles sur une carte à quatre portails.",
		"category": "combat", "tier": "or", "goal": 1, "hidden": false,
	},
	"eliminations_100": {
		"name": "Première escarmouche",
		"desc": "Éliminer 500 créatures au total.",
		"category": "combat", "tier": "bronze", "goal": 500, "hidden": false,
	},
	"eliminations_1000": {
		"name": "Défenseur aguerri",
		"desc": "Éliminer 3 000 créatures au total.",
		"category": "combat", "tier": "bronze", "goal": 3000, "hidden": false,
	},
	"eliminations_5000": {
		"name": "Vétéran des remparts",
		"desc": "Éliminer 10 000 créatures au total.",
		"category": "combat", "tier": "argent", "goal": 10000, "hidden": false,
	},
	"eliminations_15000": {
		"name": "Légende de LUMA",
		"desc": "Éliminer 25 000 créatures au total.",
		"category": "combat", "tier": "or", "goal": 25000, "hidden": false,
	},
	"vagues_50": {
		"name": "Garde constante",
		"desc": "Défendre 50 vagues avec succès.",
		"category": "combat", "tier": "bronze", "goal": 50, "hidden": false,
	},
	"vagues_200": {
		"name": "Sentinelle infatigable",
		"desc": "Défendre 200 vagues avec succès.",
		"category": "combat", "tier": "argent", "goal": 200, "hidden": false,
	},
	"en_plein_vol": {
		"name": "En plein vol",
		"desc": "Éliminer un Sautille en plein saut.",
		"category": "combat", "tier": "argent", "goal": 1, "hidden": true,
	},
	"rends_lor": {
		"name": "Rends l’or !",
		"desc": "Intercepter un Chapardeur avant qu’il ne ramène son butin au portail.",
		"category": "combat", "tier": "bronze", "goal": 1, "hidden": false,
	},
	"garde_tresor": {
		"name": "Garde du trésor",
		"desc": "Intercepter 10 Chapardeurs chargés d’or.",
		"category": "combat", "tier": "argent", "goal": 10, "hidden": false,
	},
	"avant_eclosion": {
		"name": "Avant l’éclosion",
		"desc": "Éliminer 15 Figuines avant qu’elles ne libèrent leurs Pépins.",
		"category": "combat", "tier": "bronze", "goal": 15, "hidden": false,
	},
	"sans_enfouissement": {
		"name": "Pas le temps de creuser",
		"desc": "Éliminer un Sablot avant qu’il ne puisse s’enfouir.",
		"category": "combat", "tier": "argent", "goal": 1, "hidden": true,
	},
	"deraillement": {
		"name": "Déraillement",
		"desc": "Détruire les deux wagons de Sirocco avant sa défaite.",
		"category": "combat", "tier": "argent", "goal": 1, "hidden": false,
	},
	"taille_printemps": {
		"name": "Taille de printemps",
		"desc": "Détruire 3 bourgeons de Dame Azalée avant leur floraison.",
		"category": "combat", "tier": "argent", "goal": 3, "hidden": false,
	},
	"juste_a_temps": {
		"name": "Juste devant la porte",
		"desc": "Éliminer une créature à moins de 120 unités de la porte de la serre.",
		"category": "combat", "tier": "bronze", "goal": 1, "hidden": true,
	},
	"brise_floraison": {
		"name": "Saison sèche",
		"desc": "Terminer une vague Floraison sans perdre de cœur.",
		"category": "combat", "tier": "argent", "goal": 1, "hidden": false,
	},
	"brise_gres": {
		"name": "Brise-roche",
		"desc": "Terminer une vague Plaques de grès sans perdre de cœur.",
		"category": "combat", "tier": "argent", "goal": 1, "hidden": false,
	},
	"brise_vent": {
		"name": "Contre le vent",
		"desc": "Terminer une vague Vent arrière sans perdre de cœur.",
		"category": "combat", "tier": "argent", "goal": 1, "hidden": false,
	},
	"brise_deferlante": {
		"name": "Brise-lame",
		"desc": "Terminer La déferlante (carte 26) sans perdre de cœur.",
		"category": "combat", "tier": "or", "goal": 1, "hidden": false,
	},

	# --- Arsenal et spécialisations (14) ---
	"premier_modele": {
		"name": "Première commande",
		"desc": "Acheter un premier nouveau modèle de tour à l’Usine.",
		"category": "arsenal", "tier": "bronze", "goal": 1, "hidden": false,
	},
	"arsenal_complet": {
		"name": "Arsenal complet",
		"desc": "Débloquer les 9 modèles de tours jouables à l’Usine.",
		"category": "arsenal", "tier": "argent", "goal": 9, "hidden": false,
	},
	"tour_elite": {
		"name": "Tour d’élite",
		"desc": "Améliorer au maximum portée, cadence, niveau max. et modules d’un même modèle à l’Usine.",
		"category": "arsenal", "tier": "argent", "goal": 10, "hidden": false,
	},
	"usine_maximale": {
		"name": "Usine à plein régime",
		"desc": "Acheter toutes les améliorations d’Usine pour les 9 modèles jouables.",
		"category": "arsenal", "tier": "or", "goal": 90, "hidden": false,
	},
	"premiere_spec": {
		"name": "Spécialiste",
		"desc": "Faire passer une tour au rang 5 et choisir sa spécialisation.",
		"category": "arsenal", "tier": "bronze", "goal": 1, "hidden": false,
	},
	"toutes_specs": {
		"name": "Maître tacticien",
		"desc": "Choisir au moins une fois chacune des 18 spécialisations de rang 5.",
		"category": "arsenal", "tier": "or", "goal": 18, "hidden": false,
	},
	"ligne_de_mire": {
		"name": "Ligne de mire",
		"desc": "Configurer et enregistrer une priorité de ciblage pour un modèle de tour.",
		"category": "arsenal", "tier": "bronze", "goal": 1, "hidden": false,
	},
	"tout_luciole": {
		"name": "Pure lumière",
		"desc": "Remporter une carte complète en n’utilisant que des Lucioles.",
		"category": "arsenal", "tier": "argent", "goal": 1, "hidden": false,
	},
	"orchestre_defense": {
		"name": "Orchestre de défense",
		"desc": "Remporter une carte complète avec au moins 5 modèles de tours différents en place.",
		"category": "arsenal", "tier": "argent", "goal": 1, "hidden": false,
	},
	"plateau_complet": {
		"name": "Plus une place libre",
		"desc": "Occuper simultanément tous les socles d’une carte.",
		"category": "arsenal", "tier": "argent", "goal": 1, "hidden": false,
	},
	"chasseur_tetes": {
		"name": "Tableau bien rempli",
		"desc": "Accumuler 50 éliminations avec un même Sniper spécialisé Tableau de chasse.",
		"category": "arsenal", "tier": "argent", "goal": 50, "hidden": false,
	},
	"retour_envoyeur": {
		"name": "Retour à l’envoyeur",
		"desc": "Éliminer une créature grâce aux dégâts d’Inversion de la Tour inhibitrice.",
		"category": "arsenal", "tier": "argent", "goal": 1, "hidden": true,
	},
	"cage_de_glace": {
		"name": "Sculpteur de givre",
		"desc": "Geler 50 créatures avec Neutralisation individuelle.",
		"category": "arsenal", "tier": "bronze", "goal": 50, "hidden": false,
	},
	"puissance_empalement": {
		"name": "Triple impact",
		"desc": "Déclencher 25 explosions d’Empalement avec le Canon lourd.",
		"category": "arsenal", "tier": "bronze", "goal": 25, "hidden": false,
	},

	# --- Archipel (6) ---
	"phare_allume": {
		"name": "La lumière revient",
		"desc": "Reconstruire le Phare de Port-Croissant.",
		"category": "archipel", "tier": "bronze", "goal": 1, "hidden": false,
	},
	"coeur_battant": {
		"name": "Cœur battant",
		"desc": "Réparer les quatre bâtiments stratégiques : Centre, Usine, Laboratoire et Atelier.",
		"category": "archipel", "tier": "bronze", "goal": 4, "hidden": false,
	},
	"nouveaux_horizons": {
		"name": "Nouveaux horizons",
		"desc": "Découvrir la Baie d’Écume, seconde île de l’archipel.",
		"category": "archipel", "tier": "bronze", "goal": 1, "hidden": false,
	},
	"explorateur_archipel": {
		"name": "Explorateur de l’archipel",
		"desc": "Découvrir les 5 îles de l’archipel.",
		"category": "archipel", "tier": "argent", "goal": 5, "hidden": false,
	},
	"iles_souriantes": {
		"name": "Îles souriantes",
		"desc": "Atteindre 50 points de bonheur dans l’archipel.",
		"category": "archipel", "tier": "argent", "goal": 50, "hidden": false,
	},
	"archipel_emerveille": {
		"name": "Archipel émerveillé",
		"desc": "Réparer les 44 lieux de l’archipel et atteindre 100 de bonheur.",
		"category": "archipel", "tier": "or", "goal": 44, "hidden": false,
	},

	# --- Science et atelier (10) ---
	"premiere_recherche": {
		"name": "Première découverte",
		"desc": "Terminer une première recherche au Centre technologique.",
		"category": "science", "tier": "bronze", "goal": 1, "hidden": false,
	},
	"branche_complete": {
		"name": "Spécialiste de domaine",
		"desc": "Terminer toutes les recherches d’un même domaine (Armement, Chimie ou Énergétique).",
		"category": "science", "tier": "argent", "goal": 1, "hidden": false,
	},
	"savant_citadelle": {
		"name": "Savant de la Citadelle",
		"desc": "Terminer les 21 recherches du Centre technologique.",
		"category": "science", "tier": "or", "goal": 21, "hidden": false,
	},
	"premiere_etude": {
		"name": "Biologiste de terrain",
		"desc": "Valider une première étude au Laboratoire génétique.",
		"category": "science", "tier": "bronze", "goal": 1, "hidden": false,
	},
	"toutes_etudes": {
		"name": "Généticien accompli",
		"desc": "Valider les 10 études du Laboratoire génétique.",
		"category": "science", "tier": "or", "goal": 10, "hidden": false,
	},
	"premier_module": {
		"name": "Premier atelier",
		"desc": "Fabriquer un premier module à l’Atelier des modules.",
		"category": "science", "tier": "bronze", "goal": 1, "hidden": false,
	},
	"vingt_modules": {
		"name": "Ingénieur modulaire",
		"desc": "Posséder 20 modules dans l’Atelier.",
		"category": "science", "tier": "argent", "goal": 20, "hidden": false,
	},
	"tous_modules": {
		"name": "Maître de l’Atelier",
		"desc": "Posséder les %d modules de l’Atelier, dont Harmonie de l’archipel." % MODULE_COUNT,
		"category": "science", "tier": "or", "goal": MODULE_COUNT, "hidden": false,
	},
	"sur_mesure": {
		"name": "Réglage sur-mesure",
		"desc": "Personnaliser l’équipement de modules d’un socle particulier sur la carte.",
		"category": "science", "tier": "bronze", "goal": 1, "hidden": false,
	},
	"bestiaire_complet": {
		"name": "Encyclopédie vivante",
		"desc": "Rencontrer les 33 espèces principales de la campagne dans le bestiaire.",
		"category": "science", "tier": "argent", "goal": 33, "hidden": false,
	},

	# --- Collection et économie (7) ---
	"premier_skin": {
		"name": "Premier style",
		"desc": "Acheter une première apparence dans la boutique de skins.",
		"category": "collection", "tier": "bronze", "goal": 1, "hidden": false,
	},
	"garde_robe": {
		"name": "Garde-robe stellaire",
		"desc": "Acheter 15 apparences dans la boutique de skins.",
		"category": "collection", "tier": "argent", "goal": 15, "hidden": false,
	},
	"famille_complete": {
		"name": "Collection complète",
		"desc": "Posséder les 9 apparences d’une même famille de tours payante.",
		"category": "collection", "tier": "argent", "goal": 9, "hidden": false,
	},
	"nouveau_pilote": {
		"name": "Nouveau copilote",
		"desc": "Choisir un autre pilote que le Guide.",
		"category": "collection", "tier": "bronze", "goal": 1, "hidden": false,
	},
	"tresorier": {
		"name": "Trésorier",
		"desc": "Disposer de 2 500 pièces d’or en même temps.",
		"category": "collection", "tier": "bronze", "goal": 2500, "hidden": false,
	},
	"tresor_archipel": {
		"name": "Trésor de l’archipel",
		"desc": "Disposer de 10 000 pièces d’or en même temps.",
		"category": "collection", "tier": "argent", "goal": 10000, "hidden": false,
	},
	"a_credit": {
		"name": "À crédit, sans souci",
		"desc": "Construire une tour à crédit puis rembourser intégralement sa dette au combat.",
		"category": "collection", "tier": "bronze", "goal": 1, "hidden": true,
	},
}
