"""
forecast_sites_data_process.py

Extract FORECAST-Sites steel data and aggregate it to OPEN-GEM countries (COTT) and sectors (PR):
    IND17  Iron and steel-primary
    IND18  Iron and steel-secondary

Step 1: steel_production.xlsx
    -> processed_partner_data/forecast_sites/forecast_sites_steel_production.csv               (aggregated production, with unit)
    -> processed_partner_data/forecast_sites/forecast_sites_steel_production_growth_2025.csv   (growth vs 2025: X_t / X_2025 - 1)

Step 2: OPEN-GEM A_XD (production volume) from MODEL/output.gdx
    -> processed_partner_data/forecast_sites/opengem_A_XD.csv                    (A_XD level, IND17/IND18, all COTT)
    -> processed_partner_data/forecast_sites/opengem_forecast_A_XD_adjusted.csv  (A_XD matched to FORECAST-Sites growth)
       Adjustment: A_XD_adj(t) = A_XD(2025) * (1 + growth_FS(t))   for t > 2025
                   A_XD_adj(t) = A_XD(t)                           for t <= 2025
       Countries/sectors without FORECAST-Sites data keep the OPEN-GEM values (see column 'source').
    NOTE: the gdx must come from the Baseline run (scen_type = 0).

Step 3: steel_final_energy.xlsx
    -> processed_partner_data/forecast_sites/forecast_sites_steel_final_energy.csv  (fuel mix by country, IND17/IND18 and OPEN-GEM energy sector, Mtoe/year)
       Conversion: 1 Mtoe = 41.868 PJ. Carriers mapped to null in carriers.json (e.g. Hydrogen) are excluded and reported.

Folder structure (Partner_Data/):
    raw_partner_data/forecast_sites/<FS_VERSION>/<FS_RUN>/   FORECAST-Sites raw outputs (input)
    processed_partner_data/forecast_sites/                   processed CSVs (output)
    src/forecast_sites_data_process.py
    src/mappings/forecast_sites/                             mapping JSONs

Mappings (editable JSON) in src/mappings/forecast_sites/:
    countries.json     FORECAST region (ISO2) -> OPEN-GEM COTT (null = excluded)
    technologies.json  FORECAST technology    -> Primary / Secondary
    sectors.json       Primary / Secondary    -> OPEN-GEM PR code
    carriers.json      FORECAST energy carrier -> OPEN-GEM PR energy code (null = excluded)

Validation (always active): mapped COTT/PR targets are checked against SETS_OPENGEM_REC.xlsx.
The run stops if the sets file is missing or if the mapping JSONs no longer match it.

Requirements: pandas, openpyxl. The gdx is read with gdxdump (comes with GAMS), as in MODEL/post/report.py.

Usage (defaults are relative to Partner_Data/):
    python src/forecast_sites_data_process.py
    python src/forecast_sites_data_process.py --input-dir <raw run folder> --output-dir <out folder> --sets <path>/SETS_OPENGEM_REC.xlsx --gdx <path>/output.gdx
"""
import argparse, json, shutil, subprocess, sys, tempfile
from pathlib import Path
import pandas as pd

# ------------------------------------------------------------------ paths / settings
SRC_DIR = Path(__file__).resolve().parent
PARTNER_DIR = SRC_DIR.parent
MAP_DIR = SRC_DIR / "mappings" / "forecast_sites"
FS_VERSION = "output_v1.3"
FS_RUN = "output_steel_eumfa_2025_2050_transience_steel_20261110_1703"
DEF_INPUT = PARTNER_DIR / "raw_partner_data" / "forecast_sites" / FS_VERSION / FS_RUN
DEF_OUTPUT = PARTNER_DIR / "processed_partner_data" / "forecast_sites"
DEF_SETS = (SRC_DIR / "../../MODEL/SETS_OPENGEM_REC.xlsx").resolve()  # SETS_OPENGEM_REC.xlsx (required, validates mapping targets)
DEF_GDX = (SRC_DIR / "../../MODEL/output.gdx").resolve()              # OPEN-GEM results gdx (must be the Baseline run)
GDX_SYMBOL = "A_XD"                                                   # Production (volume), A_XD(pr,cott,stime)
GDX_UNIT = "b USD2017 (volume)"
GDXDUMP_EXE = None                                                    # Example: r"C:\GAMS\47\gdxdump.exe" (None = search PATH / common locations)
BASE_YEAR = 2025
ID_COLS = ["model", "scenario", "region", "variable", "unit"]
FE_UNIT_IN, FE_UNIT_OUT, PJ_PER_MTOE = "PJ/year", "Mtoe/year", 41.868  # final energy conversion


