class_name Research
extends RefCounted
## Le Centre technologique partage ses prérequis avec le catalogue et l’usine.

const FACTORY_UNLOCK := "ARM_01"
const TARGETING := "ARM_05"
const HARMONY := "M103"
const HARMONY_HAPPINESS := 100
const DOMAINS := {"ARM": "Armement", "CHI": "Chimie", "ENE": "Énergétique"}
# Les prérequis précèdent les recherches qui en dépendent.
const TECH := {
	"ARM_01": {"name": "Mécanique d’armement", "branch": "Armement", "desc": "Permet de reconstruire l’Usine en ville pour acheter et améliorer des tours.", "req": [], "gold": 95},
	"ARM_02": {"name": "Balistique lourde", "branch": "Armement", "desc": "Propulser des projectiles lourds et concentrer la puissance de l’impact.", "req": ["ARM_01"], "gold": 170},
	"ARM_03": {"name": "Calcul balistique", "branch": "Armement", "desc": "Calculer les trajectoires, les rebonds et les angles de tir.", "req": ["ARM_01"], "gold": 135},
	"ARM_04": {"name": "Optique de précision", "branch": "Armement", "desc": "Distinguer une cible éloignée et ajuster la visée.", "req": ["ARM_01"], "gold": 125},
	"ARM_05": {"name": "Ciblage", "branch": "Armement", "desc": "Suivre une cible et la distinguer des autres ennemis.", "req": ["ARM_01"], "gold": 155},
	"ARM_06": {"name": "Chargement automatique", "branch": "Armement", "desc": "Régler l’alimentation en munitions, les salves et les cycles de recharge.", "req": ["ARM_01"], "gold": 165},
	"ARM_07": {"name": "Assemblage modulaire", "branch": "Armement", "desc": "Standardiser les pièces pour adapter une tour à son implantation et réduire les coûts en série.", "req": ["ARM_01"], "gold": 180},
	"ARM_08": {"name": "Télémétrie", "branch": "Armement", "desc": "Mesurer les distances entre une tour, sa cible et les limites de portée.", "req": ["ARM_03", "ARM_04"], "gold": 210},
	"CHI_01": {"name": "Explosifs", "branch": "Chimie", "desc": "Produire une déflagration autour du point d’impact.", "req": [], "gold": 145},
	"CHI_02": {"name": "Dispersion des fluides", "branch": "Chimie", "desc": "Projeter un fluide sur les cibles ou sur le chemin.", "req": [], "gold": 95},
	"CHI_03": {"name": "Corrosion", "branch": "Chimie", "desc": "Préparer des substances qui continuent à agir après le tir.", "req": [], "gold": 135},
	"CHI_04": {"name": "Cryogénie", "branch": "Chimie", "desc": "Refroidir une cible pour la freiner ou la geler.", "req": [], "gold": 110},
	"CHI_05": {"name": "Inhibiteurs cellulaires", "branch": "Chimie", "desc": "Perturber la récupération, les signaux et les réflexes biologiques.", "req": [], "gold": 140},
	"CHI_06": {"name": "Composés incendiaires", "branch": "Chimie", "desc": "Entretenir une combustion et maîtriser la libération de chaleur.", "req": ["CHI_01"], "gold": 190},
	"CHI_07": {"name": "Marqueurs persistants", "branch": "Chimie", "desc": "Fixer une trace temporaire sur une cible ou sur le chemin.", "req": ["CHI_02", "CHI_03"], "gold": 195},
	"CHI_08": {"name": "Réactions en chaîne", "branch": "Chimie", "desc": "Déclencher une réaction secondaire à partir d’un premier impact.", "req": ["CHI_01", "CHI_02"], "gold": 220},
	"ENE_01": {"name": "Stockage haute puissance", "branch": "Énergétique", "desc": "Conserver de l’énergie et la restituer au moment du tir.", "req": [], "gold": 130},
	"ENE_02": {"name": "Champs électromagnétiques", "branch": "Énergétique", "desc": "Accélérer des projectiles et neutraliser les boucliers ou la forme fantomatique.", "req": ["ENE_01"], "gold": 185},
	"ENE_03": {"name": "Décharges pulsées", "branch": "Énergétique", "desc": "Régler la forme, l’intensité et le délai d’une impulsion.", "req": ["ENE_01"], "gold": 160},
	"ENE_04": {"name": "Synchronisation des tours", "branch": "Énergétique", "desc": "Transmettre un signal à une autre tour et coordonner les attaques.", "req": ["ENE_01"], "gold": 195},
	"ENE_05": {"name": "Récupération d’énergie", "branch": "Énergétique", "desc": "Réutiliser une partie de l’énergie d’un tir ou d’un effet interrompu.", "req": ["ENE_02"], "gold": 220},
}
const GEN := {
	"GEN_01": {"name": "Instinct grégaire", "mob": "Pom", "mob_id": "pom", "kills": 20, "gold": 85, "desc": "Observer comment les Pom se rassemblent pour repérer les groupes denses et les cibles isolées."},
	"GEN_02": {"name": "Réflexes de fuite", "mob": "Filou", "mob_id": "filou", "kills": 10, "gold": 105, "desc": "Mesurer la vitesse de Filou et le moment où il dépasse un autre ennemi."},
	"GEN_03": {"name": "Résistance des tissus", "mob": "Carapace", "mob_id": "carapace", "kills": 5, "gold": 125, "desc": "Étudier l’endurance de Carapace pour mieux atteindre les cibles qui ont beaucoup de PV."},
	"GEN_04": {"name": "Réponse aux blessures", "mob": "Vifollet", "mob_id": "vifollet", "kills": 6, "gold": 150, "desc": "Repérer les signes de perte de vitalité qui déclenchent l’accélération de Vifollet."},
	"GEN_05": {"name": "Régénération cellulaire", "mob": "Moussu", "mob_id": "moussu", "kills": 5, "gold": 165, "desc": "Isoler le mécanisme des poussées de soins de Moussu pour modifier la durée des effets biologiques."},
	"GEN_06": {"name": "Éclosion", "mob": "Figuine", "mob_id": "figue", "kills": 4, "gold": 180, "desc": "Observer la séparation des Pépins pour anticiper l’apparition de nouvelles unités. Seules les Figuines éliminées avant l’éclosion comptent."},
	"GEN_07": {"name": "Prise d’élan", "mob": "Glissou", "mob_id": "glissou", "kills": 6, "gold": 210, "desc": "Comparer la vitesse de Glissou en ligne droite et à la sortie d’un virage."},
	"GEN_08": {"name": "Champ protecteur", "mob": "Boréole", "mob_id": "boreole", "kills": 3, "gold": 225, "desc": "Suivre le lien entre Boréole et les alliés protégés pour propager une neutralisation."},
	"GEN_09": {"name": "Pulsations de soin", "mob": "Carillon", "mob_id": "carillon", "kills": 3, "gold": 255, "desc": "Reconnaître le signal qui précède le soin de groupe de Carillon et distinguer ses bénéficiaires."},
	"GEN_10": {"name": "Cycle de phase", "mob": "Frisson", "mob_id": "frisson", "kills": 3, "gold": 310, "desc": "Repérer l’instant où Frisson redevient vulnérable et mesurer la durée de récupération de son pouvoir."},
}
const MODULES := {
	"M001": {"name": "Braises persistantes", "family": "Fondamentaux", "effect": "Une touche enflamme la cible pendant 2 s. Toutes les 0,5 s, elle subit 7,4 % de l’impact de base. La durée se renouvelle sans cumul.", "req": ["CHI_06"], "towers": ["comete", "artillerie", "railgun", "luciole", "acide"], "gold": 260, "example": "Comète enflamme un groupe entier. Une Luciole peut ensuite entretenir la brûlure sur le porteur.", "limit": "Une seule brûlure par ennemi. Un nouvel impact renouvelle sa durée sans ajouter de deuxième brûlure."},
	"M002": {"name": "Noyau de siège", "family": "Fondamentaux", "effect": "Sur la cible principale, ajoute 3,2 % de ses PV max, dans la limite de 75 % du tir (38 % sur un boss). Répit commun de 2 s.", "req": ["ARM_02", "GEN_03"], "towers": ["canon", "sniper", "railgun", "luciole", "comete"], "gold": 430, "example": "Sur le Roi Pom, Comète atteint le plafond du bonus. Une deuxième tour doit attendre deux secondes pour en profiter.", "limit": "Pendant ce répit, aucun exemplaire de la tour ne peut réappliquer le bonus à cette cible. Le plafond baisse sur les boss. Un tir absorbé ne déclenche rien."},
	"M003": {"name": "Acharnement", "family": "Fondamentaux", "effect": "Chaque tir consécutif sur la même cible ajoute 6,5 % de dégâts, jusqu’à +32,5 %. Changer de cible remet la série à zéro.", "req": ["ARM_05"], "towers": ["luciole", "canon", "sniper", "railgun"], "gold": 290, "example": "Une Luciole qui vise les plus hauts PV peut garder Moumoute sous le feu jusqu’au bonus maximal.", "limit": "La série appartient à une tour posée et à sa cible principale. Une nuée qui détourne son attention casse la série."},
	"M004": {"name": "Pointe renforcée", "family": "Fondamentaux", "effect": "Ajoute 7 dégâts à l’impact principal, avant les protections. Les voisins de la cible ne reçoivent pas ce bonus.", "req": ["ARM_01"], "towers": ["luciole", "canon", "sniper", "comete", "railgun"], "gold": 245, "example": "Une Luciole tire souvent et peut ainsi franchir le seuil où chaque balle suffit à éliminer un Pom.", "limit": "Les dégâts supplémentaires font partie du même impact. Perline ne perd donc qu’une charge par tir."},
	"M005": {"name": "Chambre de réserve", "family": "Rythme de tir", "effect": "Après 3 s sans tirer, l’attaque suivante gagne une seconde frappe à 60 % sur un ennemi à portée. Elle privilégie un autre ennemi.", "req": ["ARM_02", "ARM_06", "ENE_01"], "towers": ["canon", "comete", "givre", "sniper"], "gold": 390, "example": "Une Comète placée en sortie dispose souvent de sa frappe de réserve quand les fuyards arrivent.", "limit": "La frappe de réserve ne produit pas d’autres effets de module."},
	"M006": {"name": "Tir par salves", "family": "Rythme de tir", "effect": "Tire deux fois sur la cible puis recharge pendant 1,75 cycle. Si le premier tir tue ou fait disparaître la cible, le second est perdu.", "req": ["ARM_06"], "towers": ["luciole", "canon", "sniper"], "gold": 275, "example": "Luciole brise deux perles de Perline à chaque salve.", "limit": "La rafale remplace des tirs futurs. Frisson peut esquiver la fin de la salve."},
	"M007": {"name": "Flux continu", "family": "Rythme de tir", "effect": "Chaque seconde de tir continu ajoute 4 % de cadence, jusqu’à +22 %. La série s’arrête quand le secteur est vide.", "req": ["ARM_06", "ENE_05"], "towers": ["luciole", "comete", "railgun", "acide"], "gold": 355, "example": "Près du portail, les vagues compactes entretiennent la cadence de Comète.", "limit": "La cadence plafonne puis retombe quand le secteur se vide."},
	"M008": {"name": "Batterie de secours", "family": "Rythme de tir", "effect": "Contre au moins deux ennemis, Givre ajoute 32 % de dégâts à l’impulsion et allonge sa recharge de 10 %.", "req": ["ENE_02"], "towers": ["sniper", "givre", "iem", "inhibitrice"], "gold": 245, "example": "Les groupes de Pom rentabilisent la puissance supplémentaire de Givre.", "limit": "Une cible isolée ne donne aucun bonus et ne ralentit pas la recharge."},
	"M009": {"name": "Point d’orgue", "family": "Rythme de tir", "effect": "Tous les 4 tirs, une onde de 105 px inflige 42 % des dégâts de base aux voisins de la cible.", "req": ["ENE_01", "CHI_01"], "towers": ["luciole", "sniper", "canon", "railgun"], "gold": 325, "example": "Au quatrième tir, Luciole blesse les Pom qui entourent le porteur.", "limit": "Le compteur appartient à chaque tour. L’onde ne charge jamais le tir suivant."},
	"M011": {"name": "Coup de grâce", "family": "Rythme de tir", "effect": "Si l’impact principal tue sa cible, la recharge en cours diminue de 38 % d’un cycle.", "req": ["ARM_05", "ENE_05"], "towers": ["canon", "sniper", "luciole", "comete"], "gold": 355, "example": "Une Luciole peut enchaîner les bourgeons de Dame Azalée à mesure qu’ils apparaissent.", "limit": "Les dégâts secondaires ne comptent pas. Une cible coriace interrompt le rythme."},
	"M013": {"name": "Alternateur", "family": "Rythme de tir", "effect": "Alterne un tir lourd à 146 % et un tir rapide à 75 % privilégiant les blessés. Le délai après le tir lourd vaut 72 % du cycle.", "req": ["ARM_02", "ARM_06"], "towers": ["luciole", "canon", "sniper"], "gold": 325, "example": "La seconde balle vise en priorité un Vifollet déjà blessé.", "limit": "Le cycle se poursuit même si la cible précédente a disparu."},
	"M015": {"name": "Excédent", "family": "Santé et vulnérabilité", "effect": "Si le tir tue, 70 % des dégâts excédentaires passent à un autre ennemi à portée, en priorité le plus avancé.", "req": ["ARM_08", "ENE_05"], "towers": ["canon", "sniper", "railgun", "luciole"], "gold": 355, "example": "Une Luciole améliorée peut achever un Pom et entamer le suivant.", "limit": "Un seul transfert à portée. Le calcul utilise les dégâts réellement passés après les protections."},
	"M016": {"name": "Percée initiale", "family": "Santé et vulnérabilité", "effect": "Les ennemis encore indemnes subissent 48 % de dégâts supplémentaires au premier impact.", "req": ["ARM_08", "GEN_04"], "towers": ["canon", "sniper", "comete", "railgun", "artillerie"], "gold": 430, "example": "À l’entrée du chemin, la première explosion de Comète entame plusieurs Pom encore indemnes.", "limit": "L’avantage ne revient pas après un soin. Une Luciole placée avant la tour peut gâcher l’ouverture."},
	"M017": {"name": "Finisseur", "family": "Santé et vulnérabilité", "effect": "Sous 30 % de vie, les cibles subissent 43 % de dégâts supplémentaires.", "req": ["GEN_04"], "towers": ["luciole", "canon", "sniper", "railgun", "comete"], "gold": 380, "example": "Près de la serre, une Luciole peut achever Vifollet quand sa course devient difficile à suivre.", "limit": "Aucune exécution automatique et aucun saut de phase de boss."},
	"M018": {"name": "Rivet fendu", "family": "Santé et vulnérabilité", "effect": "Après une blessure, la cible subit 16 % de dégâts supplémentaires pendant 1,6 s. Renouvelable sans cumul.", "req": ["CHI_03", "GEN_03"], "towers": ["luciole", "railgun", "canon", "acide"], "gold": 430, "example": "Une Luciole maintient la marque sur Moumoute. Les explosions de Comète en profitent aussi.", "limit": "Les touches suivantes renouvellent la durée de la marque sans cumuler le bonus."},
	"M020": {"name": "Duel", "family": "Santé et vulnérabilité", "effect": "Le tir gagne 38 % de dégâts si aucun autre ennemi ne se trouve à moins de 160 px de la cible.", "req": ["ARM_04", "GEN_01"], "towers": ["canon", "sniper", "luciole", "railgun"], "gold": 340, "example": "Au bout du chemin, les rapides ont dépassé Moumoute. Luciole profite de cet isolement.", "limit": "Une escorte ou les ouvriers de Ruchou annulent l’avantage."},
	"M022": {"name": "Blessure profonde", "family": "Santé et vulnérabilité", "effect": "Après une blessure, les soins de la cible sont réduits de 75 % pendant 3 s. Un nouvel impact renouvelle la durée.", "req": ["CHI_05", "GEN_05"], "towers": ["luciole", "sniper", "canon", "railgun"], "gold": 490, "example": "Sur la carte 29, un ennemi marqué ne régénère plus qu’environ 6 % de ses PV par seconde au lieu de 24 %.", "limit": "Le malus reste plafonné à 75 %, même si plusieurs tours le renouvellent."},
	"M024": {"name": "Éclatement", "family": "Santé et vulnérabilité", "effect": "La première fois que la vie passe sous 50 %, une onde frappe les voisins à 115 px pour 60 % des dégâts de base.", "req": ["CHI_08", "GEN_04"], "towers": ["luciole", "comete", "railgun", "canon", "acide"], "gold": 430, "example": "La moitié des PV de Carapace devient un seuil dangereux pour les Filous qui le rattrapent.", "limit": "Chaque seuil est mémorisé par barre de vie. Aucun nouveau déclenchement si la cible se soigne."},
	"M025": {"name": "Ricochet", "family": "Foules et projectiles", "effect": "Le tir rebondit une fois sur le voisin le plus proche à moins de 125 px, pour 37 % des dégâts de base.", "req": ["ARM_03"], "towers": ["luciole", "canon", "sniper", "railgun"], "gold": 260, "example": "Une Luciole peut atteindre le Pom qui dépasse sa première cible.", "limit": "Le ricochet ne peut ni revenir sur la cible ni produire un autre ricochet."},
	"M026": {"name": "Éventail", "family": "Foules et projectiles", "effect": "Les éclats frappent dans un cône de 70° derrière la cible, jusqu’à 200 px, avec 32 % des dégâts de base.", "req": ["ARM_03", "CHI_01"], "towers": ["canon", "sniper", "comete", "railgun"], "gold": 340, "example": "Une tour placée en bout de ligne frappe le meneur et l’escorte qui le suit.", "limit": "L’effet part dans la direction du projectile. Une mauvaise orientation l’envoie hors du chemin."},
	"M027": {"name": "Tir traversant", "family": "Foules et projectiles", "effect": "La balle traverse la cible et peut toucher un autre ennemi aligné dans les 170 px suivants pour 65 % des dégâts de base.", "req": ["ARM_02"], "towers": ["canon", "luciole", "sniper"], "gold": 290, "example": "Place Luciole dans l’axe d’une ligne droite pour traverser le premier ennemi d’une file dense.", "limit": "Le second impact est atténué. La balle ne traverse qu’une seule cible."},
	"M029": {"name": "Dernier maillon", "family": "Foules et projectiles", "effect": "Chaque autre ennemi pris dans l’explosion ajoute 6,5 % de dégâts à l’impact, jusqu’à +32,5 %.", "req": ["ARM_03", "CHI_01", "GEN_01"], "towers": ["railgun", "comete", "artillerie"], "gold": 420, "example": "Si Comète touche cinq Pom, les quatre voisins de chacun apportent au total 26 % de dégâts supplémentaires.", "limit": "Chaque ennemi compte une seule fois par tir. Une cible isolée subit les dégâts habituels. Le bonus est plafonné."},
	"M030": {"name": "Rang serré", "family": "Foules et projectiles", "effect": "Chaque ennemi atteint au-delà du premier augmente le rayon du tir suivant de 9 %, jusqu’à +36 %.", "req": ["CHI_02", "CHI_03", "GEN_01"], "towers": ["comete", "railgun", "artillerie", "acide"], "gold": 435, "example": "Après cinq cibles prises dans la même explosion, le rayon de la prochaine Comète augmente de 36 %.", "limit": "Le bonus ne dure que le tir suivant et s’arrête à une largeur maximale."},
	"M031": {"name": "Onde de retour", "family": "Foules et projectiles", "effect": "Après 0,65 s, la zone frappe de nouveau pour 43 % des dégâts de base. Seuls les nouveaux arrivants sont touchés.", "req": ["ENE_03", "CHI_07", "GEN_06"], "towers": ["comete", "artillerie", "acide", "givre"], "gold": 600, "example": "La première explosion touche le Transporteur. Sa seconde impulsion peut cueillir les passagers une fois sortis.", "limit": "Ceux qui ont déjà subi le tir initial sont exclus. L’onde est différée et peut manquer les Filous."},
	"M032": {"name": "Cœur dense", "family": "Foules et projectiles", "effect": "Conserve 90 % du rayon. Les ennemis dans les 55 % centraux de ce rayon subissent 50 % de dégâts supplémentaires.", "req": ["CHI_08", "CHI_03"], "towers": ["comete", "artillerie", "acide", "givre"], "gold": 310, "example": "Regroupe les ennemis au centre de la zone avec Givre.", "limit": "Comète conserve sa portée de tir. Seul le rayon de son explosion diminue. Givre concentre tout son cercle."},
	"M033": {"name": "Dernier souffle", "family": "Foules et projectiles", "effect": "Pendant 2 s après une blessure, la mort de la cible sous un tir déclenche une explosion à 100 px pour 42 % des dégâts du marquage.", "req": ["CHI_08"], "towers": ["luciole", "sniper", "comete", "acide"], "gold": 260, "example": "Une Luciole marque les premiers Pom. Le tir d’une autre tour peut ensuite déclencher l’explosion.", "limit": "Une seule marque par victime. Les explosions secondaires ne posent ni ne déclenchent de marque."},
	"M034": {"name": "Projectiles jumeaux", "family": "Foules et projectiles", "effect": "En présence de deux cibles espacées d’au moins 120 px, partage le tir entre elles à 68 % de puissance chacune. Sur la Tour inhibitrice, les deux cibles reçoivent +68 % de dégâts.", "req": ["ARM_04", "ARM_07"], "towers": ["luciole", "sniper", "canon", "inhibitrice"], "gold": 340, "example": "Une Luciole surveille deux bras d’une boucle et peut toucher deux ennemis éloignés à chaque tir.", "limit": "Le tir direct se partage uniquement si les deux cibles sont distinctes."},
	"M035": {"name": "Déjà-vu", "family": "Tracé et placement", "effect": "La première fois qu’une cible revient à portée après l’avoir quittée, elle subit +70 % sur le prochain impact de cette tour.", "req": ["CHI_07", "ARM_05"], "towers": ["canon", "sniper", "luciole", "comete", "railgun"], "gold": 355, "example": "Place Luciole entre deux bras d’une épingle. Elle peut aussi revoir un Chapardeur après le vol.", "limit": "La zone de tir doit vraiment avoir été quittée. Une seule réactivation par couple tour et ennemi."},
	"M039": {"name": "Contre-braquage", "family": "Tracé et placement", "effect": "Un impact dans un virage ralentit la cible de 55 % pendant 0,8 s. Délai de 2 s entre deux freinages.", "req": ["ARM_03", "GEN_07"], "towers": ["givre", "luciole", "acide", "sniper"], "gold": 565, "example": "Place la tour à la sortie d’une épingle pour maintenir les ennemis dans le virage.", "limit": "Un freinage par virage et par ennemi. Peu d’intérêt sur les grandes lignes droites."},
	"M040": {"name": "Longue course", "family": "Tracé et placement", "effect": "L’impact principal gagne jusqu’à 32 % de dégâts selon la distance du tir, avec le maximum en limite de portée.", "req": ["ARM_08"], "towers": ["sniper", "canon", "railgun", "comete"], "gold": 245, "example": "Place Comète assez loin du virage pour profiter du bonus sur sa cible principale.", "limit": "Bonus limité à la portée normale. Aucune amplification des cibles secondaires."},
	"M041": {"name": "Bout portant", "family": "Tracé et placement", "effect": "Dans les premiers 65 % de portée, les impacts gagnent 28 % de dégâts et le ralentissement de Givre dure 0,37 s de plus.", "req": ["ARM_04"], "towers": ["canon", "luciole", "givre", "comete"], "gold": 260, "example": "Sur un virage intérieur, Luciole tire à courte distance. Givre peut maintenir une cible au milieu des autres tours.", "limit": "Le reste de la portée n’apporte aucun supplément. Une tour trop décalée peut n’en profiter jamais."},
	"M043": {"name": "Au bord du vide", "family": "Tracé et placement", "effect": "Dans les derniers 15 % de portée, arrête la cible pendant 0,6 s. Une fois par ennemi. Les boss sont seulement freinés.", "req": ["ARM_08", "CHI_04"], "towers": ["givre", "iem", "inhibitrice", "luciole"], "gold": 355, "example": "Un placement tangent à la route donne au reste du dispositif le temps d’intervenir.", "limit": "Un seul arrêt par trajet et par ennemi. Les boss sont seulement freinés."},
	"M044": {"name": "Balayage latéral", "family": "Tracé et placement", "effect": "L’explosion frappe aussi de chaque côté de la cible, sur une bande de 440 px de large, pour 28 % des dégâts de base.", "req": ["ARM_03", "CHI_01", "ENE_03"], "towers": ["canon", "comete", "railgun", "acide"], "gold": 375, "example": "Un tir depuis le côté du chemin balaie la file dans le sens de sa marche. Un angle habituellement médiocre devient utile.", "limit": "Les côtés ne reprennent qu’une partie de la puissance et ne frappent pas de nouveau la cible initiale."},
	"M055": {"name": "Mine de passage", "family": "Effets au sol", "effect": "Après 3 s sans tirer, une mine explose sur le premier ennemi visé. Rayon de 100 px, puissance de 45 % du tir.", "req": ["CHI_04", "CHI_08"], "towers": ["comete", "acide", "givre", "canon"], "gold": 355, "example": "Près de la serre, la première unité d’un groupe déclenche la mine.", "limit": "Une seule mine par tour. Une file continue empêche le réarmement."},
	"M056": {"name": "Empreinte", "family": "Effets au sol", "effect": "Quand une cible touchée quitte le cercle, elle laisse pendant 2,2 s une empreinte de 60 px. Le premier poursuivant est freiné de 48 % pendant 1 s.", "req": ["CHI_07"], "towers": ["acide", "givre", "iem", "inhibitrice"], "gold": 245, "example": "Le premier Filou qui suit une Carapace à la sortie du cercle peut être freiné.", "limit": "Une empreinte active par tour. L’effet est réduit et disparaît si personne ne passe."},
	"M067": {"name": "Limiteur", "family": "Mouvement et poursuite", "effect": "Pendant 2,2 s, plafonne la vitesse de la cible à 110 px/s (145 pour un boss). Un ralentissement plus fort reste prioritaire.", "req": ["CHI_04", "GEN_02"], "towers": ["givre", "luciole", "sniper", "acide"], "gold": 415, "example": "Une Luciole en début de ligne droite peut garder les rapides sous le feu des autres tours.", "limit": "Ce plafond ne s’additionne pas aux ralentissements plus forts. Les boss en subissent une version adoucie."},
	"M068": {"name": "Élan perdu", "family": "Mouvement et poursuite", "effect": "Le tir gagne 0,54 % de dégâts par px/s au-delà de 95 px/s, jusqu’à +38 %. Le calcul tient compte des ralentissements.", "req": ["ENE_05", "GEN_07"], "towers": ["sniper", "canon", "railgun", "luciole"], "gold": 520, "example": "Glissou à pleine vitesse subit le plus gros bonus avant la première impulsion de Givre.", "limit": "Bonus plafonné et réduit sur une cible déjà freinée. Les déplacements forcés ne l’alimentent pas."},
	"M069": {"name": "Point d’arrêt", "family": "Mouvement et poursuite", "effect": "Un ennemi touché moins de 1 s après avoir dépassé un voisin est ralenti de 60 % pendant 1 s. Un freinage par dépassement.", "req": ["ARM_05", "GEN_02"], "towers": ["givre", "luciole", "comete"], "gold": 385, "example": "Un Filou qui vient de dépasser Carapace peut être rattrapé par le groupe.", "limit": "Deux unités déjà côte à côte ne suffisent pas."},
	"M070": {"name": "Élastique", "family": "Mouvement et poursuite", "effect": "Une cible qui distance son poursuivant de 90 à 210 px est ralentie de 45 % pendant 1 s. Sans poursuivant, aucun freinage.", "req": ["GEN_01"], "towers": ["givre", "luciole", "acide", "comete"], "gold": 305, "example": "Une Luciole retient la tête de file dans la prochaine explosion de Comète.", "limit": "Un ennemi isolé ne déclenche pas le freinage."},
	"M071": {"name": "Butée", "family": "Mouvement et poursuite", "effect": "À l’entrée d’un virage, repousse la cible principale de 52 px, au plus une fois toutes les 3 s. Les boss et les fuyards sont ralentis de 60 % pendant 0,9 s.", "req": ["ARM_02", "ENE_03", "GEN_07"], "towers": ["canon", "comete", "railgun", "givre"], "gold": 630, "example": "Au bout d’une ligne droite, une poussée offre un tir supplémentaire aux Lucioles.", "limit": "Immunité temporaire après la poussée. Les boss et les ennemis en fuite sont freinés à la place."},
	"M072": {"name": "Course piégée", "family": "Mouvement et poursuite", "effect": "Pendant 2 s après l’impact, chaque tranche de 60 px parcourus inflige 8,7 % des dégâts de base, jusqu’à 4 tranches par marque.", "req": ["CHI_07", "GEN_02"], "towers": ["luciole", "sniper", "comete", "acide"], "gold": 370, "example": "Comète marque un groupe avant un long tronçon découvert. Luciole peut marquer un voleur sur le retour.", "limit": "Distance plafonnée. Le recul et les téléportations ne comptent pas. Geler la cible réduit ce gain."},
	"M073": {"name": "Frein à retardement", "family": "Mouvement et poursuite", "effect": "Pendant 3 s, l’entrée dans le secteur d’une autre tour ralentit la cible de 51 % pendant 1,2 s.", "req": ["ENE_04", "CHI_04"], "towers": ["givre", "acide", "luciole"], "gold": 325, "example": "Place une seconde tour en aval pour que la marque se déclenche.", "limit": "La marque expire si aucun autre secteur ne suit."},
	"M075": {"name": "Brise-glace", "family": "Combinaisons de tours", "effect": "L’impact principal dissipe le ralentissement de la cible et inflige 48 % des dégâts de base à ses voisins dans un rayon de 145 px.", "req": ["CHI_02", "CHI_04", "ARM_02"], "towers": ["canon", "sniper", "railgun", "comete"], "gold": 420, "example": "Givre rassemble les Pom. Comète sacrifie le freinage de sa cible principale pour infliger des dégâts aux voisins.", "limit": "Le joueur sacrifie le gel restant. Un seul éclatement par victime gelée, sans chaîne automatique."},
	"M076": {"name": "Réaction acide", "family": "Combinaisons de tours", "effect": "Le premier tir dépose de l’acide pendant 3 s. Un nouvel impact au même endroit le consomme et frappe à 120 px pour 46 % des dégâts de base.", "req": ["ARM_03", "CHI_03", "CHI_08"], "towers": ["comete", "canon", "artillerie", "railgun"], "gold": 375, "example": "Deux Comètes qui couvrent le même virage peuvent alternativement amorcer et consommer une flaque.", "limit": "Une seule flaque par point visé. Une frappe secondaire ne crée pas de flaque."},
	"M077": {"name": "Détonateur", "family": "Combinaisons de tours", "effect": "Le tir pose une charge pendant 2 s. Un impact d’un autre modèle la fait exploser à 110 px pour 60 % des dégâts de Luciole au même rang.", "req": ["CHI_01", "ARM_03", "ENE_04"], "towers": ["luciole", "sniper", "canon", "railgun"], "gold": 390, "example": "Une Luciole pose la charge et Comète la fait exploser. Une impulsion de Givre peut aussi la déclencher.", "limit": "Une charge par cible. Les copies d’une même tour ne peuvent pas tout faire seules."},
	"M078": {"name": "Spectre complet", "family": "Combinaisons de tours", "effect": "Chaque malus différent sur la cible ajoute 10 % de dégâts au tir. Trois malus comptent au maximum.", "req": ["CHI_05", "CHI_07"], "towers": ["luciole", "canon", "sniper", "railgun", "comete"], "gold": 340, "example": "Une Comète qui atteint un ennemi ralenti par Givre et marqué par Rivet fendu gagne 20 % de dégâts.", "limit": "Un même malus ne compte qu’une fois et le nombre de familles prises en compte est plafonné."},
	"M079": {"name": "Balise de tir", "family": "Combinaisons de tours", "effect": "Une cible balisée pendant 2,5 s reçoit 27 % de dégâts de plus des Comètes.", "req": ["ARM_02", "ARM_03", "CHI_01"], "towers": ["luciole", "givre", "iem", "inhibitrice", "sniper", "acide"], "gold": 420, "example": "Pose une Luciole ou Givre dans la zone couverte par plusieurs Comètes.", "limit": "La balise est inutile sans Comète à proximité."},
	"M080": {"name": "Hors saison", "family": "Combinaisons de tours", "effect": "Sur une cible ralentie, ajoute 18 % de dégâts et prolonge de 2 s les marques de brûlure, de vulnérabilité et de réduction des soins. Une seule prolongation par cible.", "req": ["CHI_04", "CHI_07", "GEN_05"], "towers": ["acide", "inhibitrice", "iem", "luciole", "comete"], "gold": 525, "example": "Combine le froid de Givre avec les Braises persistantes de Comète.", "limit": "Le gel lui-même ne dure pas plus longtemps."},
	"M081": {"name": "Tir de réglage", "family": "Combinaisons de tours", "effect": "Après une explosion touchant au plus un ennemi, le tir suivant gagne deux impacts latéraux à 100 px du centre. Chacun inflige 42 % de dégâts dans un rayon de 95 px.", "req": ["ARM_08", "CHI_01"], "towers": ["artillerie", "comete", "acide"], "gold": 325, "example": "Une explosion tardive après la disparition de Frisson prépare un tir plus large.", "limit": "Les deux impacts ne déclenchent pas de nouveaux effets."},
	"M082": {"name": "Tir combiné", "family": "Combinaisons de tours", "effect": "Après une touche de Comète, le tir suivant de la tour sur la même cible dans les 1,5 s ajoute 54 % de dégâts et 15 % de recharge.", "req": ["ENE_04", "ARM_02"], "towers": ["luciole", "sniper", "railgun"], "gold": 340, "example": "Une Luciole au centre du cercle de Comète peut enchaîner les répliques.", "limit": "Une même touche de Comète ne peut être consommée qu’une fois."},
	"M083": {"name": "Point de fusion", "family": "Combinaisons de tours", "effect": "Consomme la brûlure de la cible et inflige immédiatement les dégâts restants, majorés de 38 %.", "req": ["CHI_06", "GEN_05"], "towers": ["canon", "sniper", "luciole", "railgun"], "gold": 505, "example": "Après la brûlure posée par Comète, Luciole inflige immédiatement les dégâts qui auraient été perdus à la sortie du chemin.", "limit": "La future durée est consommée. Les dégâts de sol qui n’ont pas encore été subis ne sont pas inclus."},
	"M084": {"name": "Héritage", "family": "Combinaisons de tours", "effect": "Freine les Transporteurs, Fourgons et Figuines de 40 % pendant 2 s. Les passagers libérés dans les 3 s héritent du ralentissement restant et sont freinés de 40 % pendant au moins 1,5 s.", "req": ["CHI_02", "CHI_03", "GEN_06"], "towers": ["givre", "acide"], "gold": 555, "example": "Givre touche le Transporteur juste avant sa destruction. Les Filous émergent déjà freinés.", "limit": "Le ralentissement le plus fort s’applique. Les durées ne s’additionnent pas."},
	"M085": {"name": "Tour de rôle", "family": "Soutien et neutralisation", "effect": "Les ennemis qui ne sont pas déjà ralentis reçoivent un freinage renforcé de 13 points, plafonné à 70 %.", "req": ["CHI_05", "CHI_02", "GEN_09"], "towers": ["givre", "iem", "inhibitrice", "acide"], "gold": 660, "example": "Deux zones successives freinent plus fort les nouveaux arrivants.", "limit": "Les ralentissements ne se cumulent pas."},
	"M087": {"name": "Contrecoup", "family": "Soutien et neutralisation", "effect": "Quand Givre neutralise une protection, les porteurs de champ à 115 px sont aussi neutralisés pendant 0,8 s.", "req": ["ENE_02", "GEN_08"], "towers": ["iem", "inhibitrice", "givre"], "gold": 595, "example": "Une première coupure peut atteindre une seconde Boréole juste au-delà du cercle.", "limit": "La propagation ne déclenche pas de nouvelle onde."},
	"M088": {"name": "Veille active", "family": "Soutien et neutralisation", "effect": "Face à une charge ou une accélération, Givre augmente son ralentissement de 18 points, sans dépasser 70 %.", "req": ["ENE_04", "ENE_02", "GEN_09"], "towers": ["iem", "inhibitrice", "givre"], "gold": 645, "example": "Le freinage se renforce quand Mycélios entre en charge.", "limit": "Les ennemis à allure constante ne donnent aucun bonus."},
	"M089": {"name": "Récupération", "family": "Soutien et neutralisation", "effect": "Si une cible ralentie meurt dans la zone, Givre récupère 16 % de son cycle. Le gain est plafonné à 43 % par impulsion.", "req": ["ENE_05"], "towers": ["givre", "iem", "inhibitrice"], "gold": 260, "example": "Trois Pom tués sous la même impulsion par une Luciole rendent 43 % d’un cycle à Givre.", "limit": "La cible doit encore être dans le cercle et sous l’effet de cette impulsion."},
	"M090": {"name": "Fenêtre de tir", "family": "Soutien et neutralisation", "effect": "Sur une cible freinée, Givre ouvre pendant 1,5 s une fenêtre pour le prochain tir de Luciole, qui gagne 35 % de dégâts.", "req": ["ENE_02", "ARM_05", "GEN_10"], "towers": ["iem", "inhibitrice", "givre"], "gold": 705, "example": "Une Luciole profite du ralentissement de Givre même sur un ennemi isolé.", "limit": "Une seule Luciole consomme le bonus."},
	"M091": {"name": "Fausse sortie", "family": "Soutien et neutralisation", "effect": "Une impulsion suspend un champ ou une phase fantôme pendant 1,2 s. La première neutralisation de chaque ennemi dure 1 s de plus.", "req": ["ENE_02", "GEN_10"], "towers": ["iem", "inhibitrice", "givre"], "gold": 655, "example": "Sur Frisson, l’impulsion peut écourter la phase fantôme.", "limit": "L’effet ne modifie pas le calendrier des invocations des boss."},
	"M092": {"name": "Pont conducteur", "family": "Soutien et neutralisation", "effect": "Une impulsion sur un ennemi protégé coupe le champ de son porteur pendant 1,5 s, même hors de portée.", "req": ["ENE_02", "ENE_04", "GEN_08"], "towers": ["iem", "inhibitrice", "givre"], "gold": 615, "example": "Givre atteint la Boréole qui protège une Moumoute déjà entrée dans le cercle.", "limit": "Le lien doit être actif. Seul le champ du porteur est suspendu."},
	"M093": {"name": "Onde résiduelle", "family": "Soutien et neutralisation", "effect": "À la fin de l’impulsion, une traîne de froid ralentit encore la cible de 27 % pendant 1,2 s, sans cumul.", "req": ["CHI_02", "CHI_04", "GEN_10"], "towers": ["iem", "inhibitrice", "givre"], "gold": 690, "example": "Un ennemi dont le bouclier revient marche encore lentement. Une cible dégelée reprend sa course progressivement.", "limit": "N’empêche pas la réactivation du pouvoir. Aucun ralentissement en boucle."},
	"M094": {"name": "Aimant à éclats", "family": "Soutien et neutralisation", "effect": "Givre désactive les champs actifs pendant 1 s. Chaque neutralisation ajoute 16 % aux dégâts de la prochaine impulsion, jusqu’à +64 %.", "req": ["ENE_03", "ENE_05"], "towers": ["iem", "inhibitrice", "givre"], "gold": 340, "example": "Une vague avec Lampion et Boréole charge la prochaine impulsion de Givre.", "limit": "Une charge par neutralisation, aucune réserve entre les vagues."},
	"M100": {"name": "Poste isolé", "family": "Construction", "effect": "Sans autre tour à moins de 305 px, une attaque supplémentaire frappe un second ennemi à portée pour 42 % des dégâts de base.", "req": ["ARM_07"], "towers": ["luciole", "canon", "comete", "railgun", "givre"], "gold": 245, "example": "Une Luciole isolée garde un second secteur sous surveillance. Construire juste à côté lui fait perdre cet avantage.", "limit": "Le bonus cesse dès qu’un voisin s’installe. Deux cibles distinctes sont nécessaires."},
	"M101": {"name": "Tour unique", "family": "Construction", "effect": "Une unique tour Givre sur la carte gagne 22 % de cadence si au moins deux cibles sont à portée.", "req": ["ARM_07", "ARM_05", "ARM_08"], "towers": ["sniper", "canon", "givre", "iem", "inhibitrice"], "gold": 390, "example": "Au centre d’une boucle, un seul Givre peut accélérer ses impulsions sur les groupes.", "limit": "Construire une seconde tour Givre supprime immédiatement le bonus."},
	"M102": {"name": "Achats groupés", "family": "Construction", "effect": "Après une construction payante, le prochain exemplaire du modèle économise 30 % sur son passage au niveau 2. Valable jusqu’à la fin de la vague ou une revente.", "req": ["ARM_07", "ARM_06"], "towers": ["luciole", "givre", "comete", "acide", "canon", "sniper", "railgun", "artillerie", "iem", "inhibitrice"], "gold": 340, "example": "Deux Lucioles payantes équipées coûtent 150 pièces. Le passage de la seconde au rang 2 coûte 67 pièces au lieu de 95.", "limit": "La première construction doit être payante et équipée. La remise s’arrondit au prix supérieur. La revente rembourse sur la base du prix payé."},
	"M103": {"name": "Harmonie de l’archipel", "family": "Construction", "effect": "+5 % de cadence par modèle de tour différent présent sur la carte, jusqu’à +25 %. Le modèle de la tour équipée compte aussi.", "req": [], "towers": ["luciole", "givre", "comete", "acide", "canon", "sniper", "railgun", "artillerie", "iem", "inhibitrice"], "gold": 0, "example": "Luciole, Givre et Comète donnent +15 % de cadence à chaque tour équipée.", "limit": "Offert à 100 de bonheur. Plusieurs exemplaires d’un même modèle comptent pour un seul. Le bonus suit les constructions et les ventes."},
}
const TOWERS := {
	"luciole": {"name": "Luciole",
		"desc": "Élimine les ennemis faibles grâce à une succession rapide de tirs.",
		"req": [], "cat": "Monocible", "icon": 0},
	"canon": {"name": "Canon lourd",
		"desc": "Inflige de lourds dégâts aux ennemis résistants et blindés, à faible cadence.",
		"req": ["ARM_02"], "cat": "Monocible", "icon": 1},
	"sniper": {"name": "Sniper",
		"desc": "Cible à grande distance les ennemis prioritaires, notamment les unités de soutien.",
		"req": ["ARM_03", "ARM_04"], "cat": "Monocible", "icon": 2},
	"comete": {"name": "Comète",
		"desc": "Élimine les groupes d’ennemis concentrés autour du point d’impact.",
		"req": ["ARM_03", "CHI_01"], "cat": "Dégâts de zone", "icon": 3},
	"railgun": {"name": "Railgun",
		"desc": "Touche plusieurs ennemis alignés sur une même ligne droite.",
		"req": ["ARM_02", "ENE_02"], "cat": "Dégâts de zone", "icon": 4},
	"artillerie": {"name": "Artillerie",
		"desc": "Bombarde au hasard les chemins actifs de toute la carte pour toucher les vagues dispersées.",
		"req": ["ARM_02", "ARM_03", "CHI_01"], "cat": "Dégâts de zone", "icon": 5},
	"acide": {"name": "Lance-acide",
		"desc": "Crée une zone corrosive qui touche les ennemis présents et ceux qui la traversent ensuite.",
		"req": ["CHI_02", "CHI_03"], "cat": "Dégâts de zone", "icon": 6},
	"givre": {"name": "Givre",
		"desc": "Gèle les ennemis pour les exposer plus longtemps aux défenses.",
		"req": ["CHI_02", "CHI_04"], "cat": "Contrôle", "icon": 7},
	"iem": {"name": "Tour IEM",
		"desc": "Neutralise les boucliers énergétiques des ennemis.",
		"req": ["ENE_02"], "cat": "Affaiblissement", "icon": 8},
	"inhibitrice": {"name": "Tour inhibitrice",
		"desc": "Bloque la régénération, la bioluminescence de Lampion et le réflexe de déphasage de Frisson.",
		"req": ["CHI_02", "CHI_05"], "cat": "Affaiblissement", "icon": 9},
}

