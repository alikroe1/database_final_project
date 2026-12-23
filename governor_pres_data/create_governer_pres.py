import csv
import json
import time
import urllib.error
import urllib.request

BASE = "https://thecandidate.com"
STATES = """al ak az ar ca co ct de fl ga hi id il in ia ks ky la me md ma mi mn ms
mo mt ne nv nh nj nm ny nc nd oh ok or pa ri sc sd tn tx ut vt va wa wv wi wy""".split()


def get(path):
    request = urllib.request.Request(
        BASE + path,
        headers={"Accept": "application/json", "User-Agent": "coursework-csv-builder/1.0"},
    )
    for attempt in range(5):
        time.sleep(1.1)
        try:
            with urllib.request.urlopen(request, timeout=30) as response:
                return json.load(response)
        except urllib.error.HTTPError as err:
            if err.code != 429 and err.code < 500:
                raise
            time.sleep(int(err.headers.get("Retry-After") or 10))
        except urllib.error.URLError:
            time.sleep(10)
    raise RuntimeError("Giving up on " + path)


def stints(terms):
    result = []
    for term in sorted((t for t in terms if t.get("start_year")), key=lambda t: t["start_year"]):
        start, end, party = term["start_year"], term.get("end_year"), term.get("party")
        last = result[-1] if result else None
        if last and (start == last["start"] or (last["end"] is not None and start <= last["end"])):
            last["end"] = None if end is None or last["end"] is None else max(end, last["end"])
        else:
            result.append({"start": start, "end": end, "party": party})
    return result


def add(people, key, row, skipped):
    terms = [dict(t, party=t.get("party") or row.get("party")) for t in row.get("terms") or []]
    if not any(t.get("start_year") for t in terms):
        skipped.append("{} ({})".format(row.get("full_name"), row.get("state") or "president"))
        return
    person = people.setdefault(key, {"name": row["full_name"], "state": key[0], "terms": []})
    person["terms"].extend(terms)


def write(filename, id_column, people, with_state):
    header = [id_column, "Name"] + (["State"] if with_state else []) + ["Party", "Start_Year", "End_Year"]
    ordered = sorted(people.values(),
                     key=lambda p: (stints(p["terms"])[0]["start"], p["state"], p["name"]))
    with open(filename, "w", newline="", encoding="utf-8-sig") as handle:
        writer = csv.writer(handle)
        writer.writerow(header)
        for number, person in enumerate(ordered, start=1):
            for s in stints(person["terms"]):
                state = [person["state"].upper()] if with_state else []
                writer.writerow([number, person["name"]] + state + [s["party"], s["start"], s["end"]])
    print("Wrote {}: {} people".format(filename, len(ordered)))


def presidents(skipped):
    people = {}
    for row in get("/api/historical/presidents?per_page=100")["data"]:
        add(people, ("", row["full_name"].lower(), row.get("birth_date")), row, skipped)
    write("president.csv", "PresID", people, with_state=False)


def governors(skipped):
    people = {}
    for state in STATES:
        print("Fetching governors:", state.upper())
        offset = 0
        while True:
            body = get("/api/states/{}/governors?limit=200&offset={}".format(state, offset))
            for row in body["data"]:
                if not row.get("terms"):
                    try:
                        detail = get("/api/states/{}/governors/{}".format(state, row["slug"]))
                        row = detail.get("data", detail)
                    except urllib.error.HTTPError as err:
                        print("  could not fetch", row["slug"], err.code)
                add(people, (state, row["full_name"].lower(), row.get("birth_date")), row, skipped)
            offset += len(body["data"])
            if not body["data"] or offset >= body["meta"]["total"]:
                break
    write("governor.csv", "Governor_ID", people, with_state=True)


def main():
    skipped = []
    presidents(skipped)
    governors(skipped)
    if skipped:
        with open("missing_terms.txt", "w", encoding="utf-8") as handle:
            handle.write("\n".join(skipped))
        print(len(skipped), "people had no term years; see missing_terms.txt")


if __name__ == "__main__":
    main()