# ------------------------------------------------------------------ helpers
def load_map(name):
    with open(MAP_DIR / name, encoding="utf-8") as f: m = json.load(f)
    return {k: v for k, v in m.items() if not k.startswith("_")}


def validate_against_sets(sets_path, cmap, smap, emap):
    """Check that mapped countries/sectors/carriers exist in the OPEN-GEM sets workbook (COTT and PR sheets). Always active; stops on failure."""
    sets_path = Path(sets_path).resolve()
    if not sets_path.exists():
        sys.exit(f"[ERROR] Sets file not found, validation cannot run: {sets_path}\n"
                 f"        Provide the correct path with --sets <path>/SETS_OPENGEM_REC.xlsx")
    cott = pd.read_excel(sets_path, sheet_name="COTT", usecols="B:C").dropna()
    pr = pd.read_excel(sets_path, sheet_name="PR", usecols="B:C").dropna()
    cott_set, pr_set = set(cott["COTT"]), set(pr["PR"])
    bad_c = sorted({v for v in cmap.values() if v and v not in cott_set})
    bad_s = sorted({v for v in smap.values() if v not in pr_set})
    bad_e = sorted({v for v in emap.values() if v and v not in pr_set})
    if bad_c or bad_s or bad_e:
        msg = [f"[ERROR] Mapping files need to be updated: the JSON mappings do not match {sets_path.name} anymore.",
               f"        Sets file: {sets_path}"]
        if bad_c: msg.append(f"  - {(MAP_DIR / 'countries.json').resolve()}\n      COTT codes not in sheet 'COTT': {bad_c}")
        if bad_s: msg.append(f"  - {(MAP_DIR / 'sectors.json').resolve()}\n      PR codes not in sheet 'PR': {bad_s}")
        if bad_e: msg.append(f"  - {(MAP_DIR / 'carriers.json').resolve()}\n      PR codes not in sheet 'PR': {bad_e}")
        sys.exit("\n".join(msg))
    print('')
    print(f"[INFO] Mappings validated against {sets_path}")
    return dict(zip(cott["COTT"], cott["Description"])), dict(zip(pr["PR"], pr["Description"]))


def read_forecast(path, quantity):
    """Read a FORECAST-Sites IAMC-style file and split 'variable' = '<technology>|<quantity...>'."""
    df = pd.read_excel(path)
    years = [c for c in df.columns if c not in ID_COLS]
    df = df.rename(columns={c: int(c) for c in years})
    years = [int(c) for c in years]
    parts = df["variable"].str.split("|", n=1, expand=True)
    df["technology"], df["quantity"] = parts[0].str.strip(), parts[1].str.strip()
    df = df[df["quantity"] == quantity].copy()
    return df, years


def aggregate(df, years, cmap, tmap, smap, extra_keys=()):
    """Map regions/technologies to OPEN-GEM countries/sectors and sum (missing = 0). extra_keys: further grouping columns (e.g. carrier)."""
    unk_t = sorted(set(df["technology"]) - set(tmap))
    if unk_t: sys.exit(f"[ERROR] Technologies without mapping (add to technologies.json): {unk_t}")
    unk_r = sorted(set(df["region"]) - set(cmap))
    print('')
    if unk_r: print(f"[WARN] Regions without mapping, excluded (add to countries.json): {unk_r}")
    excl = sorted(r for r in set(df["region"]) if r in cmap and cmap[r] is None)
    print('')
    if excl: print(f"[INFO] Regions excluded (not individual OPEN-GEM countries): {excl}")

    df = df.assign(country=df["region"].map(cmap), sector=df["technology"].map(tmap).map(smap))
    df = df.dropna(subset=["country", "sector"])

    keys = ["model", "scenario", "country", "sector"] + list(extra_keys)
    units = df.groupby(keys)["unit"].nunique()
    if (units > 1).any(): sys.exit(f"[ERROR] Mixed units within aggregation groups:\n{units[units > 1]}")

    out = df.groupby(keys + ["unit"], as_index=False)[years].sum(min_count=1)
    out[years] = out[years].fillna(0.0)          # technology absent in a year = 0 production
    return out.sort_values(["scenario", "country", "sector"] + list(extra_keys)).reset_index(drop=True)


