import csv
from pathlib import Path

DATA_DIR = Path(__file__).resolve().parent
NULL = r"\N"

with open(DATA_DIR / "states.csv", newline="", encoding="utf-8-sig") as f:
    states = {r["State_name"] for r in csv.DictReader(f)}

rows = []
with open(DATA_DIR / "cancer.csv", newline="", encoding="utf-8-sig") as f:
    for r in csv.DictReader(f):
        if r["Notes"] or r["States"] not in states:
            continue
        count = r["Count"].replace(",", "").strip()
        rows.append([r["States"], r["Year Code"], r["Sex"], r["Race"],
                     count if count.isdigit() else NULL])

if not rows:
    raise SystemExit("No data rows found, so nothing was written. Check cancer.csv and states.csv.")

with open(DATA_DIR / "cancer_incidence.csv", "w", newline="", encoding="utf-8") as f:
    w = csv.writer(f, lineterminator="\n")
    w.writerow(["State_name", "Year", "Sex", "Race", "Cases"])
    w.writerows(rows)

print(len(rows), "rows written")