# Le catalogue garde son ordre par catégorie. TOWERS reste complet pour relire les anciens montages.
static var CATALOG := CityState.visible_towers(TOWERS.keys())
var learned := PackedStringArray()

func restore(saved: Variant = null) -> void:
	# Une sauvegarde ou un point de départ contient déjà le solde après achat.
	learned = PackedStringArray()
	if saved is PackedStringArray:
		for id in TECH:
			if id in saved and can_learn(id):
				learned.append(id)

func unlock_all() -> void:
	learned = PackedStringArray(TECH.keys())
	studies = PackedStringArray(GEN.keys())
	modules = PackedStringArray(MODULES.keys())
	update_city_reward(_city_completed)
	active_study = ""
	# Une étude validée doit conserver ses objectifs atteints à la sauvegarde.
	for info in GEN.values():
		kills[info.mob_id] = maxi(kills.get(info.mob_id, 0), info.kills)

func can_learn(id: String) -> bool:
	if owns(id) or id == HARMONY:
		return false
	if id in GEN:
		return active_study.is_empty() and discovered(id)
	if id in MODULES:
		return discovered(id) and missing(MODULES[id].req).is_empty()
	return id in TECH and missing(TECH[id].req).is_empty()

func learn(id: String, wallet: GoldWallet) -> bool:
	if not can_learn(id) or not wallet.spend(entry(id).gold):
		return false
	if id in GEN:
		active_study = id
		kills[GEN[id].mob_id] = 0
	elif id in MODULES:
		modules.append(id)
	else:
		learned.append(id)
	return true

