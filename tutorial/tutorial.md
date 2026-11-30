# Tutorial: running the chemical recycling scenario

This walk-through runs the `CHM_REC` scenario (chemical recycling sector, no oil-price or investment variants) from a fresh installation and shows where to find the results. Paths are relative to the repository root.

1. **Install the prerequisites.** Install GAMS with a valid licence, clone or download this repository, and copy the GTAP v11 GDX files into `MODEL\GTAP_Database\` (see [Prerequisites](../README.md#prerequisites)).
2. **Open the main file.** Open [`MODEL\OPEN_GEM.gms`](../MODEL/OPEN_GEM.gms) in a text editor or in GAMS Studio.
3. **Set the flags.** Edit the following lines:

   | Flag | Value | Where |
   |------|-------|-------|
   | `sw_CHM_REC` | `"1"` | `$setglobal sw_CHM_REC "1";` |
   | `scen_type` | `"1"` | `$setglobal scen_type "1";` |
   | `scen_name` | `"CHM_REC"` | Comment out the active `CHM_REC_INV_OIL` line and remove the `*` in front of the `CHM_REC` line |
   | `finalyear` | `"2050"` | `$setglobal finalyear "2050"` (shorten, e.g. `"2030"`, for a quicker test) |
   | `sw_report` | `"1"` | `$setglobal sw_report "1";` so that the result files are written |

   The scenario line should read:
   ```gams
   $if %scen_type% == "1"  $setglobal scen_name "CHM_REC";
   ```
   Save the file.
4. **Run the model**, with either option:
   - *Option 1 (script):* from the repository root run `./run_OpenGEM.sh`.
   - *Option 2 (GAMS Studio):* with `MODEL\OPEN_GEM.gms` open and `MODEL` as the working directory, press **Run** (F9).
5. **Wait for completion.** The model solves one period at a time (2017, 2020, 2025, … up to `finalyear`) and logs each solve. The run has finished when GAMS ends without errors. Check the `.lst` file in `MODEL\` for solver or compilation errors.
6. **View the results.** Open `MODEL\OPEN_GEM_REPORT.xlsx` in Excel:
   - sheet `MACRO_CHM_REC`: macroeconomic indicators by region and year;
   - sheet `SECTOR_CHM_REC`: sectoral results by region and year.

   The same data is in `MODEL\OPEN_GEM_REPORT.gdx` (parameters `REPORT_MACRO`, `REPORT_SECTOR`), which can be opened in GAMS Studio or the GAMS Data Viewer. If you used Option 1, the full model data is also in `MODEL\output.gdx`.
7. **Compare scenarios (optional).** Change `scen_name` (for example to `CHM_REC_INV`), re-run, and a new pair of sheets named after that scenario is added to the report workbook. Use `scen_type = "0"` for the baseline (`BASE`).

If the run stops early, check that the GTAP files are in place with the date set in `GTAPDate` in `MODEL\01_Database.gms`, and that `gdxxrw` can run (Excel installed, files not open in Excel).
