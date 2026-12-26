extends RefCounted
## Chaque ligne suit l'ordre de peinture du SVG. Un triplet donne la dernière
## forme incluse (à partir de zéro), la date d'entrée en ms et le mouvement.
## La pièce suivante commence à la forme qui suit, même si elle arrive avant.
enum { MUR, GAUCHE, DROITE, HAUT, BAS, TOIT, POUSSE, LUMIERE, FLEUR, AILE,
	ROUE, PENDULE, VOL, FLOTTE, LENTILLE, VITRE, VAPEUR, PIGNON, FEU, STORE }

const PORT := {
	"port-1": [[5,760,HAUT], [10,0,MUR], [14,160,GAUCHE], [15,320,DROITE],
		[17,870,FEU], [20,370,HAUT], [27,540,TOIT], [34,200,DROITE]],
	"port-3": [[0,750,PENDULE], [5,0,MUR], [6,190,BAS], [7,680,LUMIERE],
		[8,790,LUMIERE], [14,280,TOIT], [18,480,GAUCHE]],
	"port-4": [[0,390,HAUT], [1,510,HAUT], [2,630,HAUT], [5,160,DROITE],
		[27,0,MUR], [31,290,GAUCHE], [32,680,LUMIERE], [33,765,LUMIERE], [34,850,LUMIERE]],
	"port-5": [[5,0,MUR], [8,190,POUSSE], [11,260,POUSSE], [13,340,POUSSE],
		[16,430,POUSSE], [20,510,POUSSE], [23,610,VITRE], [25,330,GAUCHE], [27,820,FLEUR]],
	"port-6": [[0,740,PENDULE], [5,0,MUR], [6,150,BAS], [7,290,GAUCHE],
		[8,370,DROITE], [14,400,TOIT], [15,740,POUSSE], [16,830,POUSSE], [20,550,DROITE]],
	"port-8": [[4,0,MUR], [7,180,BAS], [8,290,GAUCHE], [9,350,DROITE],
		[14,360,TOIT], [15,470,HAUT], [16,540,GAUCHE], [17,630,DROITE], [18,790,FLOTTE]],
	"port-9": [[2,0,MUR], [3,130,BAS], [4,250,GAUCHE], [5,340,DROITE],
		[10,370,TOIT], [15,540,GAUCHE], [19,710,VOL]],
	"port-10": [[0,200,VAPEUR], [1,290,VAPEUR], [4,0,MUR], [5,180,BAS],
		[6,130,GAUCHE], [7,230,DROITE], [8,360,TOIT], [9,450,TOIT],
		[10,540,TOIT], [11,600,GAUCHE], [12,710,PIGNON]],
	"port-11": [[2,170,BAS], [6,0,MUR], [10,250,GAUCHE], [12,320,LUMIERE],
		[13,620,HAUT], [16,370,TOIT], [22,510,POUSSE], [27,580,DROITE], [28,730,PENDULE]],
	"port-12": [[0,690,PENDULE], [3,0,MUR], [4,160,BAS], [5,270,GAUCHE],
		[6,320,DROITE], [11,350,TOIT], [16,540,HAUT], [20,780,LUMIERE]],
	"port-13": [[0,320,GAUCHE], [3,0,MUR], [5,240,DROITE], [9,170,BAS],
		[16,400,VITRE], [18,490,HAUT], [21,610,VITRE], [23,700,HAUT],
		[26,810,LUMIERE], [27,650,POUSSE]],
	"port-14": [[0,310,GAUCHE], [1,410,DROITE], [6,480,HAUT], [8,0,MUR],
		[9,170,BAS], [10,290,GAUCHE], [13,590,VITRE], [15,810,FLOTTE]],
	"port-15": [[0,630,HAUT], [3,0,MUR], [4,120,BAS], [5,250,GAUCHE],
		[6,320,DROITE], [11,350,TOIT], [17,490,GAUCHE], [18,760,FLEUR]],
	"port-19": [[3,0,MUR], [7,280,POUSSE], [8,120,BAS], [10,470,FLEUR], [11,570,HAUT],
		[12,390,DROITE], [15,260,GAUCHE], [16,610,FLEUR], [17,700,FLEUR], [18,780,FLEUR], [19,860,FLEUR]],
	"port-20": [[0,190,GAUCHE], [1,280,DROITE], [12,0,MUR], [13,360,BAS],
		[14,450,BAS], [15,530,GAUCHE], [16,610,DROITE], [17,650,HAUT], [20,560,POUSSE], [30,770,FLOTTE]],
}