func missing(requirements: Array) -> Array[String]:
	var result: Array[String] = []
	for id in requirements:
		if not owns(id):
			result.append(id)
	return result

func missing_for(tower: String) -> Array[String]:
	return missing(TOWERS[tower].req)

func progress(domain: String) -> String:
	var count := 0
	var total := 0
	for id in TECH:
		if id.begins_with(domain):
			total += 1
			count += int(id in learned)
	return "%d / %d" % [count, total]

func associated(id: String) -> Array[String]:
	var result: Array[String] = []
	for tower in CATALOG:
		if id in TOWERS[tower].req:
			result.append(tower)
	return result

func completed() -> Array[String]:
	var result: Array[String] = []
	for tower in CATALOG:
		if missing_for(tower).is_empty():
			result.append(tower)
	return result

# Chaque clé ouvre une fiche du bestiaire. Seule l’étude payée progresse.
var kills := {}
var active_study := ""
var studies := PackedStringArray()
var modules := PackedStringArray()
var _city_completed := false
const SLOTS := 2
const EMPTY := ["", ""]
var equipment: Dictionary[String, PackedStringArray] = {}

func update_city_reward(completed: bool) -> void:
	_city_completed = completed
	if completed and HARMONY not in modules:
		modules.append(HARMONY)
	elif not completed and HARMONY in modules:
		modules.remove_at(modules.find(HARMONY))

