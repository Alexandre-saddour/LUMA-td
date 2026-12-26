"""Contrôle les journaux Godot et actualise les données du rapport HTML autonome."""
import argparse
import base64
import gzip
import json
from math import ceil
from pathlib import Path
from statistics import mean, median

RACINE = Path(__file__).resolve().parents[2]
RAPPORT = RACINE / "EQUILIBRAGE_2026-12-24.html"
MARQUE = '<script id="mesures" type="application/octet-stream">'
PROFILS = "decouverte depensier prudent collection impatient mixte batisseur minimaliste tacticien specialiste".split()
TEMOINS = ["reference", "integral"]
ESSAIS = dict(zip(PROFILS + TEMOINS, [2, 2, 3, 3, 3, 3, 3, 2, 3, 3, 1, 1]))


def charger(chemin):
    return json.loads(chemin.read_text())


def campagne(dossier, profil, cartes):
    journal = dossier / (profil + ".jsonl")
    parties = [json.loads(ligne) for ligne in journal.read_text().splitlines()]
    numero, essai, or_entree = 1, 1, 0
    for m in parties:
        assert (m["n"], m["essai"], m["depart"]) == (numero, essai, or_entree), journal
        assert m["pose"] + m["rang"] - m["revente"] == m["defense"], journal
        assert sum(a[2] for a in m["panier"]) == m["achats"], journal
        vagues = m["vagues"]
        socles = set()
        for i, v in enumerate(vagues):
            assert v["titre"] == cartes[numero-1]["vagues"][i]["titre"], (journal, numero, i)
            assert v["gains"] == v["butin"] + v["prime"] + v["ville"] - v["vol"] + v["restitue"]
            if i:
                prec = vagues[i-1]
                assert prec["or"] + prec["gains"] - v["or"] == v["depense"] - prec["depense"]
                assert prec["reste"] == v["vie"]
            for j, t in v["tours"].items():
                assert len(t[4]) <= 2 and len(t[4]) == len(set(t[4]))
                socles.add(int(j))
        # Un socle envisagé et jamais construit n'est pas une erreur commise.
        m["erreurs"] = [e for e in m["erreurs"] if e[0] != "socle" or e[1] in socles]
        assert m["defense"] == vagues[-1]["depense"]
        # Le pilote optimisé peut compléter sa collection après la dernière
        # victoire. Ces achats ne financent aucun tir de la campagne.
        apres_victoire = 0
        if profil in TEMOINS and numero == 30 and m["vie"]:
            apres_victoire = vagues[-1]["or"] + vagues[-1]["gains"] - m["fin"]
            assert 0 <= apres_victoire <= m["achats"]
            assert any(sum(p[2] for p in m["panier"][i:]) == apres_victoire
                       for i in range(len(m["panier"]) + 1))
            m["apresVictoire"] = apres_victoire
        assert m["depart"] - m["achats"] + apres_victoire - vagues[0]["depense"] == vagues[0]["or"]
        if m["vie"]:
            assert len(vagues) == len(cartes[numero-1]["vagues"])
            assert m["gains"] == sum(v["gains"] for v in vagues)
            assert m["ville"] == sum(v["ville"] for v in vagues)
            or_entree += m["gains"] - m["defense"] - m["achats"]
            numero, essai = numero + 1, 1
        else:
            essai += 1
        assert m["fin"] == or_entree, (journal, numero)
    assert numero == 31 or essai == ESSAIS[profil] + 1, ("Journal incomplet", journal, numero, essai)
    print(f'{dossier.name} {profil:12} {numero-1:2} victoires, {len(parties)-numero+1:2} défaites, {or_entree:5} or')
    return parties


def serie(dossier, profils):
    data = charger(dossier / "calendrier.json")
    assert len(data["cartes"]) == 30 and sum(len(m["vagues"]) for m in data["cartes"]) == 330
    data["parties"] = {p: campagne(dossier, p, data["cartes"]) for p in profils}
    return data