const ILES := {
	"ecume-1": [[1,0,MUR], [5,180,HAUT], [7,330,DROITE], [11,410,TOIT],
		[12,620,HAUT], [14,810,LUMIERE], [15,540,GAUCHE]],
	"ecume-3": [[0,580,POUSSE], [1,720,POUSSE], [2,0,MUR], [3,180,BAS],
		[7,260,GAUCHE], [9,420,VITRE], [10,640,FLEUR], [11,770,FLEUR], [12,850,FLEUR]],
	"ecume-6": [[1,0,MUR], [5,130,BAS], [9,270,TOIT], [10,410,HAUT], [12,490,GAUCHE],
		[25,620,ROUE], [26,860,LUMIERE], [27,690,POUSSE], [28,820,POUSSE]],
	"alizes-1": [[2,0,MUR], [9,150,BAS], [10,220,GAUCHE], [11,280,DROITE],
		[14,340,TOIT], [16,480,GAUCHE], [17,580,AILE], [18,680,POUSSE], [20,760,BAS], [21,820,LUMIERE]],
	"alizes-3": [[0,130,DROITE], [1,240,GAUCHE], [3,0,MUR], [6,390,TOIT],
		[9,560,BAS], [10,770,LUMIERE]],
	"alizes-6": [[0,0,MUR], [4,180,BAS], [5,520,FLOTTE], [6,350,HAUT],
		[7,390,GAUCHE], [8,650,POUSSE], [9,780,LUMIERE]],
	"petales-4": [[0,0,MUR], [1,150,GAUCHE], [2,240,DROITE], [3,400,FLEUR],
		[4,500,BAS], [5,580,BAS], [6,680,VOL], [7,810,VOL], [8,640,POUSSE]],
	"petales-6": [[2,0,MUR], [3,180,POUSSE], [6,270,FLEUR], [9,350,FLEUR],
		[12,440,FLEUR], [13,530,FLEUR], [16,550,VITRE], [17,680,BAS], [18,720,BAS], [19,810,VOL]],
	"veille-1": [[2,0,MUR], [4,160,HAUT], [7,230,BAS], [9,340,TOIT],
		[10,470,VITRE], [11,610,LENTILLE], [14,810,LUMIERE]],
	"veille-2": [[2,0,MUR], [7,170,BAS], [11,250,GAUCHE], [15,320,DROITE],
		[22,360,TOIT], [24,490,VITRE], [25,590,LUMIERE], [26,650,LUMIERE], [27,710,LUMIERE],
		[28,780,LUMIERE], [29,850,LUMIERE], [30,630,BAS], [31,560,BAS], [34,510,GAUCHE]],
	"veille-3": [[4,0,MUR], [5,180,BAS], [6,260,GAUCHE], [7,350,DROITE],
		[13,370,TOIT], [14,560,LUMIERE], [15,630,LUMIERE], [16,700,LUMIERE],
		[17,770,LUMIERE], [21,830,LUMIERE], [22,860,VITRE], [26,490,GAUCHE]],
	"veille-5": [[4,0,MUR], [5,160,BAS], [6,680,LUMIERE], [7,820,LUMIERE],
		[13,320,TOIT], [17,510,POUSSE], [21,610,LUMIERE], [22,760,FLEUR], [26,430,DROITE]],
	"veille-6": [[0,0,MUR], [5,140,BAS], [6,240,HAUT], [8,320,GAUCHE],
		[10,420,DROITE], [12,500,HAUT], [14,560,VITRE], [16,640,VITRE], [18,710,VITRE],
		[21,780,LUMIERE], [22,860,HAUT]],
}

