extends RefCounted
## Les bâtiments classiques sont peints dans fond.png et avant.png.
## Ces contours permettent de les placer seuls sur les autres socles, sans leur ancienne place.

const DECOUPES := [
	# Centre technologique
	[Vector2(306,369), Vector2(307,308), Vector2(315,278), Vector2(328,254), Vector2(353,228),
		Vector2(392,206), Vector2(404,158), Vector2(412,111), Vector2(423,86), Vector2(445,63),
		Vector2(472,45), Vector2(489,38), Vector2(489,19), Vector2(486,14), Vector2(490,8),
		Vector2(495,9), Vector2(497,15), Vector2(494,19), Vector2(494,36), Vector2(499,38),
		Vector2(499,152), Vector2(520,141), Vector2(522,126), Vector2(514,123), Vector2(514,111),
		Vector2(521,105), Vector2(530,103), Vector2(530,85), Vector2(527,80), Vector2(531,75),
		Vector2(538,78), Vector2(535,86), Vector2(535,101), Vector2(548,102), Vector2(550,96),
		Vector2(559,93), Vector2(560,86), Vector2(546,66), Vector2(540,45), Vector2(542,26),
		Vector2(551,14), Vector2(563,11), Vector2(584,13), Vector2(610,23), Vector2(636,39),
		Vector2(643,34), Vector2(643,27), Vector2(650,21), Vector2(657,22), Vector2(663,29),
		Vector2(662,36), Vector2(655,42), Vector2(648,42), Vector2(645,47), Vector2(659,63),
		Vector2(671,82), Vector2(675,99), Vector2(670,112), Vector2(659,120), Vector2(643,123),
		Vector2(622,122), Vector2(605,118), Vector2(605,135), Vector2(623,139), Vector2(637,150),
		Vector2(644,173), Vector2(654,198), Vector2(660,179), Vector2(679,173), Vector2(693,155),
		Vector2(698,154), Vector2(698,118), Vector2(693,113), Vector2(696,106), Vector2(703,105),
		Vector2(708,110), Vector2(706,116), Vector2(703,119), Vector2(705,154), Vector2(707,170),
		Vector2(719,171), Vector2(720,126), Vector2(727,123), Vector2(728,78), Vector2(722,72),
		Vector2(725,65), Vector2(731,63), Vector2(738,68), Vector2(737,74), Vector2(733,78),
		Vector2(733,123), Vector2(742,127), Vector2(743,139), Vector2(747,116), Vector2(752,120),
		Vector2(750,143), Vector2(751,178), Vector2(760,188), Vector2(759,237), Vector2(768,265),
		Vector2(784,278), Vector2(792,301), Vector2(805,309), Vector2(815,367), Vector2(766,375),
		Vector2(749,386), Vector2(728,384), Vector2(728,394), Vector2(706,394), Vector2(705,382),
		Vector2(697,379), Vector2(562,381), Vector2(562,408), Vector2(536,408), Vector2(536,397), Vector2(511,402),
		Vector2(469,396), Vector2(379,390), Vector2(343,379)],
	# Usine
	[Vector2(839,380), Vector2(842,340), Vector2(837,339), Vector2(837,325), Vector2(849,318),
		Vector2(852,298), Vector2(862,283), Vector2(880,272), Vector2(909,269), Vector2(916,246),
		Vector2(928,231), Vector2(946,221), Vector2(958,220), Vector2(959,203), Vector2(970,199),
		Vector2(970,192), Vector2(1077,113), Vector2(1108,129), Vector2(1109,144), Vector2(1157,113),
		Vector2(1178,123), Vector2(1181,82), Vector2(1176,80), Vector2(1177,62), Vector2(1192,55),
		Vector2(1191,41), Vector2(1199,33), Vector2(1217,30), Vector2(1220,21), Vector2(1229,14),
		Vector2(1245,12), Vector2(1252,4), Vector2(1268,2), Vector2(1279,10), Vector2(1289,8),
		Vector2(1299,19), Vector2(1293,35), Vector2(1279,36), Vector2(1269,30), Vector2(1256,44),
		Vector2(1241,46), Vector2(1231,56), Vector2(1239,61), Vector2(1240,82), Vector2(1235,84),
		Vector2(1239,116), Vector2(1271,133), Vector2(1276,102), Vector2(1270,98), Vector2(1271,81),
		Vector2(1287,75), Vector2(1287,66), Vector2(1297,60), Vector2(1297,52), Vector2(1304,43),
		Vector2(1319,39), Vector2(1321,30), Vector2(1335,21), Vector2(1347,22), Vector2(1361,11),
		Vector2(1377,10), Vector2(1384,18), Vector2(1395,18), Vector2(1400,34), Vector2(1390,43),
		Vector2(1380,40), Vector2(1373,41), Vector2(1367,55), Vector2(1354,62), Vector2(1337,58),
		Vector2(1326,69), Vector2(1318,69), Vector2(1318,75), Vector2(1331,83), Vector2(1331,100),
		Vector2(1327,103), Vector2(1336,191), Vector2(1367,195), Vector2(1380,206), Vector2(1386,221),
		Vector2(1388,262), Vector2(1407,265), Vector2(1423,271), Vector2(1436,286), Vector2(1441,306),
		Vector2(1442,324), Vector2(1450,328), Vector2(1449,342), Vector2(1443,343), Vector2(1444,373),
		Vector2(1390,388), Vector2(1327,402), Vector2(1276,401), Vector2(1256,396), Vector2(1187,416),
		Vector2(1148,411), Vector2(1111,404), Vector2(1087,408), Vector2(1082,408), Vector2(1081,418),
		Vector2(1057,418), Vector2(1057,391), Vector2(1045,389), Vector2(978,387), Vector2(958,392),
		Vector2(952,407), Vector2(930,407), Vector2(929,396), Vector2(921,395), Vector2(863,389)],
	# Banque
	[Vector2(19,702), Vector2(17,635), Vector2(9,630), Vector2(9,614), Vector2(55,579),
		Vector2(68,580), Vector2(73,489), Vector2(62,481), Vector2(63,445), Vector2(72,437),
		Vector2(115,425), Vector2(122,414), Vector2(134,408), Vector2(158,385), Vector2(177,374),
		Vector2(205,361), Vector2(242,354), Vector2(245,348), Vector2(276,342), Vector2(276,326),
		Vector2(283,317), Vector2(295,313), Vector2(306,317), Vector2(311,325), Vector2(310,343),
		Vector2(340,350), Vector2(345,355), Vector2(374,364), Vector2(398,375), Vector2(424,396),
		Vector2(440,414), Vector2(540,484), Vector2(541,502), Vector2(531,503), Vector2(532,517),
		Vector2(524,532), Vector2(524,615), Vector2(537,644), Vector2(489,656), Vector2(449,673),
		Vector2(370,679), Vector2(356,678), Vector2(360,709), Vector2(333,711), Vector2(326,704),
		Vector2(331,678), Vector2(318,673), Vector2(284,684), Vector2(260,685), Vector2(239,673),
		Vector2(236,751), Vector2(181,762), Vector2(116,743), Vector2(114,728), Vector2(81,735),
		Vector2(18,716)],
	# Laboratoire génétique
	[Vector2(1154,654), Vector2(1155,625), Vector2(1163,618), Vector2(1163,578), Vector2(1171,552),
		Vector2(1183,532), Vector2(1201,515), Vector2(1221,504), Vector2(1259,494), Vector2(1262,444),
		Vector2(1253,438), Vector2(1255,417), Vector2(1269,410), Vector2(1280,395), Vector2(1298,386),
		Vector2(1301,380), Vector2(1321,375), Vector2(1322,359), Vector2(1317,355), Vector2(1317,345),
		Vector2(1324,341), Vector2(1333,344), Vector2(1334,355), Vector2(1329,359), Vector2(1329,375),
		Vector2(1349,377), Vector2(1369,359), Vector2(1390,351), Vector2(1392,344), Vector2(1425,339),
		Vector2(1422,325), Vector2(1427,318), Vector2(1434,318), Vector2(1439,325), Vector2(1437,340),
		Vector2(1455,343), Vector2(1458,349), Vector2(1480,359), Vector2(1497,373), Vector2(1499,322),
		Vector2(1493,318), Vector2(1492,308), Vector2(1498,302), Vector2(1506,302), Vector2(1513,309),
		Vector2(1512,318), Vector2(1506,323), Vector2(1506,383), Vector2(1520,393), Vector2(1522,410),
		Vector2(1515,415), Vector2(1519,433), Vector2(1503,440), Vector2(1503,466), Vector2(1514,463),
		Vector2(1527,448), Vector2(1538,441), Vector2(1540,434), Vector2(1564,431), Vector2(1564,410),
		Vector2(1558,405), Vector2(1558,397), Vector2(1565,392), Vector2(1574,395), Vector2(1577,403),
		Vector2(1571,411), Vector2(1571,430), Vector2(1595,436), Vector2(1599,446), Vector2(1611,452),
		Vector2(1621,465), Vector2(1631,470), Vector2(1630,489), Vector2(1622,493), Vector2(1620,562),
		Vector2(1633,582), Vector2(1641,612), Vector2(1641,633), Vector2(1649,641), Vector2(1649,660),
		Vector2(1624,673), Vector2(1557,689), Vector2(1480,689), Vector2(1450,685), Vector2(1443,689),
		Vector2(1444,703), Vector2(1411,704), Vector2(1411,687), Vector2(1409,683), Vector2(1320,673),
		Vector2(1295,672), Vector2(1295,690), Vector2(1266,690), Vector2(1266,666), Vector2(1217,664)],
]

var points: Array[PackedVector2Array] = []
var uvs: Array[PackedVector2Array] = []

func _init(vues: Array) -> void:
	for i in DECOUPES.size():
		var forme := PackedVector2Array(DECOUPES[i])
		var rectangle := Rect2(forme[0], Vector2.ZERO)
		var texture: Texture2D = vues[2 if i < 2 else 1]
		var uv := PackedVector2Array()
		for p in forme:
			rectangle = rectangle.expand(p)
			uv.append(p / texture.get_size())
		for j in forme.size():
			forme[j] = (forme[j] - rectangle.position) / rectangle.size
		points.append(forme)
		uvs.append(uv)
