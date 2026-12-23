import csv

INPUT_FILE = "population.csv"  # change to your file name
OUTPUT_FILE = "state_population.csv"
YEARS = range(1991, 2021)  # 1991 through 2020

with open(INPUT_FILE, newline="", encoding="utf-8-sig") as infile, \
     open(OUTPUT_FILE, "w", newline="", encoding="utf-8") as outfile:
    writer = csv.writer(outfile, lineterminator="\n")
    writer.writerow(["state", "year", "population"])

    for line_number, row in enumerate(csv.reader(infile), start=1):
        if not any(cell.strip() for cell in row):
            continue  # skip blank lines

        # state name + 30 years + average annual growth
        if len(row) != len(YEARS) + 2:
            print(f"Skipped line {line_number}: {len(row)} columns, starts with {row[0]!r}")
            continue

        state = row[0].strip()
        for year, value in zip(YEARS, row[1:-1]):  # row[-1] is the growth %
            value = value.replace(",", "").strip()  # "3,303" -> "3303"
            writer.writerow([state, year, int(value) if value else ""])

print(f"Wrote {OUTPUT_FILE}")