# Les apparences ont leurs propres formes, jusque dans les accessoires de façade.
const APPARENCES := {
	"port-1": {
		"lagon": [[0,0,MUR], [1,160,GAUCHE], [2,260,DROITE], [3,380,POUSSE],
			[4,440,HAUT], [5,620,FEU], [6,840,LUMIERE], [7,540,TOIT]],
		"canopee": [[0,0,MUR], [1,240,POUSSE], [2,180,DROITE], [3,380,POUSSE],
			[4,620,FEU], [5,440,HAUT], [6,540,TOIT], [7,840,FLEUR]],
		"eclipse": [[0,0,MUR], [1,740,LUMIERE], [2,180,DROITE], [3,340,POUSSE],
			[4,620,FEU], [5,440,HAUT], [6,540,TOIT], [7,840,LUMIERE]],
	},
	"port-6": {
		"lagon": [[0,0,MUR], [1,150,BAS], [2,290,GAUCHE], [3,370,DROITE], [4,740,POUSSE],
			[5,780,PENDULE], [6,400,TOIT], [7,400,TOIT], [8,830,LUMIERE]],
		"canopee": [[0,0,MUR], [1,290,GAUCHE], [2,150,BAS], [3,740,POUSSE], [4,780,PENDULE],
			[5,400,TOIT], [6,400,TOIT], [7,780,FLEUR], [8,830,FLEUR]],
		"eclipse": [[0,0,MUR], [1,290,GAUCHE], [2,150,BAS], [3,740,POUSSE], [4,800,POUSSE],
			[5,400,TOIT], [6,400,TOIT], [7,820,LUMIERE], [8,400,TOIT], [9,840,LUMIERE], [10,400,TOIT]],
	},
	"port-8": {
		"lagon": [[8,0,MUR], [11,150,BAS], [12,240,GAUCHE], [13,310,DROITE], [30,610,POUSSE],
			[36,350,TOIT], [37,440,HAUT], [56,490,GAUCHE], [57,610,DROITE], [68,790,FLOTTE]],
		"canopee": [[8,0,MUR], [11,150,BAS], [12,240,GAUCHE], [13,310,DROITE], [18,610,FLEUR],
			[25,350,TOIT], [26,440,HAUT], [45,490,GAUCHE], [46,610,DROITE], [58,790,FLOTTE]],
		"eclipse": [[7,0,MUR], [10,150,BAS], [11,240,GAUCHE], [12,310,DROITE], [14,610,POUSSE],
			[20,350,TOIT], [21,440,HAUT], [39,490,GAUCHE], [40,610,DROITE], [51,790,FLOTTE]],
	},
	"port-10": {
		"lagon": [[0,210,VAPEUR], [1,290,VAPEUR], [5,380,HAUT], [11,510,DROITE], [16,0,MUR],
			[17,420,TOIT], [18,500,TOIT], [19,580,TOIT], [27,190,BAS], [28,710,POUSSE],
			[31,320,DROITE], [38,760,LUMIERE], [45,650,BAS], [46,820,FLEUR]],
		"canopee": [[6,220,POUSSE], [9,330,POUSSE], [15,0,MUR], [16,380,TOIT], [17,470,TOIT],
			[18,560,TOIT], [27,190,BAS], [34,650,DROITE], [37,730,FLEUR], [38,820,FLEUR]],
		"eclipse": [[0,210,VAPEUR], [1,290,VAPEUR], [4,380,HAUT], [8,0,MUR], [9,410,TOIT],
			[10,500,TOIT], [11,590,TOIT], [20,160,BAS], [23,260,GAUCHE], [24,710,POUSSE],
			[35,360,DROITE], [37,760,LUMIERE], [38,820,POUSSE]],
	},
	"port-13": {
		"lagon": [[1,570,VITRE], [3,390,VITRE], [12,0,MUR], [14,160,DROITE], [20,210,BAS],
			[25,420,HAUT], [27,660,HAUT], [28,810,LUMIERE], [30,570,VITRE], [37,490,VITRE],
			[39,390,VITRE], [49,660,POUSSE], [53,730,POUSSE]],
		"canopee": [[1,570,VITRE], [3,390,VITRE], [8,0,MUR], [10,160,DROITE], [16,210,BAS],
			[21,420,HAUT], [25,730,FLEUR], [27,570,VITRE], [34,490,VITRE],
			[36,780,FLEUR], [38,390,VITRE], [41,630,POUSSE]],
		"eclipse": [[1,570,VITRE], [3,390,VITRE], [10,0,MUR], [12,160,DROITE], [18,210,BAS],
			[23,420,HAUT], [25,680,HAUT], [28,810,LUMIERE], [30,570,VITRE], [37,490,VITRE],
			[39,390,VITRE], [41,630,POUSSE]],
	},
	"port-14": {
		"lagon": [[1,380,POUSSE], [2,220,GAUCHE], [3,290,DROITE], [6,0,MUR], [12,410,HAUT],
			[13,740,FLOTTE], [19,630,VITRE], [23,510,GAUCHE], [31,160,BAS], [41,720,POUSSE], [45,800,POUSSE]],
		"canopee": [[2,0,MUR], [6,280,TOIT], [10,690,FLEUR], [14,340,GAUCHE], [20,480,POUSSE],
			[29,570,DROITE], [32,250,BAS], [39,170,BAS], [41,740,FLEUR], [44,810,FLEUR]],
		"eclipse": [[2,460,HAUT], [4,370,DROITE], [5,230,GAUCHE], [6,310,DROITE], [9,0,MUR],
			[15,430,HAUT], [16,680,FLOTTE], [20,790,LUMIERE], [24,580,VITRE], [32,160,BAS], [34,720,POUSSE]],
	},
}