def classement(banc, cas):
    """Les rangs sont relatifs aux autres éléments de la même catégorie."""
    tours, modules = [], []
    for modele in banc[0]["tours"]:
        mesures = [c["tours"][modele][3] for c in banc]
        gains = [1000 * (z["score"] - c["vide"]["score"]) / z["cout"] for z, c in zip(mesures, banc)]
        tours.append(dict(id=modele, rendement=mean(gains), meilleur=gains.index(max(gains)),
                          coeurs=sum(c["vide"]["pertes"] - z["pertes"] for c, z in zip(banc, mesures)),
                          prix=mesures[0]["cout"], paire=mesures[0]["modules"]))
    catalogue = cas[0]["catalogue"]
    for piece, fiche in catalogue.items():
        if piece == "M102":
            continue
        essais = []
        for i, serie in enumerate(cas):
            tests = serie["essais"][piece]
            assert set(tests) == set(fiche["towers"])
            for modele, (sans, avec, _) in tests.items():
                assert 0 <= sans[0] <= 100 and 0 <= avec[0] <= 100 and sans[2] and avec[2]
                essais.append((avec[0] - sans[0], sans[1] - avec[1], i, modele))
        gain = mean(e[0] for e in essais)
        prix = fiche["gold"]
        meilleur, _, indice, modele = max(essais)
        modules.append(dict(id=piece, gain=gain, rendement=1000 * gain / prix if prix else None,
                            prix=prix, coeurs=sum(e[1] for e in essais), pic=meilleur, modele=modele,
                            meilleur=indice, n=len(essais), positifs=sum(e[0] > 0 for e in essais)))
    for elements, seuils in [(tours, [1.25, 1.05, .85, .60]), (modules, [2, 1.25, .85, .5])]:
        milieu = median(m["rendement"] for m in elements if m["rendement"] is not None)
        assert milieu > 0
        for m in elements:
            # Comparer les gains bruts des modules gratuits, sans diviser par zéro.
            rapport = m["rendement"] / milieu if m["rendement"] is not None else m["gain"] / median(
                z["gain"] for z in elements)
            m["ratio"] = rapport
            m["tier"] = "SABCD"[sum(rapport < s for s in seuils)]
    remises = cas[0]["remises"]
    assert set(remises) == set(catalogue["M102"]["towers"])
    assert remises["luciole"] == [[95, 67], [140, 98], [200, 140], [270, 189]]
    for rangs in remises.values():
        assert len(rangs) == 4 and all(b == ceil(a * 7 / 10) for a, b in rangs)
    prix = catalogue["M102"]["gold"]
    # Une tour éligible améliorée avant expiration de la remise, du R2 au rang visé.
    economies = [mean(sum(a - b for a, b in rangs[:i]) for rangs in remises.values()) for i in range(1, 5)]
    amorti = ceil(prix / economies[-1])
    modules.append(dict(id="M102", prix=prix, economies=economies, amorti=amorti, tier="SABCD"[sum(
        amorti > s for s in (4, 8, 12, 16))]))
    for elements in [tours, modules]:
        elements.sort(key=lambda t: ("SABCD".index(t["tier"]), -t.get("ratio", -1)))
    assert len(tours) == 9 and {m["id"] for m in modules} == set(catalogue)
    return dict(tours=tours, modules=modules)