def growth_vs_base(df, years, base=BASE_YEAR):
    """Growth relative to base year: X_t / X_base - 1 (NaN where base is 0)."""
    g = df.copy()
    b = g[base].where(g[base] != 0)
    for y in years: g[y] = g[y] / b - 1.0
    g["unit"] = f"growth vs {base} (fraction)"
    return g


def add_descriptions(df, cdesc, sdesc):
    if cdesc: df.insert(df.columns.get_loc("country") + 1, "country_desc", df["country"].map(cdesc))
    if sdesc: df.insert(df.columns.get_loc("sector") + 1, "sector_desc", df["sector"].map(sdesc))
    if sdesc and "carrier" in df.columns: df.insert(df.columns.get_loc("carrier") + 1, "carrier_desc", df["carrier"].map(sdesc))
    return df


# ------------------------------------------------------------------ OPEN-GEM gdx
def find_gdxdump():
    """Locate gdxdump (same search as MODEL/post/report.py)."""
    if GDXDUMP_EXE:
        executable = Path(GDXDUMP_EXE)
        if executable.exists(): return executable
        sys.exit(f"[ERROR] Configured gdxdump was not found: {executable}")
    on_path = shutil.which("gdxdump") or shutil.which("gdxdump.exe")
    if on_path: return Path(on_path)
    common_locations = [Path(r"C:\GAMS\47\gdxdump.exe"), Path(r"C:\GAMS\win64\47\gdxdump.exe"), Path(r"C:\GAMS\48\gdxdump.exe"), Path(r"C:\GAMS\win64\48\gdxdump.exe")]
    for executable in common_locations:
        if executable.exists(): return executable
    for root in [Path(r"C:\GAMS"), Path(r"C:\Program Files\GAMS")]:
        if root.exists():
            matches = sorted(root.glob("**/gdxdump.exe"), reverse=True)
            if matches: return matches[0]
    sys.exit("[ERROR] gdxdump.exe was not found. Set GDXDUMP_EXE near the top of this script.")


def read_gdx_symbol(gdx_path, symbol, dimensions=("pr", "cott", "year")):
    """Return long DataFrame [pr, cott, year, value] with the level of a (pr,cott,stime) symbol, read through gdxdump."""
    gdxdump = find_gdxdump()
    dimensions = list(dimensions)
    with tempfile.TemporaryDirectory() as tmp:
        csv_path = Path(tmp) / f"{symbol}.csv"
        command = [str(gdxdump), str(gdx_path), f"symb={symbol}", "format=csv", "cDim=N", f"output={csv_path}"]
        result = subprocess.run(command, capture_output=True, text=True)
        if result.returncode != 0 or not csv_path.exists():
            sys.exit(f"[ERROR] gdxdump could not read '{symbol}' from {gdx_path}\n        {result.stdout.strip()} {result.stderr.strip()}")
        try: data = pd.read_csv(csv_path)
        except pd.errors.EmptyDataError: sys.exit(f"[ERROR] Symbol '{symbol}' has no records in {gdx_path}")
    columns = list(data.columns)
    if len(columns) < len(dimensions) + 1: sys.exit(f"[ERROR] Unexpected gdxdump columns for {symbol}: {columns}")
    data = data.rename(columns={columns[i]: dimensions[i] for i in range(len(dimensions))})
    remaining = [c for c in data.columns if c not in dimensions]
    preferred = [c for c in remaining if str(c).strip().lower() in {"level", "value", "val", "l"}]   # variable -> Level, parameter -> Val
    value_col = preferred[0] if preferred else remaining[0]
    data = data.rename(columns={value_col: "value"})
    for d in dimensions: data[d] = data[d].astype(str).str.strip()
    data["value"] = pd.to_numeric(data["value"], errors="coerce")
    data = data[dimensions + ["value"]].dropna(subset=["value"])
    data["year"] = data["year"].astype(int)
    return data


