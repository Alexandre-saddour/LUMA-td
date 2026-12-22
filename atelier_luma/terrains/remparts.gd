extends "biomes/citadelle.gd"


## Les remparts de braise. Les deux ailes et la corniche centrale gardent
## des profils différents. Les cotes des passages étroits suivent les tours.
func sculpter() -> void:
	_ouest()
	_donjon()
	_est()


func _ouest() -> void:
	# La boucle remonte vers le château puis plonge dans le coude.
	crete(
		[
			Vector3(287, 447, 0),
			Vector3(298, 449, 12),
			Vector3(321, 462, 21),
			Vector3(340, 470, 14),
			ancre(34, -9, 15, 14),
			ancre(34, 7, 20, 18),
			Vector3(385, 464, 38),
			Vector3(403, 468, 32),
			Vector3(418, 464, 31),
			Vector3(438, 460, 20),
			Vector3(452, 452, 15),
			Vector3(474, 445, 12),
			Vector3(495, 443, 15),
			Vector3(516, 446, 19),
			Vector3(533, 460, 24),
			ancre(18, -15, 22, 24),
			Vector3(560, 475, 29),
			ancre(18, 17, 21, 29),
			Vector3(590, 474, 20),
			Vector3(604, 464, 0)
		],
		[386.],
		1.05
	)
	au_pied(550, FEUILLES, 32, true)
	# Le large versant au sud de la boucle, du portail à la rampe de la serre.
	crete(
		[
			Vector3(222, 579, 0),
			Vector3(240, 584, 6),
			Vector3(277, 609, 8),
			ancre(13, 18, 18, 10),
			Vector3(344, 608, 11),
			Vector3(374, 610, 23),
			Vector3(400, 603, 27),
			Vector3(415, 596, 31),
			Vector3(442, 594, 23),
			Vector3(475, 600, 20),
			ancre(37, 17, 23, 24),
			Vector3(538, 576, 16),
			Vector3(552, 577, 9),
			Vector3(580, 577, 6),
			ancre(43, -4, 18, 7),
			Vector3(648, 575, 0)
		],
		[415.],
		.72
	)
	# Le bord du rempart court sous le fanion.
	crete(
		[
			Vector3(134, 360, 0),
			Vector3(196, 342, 5),
			Vector3(222, 332, 13),
			Vector3(253, 326, 17),
			Vector3(302, 318, 27),
			Vector3(329, 324, 20),
			Vector3(359, 322, 21),
			Vector3(407, 326, 17),
			Vector3(444, 333, 10),
			Vector3(478, 334, 11),
			Vector3(526, 322, 22),
			Vector3(558, 319, 23),
			Vector3(589, 328, 14),
			Vector3(607, 339, 5),
			Vector3(621, 342, 0)
		],
		[],
		.45
	)


func _donjon() -> void:
	# La corniche de la serre domine le retour de la troisième voie.
	crete(
		[
			Vector3(675, 419, 0),
			Vector3(706, 417, 12),
			Vector3(737, 424, 17),
			Vector3(749, 435, 23),
			Vector3(777, 441, 21),
			Vector3(801, 438, 21),
			Vector3(839, 445, 12),
			Vector3(872, 436, 23),
			Vector3(911, 434, 26),
			Vector3(937, 425, 25),
			Vector3(962, 433, 24),
			Vector3(985, 441, 23),
			Vector3(1011, 436, 33),
			Vector3(1029, 438, 37),
			Vector3(1050, 445, 41),
			Vector3(1078, 449, 35),
			Vector3(1099, 444, 40),
			Vector3(1121, 449, 34),
			Vector3(1156, 439, 38),
			Vector3(1182, 441, 32),
			Vector3(1203, 431, 21),
			Vector3(1225, 426, 12),
			Vector3(1246, 418, 0)
		],
		[876., 1120.],
		1.26
	)
	au_pied(1144, FEUILLES, 38)
	# Une marche plus basse, ouverte sur les deux passages.
	crete(
		[
			Vector3(728, 663, 0),
			Vector3(777, 671, 11),
			ancre(25, 2, 22, 13),
			Vector3(847, 666, 21),
			Vector3(881, 670, 15),
			ancre(6, 5, 15, 20),
			Vector3(937, 659, 25),
			Vector3(953, 662, 25),
			Vector3(971, 654, 32),
			ancre(45, -8, 16, 19),
			Vector3(1027, 672, 15),
			Vector3(1053, 664, 20),
			ancre(29, -16, 20, 17),
			ancre(29, 12, 17, 15),
			Vector3(1149, 653, 12),
			Vector3(1172, 645, 5),
			Vector3(1210, 636, 0)
		],
		[],
		.64
	)


func _est() -> void:
	# La falaise vrille dans l'autre sens sur l'aile orientale.
	crete(
		[
			Vector3(1322, 433, 0),
			Vector3(1338, 458, 22),
			ancre(19, -4, 22, 30),
			ancre(19, 15, 19, 35),
			Vector3(1397, 454, 34),
			Vector3(1411, 446, 26),
			Vector3(1443, 441, 17),
			Vector3(1464, 445, 14),
			Vector3(1486, 452, 23),
			Vector3(1506, 463, 31),
			Vector3(1522, 469, 30),
			ancre(35, -14, 20, 20),
			Vector3(1579, 467, 17),
			Vector3(1606, 463, 18),
			Vector3(1626, 442, 0)
		],
		[1376.],
		.86
	)
	# Le grand pan du sud-est descend doucement jusqu’au portail.
	crete(
		[
			Vector3(1236, 552, 0),
			Vector3(1273, 565, 14),
			ancre(44, -17, 17, 8),
			ancre(44, 11, 19, 6),
			Vector3(1355, 588, 11),
			Vector3(1391, 593, 26),
			ancre(38, -18, 18, 37),
			ancre(38, 6, 22, 34),
			Vector3(1464, 598, 26),
			Vector3(1492, 586, 29),
			Vector3(1510, 580, 22),
			Vector3(1547, 565, 11),
			Vector3(1573, 543, 13),
			Vector3(1607, 534, 10),
			ancre(5, -14, 22, 6),
			Vector3(1682, 525, 0)
		],
		[1490.],
		.85
	)
