"""Contrôle les journaux Godot et actualise les données du rapport HTML autonome."""
import argparse
import base64
import gzip
import json
from datetime import date
from math import ceil
from pathlib import Path
from statistics import mean, median

MODELE = Path(__file__).with_suffix(".html")
MARQUE = '<script id="mesures" type="application/octet-stream">'
PROFILS = "decouverte depensier prudent collection impatient mixte batisseur minimaliste tacticien specialiste".split()
TEMOINS = ["reference", "integral"]



def charger(chemin):
    return json.loads(chemin.read_text())


def campagne(dossier, profil, cartes, essais):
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
            assert v["or"] >= 0 and v["titre"] == cartes[numero-1]["vagues"][i]["titre"], (journal, numero, i)
            assert v["gains"] == v["butin"] + v["prime"] + v["ville"] - v["vol"] + v["restitue"]
            if i:
                prec = vagues[i-1]
                assert 0 <= v.get("investi", 0) <= m["achats"]
                assert prec["or"] + prec["gains"] - v["or"] == v["depense"] - prec["depense"] + v.get("investi", 0)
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
        if numero == len(cartes) and m["vie"]:
            apres_victoire = vagues[-1]["or"] + vagues[-1]["gains"] - m["fin"]
            assert 0 <= apres_victoire <= m["achats"]
            assert any(sum(p[2] for p in m["panier"][i:]) == apres_victoire
                       for i in range(len(m["panier"]) + 1))
            m["apresVictoire"] = apres_victoire
        entre_vagues = sum(v.get("investi", 0) for v in vagues[1:])
        assert entre_vagues + apres_victoire <= m["achats"]
        assert m["depart"] - m["achats"] + apres_victoire + entre_vagues - vagues[0]["depense"] == vagues[0]["or"]
        if m["vie"]:
            assert len(vagues) == len(cartes[numero-1]["vagues"])
            assert m["gains"] == sum(v["gains"] for v in vagues)
            assert m["ville"] == sum(v["ville"] for v in vagues)
            or_entree += m["gains"] - m["defense"] - m["achats"]
            numero, essai = numero + 1, 1
        else:
            essai += 1
        assert m["fin"] == or_entree, (journal, numero)
    assert numero > len(cartes) or essai == essais + 1, ("Journal incomplet", journal, numero, essai)
    print(f'{dossier.name} {profil:12} {numero-1:2} victoires, {len(parties)-numero+1:2} défaites, {or_entree:5} or')
    return parties


def serie(dossier, profils):
    data = charger(dossier / "calendrier.json")
    cartes = data["cartes"]
    assert cartes and all(c["n"] == i and c["vagues"] for i, c in enumerate(cartes, 1))
    for c in cartes:
        for v in c["vagues"]:
            if "origines" in v:
                assert sum(v["origines"].values()) == v["nombre"]
                assert v["invites"] == v["nombre"] - v["origines"].get(c["biome"], 0)
    assert set(profils) == data["profils"].keys()
    data["parties"] = {p: campagne(dossier, p, cartes, data["profils"][p][-1]) for p in profils}
    for variante, base in data.get("variantes", {}).items():
        if (dossier / (variante + ".jsonl")).exists():
            data["parties"][variante] = campagne(dossier, variante, cartes, data["profils"][base][-1])
    return data


def marges(dossier):
    """Les trois contre-essais indépendants utilisent le même journal de pose."""
    resultat = {}
    for mode in ("temoin", "retrait", "reduction"):
        journal = [json.loads(s) for p in dossier.glob(f"{mode}-*.jsonl") for s in p.read_text().splitlines()]
        if not journal:
            continue
        journal.sort(key=lambda x: x["n"])
        assert [x["n"] for x in journal] == list(range(6, 30)), (dossier, mode)
        for m in journal:
            assert m["vague"] == len(m["vagues"]) and m["vie"] == m["vagues"][-1]["reste"]
            assert bool(m["retrait"]) == (mode == "retrait")
            assert all(v["pic"] >= v["especes"] and v["exposition"] >= 0 for v in m["vagues"])
        resultat[mode] = journal
    return resultat