# Préfixe de la maison, puis ornements propres à chaque famille.
const MAISONS := {
	"port-7": [[[0,420,HAUT]], [[27,590,HAUT], [28,780,VOL]]],
	"port-16": [[[0,520,HAUT]], [[27,610,HAUT], [28,760,FLEUR]]],
	"port-17": [[[0,490,HAUT]], [[27,590,HAUT], [28,650,BAS], [29,710,BAS], [30,770,BAS], [31,830,BAS]]],
	"ecume-2": [[[3,790,LUMIERE]], [[30,590,HAUT]]],
	"ecume-5": [[], [[28,680,VITRE]]],
	"alizes-2": [[], [[27,510,GAUCHE], [33,590,HAUT], [36,760,FLEUR], [38,810,POUSSE]]],
	"alizes-4": [[], [[27,510,DROITE], [33,590,HAUT], [34,770,VOL]]],
	"alizes-5": [[[1,520,HAUT], [4,750,PENDULE]], [[31,560,HAUT]]],
	"petales-1": [[[0,520,HAUT]], [[27,570,HAUT], [28,460,GAUCHE], [30,610,FLEUR],
		[32,700,FLEUR], [34,790,FLEUR], [36,540,BAS]]],
	"petales-2": [[], [[26,530,HAUT], [27,760,FLEUR]]],
	"petales-5": [[], [[26,500,HAUT], [27,580,FLEUR], [28,670,FLEUR], [29,750,FLEUR], [30,820,FLEUR]]],
}

static func _maison(id: String) -> Array:
	var plan: Array = MAISONS[id][0].duplicate()
	var debut: int = 0 if plan.is_empty() else plan.back()[0] + 1
	for p in [[4,0,MUR], [5,160,BAS], [6,260,DROITE], [19,340,TOIT],
			[21,430,GAUCHE], [22,530,LUMIERE], [25,470,DROITE]]:
		plan.append([p[0] + debut, p[1], p[2]])
	return plan + MAISONS[id][1]

static func _boutique(id: String) -> Array:
	var plan := [[5,0,MUR], [9,180,GAUCHE]]
	match id:
		"port-18": plan += [[10,440,BAS], [11,540,POUSSE], [12,620,POUSSE], [13,700,POUSSE], [15,360,BAS]]
		"ecume-4": plan += [[10,510,POUSSE], [11,580,POUSSE], [12,650,POUSSE], [13,720,POUSSE]]
		"petales-3": plan += [[12,530,BAS], [15,600,BAS], [18,670,BAS], [21,740,BAS]]
		"veille-4": plan += [[10,500,FLEUR], [11,560,FLEUR], [12,620,FLEUR], [13,680,FLEUR], [14,740,FLEUR]]
	var toit: int = plan.back()[0] + 2
	plan.append([toit,230,HAUT])
	for i in 7:
		plan.append([toit + 1 + i, 280 + 56 * i, STORE])
	plan.append([toit + 8,490,DROITE])
	plan.append([toit + 9,780,PENDULE])
	return plan

static func _boulangerie() -> Array:
	var plan := [[3,0,MUR], [5,80,HAUT], [7,180,DROITE]]
	for colonne in 4:
		plan.append([8 + 2 * colonne, 650 + colonne * 68, POUSSE])
		plan.append([9 + 2 * colonne, 530 + colonne * 68, POUSSE])
	plan.append([17,190,GAUCHE])
	for i in 6:
		plan.append([20 + i * 3, 240 + i * 68, STORE])
	plan.append([39,530,GAUCHE])
	return plan

static func pour_lieu(id: String, cle: String) -> Array:
	if id in APPARENCES and not cle.ends_with("-construit"):
		return APPARENCES[id].get(cle.rsplit("-", true, 1)[-1], [])
	if id == "port-2":
		return _boulangerie()
	if id in MAISONS:
		return _maison(id)
	if id in ["port-18", "ecume-4", "petales-3", "veille-4"]:
		return _boutique(id)
	return PORT.get(id, ILES.get(id, []))