def generer():
    options = argparse.ArgumentParser(description=__doc__)
    options.add_argument("--avant", type=Path, help="Journaux de la première passe, sinon utilise l’archive HTML")
    options.add_argument("--avant-ronde", type=Path, help="Contrôle de la finale de C6 avec la nouvelle Artillerie et l’ancien défilé")
    options.add_argument("--apres", type=Path, default=RACINE / "build/eval/passe2")
    options.add_argument("--sortie", type=Path, default=RAPPORT)
    args = options.parse_args()
    debut, reste = RAPPORT.read_text().split(MARQUE)
    ancien, fin = reste.split("</script>", 1)
    archive = json.loads(gzip.decompress(base64.b64decode(ancien)))
    origine = archive.get("origine", archive["avant"])
    avant = archive["avant"] if "origine" in archive else archive["apres"]
    if args.avant:
        avant = serie(args.avant, PROFILS + TEMOINS)
    apres = serie(args.apres, PROFILS + TEMOINS)
    reparations = charger(args.apres / "reparations.json")
    for profil, journal in apres["parties"].items():
        fin_biome = next((m for m in journal if m["n"] == 25 and m["vie"]), None)
        assert bool(fin_biome) == (profil in reparations)
        if fin_biome:
            etat = reparations[profil]
            assert (etat["depart"], etat["lieux"]) == (fin_biome["fin"], fin_biome["lieux"])
            assert etat["lieux"] + len(etat["achats"]) == etat["total"] <= 44
            if etat["total"] == 44:
                assert etat["depart"] - etat["cout"] == etat["reste"] >= 0
    total_modules = sum(key.startswith("M") and key[1:].isdigit() for key in apres["catalogue"])
    for id_temoin in TEMOINS:
        journal = apres["parties"][id_temoin]
        dernier = journal[-1]
        assert len(journal) == 30 and all(m["vie"] for m in journal)
        assert [dernier[k] for k in ("lieux", "tech", "etudes", "modules")] == [44, 21, 10, total_modules]
        assert sum(sum(p.values()) for p in dernier["usine"].values()) == 90
        if id_temoin == "integral":
            assert len({t[0] for m in journal for v in m["vagues"] for t in v["tours"].values() if t[5]}) == 9
        else:
            acquis = {id for m in journal for famille, id, _ in m["panier"] if famille == "skin"}
            restant = sum(prix for id, prix in apres.get("skins", {}).items() if id not in acquis)
            assert dernier["fin"] >= (restant if "skins" in apres else 8220)
    banc = [charger(p) for p in sorted(args.apres.glob("arsenal-*.json"))]
    assert len(banc) == 10 and all(len(c["tours"]) == 9 for c in banc)
    places = [charger(p) for p in sorted(args.apres.glob("position-*.json"))]
    assert len(places) == 7 and len({p["defense"] for p in places}) == 1
    situation = next(m for m in apres["parties"]["specialiste"] if m["n"] == 30 and m["essai"] == 2)
    assert places[0]["socle"] == 7 and places[0]["victoire"] == bool(situation["vie"])
    assert places[0]["pertes"] == 12 - situation["vie"] and places[0]["defense"] == situation["defense"]
    assert places[0]["solde"] == situation["fin"]
    contres = charger(args.apres / "contres.json")
    assert len(contres) == 14
    cas = [charger(args.apres / f"modules-{i}.json") for i in range(8)]
    tiers = classement(banc, cas)
    artillerie = [charger(p) for p in sorted(args.apres.glob("artillerie-*.json"))]
    assert len(artillerie) == len(banc)
    options = [e["option"] for e in artillerie[0]["essais"]]
    rang = apres["modeles"]["artillerie"][-1]
    assert options[0] == [rang[1], rang[7], rang[2], rang[3]] and rang[3] is None and rang[6] is None
    for cas_art, reference in zip(artillerie, banc):
        assert all(cas_art[k] == reference[k] for k in ("n", "v", "vide"))
        assert [e["option"] for e in cas_art["essais"]] == options
        assert cas_art["essais"][0]["crusher"] == reference["tours"]["artillerie"][3]
    duos = [e for p in sorted(args.apres.glob("duos-*.json")) for e in charger(p)]
    modeles = ("luciole", "comete")
    assert len(duos) == 612 and {tuple(e[:4]) for e in duos} == {
        (i, j, a, b) for i in range(1, 19) for j in range(i+1, 19) for a in modeles for b in modeles}
    autres = charger(args.apres / "autres.json")
    matrice = [e for e in duos if e[:2] == [7, 11]] + autres
    assert len(autres) == 77 and {tuple(e[2:4]) for e in matrice} == {
        (a, b) for a in apres["modeles"] for b in apres["modeles"]}
    salves = [e for p in sorted(args.apres.glob("salves-*.json")) for e in charger(p)]
    assert len(salves) == 153 and {tuple(e[:4]) for e in salves} == {
        (i, j, "luciole", "luciole") for i in range(1, 19) for j in range(i+1, 19)}
    tapis = charger(args.apres / "tapis.json")
    modeles = [*apres["modeles"], "carpet"]
    assert len(tapis) == 19 and {tuple(e[:4]) for e in tapis} == {
        (7, 11, a, b) for a in modeles for b in modeles if "carpet" in (a, b)}
    givre = [e for p in sorted(args.apres.glob("givre-*.json")) for e in charger(p)]
    assert len(givre) == 304 and {tuple(e[:4]) for e in givre} == {
        (i, j, a, b) for i in range(1, 19) for j in range(i+1, 19) if (i, j) != (7, 11)
        for a, b in (("carpet", "givre"), ("givre", "carpet"))}
    lucioles = [e for p in sorted(args.apres.glob("lucioles-*.json")) for e in charger(p)]
    virages = [1, 3, 5, 7, 11, 15, 17]
    assert len(lucioles) == 63 and {tuple(e[:4]) for e in lucioles} == {
        (i, j, a, b) for i in virages for j in virages if j > i
        for a, b in (("M013", "M004"), ("M013", "M020"), ("M004", "M020"))}
    defenses = duos + autres + salves + tapis + givre + lucioles
    print(f"{len(defenses)} duos, {sum(e[-1]<12 for e in defenses)} survies sur la finale de C6")
    # Conserver le témoin avec les mêmes dégâts et modules pour isoler l'effet du défilé.
    avant_ronde = archive.get("avantRonde")
    if args.avant_ronde:
        calendrier = charger(args.avant_ronde / "calendrier.json")
        essais = [e for p in sorted(args.avant_ronde.glob("givre-*.json")) for e in charger(p)]
        essais.extend(e for e in charger(args.avant_ronde / "tapis.json") if "givre" in e)
        assert calendrier["modeles"] == apres["modeles"]
        avant_ronde = {"finale": calendrier["cartes"][5]["vagues"][-1], "essais": essais}
    if avant_ronde:
        assert len(avant_ronde["essais"]) == 306 and {tuple(e[:4]) for e in avant_ronde["essais"]} == {
            tuple(e[:4]) for e in givre + tapis if "givre" in e}
    data = {"origine": origine, "avant": avant, "apres": apres, "banc": banc, "contres": contres,
            "positions": places, "premiersSocles": archive.get("premiersSocles", archive["positions"]), "modules": cas, "tiers": tiers, "duos": duos,
            "ancien14": charger(args.apres / "ancien14.json"), "autres": autres, "reparations": reparations,
            "premierBanc": archive.get("premierBanc", archive["banc"]),
            "avantRenforts": archive.get("avantRenforts", archive["tiers"]),
            "avantNeuf": archive.get("avantNeuf", archive["tiers"]),
            "avantRonde": avant_ronde,
            "precedent": archive.get("precedent", archive["apres"]),
            "apres35": archive.get("apres35", archive["tiers"]),
            "premiersEssaisArtillerie": archive.get("premiersEssaisArtillerie", archive["artillerie"]),
            "artillerie": artillerie, "salves": salves, "tapis": tapis, "givre": givre,
            "lucioles": lucioles}
    brut = json.dumps(data, ensure_ascii=False, allow_nan=False, separators=(",", ":")).encode()
    chaine = base64.b64encode(gzip.compress(brut, mtime=0)).decode()
    args.sortie.write_text(debut + MARQUE + chaine + "</script>" + fin)


if __name__ == "__main__":
    generer()