def read_opengem_axd(gdx_path, sectors, cdesc, sdesc):
    """A_XD for the given sectors and all model countries, wide format (country, sector, unit, years)."""
    gdx_path = Path(gdx_path).resolve()
    if not gdx_path.exists():
        sys.exit(f"[ERROR] OPEN-GEM gdx not found: {gdx_path}\n"
                 f"        Provide the correct path with --gdx <path>/output.gdx")
    print('')
    print("[WARN] " + "!" * 90)
    print(f"[WARN] Reading {GDX_SYMBOL} from the CURRENT gdx file: {gdx_path}")
    print("[WARN] The adjustment requires the BASELINE run (scen_type = 0, scen_name = BASE).")
    print("[WARN] Make sure this gdx was produced by the Baseline, otherwise the adjusted values are wrong.")
    print("[WARN] " + "!" * 90)

    df = read_gdx_symbol(gdx_path, GDX_SYMBOL)
    df = df[df["pr"].isin(sectors)]
    missing = sorted(set(sectors) - set(df["pr"]))
    if missing: print(f"[WARN] Sectors without {GDX_SYMBOL} records in gdx: {missing}")
    if cdesc:
        unk = sorted(set(df["cott"]) - set(cdesc))
        if unk: print(f"[WARN] gdx countries not in sheet 'COTT' of the sets file: {unk}")

    wide = (df.pivot_table(index=["cott", "pr"], columns="year", values="value", aggfunc="sum")
              .reset_index().rename(columns={"cott": "country", "pr": "sector"}))
    wide.columns.name = None
    years = sorted(c for c in wide.columns if isinstance(c, (int,)) or str(c).isdigit())
    wide[years] = wide[years].fillna(0.0)
    wide.insert(2, "unit", GDX_UNIT)
    wide.insert(0, "variable", GDX_SYMBOL)
    # keep sets-file order for countries if available
    if cdesc:
        order = {c: i for i, c in enumerate(cdesc)}
        wide = wide.sort_values(["country", "sector"], key=lambda s: s.map(order) if s.name == "country" else s)
    return wide.reset_index(drop=True), years


def adjust_axd(axd, ax_years, grow, fs_years, base=BASE_YEAR):
    """A_XD_adj(t) = A_XD(base) * (1 + g_FS(t)) for t > base (per FORECAST scenario); unchanged for t <= base."""
    if base not in ax_years: sys.exit(f"[ERROR] Base year {base} not available in OPEN-GEM {GDX_SYMBOL} years {ax_years}")
    adj_years = [y for y in ax_years if y > base]
    no_fs = [y for y in adj_years if y not in fs_years]
    if no_fs: print(f"[WARN] Model years without FORECAST-Sites growth, kept at OPEN-GEM values: {no_fs}")

    out = []
    for scen in sorted(grow["scenario"].unique()):
        g = grow[grow["scenario"] == scen].set_index(["country", "sector"])
        a = axd.copy()
        a.insert(1, "scenario", scen)
        a["source"] = "OPEN-GEM (no FORECAST-Sites data)"
        for i, r in a.iterrows():
            key = (r["country"], r["sector"])
            if key not in g.index: continue
            gr = g.loc[key]
            if pd.isna(gr[base]) or r[base] == 0:     # FS base 0 -> growth undefined; OPEN-GEM base 0 -> nothing to scale
                print(f"[WARN] Scenario {scen}, {key}: no valid base-year value (FORECAST or OPEN-GEM), kept OPEN-GEM values")
                continue
            for y in adj_years:
                if y in fs_years and pd.notna(gr[y]): a.at[i, y] = r[base] * (1.0 + gr[y])
            a.at[i, "source"] = f"OPEN-GEM {base} x FORECAST-Sites growth"
        out.append(a)
    out = pd.concat(out, ignore_index=True)
    out["variable"] = f"{GDX_SYMBOL}_adjusted"
    n_adj = (out["source"] != "OPEN-GEM (no FORECAST-Sites data)").sum()
    print('')
    print(f"[INFO] {GDX_SYMBOL} adjusted for {n_adj} country-sector-scenario rows; others kept at OPEN-GEM values")
    return out


# ------------------------------------------------------------------ main
def process_production(input_dir, output_dir, cmap, tmap, smap, cdesc, sdesc):
    src = input_dir / "steel_production.xlsx"
    df, years = read_forecast(src, "Production")
    print('')
    print(f"[INFO] {src.name}: {len(df)} rows, scenarios {sorted(df['scenario'].unique())}, years {years}")

    prod = aggregate(df, years, cmap, tmap, smap)
    grow = growth_vs_base(prod, years)

    output_dir.mkdir(parents=True, exist_ok=True)
    f1 = output_dir / "forecast_sites_steel_production.csv"
    f2 = output_dir / f"forecast_sites_steel_production_growth_{BASE_YEAR}.csv"
    add_descriptions(prod.copy(), cdesc, sdesc).to_csv(f1, index=False)
    add_descriptions(grow.copy(), cdesc, sdesc).to_csv(f2, index=False)
    print('')
    print(f"[INFO] Written: {f1}\n[INFO] Written: {f2}")
    return prod, grow, years


