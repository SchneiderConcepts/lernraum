"""Audit published learning materials. Generate blank forms for independent review."""
import argparse
import csv
import hashlib
import json
from pathlib import Path

ASSETS = Path(__file__).resolve().parents[1] / "assets"
CLOSED = {"number", "choice", "order"}


def load(name, root=ASSETS):
    return json.loads((root / (name + ".json")).read_text(encoding="utf-8"))


def require(condition, label):
    if not condition:
        raise ValueError(label)


def inventory(root=ASSETS):
    bridges = load("paths/bridges", root)
    goals, paths, additions = {}, {}, {}
    for subject, prefix in (("math", "M"), ("german", "D")):
        entries = load("curriculum/" + subject, root)
        practice = load("practice/" + subject, root)
        routes = load("paths/" + subject, root)
        expected = {f"{prefix}{grade}.{i:02}" for grade in range(1, 5) for i in range(1, 11)}
        require(len(entries) == len(expected) and
                {g["id"] for g in entries} == set(practice) == set(routes) == expected, subject)
        goals.update({g["id"]: g for g in entries})
        paths.update(routes)
        additions.update(practice)
    require(set(bridges) == set(goals), "bridge coverage")
    for topic, goal in goals.items():
        target, index = bridges[topic]["route"].split("/")
        require(target in paths and target[0] != topic[0] and
                0 <= int(index) < len(paths[target]["routes"]) and
                bridges[topic]["prompt"].strip(), "bridge " + topic)
        base = goal["tasks"]
        extra = additions[topic]
        require(len(extra) == 2, "practice " + topic)
        for t in extra:
            source = t["sourceTask"]
            require(type(source) is int and 0 <= source < len(base), "source " + topic)
            require(t["kind"] in CLOSED and all(t[k].strip() for k in
                    ("hint", "hintTr", "prompt", "explanation")), "support " + topic)
        tasks = base + extra
        require(len({t["prompt"].strip() for t in tasks}) == len(tasks), "duplicate " + topic)
        require(sum(t["kind"] in CLOSED for t in tasks) >= 3, "practice evidence " + topic)
        for i, t in enumerate(tasks):
            suffix = str(i+1) if i < len(base) else f"practice:{i-len(base)+1}"
            yield {
                "ID": f"curriculum:{topic}:{suffix}", "Ziel": goal["title"],
                "Stufe": topic[1], "Typ": t["kind"],
                "Auftrag": t["prompt"], "Kontext": t.get("context", ""),
                "Material": t.get("visual", "") or " | ".join(t.get("cards", [])),
                "Eigene Lösung": "", "Barriere": "", "Änderungsbedarf": "",
                "Schlüssel": t.get("answer") or " | ".join(t.get("sequence", t.get("steps", []))),
                "Tipp": t["hint"], "Rückmeldung": t["explanation"],
                "Fachwechsel": bridges[topic]["route"], "Gegenprüfung": "",
            }


def export(rows, folder, root=ASSETS):
    folder.mkdir(exist_ok=True, parents=True)
    for name, fields in (("aufgaben", list(rows[0])[:9]), ("abgleich", list(rows[0]))):
        with (folder / (name + ".csv")).open("x", encoding="utf-8-sig", newline="") as out:
            writer = csv.DictWriter(out, fieldnames=fields, extrasaction="ignore", delimiter=";")
            writer.writeheader()
            for row in rows:
                # Quoting alone does not inhibit formula interpretation in spreadsheets.
                writer.writerow({k: "'" + v if v.lstrip().startswith(("=", "@", "+", "-")) else v
                                 for k, v in row.items()})
    with (folder / "SHA256SUMS").open("x", encoding="utf-8") as out:
        for path in sorted(root.rglob("*.json")):
            print(hashlib.sha256(path.read_bytes()).hexdigest(), " assets/" + path.relative_to(root).as_posix(), file=out)


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--review", type=Path)
    args = parser.parse_args()
    items = list(inventory())
    closed = sum(t["Typ"] in CLOSED for t in items)
    require(len(items) == 400 and closed == 296, "check expected item counts for this release")
    if args.review:
        export(items, args.review)
    print(f"80 goals, {closed} closed, {len(items)-closed} open. Independent review pending.")
