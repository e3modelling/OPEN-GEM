# OPEN-GEM
*This repository displays the status of development for the OPEN-GEM within the TRANSIENCE project (Task 4.1).*

## Acknowledgements
The module development is funded from the European Union’s Horizon programme under Grant Agreement No. 101137606 (TRANSIENCE). 
The responsibility for the content lies solely with the contributors.

## Overview
*OPEN-GEM* is an open source multi-regional, multi-sectoral general equilibrium model covering the economy, energy and environment. It is formulated as a mixed complementarity problem (MCP) and solved recursively (period by period, 2017–2050 in 5-year steps), fully accounting for intersectoral and interregional trade in goods.

## Prerequisites
1. **GAMS and a GAMS licence.** OPEN-GEM is written in GAMS (General Algebraic Modelling System). A valid licence is required, with a solver able to handle MCP models (e.g. PATH). The `gams` executable must be on your `PATH` if you use the run script.
2. **GTAP Database.** The GTAP v11 (circular) GDX files are the main input and are **not** distributed with this repository. Obtain them under your own GTAP licence and place them in `MODEL\GTAP_Database\`. The files expected are:
   - `GTAP_v11_circular_GSDFDAT_<date>.gdx`
   - `GTAP_v11_circular_GSDFVOLE_<date>.gdx`
   - `GTAP_v11_circular_GSDFEMISS_<date>.gdx`
   - `GTAP_v11_circular_GSDFPAR_<date>.gdx`

   `<date>` is set by `GTAPDate` (default `v20250320`) in `MODEL\01_Database.gms`. The path is set by `gtap_path` in the same file.
3. **Microsoft Excel and `GDXXRW`** (Windows). The model reads the set mappings and exogenous assumptions from `.xlsx` files and writes the report to Excel through `gdxxrw`, which ships with GAMS on Windows.

## Repository structure
```
run_OpenGEM.sh                 Run script (bash)
MODEL/
  OPEN_GEM.gms                 Main file: switches, time loop, solve
  01_Database.gms              Loads the GTAP GDX files
  02_OPENGEM_Mapping.gms       Maps GTAP regions/sectors to OPEN-GEM (SETS_OPENGEM*.xlsx)
  02a_Chemical_Recycling.gms   Extra sector for chemical recycling (sw_CHM_REC = 1)
  03_Calibration.gms           Calibration of the model to the base year
  04_Initialization.gms        Declaration/initialisation of parameters and variables
  05_Model_Equations.gms       Model equations
  06_Baseline_Assumptions.gms  Baseline exogenous assumptions (Exogenous_Assumptions*.xlsx)
  06_Scenario_Assumptions_*.gms  Scenario-specific assumptions
  07_Initial_Values.gms        Updates values between periods of the recursive loop
  08_Report.gms                Output report (GDX and Excel)
  *.xlsx                       Set mappings and exogenous assumptions
