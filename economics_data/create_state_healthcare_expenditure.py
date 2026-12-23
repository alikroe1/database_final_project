import csv
from pathlib import Path

DATA_DIR = Path(__file__).resolve().parent
INPUT_FILE = DATA_DIR / "healthcare_expend.csv"
OUTPUT_FILE = DATA_DIR / "state_health_expenditure.csv"

with open(DATA_DIR / "states.csv", newline="", encoding="utf-8-sig") as f:
    states = {r["State_name"] for r in csv.DictReader(f)}

rows, found = [], set()
with open(INPUT_FILE, newline="", encoding="utf-8-sig") as f:
    reader = csv.DictReader(f)
    for r in reader:
        state = r["state"].strip()
        if state not in states:
            continue
        found.add(state)
        for column in reader.fieldnames:
            if column.strip().isdigit():
                value = r[column].replace(",", "").strip()
                if value:
                    rows.append([state, int(column), int(value)])

with open(OUTPUT_FILE, "w", newline="", encoding="utf-8") as f:
    w = csv.writer(f, lineterminator="\n")
    w.writerow(["State_name", "Year", "Expenditure"])
    w.writerows(rows)

print(len(rows), "rows,", len(found), "states")
print("Missing states:", sorted(states - found))