def process_opengem_axd(gdx_path, output_dir, grow, fs_years, smap, cdesc, sdesc):
    sectors = sorted(set(smap.values()))
    axd, ax_years = read_opengem_axd(gdx_path, sectors, cdesc, sdesc)
    adj = adjust_axd(axd, ax_years, grow, fs_years)

    f3 = output_dir / f"opengem_{GDX_SYMBOL}.csv"
    f4 = output_dir / f"opengem_forecast_{GDX_SYMBOL}_adjusted.csv"
    add_descriptions(axd.copy(), cdesc, sdesc).to_csv(f3, index=False)
    add_descriptions(adj.copy(), cdesc, sdesc).to_csv(f4, index=False)
    print('')
    print(f"[INFO] Written: {f3}\n[INFO] Written: {f4}")
    return axd, adj


def process_final_energy(input_dir, output_dir, cmap, tmap, smap, emap, cdesc, sdesc):
    """Fuel mix by country, IND17/IND18 and OPEN-GEM energy sector in Mtoe/year. 'variable' = '<technology>|Final Energy|<carrier>'."""
    src = input_dir / "steel_final_energy.xlsx"
    df = pd.read_excel(src)
    years = [c for c in df.columns if c not in ID_COLS]
    df = df.rename(columns={c: int(c) for c in years}); years = [int(c) for c in years]
    parts = df["variable"].str.split("|", n=2, expand=True)
    df["technology"], df["quantity"], df["fs_carrier"] = parts[0].str.strip(), parts[1].str.strip(), parts[2].str.strip()
    df = df[df["quantity"] == "Final Energy"].copy()
    print('')
    print(f"[INFO] {src.name}: {len(df)} rows, scenarios {sorted(df['scenario'].unique())}, years {years}")

    bad_u = sorted(set(df["unit"]) - {FE_UNIT_IN})
    if bad_u: sys.exit(f"[ERROR] Unexpected final energy units {bad_u}; expected {FE_UNIT_IN}")
    unk_e = sorted(set(df["fs_carrier"]) - set(emap))
    if unk_e: sys.exit(f"[ERROR] Energy carriers without mapping (add to carriers.json): {unk_e}")

    excl = df[df["fs_carrier"].map(emap).isna()]
    if not excl.empty:
        tot = excl.groupby(["scenario", "fs_carrier"])[years].sum().div(PJ_PER_MTOE)
        print('')
        print(f"[WARN] Carriers mapped to null in carriers.json are excluded from the fuel mix (totals over all regions, {FE_UNIT_OUT}):")
        print(tot.round(4).to_string())

    df = df[df["fs_carrier"].map(emap).notna()].assign(carrier=lambda d: d["fs_carrier"].map(emap))
    fe = aggregate(df, years, cmap, tmap, smap, extra_keys=("carrier",))
    fe[years] = fe[years] / PJ_PER_MTOE
    fe["unit"] = FE_UNIT_OUT

    f5 = output_dir / "forecast_sites_steel_final_energy.csv"
    output_dir.mkdir(parents=True, exist_ok=True)
    add_descriptions(fe.copy(), cdesc, sdesc).to_csv(f5, index=False)
    print('')
    print(f"[INFO] Written: {f5}")
    return fe


def main():
    ap = argparse.ArgumentParser(description="Aggregate FORECAST-Sites steel data to OPEN-GEM countries/sectors.")
    ap.add_argument("--input-dir", type=Path, default=DEF_INPUT, help="Folder with FORECAST-Sites xlsx files")
    ap.add_argument("--output-dir", type=Path, default=DEF_OUTPUT, help="Folder for CSV outputs")
    ap.add_argument("--sets", type=Path, default=DEF_SETS, help="SETS_OPENGEM_REC.xlsx used for (mandatory) mapping validation")
    ap.add_argument("--gdx", type=Path, default=DEF_GDX, help="OPEN-GEM results gdx (Baseline run) to read A_XD from")
    a = ap.parse_args()

    cmap, tmap, smap = load_map("countries.json"), load_map("technologies.json"), load_map("sectors.json")
    emap = load_map("carriers.json")
    cdesc, sdesc = validate_against_sets(a.sets, cmap, smap, emap)
    prod, grow, fs_years = process_production(a.input_dir, a.output_dir, cmap, tmap, smap, cdesc, sdesc)
    process_opengem_axd(a.gdx, a.output_dir, grow, fs_years, smap, cdesc, sdesc)
    process_final_energy(a.input_dir, a.output_dir, cmap, tmap, smap, emap, cdesc, sdesc)


if __name__ == "__main__":
    main()