def classement(banc, cas):
    """Les rangs sont relatifs aux autres éléments de la même catégorie."""
    tours, modules = [], []
    for modele in banc[0]["tours"]:
        mesures = [c["tours"][modele][3] for c in banc]
        gains = [1000 * (z["score"] - c["vide"]["score"]) / z["cout"] for z, c in zip(mesures, banc)]
        tours.append(dict(id=modele, gain=mean(z["score"] - c["vide"]["score"] for z, c in zip(mesures, banc)),
                          rendement=mean(gains), meilleur=gains.index(max(gains)),
                          coeurs=sum(c["vide"]["pertes"] - z["pertes"] for c, z in zip(banc, mesures)),
                          prix=mesures[0]["cout"], paire=mesures[0]["modules"]))
    catalogue = cas[0]["catalogue"]
    for piece, fiche in catalogue.items():
        if piece == "M102":
            continue
        essais = []
        signaux = cibles = 0
        for i, serie in enumerate(cas):
            tests = serie["essais"][piece]
            assert set(tests) == set(fiche["towers"])
            for modele, (sans, avec, _) in tests.items():
                assert 0 <= sans[0] <= 100 and 0 <= avec[0] <= 100 and sans[2] and avec[2]
                signaux += avec[3]
                cibles += avec[4]
                essais.append((avec[0] - sans[0], sans[1] - avec[1], i, modele))
        gain = mean(e[0] for e in essais)
        prix = fiche["gold"]
        meilleur, _, indice, modele = max(essais)
        modules.append(dict(id=piece, signaux=signaux, cibles=cibles, gain=gain, rendement=1000 * gain / prix if prix else None,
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
    for rangs in remises.values():
        assert len(rangs) == len(remises["luciole"]) and all(0 < b < a for a, b in rangs)
    prix = catalogue["M102"]["gold"]
    # Une tour éligible améliorée avant expiration de la remise, du R2 au rang visé.
    economies = [mean(sum(a - b for a, b in rangs[:i]) for rangs in remises.values()) for i in range(1, len(remises["luciole"]) + 1)]
    amorti = ceil(prix / economies[-1])
    modules.append(dict(id="M102", prix=prix, economies=economies, amorti=amorti, tier="SABCD"[sum(
        amorti > s for s in (4, 8, 12, 16))]))
    for elements in [tours, modules]:
        elements.sort(key=lambda t: ("SABCD".index(t["tier"]), -t.get("ratio", -1)))
    assert {m["id"] for m in modules} == set(catalogue)
    return dict(tours=tours, modules=modules)


def archive(chemin):
    bloc = chemin.read_text().split(MARQUE, 1)[1].split("</script>", 1)[0]
    return json.loads(gzip.decompress(base64.b64decode(bloc)))


def lecture(dossier):
    data = serie(dossier, PROFILS + TEMOINS)
    if essais := marges(dossier):
        data["marges"] = essais
    for fichier in sorted(dossier.glob("decisions-*.json")):
        profil = fichier.stem.removeprefix("decisions-")
        dernier = data["parties"][profil][-1]
        cas = charger(fichier)
        temoin = cas["temoin"]
        assert not dernier["vie"] and not temoin["vie"]
        assert temoin["vague"] == len(dernier["vagues"]) and temoin["defense"] == dernier["defense"]
        assert temoin["degats"] == sum(v["degats"] for v in dernier["vagues"])
        assert temoin["tirs"] == sum(t[5] for v in dernier["vagues"] for t in v["tours"].values())
        assert temoin["fuites"] == sum(sum(v["fuites"].values()) for v in dernier["vagues"])
        for m in cas.values():
            assert 1 <= m["vague"] <= len(data["cartes"][dernier["n"]-1]["vagues"])
            assert 0 <= m.get("achats", dernier["achats"]) <= dernier["depart"]
        data.setdefault("decisions", {})[profil] = cas
    reparations = charger(dossier / "reparations.json")
    for p, journal in data["parties"].items():
        victoires = [m for m in journal if m["vie"]]
        assert len(victoires) == len(reparations[p])
        for etat, m in zip(reparations[p], victoires):
            assert (etat["depart"], etat["lieux"]) == (m["fin"], m["lieux"])
            assert etat["lieux"] + len(etat["achats"]) == etat["total"] <= data["lieux"]
            if etat["total"] == data["lieux"]:
                assert etat["depart"] - etat["cout"] == etat["reste"] >= 0
    data["reparations"] = reparations
    banc = [charger(p) for p in sorted(dossier.glob("arsenal-*.json"))]
    cas = [charger(p) for p in sorted(dossier.glob("modules-*.json"))]
    assert len(banc) == 10 and all(c["tours"].keys() == data["modeles"].keys() for c in banc)
    assert len(cas) == 8 and all(c["combats"] for c in cas)
    assert {k for k in data["catalogue"] if k.startswith("M") and k[1:].isdigit()} == cas[0]["catalogue"].keys()
    data.update(banc=banc, modules=cas, tiers=classement(banc, cas), contres=charger(dossier / "contres.json"))
    data["clairiere"] = [charger(p) for p in sorted(dossier.glob("clairiere-*.json"))]
    duos = data["clairiere"]
    assert len(duos) == len({tuple(d["socles"]) for d in duos}) == 21
    data["bombardement"] = [charger(p) for p in sorted(dossier.glob("bombardement-*.json"))]
    if data["bombardement"]:
        assert len(data["bombardement"]) == 8
    for d in duos + data["bombardement"]:
        if "achats" in d:
            assert d["or"] + sum(x[2] for x in d["achats"]) == d["entree"][-1]
        assert d["entree"] == [m["fin"] for m in data["parties"]["reference"][:5]]
        assert d["victoire"] == (d["vies"][-1] > 0)
        if d["victoire"]:
            assert len(d["vies"]) == len(data["cartes"][5]["vagues"])
    return data


def generer():
    options = argparse.ArgumentParser(description=__doc__)
    options.add_argument("--avant", type=Path, help="Dossier de mesures ou rapport de référence")
    options.add_argument("--initial", action="store_true", help="Reprendre la série initiale du rapport de référence")
    options.add_argument("--apres", type=Path, required=True)
    options.add_argument("--historique", type=Path, help="Classement archivé pour comparaison")
    options.add_argument("--sortie", type=Path)
    options.add_argument("--date", default=date.today().isoformat())
    options.add_argument("--revision", default="")
    args = options.parse_args()
    apres = lecture(args.apres)
    donnees = dict(date=args.date, revision=args.revision, profils=PROFILS, temoins=TEMOINS, apres=apres)
    if args.avant:
        avant = (lecture(args.avant) if args.avant.is_dir()
                 else archive(args.avant)["avant" if args.initial else "apres"])
        assert avant["profils"] == apres["profils"], "Les décisions des profils ont changé"
        donnees["avant"] = avant
    if args.historique:
        ancien = archive(args.historique)
        donnees["historique"] = dict(nom=args.historique.stem, tiers=ancien.get("tiers") or ancien["apres"]["tiers"])
    brut = json.dumps(donnees, ensure_ascii=False, allow_nan=False, separators=(",", ":")).encode()
    chaine = base64.b64encode(gzip.compress(brut, mtime=0)).decode()
    sortie = args.sortie or args.apres / "rapport.html"
    modele = MODELE.read_text()
    assert modele.count(MARQUE) == 1
    sortie.write_text(modele.replace(MARQUE, MARQUE + chaine))
    print(sortie)


if __name__ == "__main__":
    generer()
