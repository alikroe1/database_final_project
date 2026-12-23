import csv, json
from pathlib import Path

LAST_YEAR = 2026
NULL = r"\N"
DATA_DIR = Path(__file__).resolve().parent  # -- change path if repository changes

with open(DATA_DIR.parent / "states.csv", newline="", encoding="utf-8-sig") as f:
    states = {r["Abbreviation"]: r["State_name"] for r in csv.DictReader(f)}

people, service = {}, {}
for filename in ["legislators-historical.json", "legislators-current.json"]:
    with open(DATA_DIR / filename, encoding="utf-8") as f:
        data = json.load(f)
    for p in data:
        bid, name, bio = p["id"]["bioguide"], p["name"], p.get("bio", {})
        full = name.get("official_full") or f"{name['first']} {name['last']}"
        people[bid] = [bid, full, bio.get("birthday", NULL), bio.get("gender", NULL)]

        for t in p["terms"]:
            if t["state"] not in states:
                continue
            first = int(t["start"][:4])
            last = int(t["end"][:4])
            if t["end"][5:7] == "01":
                last -= 1
            last = min(max(last, first), LAST_YEAR)
            chamber = "senate" if t["type"] == "sen" else "house"
            district = t.get("district", NULL)
            if district == -1:
                district = NULL

            for year in range(first, last + 1):
                party = t.get("party", "Unknown")
                for a in t.get("party_affiliations", []):
                    if a["start"] <= f"{year}-12-31":
                        party = a["party"]
                service[(bid, year, chamber)] = [bid, year, chamber, states[t["state"]], district, party]

def write(filename, header, rows):
    with open(DATA_DIR / filename, "w", newline="", encoding="utf-8") as f:
        w = csv.writer(f, lineterminator="\n")
        w.writerow(header)
        w.writerows(rows)
    print(filename, len(rows), "rows")

write("legislators.csv", ["Bioguide_id", "Name", "Birthday", "Gender"], list(people.values()))
write("has_legislator.csv", ["Bioguide_id", "Year", "Chamber", "State_name", "District", "Party"],
      list(service.values()))