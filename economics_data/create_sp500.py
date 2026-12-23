import csv
from datetime import datetime
from pathlib import Path

DATA_DIR = Path(__file__).resolve().parent
NULL = r"\N"
FILES = [f"S&P500_Historical_Data_{years}.csv" for years in ["70_to_89", "89_to_09", "09_to_26"]]

def number(text):
    text = text.replace(",", "").replace("%", "").strip()
    return text if text else NULL

rows = {}
for filename in FILES:
    with open(DATA_DIR / filename, newline="", encoding="utf-8-sig") as f:
        for r in csv.DictReader(f):
            date = datetime.strptime(r["Date"], "%m/%d/%Y").strftime("%Y-%m-%d")
            rows[date] = [date, number(r["Price"]), number(r["Open"]), number(r["High"]),
                          number(r["Low"]), r["Vol."] or NULL, number(r["Change %"])]

with open(DATA_DIR / "sp500.csv", "w", newline="", encoding="utf-8") as f:
    w = csv.writer(f, lineterminator="\n")
    w.writerow(["Date", "Price", "Open", "High", "Low", "Volume", "Change"])
    w.writerows(rows[d] for d in sorted(rows))

print(len(rows), "rows,", min(rows), "to", max(rows))