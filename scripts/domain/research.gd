class_name Research
extends RefCounted
## Le Centre technologique partage ses prérequis avec le catalogue et l’usine.

const COST := 1
const FACTORY_UNLOCK := "ARM_01"
const TARGETING := "ARM_05"
const DOMAINS := {"ARM": "Armement", "CHI": "Chimie", "ENE": "Énergétique"}
# Les prérequis précèdent les recherches qui en dépendent.
const TECH := {
	"ARM_01": {"name": "Mécanique d’armement", "branch": "Armement", "desc": "Permet de reconstruire l’Usine en ville pour acheter et améliorer des tours.", "req": [], "gold": 1},
	"ARM_02": {"name": "Balistique lourde", "branch": "Armement", "desc": "Propulser des projectiles lourds et concentrer la puissance de l’impact.", "req": ["ARM_01"], "gold": 1},
	"ARM_03": {"name": "Calcul balistique", "branch": "Armement", "desc": "Calculer les trajectoires, les rebonds et les angles de tir.", "req": ["ARM_01"], "gold": 1},
	"ARM_04": {"name": "Optique de précision", "branch": "Armement", "desc": "Distinguer une cible éloignée et ajuster la visée.", "req": ["ARM_01"], "gold": 1},
	"ARM_05": {"name": "Ciblage", "branch": "Armement", "desc": "Suivre une cible et la distinguer des autres ennemis.", "req": ["ARM_01"], "gold": 1},
	"ARM_06": {"name": "Chargement automatique", "branch": "Armement", "desc": "Régler l’alimentation en munitions, les salves et les cycles de recharge.", "req": ["ARM_01"], "gold": 1},
	"ARM_07": {"name": "Assemblage modulaire", "branch": "Armement", "desc": "Standardiser les pièces pour adapter une tour à son implantation et réduire les coûts en série.", "req": ["ARM_01"], "gold": 1},
	"ARM_08": {"name": "Télémétrie", "branch": "Armement", "desc": "Mesurer les distances entre une tour, sa cible et les limites de portée.", "req": ["ARM_03", "ARM_04"], "gold": 1},
	"CHI_01": {"name": "Explosifs", "branch": "Chimie", "desc": "Produire une déflagration autour du point d’impact.", "req": [], "gold": 1},
	"CHI_02": {"name": "Dispersion des fluides", "branch": "Chimie", "desc": "Projeter un fluide sur les cibles ou sur le chemin.", "req": [], "gold": 1},
	"CHI_03": {"name": "Corrosion", "branch": "Chimie", "desc": "Préparer des substances qui continuent à agir après le tir.", "req": [], "gold": 1},
	"CHI_04": {"name": "Cryogénie", "branch": "Chimie", "desc": "Refroidir une cible pour la freiner ou la geler.", "req": [], "gold": 1},
	"CHI_05": {"name": "Inhibiteurs cellulaires", "branch": "Chimie", "desc": "Perturber les mécanismes biologiques de récupération.", "req": [], "gold": 1},
	"CHI_06": {"name": "Composés incendiaires", "branch": "Chimie", "desc": "Entretenir une combustion et maîtriser la libération de chaleur.", "req": ["CHI_01"], "gold": 1},
	"CHI_07": {"name": "Marqueurs persistants", "branch": "Chimie", "desc": "Fixer une trace temporaire sur une cible ou sur le chemin.", "req": ["CHI_02", "CHI_03"], "gold": 1},
	"CHI_08": {"name": "Réactions en chaîne", "branch": "Chimie", "desc": "Déclencher une réaction secondaire à partir d’un premier impact.", "req": ["CHI_01", "CHI_02"], "gold": 1},
	"ENE_01": {"name": "Stockage haute puissance", "branch": "Énergétique", "desc": "Conserver de l’énergie et la restituer au moment du tir.", "req": [], "gold": 1},
	"ENE_02": {"name": "Champs électromagnétiques", "branch": "Énergétique", "desc": "Accélérer des projectiles et neutraliser les boucliers ou la forme fantomatique.", "req": ["ENE_01"], "gold": 1},
	"ENE_03": {"name": "Décharges pulsées", "branch": "Énergétique", "desc": "Régler la forme, l’intensité et le délai d’une impulsion.", "req": ["ENE_01"], "gold": 1},
	"ENE_04": {"name": "Synchronisation des tours", "branch": "Énergétique", "desc": "Transmettre un signal à une autre tour et coordonner les attaques.", "req": ["ENE_01"], "gold": 1},
	"ENE_05": {"name": "Récupération d’énergie", "branch": "Énergétique", "desc": "Réutiliser une partie de l’énergie d’un tir ou d’un effet interrompu.", "req": ["ENE_02"], "gold": 1},
}
const GEN := {
	"GEN_01": {"name": "Instinct grégaire", "mob": "Pom", "mob_id": "pom", "kills": 20, "gold": 1, "desc": "Observer comment les Pom se rassemblent pour repérer les groupes denses et les cibles isolées."},
	"GEN_02": {"name": "Réflexes de fuite", "mob": "Filou", "mob_id": "filou", "kills": 10, "gold": 1, "desc": "Mesurer la vitesse de Filou et le moment où il dépasse un autre ennemi."},
	"GEN_03": {"name": "Résistance des tissus", "mob": "Carapace", "mob_id": "carapace", "kills": 5, "gold": 1, "desc": "Étudier l’endurance de Carapace pour mieux atteindre les cibles qui ont beaucoup de PV."},
	"GEN_04": {"name": "Réponse aux blessures", "mob": "Vifollet", "mob_id": "vifollet", "kills": 6, "gold": 1, "desc": "Repérer les signes de perte de vitalité qui déclenchent l’accélération de Vifollet."},
	"GEN_05": {"name": "Régénération cellulaire", "mob": "Moussu", "mob_id": "moussu", "kills": 5, "gold": 1, "desc": "Isoler le mécanisme des poussées de soins de Moussu pour modifier la durée des effets biologiques."},
	"GEN_06": {"name": "Éclosion", "mob": "Figuine", "mob_id": "figue", "kills": 4, "gold": 1, "desc": "Observer la séparation des Pépins pour anticiper l’apparition de nouvelles unités. Seules les Figuines éliminées avant l’éclosion comptent."},
	"GEN_07": {"name": "Prise d’élan", "mob": "Glissou", "mob_id": "glissou", "kills": 6, "gold": 1, "desc": "Comparer la vitesse de Glissou en ligne droite et à la sortie d’un virage."},
	"GEN_08": {"name": "Champ protecteur", "mob": "Boréole", "mob_id": "boreole", "kills": 3, "gold": 1, "desc": "Suivre le lien entre Boréole et les alliés protégés pour propager une neutralisation."},
	"GEN_09": {"name": "Pulsations de soin", "mob": "Carillon", "mob_id": "carillon", "kills": 3, "gold": 1, "desc": "Reconnaître le signal qui précède le soin de groupe de Carillon et distinguer ses bénéficiaires."},
	"GEN_10": {"name": "Cycle de phase", "mob": "Frisson", "mob_id": "frisson", "kills": 3, "gold": 1, "desc": "Repérer l’instant où Frisson redevient vulnérable et mesurer la durée de récupération de son pouvoir."},
}
const MODULES := {
	"M001": {"name": "Braises persistantes", "family": "Fondamentaux", "effect": "Chaque ennemi blessé prend feu. Une nouvelle touche prolonge la brûlure sans la cumuler ni retarder la prochaine pulsation.", "req": ["CHI_06"], "towers": ["comete", "artillerie", "railgun", "luciole", "acide"], "gold": 1, "example": "Comète enflamme un groupe entier. Le Railgun dépose la même brûlure le long d’une file.", "limit": "Une brûlure commune par ennemi. Une flaque peut l’appliquer à l’entrée, jamais à chaque pulsation."},
	"M002": {"name": "Noyau de siège", "family": "Fondamentaux", "effect": "Le tir inflige à sa cible principale un supplément basé sur ses PV max, plafonné par la puissance de l’impact. La cible bénéficie ensuite d’un répit.", "req": ["ARM_02", "GEN_03"], "towers": ["canon", "sniper", "railgun", "luciole", "comete"], "gold": 1, "example": "Le Canon lourd profite de son gros impact et du temps entre ses tirs. Les balles de Luciole ne peuvent pas répéter le bonus en rafale.", "limit": "Pendant ce répit, aucun exemplaire de la tour ne peut réappliquer le bonus à cette cible. Le plafond baisse sur les boss. Un tir absorbé ne déclenche rien."},
	"M003": {"name": "Acharnement", "family": "Fondamentaux", "effect": "Chaque tir consécutif sur le même ennemi frappe plus fort, jusqu’à un plafond. Changer de cible remet la série à zéro.", "req": ["ARM_05"], "towers": ["luciole", "canon", "sniper", "railgun"], "gold": 1, "example": "Luciole monte vite en puissance. Un Sniper couvre plus longtemps la même cible, même quand elle change de tronçon.", "limit": "La série appartient à une tour posée et à sa cible principale. Une nuée qui détourne son attention casse la série."},
	"M004": {"name": "Pointe renforcée", "family": "Fondamentaux", "effect": "Chaque tir ajoute une quantité fixe de dégâts à son impact principal.", "req": ["ARM_01"], "towers": ["luciole", "canon", "sniper", "comete", "railgun"], "gold": 1, "example": "Une Luciole tire souvent et peut ainsi franchir le seuil où chaque balle suffit à éliminer un Pom.", "limit": "Les dégâts supplémentaires font partie du même impact. Perline ne perd donc qu’une charge par tir."},
	"M005": {"name": "Chambre de réserve", "family": "Rythme de tir", "effect": "Après une période sans cible, la tour stocke un tir de secours qui accompagne sa prochaine attaque.", "req": ["ARM_02", "ARM_06", "ENE_01"], "towers": ["canon", "comete", "givre", "sniper"], "gold": 1, "example": "Un Canon lourd près de la serre devient une assurance contre la première fuite. Givre peut intercepter deux fuyards distincts.", "limit": "Le tir de réserve cherche une autre cible si le premier suffit. Une file continue empêche le rechargement."},
	"M006": {"name": "Tir par salves", "family": "Rythme de tir", "effect": "La tour regroupe ses attaques en une rafale concentrée, puis laisse passer un temps de récupération.", "req": ["ARM_06"], "towers": ["luciole", "canon", "sniper"], "gold": 1, "example": "Le Canon lourd cherche à éliminer Moussu entre deux soins. Luciole dépense d’un coup plusieurs tirs contre Perline.", "limit": "La rafale remplace des tirs futurs. Frisson peut esquiver la fin de la salve."},
	"M007": {"name": "Flux continu", "family": "Rythme de tir", "effect": "Tant que le secteur reste occupé, la tour accélère progressivement, même si elle change de cible.", "req": ["ARM_06", "ENE_05"], "towers": ["luciole", "comete", "railgun", "acide"], "gold": 1, "example": "Près du portail, les vagues compactes entretiennent la cadence. À distance, une seule nuée peut relancer la production de flaques.", "limit": "La cadence plafonne puis retombe quand le secteur se vide."},
	"M008": {"name": "Batterie de secours", "family": "Rythme de tir", "effect": "Pendant sa recharge, la tour peut encore effectuer une intervention réduite si une autre cible arrive à portée.", "req": ["ENE_02"], "towers": ["sniper", "givre", "iem", "inhibitrice"], "gold": 1, "example": "Deux porteurs de bouclier entrent l’un après l’autre. L’IEM peut traiter les deux sans attendre un cycle complet.", "limit": "Le tir de secours prolonge la recharge en cours. Aucun tir en plus sur un ennemi unique."},
	"M009": {"name": "Point d’orgue", "family": "Rythme de tir", "effect": "Après une série de tirs ordinaires, le prochain tir produit une petite onde autour de son impact.", "req": ["ENE_01", "CHI_01"], "towers": ["luciole", "sniper", "canon", "railgun"], "gold": 1, "example": "Luciole acquiert une réponse ponctuelle aux groupes. Le Sniper fait éclater une petite escorte autour du soutien visé.", "limit": "Le compteur appartient à chaque tour. L’onde ne charge jamais le tir suivant."},
	"M011": {"name": "Coup de grâce", "family": "Rythme de tir", "effect": "Une élimination avec l’impact principal écourte la préparation du prochain tir.", "req": ["ARM_05", "ENE_05"], "towers": ["canon", "sniper", "luciole", "comete"], "gold": 1, "example": "Un Sniper peut récolter les bourgeons de Dame Azalée à mesure qu’ils apparaissent.", "limit": "Les dégâts secondaires ne comptent pas. Une cible coriace interrompt le rythme."},
	"M013": {"name": "Alternateur", "family": "Rythme de tir", "effect": "La tour alterne un projectile lourd et un projectile rapide qui privilégie les survivants blessés.", "req": ["ARM_02", "ARM_06"], "towers": ["luciole", "canon", "sniper"], "gold": 1, "example": "Le premier tir entame Vifollet. Le second essaie de le rattraper pendant son accélération.", "limit": "Le coup rapide est moins puissant. Le cycle se poursuit même si la cible précédente a disparu."},
	"M015": {"name": "Excédent", "family": "Santé et vulnérabilité", "effect": "Quand un tir tue, une partie de ses dégâts inutilisés frappe l’ennemi suivant dans la file.", "req": ["ARM_08", "ENE_05"], "towers": ["canon", "sniper", "railgun"], "gold": 1, "example": "Un Canon lourd cesse de gaspiller un énorme obus sur un Pom déjà blessé. Le Sniper peut finir un soutien puis atteindre son escorte.", "limit": "Un seul transfert à portée. Le calcul utilise les dégâts réellement passés après les protections."},
	"M016": {"name": "Percée initiale", "family": "Santé et vulnérabilité", "effect": "Les tirs blessent davantage les ennemis dont la vie est encore intacte.", "req": ["ARM_08", "GEN_04"], "towers": ["canon", "sniper", "comete", "railgun", "artillerie"], "gold": 1, "example": "En tête de parcours, le Railgun peut entamer plusieurs ennemis neufs. Le Canon lourd peut tenter une élimination immédiate.", "limit": "L’avantage ne revient pas après un soin. Une Luciole placée avant la tour peut gâcher l’ouverture."},
	"M017": {"name": "Finisseur", "family": "Santé et vulnérabilité", "effect": "Le tir gagne en puissance quand la cible n’a presque plus de vie.", "req": ["GEN_04"], "towers": ["luciole", "canon", "sniper", "railgun", "comete"], "gold": 1, "example": "Face à Vifollet, un Sniper de fin de parcours peut conclure avant que la course ne devienne incontrôlable.", "limit": "Aucune exécution automatique et aucun saut de phase de boss."},
	"M018": {"name": "Rivet fendu", "family": "Santé et vulnérabilité", "effect": "Augmente temporairement les dégâts que la cible reçoit de toutes les tours.", "req": ["CHI_03", "GEN_03"], "towers": ["luciole", "railgun", "canon", "acide"], "gold": 1, "example": "Une Luciole maintient la marque sur Moumoute. Le Canon lourd profite de cette vulnérabilité à chaque tir.", "limit": "Les impacts suivants renouvellent la durée de la marque sans cumuler le bonus. Son intensité reste à définir."},
	"M020": {"name": "Duel", "family": "Santé et vulnérabilité", "effect": "Les attaques gagnent en puissance quand aucun autre ennemi ne se trouve à proximité de la victime.", "req": ["ARM_04", "GEN_01"], "towers": ["canon", "sniper", "luciole", "railgun"], "gold": 1, "example": "Au bout d’un long chemin, les rapides ont dépassé Moumoute. Le Canon lourd profite de cet isolement.", "limit": "Une escorte ou les ouvriers de Ruchou annulent l’avantage."},
	"M022": {"name": "Blessure profonde", "family": "Santé et vulnérabilité", "effect": "Réduit de 50 % les soins reçus et la régénération de PV de la cible touchée.", "req": ["CHI_05", "GEN_05"], "towers": ["luciole", "sniper", "canon", "railgun"], "gold": 1, "example": "Sur Moussu, chaque poussée de régénération rend moitié moins de PV. Face à Carillon, il faut toucher les ennemis qui vont recevoir le soin.", "limit": "Les tirs suivants renouvellent la durée de l’effet sans dépasser 50 % de réduction. Si l’Inhibitrice bloque les soins, ce blocage total reste prioritaire."},
	"M024": {"name": "Éclatement", "family": "Santé et vulnérabilité", "effect": "En franchissant un seuil de vie sous les tirs de cette tour, l’ennemi produit un éclat qui frappe son entourage.", "req": ["CHI_08", "GEN_04"], "towers": ["luciole", "comete", "railgun", "canon", "acide"], "gold": 1, "example": "Un gros ennemi au centre d’un groupe devient un point de détonation régulier pendant qu’on le blesse.", "limit": "Chaque seuil est mémorisé par barre de vie. Aucun nouveau déclenchement si la cible se soigne."},
	"M025": {"name": "Ricochet", "family": "Foules et projectiles", "effect": "Le projectile saute vers un voisin en perdant de la puissance.", "req": ["ARM_03"], "towers": ["luciole", "canon", "sniper", "railgun"], "gold": 1, "example": "Une Luciole traite les duos. Un Canon lourd peut toucher le Pom qui dépasse son premier adversaire.", "limit": "Le ricochet ne peut ni revenir sur la cible ni produire un autre ricochet."},
	"M026": {"name": "Éventail", "family": "Foules et projectiles", "effect": "L’impact détache des éclats en cône derrière l’ennemi, dans l’axe du tir.", "req": ["ARM_03", "CHI_01"], "towers": ["canon", "sniper", "comete", "railgun"], "gold": 1, "example": "Une tour placée en bout de ligne frappe le meneur et l’escorte qui le suit.", "limit": "L’effet part dans la direction du projectile. Une mauvaise orientation l’envoie hors du chemin."},
	"M027": {"name": "Tir traversant", "family": "Foules et projectiles", "effect": "Le projectile continue sa course jusqu’à un second ennemi aligné.", "req": ["ARM_02"], "towers": ["canon", "luciole", "sniper"], "gold": 1, "example": "Un Canon lourd à la sortie d’une ligne peut atteindre deux wagons. Luciole profite de l’effet dans les files denses.", "limit": "Le second impact est atténué. La traversée reste courte pour préserver la spécialité du Railgun."},
	"M029": {"name": "Dernier maillon", "family": "Foules et projectiles", "effect": "Plus un même tir touche d’ennemis distincts, plus il inflige de dégâts à chacun d’eux.", "req": ["ARM_03", "CHI_01", "GEN_01"], "towers": ["railgun", "comete", "artillerie"], "gold": 1, "example": "Si le Railgun traverse cinq Pom, les cinq subissent les mêmes dégâts supplémentaires. Une explosion de Comète devient aussi plus puissante quand les ennemis sont regroupés.", "limit": "Chaque ennemi compte une seule fois par tir. Une cible isolée subit les dégâts habituels. Le bonus est plafonné."},
	"M030": {"name": "Rang serré", "family": "Foules et projectiles", "effect": "Plus le tir atteint de corps distincts, plus le projectile suivant couvre large.", "req": ["CHI_02", "CHI_03", "GEN_01"], "towers": ["comete", "railgun", "artillerie", "acide"], "gold": 1, "example": "Le Railgun élargit sa ligne après une file dense. L’Artillerie profite des vagues nombreuses.", "limit": "Le bonus ne dure que le tir suivant et s’arrête à une largeur maximale."},
	"M031": {"name": "Onde de retour", "family": "Foules et projectiles", "effect": "Après le premier impact, une impulsion revient au même endroit et touche uniquement les nouveaux arrivants.", "req": ["ENE_03", "CHI_07", "GEN_06"], "towers": ["comete", "artillerie", "acide", "givre"], "gold": 1, "example": "La première explosion touche le Transporteur. Sa seconde impulsion peut cueillir les passagers une fois sortis.", "limit": "Ceux qui ont déjà subi le tir initial sont exclus. L’onde est différée et peut manquer les Filous."},
	"M032": {"name": "Cœur dense", "family": "Foules et projectiles", "effect": "La zone se rétrécit autour de son centre et concentre la puissance sur les ennemis proches du point d’impact.", "req": ["CHI_08", "CHI_03"], "towers": ["comete", "artillerie", "acide", "givre"], "gold": 1, "example": "Comète peut aider contre un duo compact. Sur Givre, le centre immobilise plus longtemps au prix d’une zone réduite.", "limit": "Les bords perdent en efficacité. L’Artillerie reste imprécise."},
	"M033": {"name": "Dernier souffle", "family": "Foules et projectiles", "effect": "Un ennemi marqué qui meurt laisse une petite explosion après sa chute.", "req": ["CHI_08"], "towers": ["luciole", "sniper", "comete", "acide"], "gold": 1, "example": "Une Luciole marque les premiers Pom. Le tir d’une autre tour peut ensuite déclencher l’explosion.", "limit": "Une seule marque par victime. Les explosions secondaires ne posent ni ne déclenchent de marque."},
	"M034": {"name": "Projectiles jumeaux", "family": "Foules et projectiles", "effect": "La tour partage son attaque entre deux cibles éloignées l’une de l’autre lorsque les deux sont disponibles.", "req": ["ARM_04", "ARM_07"], "towers": ["luciole", "sniper", "canon", "inhibitrice"], "gold": 1, "example": "Un Sniper menace deux soutiens dispersés. L’Inhibitrice applique deux effets plus courts.", "limit": "La puissance ou la durée se divise. Le jeu ne doit pas compter deux coups sur un ennemi unique."},
	"M035": {"name": "Déjà-vu", "family": "Tracé et placement", "effect": "Un ennemi qui sort de la portée de cette tour puis y revient reçoit une attaque renforcée à son retour.", "req": ["CHI_07", "ARM_05"], "towers": ["canon", "sniper", "luciole", "comete", "railgun"], "gold": 1, "example": "Place un Canon lourd entre deux bras d’une épingle. Il peut aussi revoir un Chapardeur après le vol.", "limit": "La zone de tir doit vraiment avoir été quittée. Une seule réactivation par couple tour et ennemi."},
	"M039": {"name": "Contre-braquage", "family": "Tracé et placement", "effect": "L’impact sur une cible qui négocie une courbe ajoute un bref freinage en sortie de virage.", "req": ["ARM_03", "GEN_07"], "towers": ["givre", "luciole", "acide", "sniper"], "gold": 1, "example": "Givre prolonge le passage lent de Glissou juste avant sa prochaine ligne d’accélération.", "limit": "Un freinage par virage et par ennemi. Peu d’intérêt sur les grandes lignes droites."},
	"M040": {"name": "Longue course", "family": "Tracé et placement", "effect": "Plus le projectile parcourt de distance jusqu’au premier impact, plus il frappe fort.", "req": ["ARM_08"], "towers": ["sniper", "canon", "railgun", "comete"], "gold": 1, "example": "Un Sniper à l’écart du chemin peut exploiter sa portée sur les soutiens. Le Railgun choisit son angle avec soin.", "limit": "Bonus limité à la portée normale. Aucune amplification des cibles secondaires."},
	"M041": {"name": "Bout portant", "family": "Tracé et placement", "effect": "Une cible très proche de la tour subit un tir plus puissant ou un contrôle plus long.", "req": ["ARM_04"], "towers": ["canon", "luciole", "givre", "comete"], "gold": 1, "example": "Sur un virage intérieur, le Canon lourd tire à courte distance. Givre peut maintenir une cible au milieu des autres tours.", "limit": "Le reste de la portée n’apporte aucun supplément. Une tour trop décalée peut n’en profiter jamais."},
	"M043": {"name": "Au bord du vide", "family": "Tracé et placement", "effect": "Le premier tir qui atteint un ennemi tout au bord de la portée de la tour l’y retient brièvement.", "req": ["ARM_08", "CHI_04"], "towers": ["givre", "iem", "inhibitrice", "luciole"], "gold": 1, "example": "Un placement tangent à la route donne au reste du dispositif le temps d’intervenir.", "limit": "Un seul arrêt par trajet et par ennemi. Les boss sont seulement freinés."},
	"M044": {"name": "Balayage latéral", "family": "Tracé et placement", "effect": "L’attaque envoie une courte vague perpendiculaire au tir, de part et d’autre de l’impact.", "req": ["ARM_03", "CHI_01", "ENE_03"], "towers": ["canon", "comete", "railgun", "acide"], "gold": 1, "example": "Un tir depuis le côté du chemin balaie la file dans le sens de sa marche. Un angle habituellement médiocre devient utile.", "limit": "Les côtés ne reprennent qu’une partie de la puissance et ne frappent pas de nouveau la cible initiale."},
	"M055": {"name": "Mine de passage", "family": "Effets au sol", "effect": "Si la tour reste sans cible, elle dépose une mine à l’entrée du chemin dans sa zone.", "req": ["CHI_04", "CHI_08"], "towers": ["comete", "acide", "givre", "canon"], "gold": 1, "example": "Une Comète peu sollicitée prépare une explosion. Givre laisse une mine de glace pour intercepter le premier coureur.", "limit": "Une mine par tour, sans accumulation entre les vagues. Un tank isolé peut l’encaisser."},
	"M056": {"name": "Empreinte", "family": "Effets au sol", "effect": "Quand la cible touchée sort de portée, elle laisse une empreinte sur le chemin. Le poursuivant qui marche dessus subit l’effet de la tour.", "req": ["CHI_07"], "towers": ["acide", "givre", "iem", "inhibitrice"], "gold": 1, "example": "Givre retient le suivant. L’IEM laisse une impulsion pour le générateur de bouclier placé en retrait.", "limit": "Une empreinte active par tour. L’effet est réduit et disparaît si personne ne passe."},
	"M067": {"name": "Limiteur", "family": "Mouvement et poursuite", "effect": "La marque impose un plafond de vitesse aux cibles les plus rapides, sans affecter les lentes.", "req": ["CHI_04", "GEN_02"], "towers": ["givre", "luciole", "sniper", "acide"], "gold": 1, "example": "Une Luciole en début de ligne droite peut garder les rapides sous le feu des autres. Une flaque peut couvrir toute une file.", "limit": "Ce plafond ne s’additionne pas aux ralentissements plus forts. Les boss en subissent une version adoucie."},
	"M068": {"name": "Élan perdu", "family": "Mouvement et poursuite", "effect": "La prochaine frappe sur une cible rapide convertit une part de son allure actuelle en dégâts supplémentaires.", "req": ["ENE_05", "GEN_07"], "towers": ["sniper", "canon", "railgun", "luciole"], "gold": 1, "example": "Au bout d’une ligne droite, un Sniper profite de la pleine vitesse de Glissou. Il vaut mieux tirer avant Givre.", "limit": "Bonus plafonné et réduit sur une cible déjà freinée. Les déplacements forcés ne l’alimentent pas."},
	"M069": {"name": "Point d’arrêt", "family": "Mouvement et poursuite", "effect": "La tour freine la cible qui vient de dépasser un autre ennemi et la maintient un instant dans le groupe.", "req": ["ARM_05", "GEN_02"], "towers": ["givre", "luciole", "comete"], "gold": 1, "example": "Une Comète vise le dépassement pour toucher le rapide et le lent ensemble.", "limit": "Un seul freinage par dépassement réel. Deux unités déjà côte à côte ne suffisent pas."},
	"M070": {"name": "Élastique", "family": "Mouvement et poursuite", "effect": "L’ennemi marqué qui prend trop d’avance sur son groupe se retrouve brièvement ralenti.", "req": ["GEN_01"], "towers": ["givre", "luciole", "acide", "comete"], "gold": 1, "example": "Une Luciole entretient le regroupement avant une explosion de Comète.", "limit": "Un solitaire ne déclenche rien. Garder des ennemis ensemble peut aussi les maintenir près de Boréole."},
	"M071": {"name": "Butée", "family": "Mouvement et poursuite", "effect": "Un impact en bout de ligne droite repousse légèrement la première cible vers le portail.", "req": ["ARM_02", "ENE_03", "GEN_07"], "towers": ["canon", "comete", "railgun", "givre"], "gold": 1, "example": "Un Canon lourd protège la dernière ligne. Givre offre un répit supplémentaire au socle suivant.", "limit": "Immunité temporaire après la poussée. Les boss et les ennemis en fuite sont freinés à la place."},
	"M072": {"name": "Course piégée", "family": "Mouvement et poursuite", "effect": "La cible touchée accumule des dégâts selon la distance parcourue pendant la marque.", "req": ["CHI_07", "GEN_02"], "towers": ["luciole", "sniper", "comete", "acide"], "gold": 1, "example": "Un Sniper marque une Méduse avant un long tronçon découvert. Luciole peut l’appliquer au retour d’un voleur.", "limit": "Distance plafonnée. Le recul et les téléportations ne comptent pas. Geler la cible réduit ce gain."},
	"M073": {"name": "Frein à retardement", "family": "Mouvement et poursuite", "effect": "Le ralentissement se déclenche seulement lorsque l’ennemi entre dans la portée d’une autre tour.", "req": ["ENE_04", "CHI_04"], "towers": ["givre", "acide", "luciole"], "gold": 1, "example": "Givre peut être placé avant le Canon lourd sans gaspiller le ralentissement entre les deux défenses.", "limit": "La marque expire si aucun autre secteur ne suit. Les zones de l’Artillerie globale ne comptent pas."},
	"M074": {"name": "Comité d’accueil", "family": "Mouvement et poursuite", "effect": "Après avoir touché un transporteur, la tour réserve un tir pour les passagers dès que la coque se brise.", "req": ["ARM_05", "CHI_07", "GEN_06"], "towers": ["comete", "acide", "givre", "canon"], "gold": 1, "example": "Avec Givre, les voleurs qui débarquent sont immédiatement ciblés. Comète vise le centre de la nouvelle troupe.", "limit": "Le tir fatal n’atteint pas les passagers. Ce tir de réponse exige que la tour soit chargée et que le lieu reste à portée."},
	"M075": {"name": "Brise-glace", "family": "Combinaisons de tours", "effect": "Le tir consomme le gel de la cible et projette des éclats sur les voisins.", "req": ["CHI_02", "CHI_04", "ARM_02"], "towers": ["canon", "sniper", "railgun", "comete"], "gold": 1, "example": "Givre rassemble les Pom. Un obus les blesse ensemble. Équiper le Railgun permet de choisir une file entière.", "limit": "Le joueur sacrifie le gel restant. Un seul éclatement par victime gelée, sans chaîne automatique."},
	"M076": {"name": "Réaction acide", "family": "Combinaisons de tours", "effect": "Un impact direct dans une flaque la consomme et blesse immédiatement tous ses occupants.", "req": ["ARM_03", "CHI_03", "CHI_08"], "towers": ["comete", "canon", "artillerie", "railgun"], "gold": 1, "example": "Une Comète fait réagir la flaque quand les Pom sont regroupés. L’Artillerie offre une variante plus imprévisible.", "limit": "Le chemin redevient libre pour la suite. Une seule flaque consommée par attaque."},
	"M077": {"name": "Détonateur", "family": "Combinaisons de tours", "effect": "Le tir arme une charge sur la cible. Une tour d’un autre type doit la toucher pour provoquer l’explosion.", "req": ["CHI_01", "ARM_03", "ENE_04"], "towers": ["luciole", "sniper", "canon", "railgun"], "gold": 1, "example": "Une Luciole amorce rapidement et Comète déclenche. Un Sniper peut préparer une cible très en amont.", "limit": "Une charge par cible. Les copies d’une même tour ne peuvent pas tout faire seules."},
	"M078": {"name": "Spectre complet", "family": "Combinaisons de tours", "effect": "La puissance du tir dépend de la diversité des malus qui affectent la cible au moment de l’impact.", "req": ["CHI_05", "CHI_07"], "towers": ["luciole", "canon", "sniper", "railgun", "comete"], "gold": 1, "example": "Un Canon lourd placé après Givre et l’Inhibitrice profite du cumul de deux effets de nature différente.", "limit": "Un même malus ne compte qu’une fois et le nombre de familles prises en compte est plafonné."},
	"M079": {"name": "Balise de tir", "family": "Combinaisons de tours", "effect": "Les impacts marquent une portion de chemin. L’Artillerie bombarde plus souvent les tronçons actifs marqués.", "req": ["ARM_02", "ARM_03", "CHI_01"], "towers": ["luciole", "givre", "iem", "inhibitrice", "sniper", "acide"], "gold": 1, "example": "Givre retient une file puis augmente les chances d’y faire tomber un obus. Une IEM peut désigner la zone du bouclier détruit.", "limit": "Le point de chute reste aléatoire. La balise perd tout intérêt sans Artillerie."},
	"M080": {"name": "Hors saison", "family": "Combinaisons de tours", "effect": "Un ennemi pris dans le gel garde plus longtemps les autres effets temporaires de la tour équipée.", "req": ["CHI_04", "CHI_07", "GEN_05"], "towers": ["acide", "inhibitrice", "iem"], "gold": 1, "example": "Une nappe d’acide sous Givre persiste un peu plus longtemps. Une Inhibitrice prolonge sa fenêtre de blocage.", "limit": "Une seule prolongation par effet. Aucune extension du gel lui-même."},
	"M081": {"name": "Tir de réglage", "family": "Combinaisons de tours", "effect": "Après un tir dans le vide, le prochain impact couvre deux points voisins au lieu d’un.", "req": ["ARM_08", "CHI_01"], "towers": ["artillerie", "comete", "acide"], "gold": 1, "example": "L’Artillerie reste aléatoire mais couvre mieux un chemin peu chargé. Une Comète qui a raté un Filou élargit son prochain tir.", "limit": "La puissance se répartit entre les deux impacts. Une flaque compte comme un échec uniquement si elle expire sans avoir touché de cible."},
	"M082": {"name": "Tir combiné", "family": "Combinaisons de tours", "effect": "Après une frappe lourde, la tour équipée peut placer une réplique rapide sur la même cible.", "req": ["ENE_04", "ARM_02"], "towers": ["luciole", "sniper", "railgun"], "gold": 1, "example": "Le Canon ouvre le feu, la Luciole répond immédiatement. Le Railgun peut transformer la réponse en tir de ligne réduit.", "limit": "La réplique consomme une part de la prochaine recharge et ne peut pas déclencher de nouvelle réplique."},
	"M083": {"name": "Point de fusion", "family": "Combinaisons de tours", "effect": "L’impact condense les dégâts périodiques restants sur la cible en une frappe immédiate et met fin à ces effets.", "req": ["CHI_06", "GEN_05"], "towers": ["canon", "sniper", "luciole", "railgun"], "gold": 1, "example": "Le Sniper inflige immédiatement la corrosion qui allait se perdre à la sortie du chemin.", "limit": "La future durée est consommée. Les dégâts de sol qui n’ont pas encore été subis ne sont pas inclus."},
	"M084": {"name": "Héritage", "family": "Combinaisons de tours", "effect": "Une cible qui se divise ou libère ses passagers leur transmet le gel ou la corrosion pour la durée restante.", "req": ["CHI_02", "CHI_03", "GEN_06"], "towers": ["givre", "acide"], "gold": 1, "example": "Givre touche le Transporteur juste avant sa destruction. Les Filous émergent déjà freinés. Le Lance-acide laisse sur les passagers une corrosion brève calculée sur la durée restante de la flaque.", "limit": "Le coup mortel ne frappe jamais les passagers. Seuls les effets encore actifs et utiles sont transmis, sans renouvellement."},
	"M085": {"name": "Tour de rôle", "family": "Soutien et neutralisation", "effect": "La tour vise en priorité des ennemis qui ne portent pas encore son effet.", "req": ["CHI_05", "CHI_02", "GEN_09"], "towers": ["givre", "iem", "inhibitrice", "acide"], "gold": 1, "example": "L’Inhibitrice répartit ses marques avant un soin collectif. Givre répartit les arrêts au sein d’une file.", "limit": "Un malus important peut expirer. La tour conserve sa priorité normale si toutes les cibles utiles sont marquées."},
	"M087": {"name": "Contrecoup", "family": "Soutien et neutralisation", "effect": "Neutraliser réellement une capacité produit une impulsion du même effet sur les voisins.", "req": ["ENE_02", "GEN_08"], "towers": ["iem", "inhibitrice"], "gold": 1, "example": "L’IEM coupe la bulle d’un porteur et atteint Perline à ses côtés. L’Inhibitrice bloque une poussée de soin et étend l’interdiction.", "limit": "Une vraie neutralisation est nécessaire. L’onde ne peut pas en lancer une autre."},
	"M088": {"name": "Veille active", "family": "Soutien et neutralisation", "effect": "La tour conserve son tir jusqu’au moment où son effet peut interrompre une capacité ou une accélération.", "req": ["ENE_04", "ENE_02", "GEN_09"], "towers": ["iem", "inhibitrice", "givre"], "gold": 1, "example": "L’IEM garde sa décharge pour la disparition de Frisson. L’Inhibitrice vise la cible d’un soin imminent. Givre attend une charge.", "limit": "Le joueur renonce aux applications préventives. Il faut un signal de préparation ou un début d’effet détectable."},
	"M089": {"name": "Récupération", "family": "Soutien et neutralisation", "effect": "Quand une cible meurt prématurément, une part du temps d’effet inutilisé alimente la prochaine recharge de la tour.", "req": ["ENE_05"], "towers": ["givre", "iem", "inhibitrice"], "gold": 1, "example": "Givre récupère plus vite si un allié achève une cible gelée. L’IEM peut aussi en profiter quand un porteur neutralisé disparaît.", "limit": "Seulement pour les effets temporaires. Une perle définitivement détruite n’offre aucun temps à récupérer."},
	"M090": {"name": "Fenêtre de tir", "family": "Soutien et neutralisation", "effect": "Une neutralisation réussie rend la cible vulnérable au prochain impact direct d’une autre tour.", "req": ["ENE_02", "ARM_05", "GEN_10"], "towers": ["iem", "inhibitrice", "givre"], "gold": 1, "example": "Un Sniper tire après l’IEM sur Frisson. Une Luciole peut consommer la fenêtre avant le Canon, selon le placement.", "limit": "Un seul allié en profite, pas de cumul. Le gel doit réellement arrêter la cible."},
	"M091": {"name": "Fausse sortie", "family": "Soutien et neutralisation", "effect": "Si la cible recommence à utiliser son pouvoir juste après la fin du blocage, un dernier écho prolonge brièvement ce même blocage.", "req": ["ENE_02", "GEN_10"], "towers": ["iem", "inhibitrice"], "gold": 1, "example": "L’IEM rattrape une bulle réactivée trop tôt. L’Inhibitrice intercepte une nouvelle tentative de soin.", "limit": "Un seul écho possible par cible pendant la rencontre. Aucun délai d’action du boss n’est réinitialisé."},
	"M092": {"name": "Pont conducteur", "family": "Soutien et neutralisation", "effect": "La décharge remonte un bouclier jusqu’à son porteur ou suit un soin de groupe jusqu’à un autre bénéficiaire, même hors de portée.", "req": ["ENE_02", "ENE_04", "GEN_08"], "towers": ["iem", "inhibitrice"], "gold": 1, "example": "L’IEM touche un Glissou et remonte sa bulle jusqu’à Floé. L’Inhibitrice prend aussi pour cible un autre bénéficiaire du même soin.", "limit": "Le lien doit être actif. Une seule propagation. L’IEM coupe le champ à sa source et ne neutralise pas les autres capacités."},
	"M093": {"name": "Onde résiduelle", "family": "Soutien et neutralisation", "effect": "Quand son effet expire naturellement, la tour laisse une pulsation qui ralentit brièvement la cible.", "req": ["CHI_02", "CHI_04", "GEN_10"], "towers": ["iem", "inhibitrice", "givre"], "gold": 1, "example": "Un ennemi dont le bouclier revient marche encore lentement. Une cible dégelée reprend sa course progressivement.", "limit": "N’empêche pas la réactivation du pouvoir. Aucun ralentissement en boucle."},
	"M094": {"name": "Aimant à éclats", "family": "Soutien et neutralisation", "effect": "Quand la tour empêche un pouvoir, elle récupère une charge. À la prochaine attaque, elle libère ses charges en petites frappes sur les voisins.", "req": ["ENE_03", "ENE_05"], "towers": ["iem", "inhibitrice"], "gold": 1, "example": "Des soins empêchés chargent l’Inhibitrice. La prochaine décharge de soutien peut finir des Pom qui escortent le porteur.", "limit": "Une seule charge par neutralisation, même si plusieurs perles sautent. La réserve est limitée et se vide entre les vagues."},
	"M100": {"name": "Poste isolé", "family": "Construction", "effect": "Une tour sans autre construction sur les socles voisins obtient une attaque secondaire réduite vers la cible la plus avancée.", "req": ["ARM_07"], "towers": ["luciole", "canon", "comete", "railgun", "givre"], "gold": 1, "example": "Une Luciole isolée garde un second secteur sous surveillance. Construire juste à côté lui fait perdre cet avantage.", "limit": "Le bonus cesse dès qu’un voisin s’installe. Deux cibles distinctes sont nécessaires."},
	"M101": {"name": "Tour unique", "family": "Construction", "effect": "Si ce modèle n’existe qu’en un seul exemplaire, il maintient deux cibles en mémoire et alterne sans perdre de temps de visée.", "req": ["ARM_07", "ARM_05", "ARM_08"], "towers": ["sniper", "canon", "givre", "iem", "inhibitrice"], "gold": 1, "example": "Un Sniper unique peut suivre deux soutiens. L’IEM garde un œil sur un second porteur pendant qu’elle vise le premier.", "limit": "Un seul tir à la fois. Une deuxième construction du même modèle supprime cet avantage."},
	"M102": {"name": "Achats groupés", "family": "Construction", "effect": "Acheter un exemplaire de ce type réduit le coût de la première amélioration du suivant pendant la même vague.", "req": ["ARM_07", "ARM_06"], "towers": ["luciole", "givre", "comete", "acide", "canon", "sniper", "railgun", "artillerie", "iem", "inhibitrice"], "gold": 1, "example": "Pour un joueur riche, construire plusieurs Lucioles permet de répartir les améliorations sur les deux bras d’un virage.", "limit": "Réduction unique par achat et non cumulable. Une revente rembourse sur la dépense réelle et annule les réductions en attente."},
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
		"desc": "Perturbe ou empêche la régénération biologique des ennemis.",
		"req": ["CHI_02", "CHI_05"], "cat": "Affaiblissement", "icon": 9},
}

