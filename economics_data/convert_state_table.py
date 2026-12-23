import pandas as pd

INPUT_FILE = "state_economic_statistics.csv" 
OUTPUT_FILE = "Economic_statistics.csv"

LINE_CODES = {
    1: "realGDP",
    2: "realPersonalIncome",
    3: "realPCE",
    4: "GDP",
    5: "personalIncome",
    6: "disposablePersonalIncome",
    7: "personalConsumption",
    8: "realPerCapitaPersonalIncome",
    9: "realPerCapitaPCE",
    10: "perCapitaPersonalIncome",
    11: "perCapitaDisposablePersonalIncome",
    12: "perCapitaPCE",
    13: "regionalPriceParity",
    14: "regionalPriceDeflator",
    15: "totalEmployment",
}

df = pd.read_csv(INPUT_FILE, dtype=str, skipinitialspace=True,
                 encoding="utf-8-sig", encoding_errors="replace")
df.columns = df.columns.str.strip()

# Keep the 50 states + DC (drops US total, regions and footnote rows)
fips = pd.to_numeric(df["GeoFIPS"].str.strip(' "'), errors="coerce")
df = df[fips.between(1000, 56999)].copy()

df["state"] = df["GeoName"].str.replace("*", "", regex=False).str.strip()
df["LineCode"] = pd.to_numeric(df["LineCode"], errors="coerce")

# Check that these descriptions match the names above
print(df[["LineCode", "Description"]].drop_duplicates("LineCode").to_string(index=False))

df = df[df["LineCode"].isin(list(LINE_CODES))]
years = [c for c in df.columns if c.isdigit()]

# Years: columns -> rows
long = df.melt(id_vars=["state", "LineCode"], value_vars=years,
               var_name="year", value_name="value")
long["value"] = pd.to_numeric(long["value"].str.replace(",", "", regex=False),
                              errors="coerce")  # (NA), (D) etc. become blank

# Statistics: rows -> columns
wide = long.pivot(index=["state", "year"], columns="LineCode", values="value")
wide = wide.reindex(columns=list(LINE_CODES)).rename(columns=LINE_CODES)
wide = wide.reset_index()
wide.columns.name = None
wide["year"] = wide["year"].astype(int)

wide.to_csv(OUTPUT_FILE, index=False)
print(f"Wrote {len(wide)} rows to {OUTPUT_FILE}")