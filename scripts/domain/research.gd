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
	"M001": {"name": "Braises persistantes", "family": "Fondamentaux", "effect": "Enflamme la cible et lui inflige des dégâts de brûlure réguliers pendant quelques secondes. Un nouvel impact prolonge la brûlure sans la cumuler.", "detail": "Enflamme la cible pendant 2 s et lui inflige 7,4 % des dégâts de base toutes les 0,5 s. Un nouvel impact renouvelle la durée sans cumul.", "req": ["CHI_06"], "towers": ["comete", "artillerie", "railgun", "luciole", "acide"], "gold": 260, "example": "Comète enflamme un groupe entier. Une Luciole peut ensuite entretenir la brûlure sur le porteur.", "limit": "Une seule brûlure par ennemi. Un nouvel impact renouvelle sa durée sans ajouter de deuxième brûlure."},
	"M002": {"name": "Noyau de siège", "family": "Fondamentaux", "effect": "L’impact principal inflige des dégâts bonus selon les PV max de la cible, plafonnés par la puissance du tir. Un court délai empêche de le redéclencher aussitôt sur le même ennemi.", "detail": "Inflige à la cible principale des dégâts bonus égaux à 3,2 % de ses PV max (max +75 % du tir, +38 % sur un boss). Délai partagé de 2 s par ennemi.", "req": ["ARM_02", "GEN_03"], "towers": ["canon", "sniper", "railgun", "luciole", "comete"], "gold": 430, "example": "Sur le Roi Pom, Comète atteint le plafond du bonus. Une deuxième tour doit attendre deux secondes pour en profiter.", "limit": "Pendant les 2 s de délai, aucune tour équipée de ce module ne peut réappliquer le bonus à cette cible. Le plafond baisse sur les boss. Un tir absorbé ne déclenche rien."},
	"M003": {"name": "Acharnement", "family": "Fondamentaux", "effect": "Chaque tir consécutif sur la même cible augmente les dégâts jusqu’à un plafond. Changer de cible réinitialise le bonus.", "detail": "Chaque tir consécutif sur la même cible ajoute +6,5 % de dégâts, jusqu’à +32,5 %. Changer de cible remet la série à zéro.", "req": ["ARM_05"], "towers": ["luciole", "canon", "sniper", "railgun"], "gold": 290, "example": "Une Luciole qui vise les plus hauts PV peut garder Moumoute sous le feu jusqu’au bonus maximal.", "limit": "La série appartient à une tour posée et à sa cible principale. Une nuée qui détourne son attention casse la série."},
	"M004": {"name": "Pointe renforcée", "family": "Fondamentaux", "effect": "Ajoute un bonus fixe de dégâts à l’impact principal, avant les protections. Les ennemis voisins n’en profitent pas.", "detail": "Ajoute +7 dégâts à l’impact principal, avant les protections. Les voisins de la cible ne reçoivent pas ce bonus.", "req": ["ARM_01"], "towers": ["luciole", "canon", "sniper", "comete", "railgun"], "gold": 245, "example": "Une Luciole tire souvent et peut ainsi franchir le seuil où chaque balle suffit à éliminer un Pom.", "limit": "Les dégâts supplémentaires font partie du même impact. Perline ne perd donc qu’une charge par tir."},
	"M005": {"name": "Chambre de réserve", "family": "Rythme de tir", "effect": "Après quelques secondes sans tirer, l’attaque suivante porte une seconde frappe réduite sur un ennemi à portée, en visant un autre ennemi si possible.", "detail": "Après 3 s sans tirer, l’attaque suivante gagne une seconde frappe à 60 % des dégâts sur un ennemi à portée, en privilégiant un autre ennemi.", "req": ["ARM_02", "ARM_06", "ENE_01"], "towers": ["canon", "comete", "givre", "sniper"], "gold": 390, "example": "Une Comète placée en sortie dispose souvent de sa frappe de réserve quand les fuyards arrivent.", "limit": "La frappe de réserve ne produit pas d’autres effets de module."},
	"M006": {"name": "Tir par salves", "family": "Rythme de tir", "effect": "Tire une double rafale sur la cible au prix d’une recharge plus longue. Si le premier tir élimine ou fait disparaître la cible, le suivant est perdu.", "detail": "Tire 2 fois de suite sur la cible puis recharge pendant 1,75 cycle. Si le premier tir tue ou fait disparaître la cible, le second est perdu.", "req": ["ARM_06"], "towers": ["luciole", "canon", "sniper"], "gold": 275, "example": "Luciole brise deux perles de Perline à chaque salve.", "limit": "La rafale remplace des tirs futurs. Frisson peut esquiver la fin de la salve."},
	"M007": {"name": "Flux continu", "family": "Rythme de tir", "effect": "Tirer sans interruption augmente progressivement la cadence de tir jusqu’à un plafond. Le bonus retombe dès qu’aucun ennemi n’est à portée.", "detail": "Chaque seconde de tir continu augmente la cadence de 4 %, jusqu’à +22 %. La série s’arrête quand le secteur est vide.", "req": ["ARM_06", "ENE_05"], "towers": ["luciole", "comete", "railgun", "acide"], "gold": 355, "example": "Près du portail, les vagues compactes entretiennent la cadence de Comète.", "limit": "La cadence plafonne puis retombe quand le secteur se vide."},
	"M008": {"name": "Batterie de secours", "family": "Rythme de tir", "effect": "Quand plusieurs ennemis sont à portée, l’attaque inflige davantage de dégâts mais sa recharge s’allonge légèrement.", "detail": "Contre au moins 2 ennemis à portée, l’attaque inflige +32 % de dégâts mais sa recharge s’allonge de 10 %.", "req": ["ENE_02"], "towers": ["sniper", "givre", "iem", "inhibitrice"], "gold": 245, "example": "Les groupes de Pom rentabilisent la puissance supplémentaire de Givre.", "limit": "Une cible isolée ne donne aucun bonus et ne ralentit pas la recharge."},
	"M009": {"name": "Point d’orgue", "family": "Rythme de tir", "effect": "Après plusieurs tirs, l’attaque inflige aussi des dégâts de zone aux ennemis proches de la cible.", "detail": "Tous les 4 tirs, inflige aussi des dégâts de zone aux ennemis proches (42 % des dégâts de base).", "req": ["ENE_01", "CHI_01"], "towers": ["luciole", "sniper", "canon", "railgun"], "gold": 325, "example": "Au quatrième tir, Luciole blesse les Pom qui entourent le porteur.", "limit": "Le compteur appartient à chaque tour. Ces dégâts de zone ne comptent pas comme un tir supplémentaire."},
	"M011": {"name": "Coup de grâce", "family": "Rythme de tir", "effect": "Tuer un ennemi avec l’impact principal augmente la vitesse d’attaque pendant quelques secondes. Les éliminations suivantes prolongent la durée sans cumuler le bonus.", "detail": "Si l’impact principal tue sa cible, la vitesse d’attaque augmente de 20 % pendant 5 s. Chaque nouvelle élimination ajoute 5 s sans cumuler le bonus.", "req": ["ARM_05", "ENE_05"], "towers": ["canon", "sniper", "luciole", "comete"], "gold": 355, "example": "Une Luciole peut enchaîner les bourgeons de Dame Azalée à mesure qu’ils apparaissent.", "limit": "Les dégâts secondaires ne comptent pas. Le bonus reste à +20 % : seule la durée restante s’additionne."},
	"M013": {"name": "Alternateur", "family": "Rythme de tir", "effect": "Alterne un tir renforcé suivi d’une recharge courte et un tir plus léger qui vise en priorité les ennemis déjà blessés.", "detail": "Alterne un tir lourd à 146 % de dégâts et un tir rapide à 75 % privilégiant les blessés. Le délai après le tir lourd vaut 72 % du cycle.", "req": ["ARM_02", "ARM_06"], "towers": ["luciole", "canon", "sniper"], "gold": 325, "example": "La seconde balle vise en priorité un Vifollet déjà blessé.", "limit": "Le cycle se poursuit même si la cible précédente a disparu."},
	"M015": {"name": "Excédent", "family": "Santé et vulnérabilité", "effect": "Quand un tir élimine sa cible, une grande partie des dégâts excédentaires est transférée à un autre ennemi à portée, en priorité le plus avancé.", "detail": "Si le tir tue sa cible, 70 % des dégâts excédentaires passent à un autre ennemi à portée, en priorité le plus avancé.", "req": ["ARM_08", "ENE_05"], "towers": ["canon", "sniper", "railgun", "luciole"], "gold": 355, "example": "Une Luciole améliorée peut achever un Pom et entamer le suivant.", "limit": "Un seul transfert à portée. Le calcul utilise les dégâts réellement passés après les protections."},
	"M016": {"name": "Percée initiale", "family": "Santé et vulnérabilité", "effect": "Inflige nettement plus de dégâts aux ennemis encore indemnes lors de leur premier impact.", "detail": "Les ennemis encore indemnes subissent +48 % de dégâts au premier impact.", "req": ["ARM_08", "GEN_04"], "towers": ["canon", "sniper", "comete", "railgun", "artillerie"], "gold": 430, "example": "À l’entrée du chemin, la première explosion de Comète entame plusieurs Pom encore indemnes.", "limit": "L’avantage ne revient pas après un soin. Une Luciole placée avant la tour peut gâcher l’ouverture."},
	"M017": {"name": "Finisseur", "family": "Santé et vulnérabilité", "effect": "Inflige nettement plus de dégâts aux ennemis très affaiblis dont la vie est basse.", "detail": "Sous 30 % de vie, les cibles subissent +43 % de dégâts.", "req": ["GEN_04"], "towers": ["luciole", "canon", "sniper", "railgun", "comete"], "gold": 380, "example": "Près de la serre, une Luciole peut achever Vifollet quand sa course devient difficile à suivre.", "limit": "Aucune exécution automatique et aucun saut de phase de boss."},
	"M018": {"name": "Rivet fendu", "family": "Santé et vulnérabilité", "effect": "Infliger des dégâts à un ennemi le rend plus vulnérable à tous les dégâts pendant un court instant. De nouveaux dégâts prolongent la durée sans cumul.", "detail": "Infliger des dégâts à un ennemi lui fait subir +16 % de dégâts pendant 1,6 s. De nouveaux dégâts renouvellent la durée sans cumul.", "req": ["CHI_03", "GEN_03"], "towers": ["luciole", "railgun", "canon", "acide"], "gold": 430, "example": "Une Luciole maintient la marque sur Moumoute. Les explosions de Comète en profitent aussi.", "limit": "Les tirs suivants qui infligent des dégâts renouvellent la durée de la marque sans cumuler le bonus."},
	"M020": {"name": "Duel", "family": "Santé et vulnérabilité", "effect": "Inflige davantage de dégâts quand la cible est isolée, sans aucun autre ennemi à proximité.", "detail": "Le tir gagne +38 % de dégâts si aucun autre ennemi ne se trouve à proximité de la cible.", "req": ["ARM_04", "GEN_01"], "towers": ["canon", "sniper", "luciole", "railgun"], "gold": 340, "example": "Au bout du chemin, les rapides ont dépassé Moumoute. Luciole profite de cet isolement.", "limit": "Une escorte ou les ouvriers de Ruchou annulent l’avantage."},
	"M022": {"name": "Blessure profonde", "family": "Santé et vulnérabilité", "effect": "Infliger des dégâts à un ennemi réduit fortement les soins et la régénération qu’il reçoit pendant quelques secondes. De nouveaux dégâts renouvellent la durée.", "detail": "Infliger des dégâts à un ennemi réduit de 75 % les soins et la régénération qu’il reçoit pendant 3 s. De nouveaux dégâts renouvellent la durée.", "req": ["CHI_05", "GEN_05"], "towers": ["luciole", "sniper", "canon", "railgun"], "gold": 490, "example": "Sur la carte 29, un ennemi marqué ne régénère plus qu’environ 6 % de ses PV par seconde au lieu de 24 %.", "limit": "Le malus reste plafonné à 75 %, même si plusieurs tours le renouvellent."},
	"M024": {"name": "Éclatement", "family": "Santé et vulnérabilité", "effect": "La première fois qu’un ennemi tombe sous la moitié de sa vie, il déclenche des dégâts de zone sur les ennemis proches.", "detail": "La première fois que la vie de la cible passe sous 50 %, inflige des dégâts de zone aux ennemis proches pour 60 % des dégâts de base.", "req": ["CHI_08", "GEN_04"], "towers": ["luciole", "comete", "railgun", "canon", "acide"], "gold": 430, "example": "La moitié des PV de Carapace devient un seuil dangereux pour les Filous qui le rattrapent.", "limit": "Chaque seuil est mémorisé par barre de vie. Aucun nouveau déclenchement si la cible se soigne."},
	"M025": {"name": "Ricochet", "family": "Foules et projectiles", "effect": "Le tir rebondit une fois sur l’ennemi le plus proche pour lui infliger des dégâts réduits.", "detail": "Le tir rebondit une fois sur l’ennemi le plus proche à courte distance, pour 37 % des dégâts de base.", "req": ["ARM_03"], "towers": ["luciole", "canon", "sniper", "railgun"], "gold": 260, "example": "Une Luciole peut atteindre le Pom qui dépasse sa première cible.", "limit": "Le ricochet ne peut ni revenir sur la cible ni produire un autre ricochet."},
	"M026": {"name": "Éventail", "family": "Foules et projectiles", "effect": "Projette des éclats en cône derrière la cible pour infliger des dégâts réduits aux ennemis qui la suivent.", "detail": "Projette des éclats dans un cône de 70° derrière la cible, infligeant 32 % des dégâts de base aux ennemis dans l’axe.", "req": ["ARM_03", "CHI_01"], "towers": ["canon", "sniper", "comete", "railgun"], "gold": 340, "example": "Une tour placée en bout de ligne frappe le meneur et l’escorte qui le suit.", "limit": "L’effet part dans la direction du projectile. Une mauvaise orientation l’envoie hors du chemin."},
	"M027": {"name": "Tir traversant", "family": "Foules et projectiles", "effect": "Le tir traverse la cible pour frapper un autre ennemi aligné juste derrière elle avec des dégâts réduits.", "detail": "La balle traverse la cible et peut toucher un autre ennemi aligné derrière elle pour 65 % des dégâts de base.", "req": ["ARM_02"], "towers": ["canon", "luciole", "sniper"], "gold": 290, "example": "Place Luciole dans l’axe d’une ligne droite pour traverser le premier ennemi d’une file dense.", "limit": "Le second impact est atténué. La balle ne traverse qu’une seule cible."},
	"M029": {"name": "Dernier maillon", "family": "Foules et projectiles", "effect": "Plus l’attaque touche d’ennemis en même temps, plus ses dégâts augmentent, jusqu’à un plafond.", "detail": "Chaque autre ennemi pris dans l’attaque ajoute +6,5 % de dégâts, jusqu’à +32,5 %.", "req": ["ARM_03", "CHI_01", "GEN_01"], "towers": ["railgun", "comete", "artillerie"], "gold": 420, "example": "Si Comète touche cinq Pom, les quatre voisins de chacun apportent au total 26 % de dégâts supplémentaires.", "limit": "Chaque ennemi compte une seule fois par tir. Une cible isolée subit les dégâts habituels. Le bonus est plafonné."},
	"M030": {"name": "Rang serré", "family": "Foules et projectiles", "effect": "Toucher plusieurs ennemis d’un coup élargit la zone d’impact du tir suivant, jusqu’à une limite.", "detail": "Chaque ennemi touché au-delà du premier élargit la zone du tir suivant de 9 %, jusqu’à +36 %.", "req": ["CHI_02", "CHI_03", "GEN_01"], "towers": ["comete", "railgun", "artillerie", "acide"], "gold": 435, "example": "Après cinq cibles prises dans la même explosion, le rayon de la prochaine Comète augmente de 36 %.", "limit": "Le bonus ne dure que le tir suivant et s’arrête à une largeur maximale."},
	"M031": {"name": "Onde de retour", "family": "Foules et projectiles", "effect": "Peu après l’attaque, la zone frappe une seconde fois avec des dégâts réduits. Seuls les nouveaux arrivants sont touchés.", "detail": "Après 0,65 s, la zone frappe de nouveau pour 43 % des dégâts de base. Seuls les nouveaux arrivants sont touchés.", "req": ["ENE_03", "CHI_07", "GEN_06"], "towers": ["comete", "artillerie", "acide", "givre"], "gold": 600, "example": "La première explosion touche le Transporteur. Sa seconde impulsion peut cueillir les passagers une fois sortis.", "limit": "Ceux qui ont déjà subi le tir initial sont exclus. L’onde est différée et peut manquer les Filous."},
	"M032": {"name": "Cœur dense", "family": "Foules et projectiles", "effect": "Réduit légèrement la zone d’effet, mais les ennemis pris au centre subissent nettement plus de dégâts.", "detail": "Conserve 90 % du rayon de la zone. Les ennemis dans les 55 % centraux subissent +50 % de dégâts.", "req": ["CHI_08", "CHI_03"], "towers": ["comete", "artillerie", "acide", "givre"], "gold": 310, "example": "Regroupe les ennemis au centre de la zone avec Givre.", "limit": "Comète conserve sa portée de tir. Seul le rayon de son explosion diminue. Givre concentre tout son cercle."},
	"M033": {"name": "Dernier souffle", "family": "Foules et projectiles", "effect": "Infliger des dégâts à un ennemi le marque brièvement : s’il est éliminé par un tir avant la fin de la marque, il explose et inflige des dégâts de zone autour de lui.", "detail": "Infliger des dégâts à un ennemi le marque pendant 2 s : si un tir le tue, il explose et inflige des dégâts de zone autour de lui pour 42 % des dégâts du marquage.", "req": ["CHI_08"], "towers": ["luciole", "sniper", "comete", "acide"], "gold": 260, "example": "Une Luciole marque les premiers Pom. Le tir d’une autre tour peut ensuite déclencher l’explosion.", "limit": "Une seule marque par victime. Les explosions secondaires ne posent ni ne déclenchent de marque."},
	"M034": {"name": "Projectiles jumeaux", "family": "Foules et projectiles", "effect": "Quand un autre ennemi assez éloigné est à portée, partage le tir entre lui et la cible avec des dégâts réduits (ou renforcés sur la Tour inhibitrice).", "detail": "Si deux cibles suffisamment espacées sont à portée, partage le tir entre elles à 68 % de puissance chacune. Sur la Tour inhibitrice, elles reçoivent +68 % de dégâts.", "req": ["ARM_04", "ARM_07"], "towers": ["luciole", "sniper", "canon", "inhibitrice"], "gold": 340, "example": "Une Luciole surveille deux bras d’une boucle et peut toucher deux ennemis éloignés à chaque tir.", "limit": "Le tir direct se partage uniquement si les deux cibles sont distinctes."},
	"M035": {"name": "Déjà-vu", "family": "Tracé et placement", "effect": "La première fois qu’un ennemi revient à portée après l’avoir quittée, le prochain impact de cette tour lui inflige un lourd bonus de dégâts.", "detail": "La première fois qu’une cible revient à portée après l’avoir quittée, elle subit +70 % de dégâts sur le prochain impact de cette tour.", "req": ["CHI_07", "ARM_05"], "towers": ["canon", "sniper", "luciole", "comete", "railgun"], "gold": 355, "example": "Place Luciole entre deux bras d’une épingle. Elle peut aussi revoir un Chapardeur après le vol.", "limit": "La zone de tir doit vraiment avoir été quittée. Une seule réactivation par couple tour et ennemi."},
	"M039": {"name": "Contre-braquage", "family": "Tracé et placement", "effect": "Toucher un ennemi dans un virage le ralentit fortement pendant un court instant, avec un court délai avant de pouvoir le freiner à nouveau.", "detail": "Un impact dans un virage ralentit la cible de 55 % pendant 0,8 s. Délai de 2 s entre deux freinages sur un même ennemi.", "req": ["ARM_03", "GEN_07"], "towers": ["givre", "luciole", "acide", "sniper"], "gold": 565, "example": "Place la tour à la sortie d’une épingle pour maintenir les ennemis dans le virage.", "limit": "Un freinage par virage et par ennemi. Peu d’intérêt sur les grandes lignes droites."},
	"M040": {"name": "Longue course", "family": "Tracé et placement", "effect": "Plus la cible est éloignée de la tour, plus l’impact principal inflige de dégâts, jusqu’à un maximum en limite de portée.", "detail": "L’impact principal gagne jusqu’à +32 % de dégâts selon la distance du tir, avec le maximum en limite de portée.", "req": ["ARM_08"], "towers": ["sniper", "canon", "railgun", "comete", "artillerie"], "gold": 245, "example": "Place Comète assez loin du virage pour profiter du bonus sur sa cible principale.", "limit": "Bonus limité à la portée normale. Aucune amplification des cibles secondaires."},
	"M041": {"name": "Bout portant", "family": "Tracé et placement", "effect": "Contre les ennemis proches de la tour, les impacts infligent davantage de dégâts et le ralentissement de Givre dure plus longtemps.", "detail": "Dans les premiers 65 % de la portée, les impacts gagnent +28 % de dégâts et le ralentissement de Givre dure 0,37 s de plus.", "req": ["ARM_04"], "towers": ["canon", "luciole", "givre", "comete"], "gold": 260, "example": "Sur un virage intérieur, Luciole tire à courte distance. Givre peut maintenir une cible au milieu des autres tours.", "limit": "Le reste de la portée n’apporte aucun supplément. Une tour trop décalée peut n’en profiter jamais."},
	"M043": {"name": "Au bord du vide", "family": "Tracé et placement", "effect": "En limite extérieure de portée, immobilise brièvement la cible une seule fois par trajet. Les boss sont seulement ralentis.", "detail": "Dans les derniers 15 % de la portée, arrête la cible pendant 0,6 s (une fois par ennemi). Les boss sont seulement freinés.", "req": ["ARM_08", "CHI_04"], "towers": ["givre", "iem", "inhibitrice", "luciole"], "gold": 355, "example": "Un placement tangent à la route donne au reste du dispositif le temps d’intervenir.", "limit": "Un seul arrêt par trajet et par ennemi. Les boss sont seulement freinés."},
	"M044": {"name": "Balayage latéral", "family": "Tracé et placement", "effect": "L’impact inflige aussi des dégâts de zone sur une large bande de chaque côté de la cible, perpendiculairement au tir.", "detail": "L’impact inflige aussi des dégâts de zone de chaque côté de la cible, sur une large bande perpendiculaire au tir, pour 28 % des dégâts de base.", "req": ["ARM_03", "CHI_01", "ENE_03"], "towers": ["canon", "comete", "railgun", "acide"], "gold": 375, "example": "Un tir depuis le côté du chemin balaie la file dans le sens de sa marche. Un angle habituellement médiocre devient utile.", "limit": "Les côtés ne reprennent qu’une partie de la puissance et ne frappent pas de nouveau la cible initiale."},
	"M055": {"name": "Mine de passage", "family": "Effets au sol", "effect": "Après quelques secondes sans cible à portée, pose régulièrement des mines sur le chemin dans sa zone, jusqu’à une limite. Chaque mine explose au passage d’un ennemi en infligeant des dégâts de zone.", "detail": "Après 5 s sans ennemi à portée, pose une mine sur le chemin toutes les 5 s (max 3 actives par tour). Chaque mine explose au passage d’un ennemi et inflige des dégâts de zone pour 45 % des dégâts de la tour.", "req": ["CHI_04", "CHI_08"], "towers": ["comete", "acide", "givre", "canon"], "gold": 355, "example": "Placée loin du portail ou près de la serre, la tour prépare des mines avant l’arrivée des ennemis ou entre deux groupes.", "limit": "Maximum 3 mines actives par tour. La présence d’un ennemi à portée interrompt la pose. Les mines disparaissent en fin de vague."},
	"M056": {"name": "Empreinte", "family": "Effets au sol", "effect": "Quand une cible touchée quitte la portée, elle laisse une trace au sol quelques secondes : le premier poursuivant qui marche dessus est fortement ralenti.", "detail": "Quand une cible touchée quitte la portée, elle laisse une empreinte au sol pendant 2,2 s. Le premier poursuivant qui passe dessus est freiné de 48 % pendant 1 s.", "req": ["CHI_07"], "towers": ["acide", "givre", "iem", "inhibitrice"], "gold": 245, "example": "Le premier Filou qui suit une Carapace à la sortie du cercle peut être freiné.", "limit": "Une empreinte active par tour. L’effet est réduit et disparaît si personne ne passe."},
	"M067": {"name": "Limiteur", "family": "Mouvement et poursuite", "effect": "Plafonne temporairement la vitesse de la cible pour brider les ennemis rapides ou en accélération. Un ralentissement plus fort reste prioritaire.", "detail": "Pendant 2,2 s, plafonne la vitesse de la cible à une allure modérée (plafond plus élevé sur les boss). Un ralentissement plus fort reste prioritaire.", "req": ["CHI_04", "GEN_02"], "towers": ["givre", "luciole", "sniper", "acide"], "gold": 415, "example": "Une Luciole en début de ligne droite peut garder les rapides sous le feu des autres tours.", "limit": "Ce plafond ne s’additionne pas aux ralentissements plus forts. Les boss en subissent une version adoucie."},
	"M068": {"name": "Élan perdu", "family": "Mouvement et poursuite", "effect": "Inflige davantage de dégâts aux ennemis rapides, proportionnellement à leur vitesse actuelle.", "detail": "Ajoute jusqu’à +38 % de dégâts selon la vitesse actuelle de la cible au-delà d’une allure moyenne. Le calcul tient compte des ralentissements.", "req": ["ENE_05", "GEN_07"], "towers": ["sniper", "canon", "railgun", "luciole"], "gold": 520, "example": "Glissou à pleine vitesse subit le plus gros bonus avant la première impulsion de Givre.", "limit": "Bonus plafonné et réduit sur une cible déjà freinée. Les déplacements forcés ne l’alimentent pas."},
	"M069": {"name": "Point d’arrêt", "family": "Mouvement et poursuite", "effect": "Toucher un ennemi juste après qu’il a dépassé un voisin le ralentit fortement pendant un court instant.", "detail": "Un ennemi touché moins de 1 s après avoir dépassé un voisin est ralenti de 60 % pendant 1 s. Un freinage par dépassement.", "req": ["ARM_05", "GEN_02"], "towers": ["givre", "luciole", "comete"], "gold": 385, "example": "Un Filou qui vient de dépasser Carapace peut être rattrapé par le groupe.", "limit": "Deux unités déjà côte à côte ne suffisent pas."},
	"M070": {"name": "Élastique", "family": "Mouvement et poursuite", "effect": "Ralentit brièvement un ennemi qui prend de l’avance sur son poursuivant, pour éviter qu’il ne s’échappe du groupe.", "detail": "Ralentit la cible de 45 % pendant 1 s lorsqu’elle distance son poursuivant à moyenne distance. Sans poursuivant, aucun freinage.", "req": ["GEN_01"], "towers": ["givre", "luciole", "acide", "comete"], "gold": 305, "example": "Une Luciole retient la tête de file dans la prochaine explosion de Comète.", "limit": "Un ennemi isolé ne déclenche pas le freinage."},
	"M071": {"name": "Butée", "family": "Mouvement et poursuite", "effect": "À l’entrée d’un virage, repousse la cible principale en arrière sur le chemin, avec un court délai de récupération. Les boss et les fuyards sont ralentis à la place.", "detail": "À l’entrée d’un virage, fait reculer la cible principale sur le chemin (au plus une fois toutes les 3 s). Les boss et les fuyards sont ralentis de 60 % pendant 0,9 s.", "req": ["ARM_02", "ENE_03", "GEN_07"], "towers": ["canon", "comete", "railgun", "givre"], "gold": 630, "example": "Au bout d’une ligne droite, une poussée offre un tir supplémentaire aux Lucioles.", "limit": "Immunité temporaire après la poussée. Les boss et les ennemis en fuite sont freinés à la place."},
	"M072": {"name": "Course piégée", "family": "Mouvement et poursuite", "effect": "Marque la cible pendant quelques secondes : elle subit des dégâts supplémentaires réguliers à mesure qu’elle avance sur le chemin.", "detail": "Pendant 2 s après l’impact, la cible subit 8,7 % des dégâts de base à chaque étape parcourue, jusqu’à 4 déclenchements par marque.", "req": ["CHI_07", "GEN_02"], "towers": ["luciole", "sniper", "comete", "acide"], "gold": 370, "example": "Comète marque un groupe avant un long tronçon découvert. Luciole peut marquer un voleur sur le retour.", "limit": "Distance plafonnée. Le recul et les téléportations ne comptent pas. Geler la cible réduit ce gain."},
	"M073": {"name": "Frein à retardement", "family": "Mouvement et poursuite", "effect": "Marque temporairement la cible : dès qu’elle entre dans la portée d’une autre tour, elle subit un fort ralentissement.", "detail": "Pendant 3 s, l’entrée dans le secteur d’une autre tour ralentit la cible de 51 % pendant 1,2 s.", "req": ["ENE_04", "CHI_04"], "towers": ["givre", "acide", "luciole"], "gold": 325, "example": "Place une seconde tour en aval pour que la marque se déclenche.", "limit": "La marque expire si aucun autre secteur ne suit."},
	"M075": {"name": "Brise-glace", "family": "Combinaisons de tours", "effect": "Sur une cible ralentie, l’impact principal dissipe son ralentissement et inflige des dégâts de zone aux ennemis proches.", "detail": "Sur une cible ralentie, l’impact principal dissipe son ralentissement et inflige des dégâts de zone aux ennemis proches pour 48 % des dégâts de base.", "req": ["CHI_02", "CHI_04", "ARM_02"], "towers": ["canon", "sniper", "railgun", "comete"], "gold": 420, "example": "Givre rassemble les Pom. Comète sacrifie le freinage de sa cible principale pour infliger des dégâts aux voisins.", "limit": "Le joueur sacrifie le gel restant. Un seul éclatement par victime gelée, sans chaîne automatique."},
	"M076": {"name": "Réaction acide", "family": "Combinaisons de tours", "effect": "Un premier tir dépose de l’acide au sol pendant quelques secondes. Un nouvel impact au même endroit le fait exploser en infligeant des dégâts de zone.", "detail": "Le premier tir dépose de l’acide pendant 3 s. Un nouvel impact au même endroit le consomme et inflige des dégâts de zone pour 46 % des dégâts de base.", "req": ["ARM_03", "CHI_03", "CHI_08"], "towers": ["comete", "canon", "artillerie", "railgun"], "gold": 375, "example": "Deux Comètes qui couvrent le même virage peuvent alternativement amorcer et consommer une flaque.", "limit": "Une seule flaque par point visé. Une frappe secondaire ne crée pas de flaque."},
	"M077": {"name": "Détonateur", "family": "Combinaisons de tours", "effect": "Pose temporairement une charge sur la cible : un tir d’un autre modèle de tour la fait exploser et inflige des dégâts de zone autour d’elle.", "detail": "Le tir pose une charge pendant 2 s. Un impact d’un autre modèle la fait exploser et inflige des dégâts de zone pour 60 % des dégâts d’une Luciole au même rang.", "req": ["CHI_01", "ARM_03", "ENE_04"], "towers": ["luciole", "sniper", "canon", "railgun"], "gold": 390, "example": "Une Luciole pose la charge et Comète la fait exploser. Une impulsion de Givre peut aussi la déclencher.", "limit": "Une charge par cible. Les copies d’une même tour ne peuvent pas tout faire seules."},
	"M078": {"name": "Spectre complet", "family": "Combinaisons de tours", "effect": "Augmente les dégâts du tir pour chaque malus différent actif sur la cible, jusqu’à un plafond.", "detail": "Chaque malus différent sur la cible ajoute +10 % de dégâts au tir, jusqu’à 3 malus maximum (+30 %).", "req": ["CHI_05", "CHI_07"], "towers": ["luciole", "canon", "sniper", "railgun", "comete"], "gold": 340, "example": "Une Comète qui atteint un ennemi ralenti par Givre et marqué par Rivet fendu gagne 20 % de dégâts.", "limit": "Un même malus ne compte qu’une fois et le nombre de familles prises en compte est plafonné."},
	"M079": {"name": "Balise de tir", "family": "Combinaisons de tours", "effect": "Balise la cible pendant quelques secondes pour qu’elle subisse davantage de dégâts des Comètes.", "detail": "Balise la cible pendant 2,5 s : elle subit +27 % de dégâts de la part des Comètes.", "req": ["ARM_02", "ARM_03", "CHI_01"], "towers": ["luciole", "givre", "iem", "inhibitrice", "sniper", "acide"], "gold": 420, "example": "Pose une Luciole ou Givre dans la zone couverte par plusieurs Comètes.", "limit": "La balise est inutile sans Comète à proximité."},
	"M080": {"name": "Hors saison", "family": "Combinaisons de tours", "effect": "Contre une cible ralentie, inflige davantage de dégâts et prolonge une fois ses marques de brûlure, de vulnérabilité et de réduction des soins.", "detail": "Sur une cible ralentie, ajoute +18 % de dégâts et prolonge de 2 s les marques de brûlure, de vulnérabilité et de réduction des soins (une fois par cible).", "req": ["CHI_04", "CHI_07", "GEN_05"], "towers": ["acide", "inhibitrice", "iem", "luciole", "comete"], "gold": 525, "example": "Combine le froid de Givre avec les Braises persistantes de Comète.", "limit": "Le gel lui-même ne dure pas plus longtemps."},
	"M081": {"name": "Tir de réglage", "family": "Combinaisons de tours", "effect": "Après une explosion qui ne touche presque personne, le tir suivant ajoute un impact secondaire de chaque côté.", "detail": "Après une explosion touchant au plus 1 ennemi, le tir suivant ajoute un impact de chaque côté, infligeant chacun 42 % des dégâts dans une petite zone.", "req": ["ARM_08", "CHI_01"], "towers": ["artillerie", "comete", "acide"], "gold": 325, "example": "Une explosion tardive après la disparition de Frisson prépare un tir plus large.", "limit": "Les deux impacts ne déclenchent pas de nouveaux effets."},
	"M082": {"name": "Tir combiné", "family": "Combinaisons de tours", "effect": "Si la cible vient de subir des dégâts d’une Comète, le prochain tir inflige nettement plus de dégâts au prix d’une recharge légèrement plus longue.", "detail": "Après que la cible a subi des dégâts d’une Comète, le tir suivant sur elle dans les 1,5 s inflige +54 % de dégâts et allonge la recharge de 15 %.", "req": ["ENE_04", "ARM_02"], "towers": ["luciole", "sniper", "railgun"], "gold": 340, "example": "Une Luciole au centre du cercle de Comète peut enchaîner les répliques.", "limit": "Une même attaque de Comète ne peut être consommée qu’une fois."},
	"M083": {"name": "Point de fusion", "family": "Combinaisons de tours", "effect": "Consomme la brûlure active sur la cible pour lui infliger immédiatement tous ses dégâts restants, amplifiés.", "detail": "Consomme la brûlure de la cible et inflige immédiatement les dégâts restants, majorés de 38 %.", "req": ["CHI_06", "GEN_05"], "towers": ["canon", "sniper", "luciole", "railgun"], "gold": 505, "example": "Après la brûlure posée par Comète, Luciole inflige immédiatement les dégâts qui auraient été perdus à la sortie du chemin.", "limit": "La future durée est consommée. Les dégâts de sol qui n’ont pas encore été subis ne sont pas inclus."},
	"M084": {"name": "Héritage", "family": "Combinaisons de tours", "effect": "Ralentit les Transporteurs, Fourgons et Figuines. S’ils libèrent leurs passagers peu après, ceux-ci héritent du ralentissement.", "detail": "Freine les Transporteurs, Fourgons et Figuines de 40 % pendant 2 s. Les passagers libérés dans les 3 s héritent du ralentissement restant (au moins 40 % pendant 1,5 s).", "req": ["CHI_02", "CHI_03", "GEN_06"], "towers": ["givre", "acide"], "gold": 555, "example": "Givre touche le Transporteur juste avant sa destruction. Les Filous émergent déjà freinés.", "limit": "Le ralentissement le plus fort s’applique. Les durées ne s’additionnent pas."},
	"M085": {"name": "Tour de rôle", "family": "Soutien et neutralisation", "effect": "Renforce le ralentissement appliqué aux ennemis qui ne sont pas encore freinés, jusqu’à un plafond.", "detail": "Les ennemis qui ne sont pas déjà ralentis reçoivent un freinage renforcé de 13 points, plafonné à 70 %.", "req": ["CHI_05", "CHI_02", "GEN_09"], "towers": ["givre", "iem", "inhibitrice", "acide"], "gold": 660, "example": "Deux zones successives freinent plus fort les nouveaux arrivants.", "limit": "Les ralentissements ne se cumulent pas."},
	"M087": {"name": "Contrecoup", "family": "Soutien et neutralisation", "effect": "Quand l’impulsion neutralise une protection, l’interruption se propage brièvement aux porteurs de champ voisins.", "detail": "Quand l’impulsion neutralise une protection, les porteurs de champ proches sont aussi neutralisés pendant 0,8 s.", "req": ["ENE_02", "GEN_08"], "towers": ["iem", "inhibitrice", "givre"], "gold": 595, "example": "Une première coupure peut atteindre une seconde Boréole juste au-delà du cercle.", "limit": "La propagation ne se déclenche qu’une fois, sans réaction en chaîne."},
	"M088": {"name": "Veille active", "family": "Soutien et neutralisation", "effect": "Renforce le ralentissement contre les ennemis en charge ou en accélération, jusqu’à un plafond.", "detail": "Face à une charge ou une accélération, l’impulsion augmente son ralentissement de 18 points, sans dépasser 70 %.", "req": ["ENE_04", "ENE_02", "GEN_09"], "towers": ["iem", "inhibitrice", "givre"], "gold": 645, "example": "Le freinage se renforce quand Mycélios entre en charge.", "limit": "Les ennemis à allure constante ne donnent aucun bonus."},
	"M089": {"name": "Récupération", "family": "Soutien et neutralisation", "effect": "Quand un ennemi affecté par l’impulsion meurt dans la zone, la tour réduit son temps de recharge, jusqu’à un plafond par impulsion.", "detail": "Si un ennemi affecté meurt dans la zone, la tour récupère 16 % de son cycle, jusqu’à 43 % par impulsion.", "req": ["ENE_05"], "towers": ["givre", "iem", "inhibitrice"], "gold": 260, "example": "Trois Pom tués sous la même impulsion par une Luciole rendent 43 % d’un cycle à Givre.", "limit": "La cible doit encore être dans le cercle et sous l’effet de cette impulsion."},
	"M090": {"name": "Fenêtre de tir", "family": "Soutien et neutralisation", "effect": "L’impulsion marque brièvement les cibles touchées pour que le prochain tir direct reçu leur inflige davantage de dégâts.", "detail": "L’impulsion ouvre pendant 1,5 s une fenêtre sur chaque cible touchée : le prochain tir direct (Luciole, Canon lourd, Sniper ou Railgun) gagne +35 % de dégâts.", "req": ["ENE_02", "ARM_05", "GEN_10"], "towers": ["iem", "inhibitrice", "givre"], "gold": 705, "example": "Une Luciole profite du ralentissement de Givre même sur un ennemi isolé.", "limit": "Un seul tir direct consomme le bonus."},
	"M091": {"name": "Fausse sortie", "family": "Soutien et neutralisation", "effect": "L’impulsion coupe temporairement les champs protecteurs et les phases fantômes, avec une durée prolongée lors de la première neutralisation de chaque ennemi.", "detail": "Une impulsion suspend un champ ou une phase fantôme pendant 1,2 s. La première neutralisation de chaque ennemi dure 1 s de plus (2,2 s).", "req": ["ENE_02", "GEN_10"], "towers": ["iem", "inhibitrice", "givre"], "gold": 655, "example": "Sur Frisson, l’impulsion peut écourter la phase fantôme.", "limit": "L’effet ne modifie pas le calendrier des invocations des boss."},
	"M092": {"name": "Pont conducteur", "family": "Soutien et neutralisation", "effect": "Toucher un ennemi protégé par un champ coupe temporairement le champ de son porteur, même s’il est hors de portée.", "detail": "Une impulsion sur un ennemi protégé coupe le champ de son porteur pendant 1,5 s, même hors de portée.", "req": ["ENE_02", "ENE_04", "GEN_08"], "towers": ["iem", "inhibitrice", "givre"], "gold": 615, "example": "Givre atteint la Boréole qui protège une Moumoute déjà entrée dans le cercle.", "limit": "Le lien doit être actif. Seul le champ du porteur est suspendu."},
	"M093": {"name": "Onde résiduelle", "family": "Soutien et neutralisation", "effect": "À la fin de l’impulsion, une traîne résiduelle continue de ralentir la cible pendant un court instant, sans cumul.", "detail": "À la fin de l’impulsion, une traîne résiduelle ralentit encore la cible de 27 % pendant 1,2 s, sans cumul.", "req": ["CHI_02", "CHI_04", "GEN_10"], "towers": ["iem", "inhibitrice", "givre"], "gold": 690, "example": "Un ennemi dont le bouclier revient marche encore lentement. Une cible dégelée reprend sa course progressivement.", "limit": "N’empêche pas la réactivation du pouvoir. Aucun ralentissement en boucle."},
	"M094": {"name": "Aimant à éclats", "family": "Soutien et neutralisation", "effect": "Désactive brièvement les champs actifs. Chaque neutralisation renforce les dégâts de l’impulsion suivante, jusqu’à un plafond.", "detail": "Désactive les champs actifs pendant 1 s. Chaque neutralisation ajoute +16 % aux dégâts de la prochaine impulsion, jusqu’à +64 %.", "req": ["ENE_03", "ENE_05"], "towers": ["iem", "inhibitrice", "givre"], "gold": 340, "example": "Une vague avec Lampion et Boréole charge la prochaine impulsion de Givre.", "limit": "Une charge par neutralisation, aucune réserve entre les vagues."},
	"M100": {"name": "Poste isolé", "family": "Construction", "effect": "S’il n’y a aucune autre tour construite à proximité, chaque attaque frappe aussi un second ennemi à portée avec des dégâts réduits.", "detail": "Sans autre tour à proximité, une attaque supplémentaire frappe un second ennemi à portée pour 42 % des dégâts de base.", "req": ["ARM_07"], "towers": ["luciole", "canon", "comete", "railgun", "givre"], "gold": 245, "example": "Une Luciole isolée garde un second secteur sous surveillance. Construire juste à côté lui fait perdre cet avantage.", "limit": "Le bonus cesse dès qu’un voisin s’installe. Deux cibles distinctes sont nécessaires."},
	"M101": {"name": "Tour unique", "family": "Construction", "effect": "Si cette tour est le seul exemplaire de son modèle sur la carte, sa cadence augmente dès que plusieurs ennemis sont à portée.", "detail": "Si cette tour est le seul exemplaire de son modèle sur la carte, elle gagne +22 % de cadence dès qu’au moins 2 ennemis sont à portée.", "req": ["ARM_07", "ARM_05", "ARM_08"], "towers": ["sniper", "canon", "givre", "iem", "inhibitrice"], "gold": 390, "example": "Au centre d’une boucle, un seul Givre peut accélérer ses impulsions sur les groupes.", "limit": "Construire un second exemplaire de ce modèle supprime immédiatement le bonus."},
	"M102": {"name": "Achats groupés", "family": "Construction", "effect": "Après une construction payante, le prochain exemplaire du même modèle profite d’une remise sur sa première amélioration. Valable jusqu’à la fin de la vague ou une revente.", "detail": "Après une construction payante, le prochain exemplaire du modèle économise 30 % sur son passage au niveau 2. Valable jusqu’à la fin de la vague ou une revente.", "req": ["ARM_07", "ARM_06"], "towers": ["luciole", "givre", "comete", "acide", "canon", "sniper", "railgun", "artillerie", "iem", "inhibitrice"], "gold": 340, "example": "Deux Lucioles payantes équipées coûtent 150 pièces. Le passage de la seconde au rang 2 coûte 67 pièces au lieu de 95.", "limit": "La première construction doit être payante et équipée. La remise s’arrondit au prix supérieur. La revente rembourse sur la base du prix payé."},
	"M103": {"name": "Harmonie de l’archipel", "family": "Construction", "effect": "Augmente la cadence de tir pour chaque modèle de tour différent présent sur la carte, jusqu’à un plafond. Le modèle de cette tour compte aussi.", "detail": "+5 % de cadence par modèle de tour différent présent sur la carte, jusqu’à +25 % (5 modèles). Le modèle de la tour équipée compte aussi.", "req": [], "towers": ["luciole", "givre", "comete", "acide", "canon", "sniper", "railgun", "artillerie", "iem", "inhibitrice"], "gold": 0, "example": "Luciole, Givre et Comète donnent +15 % de cadence à chaque tour équipée.", "limit": "Offert à 100 de bonheur. Plusieurs exemplaires d’un même modèle comptent pour un seul. Le bonus suit les constructions et les ventes."},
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