var learned := PackedStringArray()

func restore(saved: Variant = null) -> void:
	# Une sauvegarde ou un point de départ contient déjà le solde après achat.
	learned = PackedStringArray()
	if saved is PackedStringArray:
		for id in TECH:
			if id in saved and can_learn(id):
				learned.append(id)

func can_learn(id: String) -> bool:
	if owns(id):
		return false
	if id in GEN:
		return kills.get(GEN[id].mob_id, 0) >= GEN[id].kills
	if id in MODULES:
		return discovered(id) and missing(MODULES[id].req).is_empty()
	return id in TECH and missing(TECH[id].req).is_empty()

func learn(id: String, wallet: GoldWallet) -> bool:
	if not can_learn(id) or not wallet.spend(entry(id).gold):
		return false
	if id in GEN:
		studies.append(id)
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
	for tower in TOWERS:
		if id in TOWERS[tower].req:
			result.append(tower)
	return result

func completed() -> Array[String]:
	var result: Array[String] = []
	for tower in TOWERS:
		if missing_for(tower).is_empty():
			result.append(tower)
	return result

# Une entrée à zéro correspond à une espèce rencontrée pendant une vague.
var kills := {}
var studies := PackedStringArray()
var modules := PackedStringArray()

func observe(species: String, eliminated := false) -> void:
	for study in GEN.values():
		if study.mob_id == species:
			kills[species] = mini(study.kills, kills.get(species, 0) + int(eliminated))
			return

func restore_collection(counts: Variant, genetics: Variant, purchases: Variant) -> void:
	kills.clear()
	studies.clear()
	modules.clear()
	for id in GEN:
		var info: Dictionary = GEN[id]
		var count: Variant = counts.get(info.mob_id) if counts is Dictionary else null
		if count is int and count >= 0:
			kills[info.mob_id] = mini(count, info.kills)
			if genetics is PackedStringArray and id in genetics and count >= info.kills:
				studies.append(id)
	# Une réinitialisation technique ne supprime pas les achats de l’atelier.
	if purchases is PackedStringArray:
		for id in MODULES:
			if id in purchases:
				modules.append(id)

func discovered(id: String) -> bool:
	if id in GEN:
		return GEN[id].mob_id in kills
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