func can_fit(tower: String, id: String) -> bool:
	return id in modules and tower in MODULES[id].towers

func loadout(tower: String) -> PackedStringArray:
	return equipment[tower] if tower in equipment else PackedStringArray(EMPTY)

func restore_equipment(saved: Variant) -> void:
	equipment.clear()
	if saved is Dictionary:
		for tower in saved:
			if tower not in TOWERS or not saved[tower] is PackedStringArray:
				continue
			var pair := PackedStringArray(EMPTY)
			for i in mini(SLOTS, saved[tower].size()):
				var id: String = saved[tower][i]
				if can_fit(tower, id) and id not in pair:
					pair[i] = id
			equipment[tower] = pair

func observe(species: String, eliminated := false) -> void:
	if species not in Bestiary.species_by_id:
		return
	if species not in kills:
		kills[species] = 0
	if eliminated and active_study and GEN[active_study].mob_id == species:
		kills[species] = mini(GEN[active_study].kills, kills[species] + 1)

func can_validate(id: String) -> bool:
	return id in GEN and id == active_study and kills[GEN[id].mob_id] >= GEN[id].kills

func validate_study(id: String) -> bool:
	if not can_validate(id):
		return false
	studies.append(id)
	active_study = ""
	return true

func restore_collection(counts: Variant, genetics: Variant, purchases: Variant, active: Variant = "") -> void:
	kills = {}
	active_study = ""
	equipment.clear()
	studies.clear()
	modules.clear()
	# Les anciens profils comptaient aussi les éliminations avant l’achat.
	# Elles révèlent l’espèce sans avancer la prochaine étude.
	if counts is Dictionary:
		for species in Bestiary.species_by_id:
			var count: Variant = counts.get(species)
			if count is int and count >= 0:
				kills[species] = 0
	for id in GEN:
		var info: Dictionary = GEN[id]
		if not discovered(id):
			continue
		var count: int = counts[info.mob_id]
		if genetics is PackedStringArray and id in genetics and count >= info.kills:
			studies.append(id)
			kills[info.mob_id] = info.kills
		elif active is String and id == active:
			active_study = id
			kills[info.mob_id] = mini(count, info.kills)
	# Une réinitialisation technique ne supprime pas les achats de l’atelier.
	if purchases is PackedStringArray:
		for id in MODULES:
			if id != HARMONY and id in purchases:
				modules.append(id)
	update_city_reward(_city_completed)

func discovered(id: String) -> bool:
	if id in GEN:
		return GEN[id].mob_id in kills
	if id in Bestiary.species_by_id:
		return id in kills
	if id in MODULES:
		for req in MODULES[id].req:
			if req in GEN and not discovered(req):
				return false
	return true

func owns(id: String) -> bool:
	return id in learned or id in studies or id in modules

static func entry(id: String) -> Dictionary:
	if id in TECH:
		return TECH[id]
	if id in GEN:
		return GEN[id]
	return MODULES[id]