```

## Running the model
All paths are relative to the `MODEL` folder, which must be the working directory (`path` is set to `.\` in `OPEN_GEM.gms`).

### Option 1: `run_OpenGEM.sh`
From the repository root (in a bash shell, e.g. Git Bash, WSL or Linux):

```bash
./run_OpenGEM.sh            # normal run
./run_OpenGEM.sh quiet      # no log output (lo=0)
./run_OpenGEM.sh debug      # verbose log (lo=4), profiling and trace file
./run_OpenGEM.sh clean      # delete *.log and *.lst files in MODEL/
```

| Command | Effect |
|---------|--------|
| *(none)* | `gams OPEN_GEM.gms lo=2 gdx=output.gdx` |
| `quiet` | As above with `lo=0` |
| `debug` | `lo=4 profile=1 trace=trace.txt` |
| `clean` | Removes log and listing files; the model is not run |

The script changes into `MODEL\` and writes `output.gdx` there. Only one command is accepted at a time.

### Option 2: GAMS interface (GAMS Studio / IDE)
1. Open `MODEL\OPEN_GEM.gms` in GAMS Studio.
2. Make sure the project/working directory is the `MODEL` folder.
3. Set the options below in the file header (see next section) and press **Run** (F9).

Equivalent command line: `cd MODEL` then `gams OPEN_GEM.gms lo=2 gdx=output.gdx`.

## Main options
Options are set by editing the `$setglobal` statements in [MODEL/OPEN_GEM.gms](MODEL/OPEN_GEM.gms) (they are not command line arguments).

| Option | Default | Description |
|--------|---------|-------------|
| `sw_CHM_REC` | `"1"` | `"1"` adds the chemical recycling sector (`IND36`; uses `SETS_OPENGEM_REC.xlsx` and `Exogenous_Assumptions_REC.xlsx`); `"0"` uses the standard sectors (`SETS_OPENGEM.xlsx`, `Exogenous_Assumptions.xlsx`). |
| `scen_type` | `"1"` | `"0"`: baseline run (`scen_name = "BASE"`). `"1"`: scenario run, loading `06_Scenario_Assumptions_<scen_name>.gms` on top of the baseline. |
| `scen_name` | `"CHM_REC_INV_OIL"` | Scenario name when `scen_type = "1"`. Select by uncommenting exactly one of the `$setglobal scen_name` lines. |
| `finalyear` | `"2050"` | Last model year. |
| `uperiod` | `"5"` | Length (years) of the last period. |
| `sw_report` | `"1"` | `"1"` writes the report (`08_Report.gms`); `"0"` skips it. |

Available scenarios:

| `scen_name` | File |
|-------------|------|
| `BASE_OIL` | `06_Scenario_Assumptions_BASE_OIL.gms` |
| `CHM_REC` | `06_Scenario_Assumptions_CHM_REC.gms` |
| `CHM_REC_OIL` | `06_Scenario_Assumptions_CHM_REC_OIL.gms` |
| `CHM_REC_INV` | `06_Scenario_Assumptions_CHM_REC_INV.gms` |
| `CHM_REC_INV_OIL` | `06_Scenario_Assumptions_CHM_REC_INV_OIL.gms` |

Scenarios with `CHM_REC` in the name require `sw_CHM_REC = "1"`. Other settings in the files, such as the GTAP version/date and currency (`01_Database.gms`), can be changed in the same way.

Example, running the `CHM_REC` scenario: in `OPEN_GEM.gms`, comment the `CHM_REC_INV_OIL` line, uncomment

```gams
$if %scen_type% == "1"  $setglobal scen_name "CHM_REC";
```

then run the model.

## Tutorial: running the chemical recycling scenario
A step-by-step example (running the `CHM_REC` scenario from a fresh installation and finding the results) is available in the [tutorial](tutorial/tutorial.md).

## Outputs
- `MODEL\OPEN_GEM_REPORT.gdx`: report parameters `REPORT_MACRO` and `REPORT_SECTOR`.
- `MODEL\OPEN_GEM_REPORT.xlsx`: the same results in Excel, one sheet per scenario (`MACRO_<scen_name>`, `SECTOR_<scen_name>`).
- `MODEL\output.gdx`: full GAMS data dump (run script only).
- `.log`/`.lst` files in `MODEL\` (removed with `./run_OpenGEM.sh clean`).

## Documentation
This README is the main documentation of the model. In addition:
- The numbered `.gms` files are commented and read in order (database → mapping → calibration → initialisation → equations → assumptions → loop → report); each file's header describes its role.
- `MODEL\README` gives a short description of the model.
- When adding a scenario, create `MODEL\06_Scenario_Assumptions_<name>.gms`, add its `$setglobal scen_name` line in `OPEN_GEM.gms`, and list it in the table above.
- Issues and questions can be raised through the GitHub repository.

## License
OPEN-GEM © 2025 by [E3Modelling](https://e3modelling.com/) is licensed under [GNU AGPL 3.0](https://www.gnu.org/licenses/agpl-3.0.html)
