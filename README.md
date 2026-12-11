# STPGS: Structure-Tensor Phase-Gradient Stacking

MATLAB implementation of **Structure-Tensor Phase-Gradient Stacking (STPGS)** for active-landslide detection in InSAR data.

Chinese version: [README_zh.md](README_zh.md).

STPGS uses only two orthogonal symmetric wrapped-phase differences (east–west and north–south), circular stacking, a structure tensor, eigenvalue-derived main amplitude, directional coherence, a spatial penalty, weighted fusion, median filtering, and P1/P99 normalization. It does not use phase unwrapping, training samples, or a deep-learning detector.

This repository contains the STPGS-only code path.

## Requirements

- MATLAB R2020b or newer
- Image Processing Toolbox (`fspecial`, `imfilter`, `medfilt2`, `stdfilt`, `fspecial`)
- Mapping Toolbox (`georefcells`, `geotiffwrite`) for the real-data GeoTIFF output

The simulation experiment additionally needs the files under `data/simulation/` (tracked with Git LFS).

## Quick start

```matlab
cd STPGS_github
run_stpgs          % simulation experiment
run_stpgs('sim')   % same as above
run_stpgs('real')  % real Sentinel-1 experiment
```

`run_stpgs` adds `src/` to the MATLAB path, reads `src/config/stpgs_config.m`, and dispatches to the simulation or real-data entry point.

## Repository layout

```text
STPGS_github/
├── run_stpgs.m
├── src/
│   ├── config/stpgs_config.m
│   ├── simulation/run_stpgs_simulation.m
│   ├── real/run_stpgs_real.m
│   ├── core/
│   │   ├── stpgs_core.m
│   │   └── normalize_response.m
│   ├── metrics/
│   │   ├── pgs_prepare_evaluation.m
│   │   ├── pgs_evaluate.m
│   │   ├── pgs_paired_nrmse.m
│   │   ├── ranking_curve.m
│   │   ├── partial_auc.m
│   │   └── unit_scale.m
│   ├── io/
│   │   ├── clean_phase_pair.m
│   │   ├── discover_phase_files.m
│   │   ├── detect_phase_format.m
│   │   ├── read_wrapped_phase.m
│   │   ├── validate_gamma_size.m
│   │   ├── read_gamma_mli_par.m
│   │   ├── read_gamma_dem_par.m
│   │   ├── read_gamma_lut.m
│   │   ├── read_gamma_float32.m
│   │   └── read_mean_coherence.m
│   ├── geo/
│   │   ├── make_geo_rasterref.m
│   │   ├── write_numeric_geotiff.m
│   │   └── set_geotiff_nodata.m
│   ├── plot/
│   │   ├── save_response_png.m
│   │   ├── save_geo_png.m
│   │   ├── save_diag_png.m
│   │   └── blue_white_red.m
│   └── utils/delete_if_exists.m
├── data/
│   ├── simulation/
│   │   ├── sim_interferograms.mat
│   │   ├── truth_reference.mat
│   │   ├── sim_config.mat
│   │   ├── network_selection.mat
│   │   ├── noise_diagnostics.mat
│   │   ├── pair_network.csv
│   │   ├── acquisition_network.csv
│   │   ├── component_statistics.csv
│   │   ├── sim_overview.png
│   │   └── README.md / README_zh.md
│   └── real/README.md / README_zh.md
├── results/
│   ├── simulation/
│   └── real/
├── README.md
└── README_zh.md
```

## Simulation experiment

Input files:

![Simulation data overview](data/simulation/sim_overview.png)

The overview shows one wrapped interferogram and the simulated deformation, topographic residual, atmospheric, noise, LOS-rate, and DEM components.

- `data/simulation/sim_interferograms.mat`: 288 wrapped interferograms on a 500 × 500 grid, plus `meta`, `deformation_phase_ts`, and related fields.
- `data/simulation/truth_reference.mat`: truth mask and truth boundary.

The simulation run:

1. Applies STPGS to the wrapped interferograms.
2. Applies the same operator to the clean deformation-only phase time series to obtain the NRMSE reference.
3. Evaluates CNR, NRMSE, AP, and RecallAtFPR with the truth mask.
4. Writes `results/simulation/STPGS_simulation.mat`, `STPGS_simulation_metrics.csv`, and `STPGS_simulation_response_norm.png`.

Expected values with the supplied data and default parameters:

```text
CNR         9.0491
NRMSE       0.0585
AP          0.9326
RecallAtFPR 0.6937
```

Default parameters are `step_size = 3`, `tensor_window = 5`, `coherence_power = 0.8`, and 3 × 3 median filters.

## Real-data experiment

The real Sentinel-1 data are not included in this repository.

The real run reads the same wrapped interferograms used by the manuscript, applies STPGS on the 1000 × 1000 radar grid, geocodes the response with the GAMMA lookup table, and writes:

- `results/real/STPGS_normalized.tif`
- `results/real/STPGS_response.png`
- `results/real/STPGS_real.mat`

By default the coherence mask is **off**, matching the original real-data run. To enable it, set `cfg.real.coherence_mask_enable = true` in `src/config/stpgs_config.m`; the threshold is 0.50 and the minimum observation count is 5. The mask is applied to the response only; it does not modify the input phase or the STPGS core.

## Included results

`results/` contains one default run generated with the code and data described above:

- `results/simulation/STPGS_simulation.mat`
- `results/simulation/STPGS_simulation_metrics.csv`
- `results/simulation/STPGS_simulation_response_norm.png`
- `results/real/STPGS_normalized.tif`
- `results/real/STPGS_response.png`
- `results/real/STPGS_real.mat`

The real-data outputs were generated with the Sentinel-1 inputs described in `data/real/`; those inputs themselves are not included.

## Configuration

All paths and parameters are in `src/config/stpgs_config.m`. Paths are resolved from the repository root:

- `cfg.data_dir`: `data/`
- `cfg.sim_data_file`: `data/simulation/sim_interferograms.mat`
- `cfg.truth_file`: `data/simulation/truth_reference.mat`
- `cfg.real_data_dir`: `data/real/`
- `cfg.output_dir`: empty by default, so results go to `results/simulation` or `results/real`

To use real data in another location, set `cfg.real_data_dir` to that directory.

## Simulation data and Git LFS

`data/simulation/sim_interferograms.mat` is about 447 MB. The repository includes a `.gitattributes` file that routes `*.mat`, `*.tif`, `*.tiff`, `*.png`, and `*.jpg` through Git LFS.

Before the first commit:

```bash
git lfs install
git add .gitattributes
git add data src run_stpgs.m README.md README_zh.md
git commit -m "Initial STPGS release"
```

If Git LFS is not available, do not commit the large `.mat` file directly; use a release asset or an external data repository instead and update `cfg.sim_data_file`.

## Notes

- The simulation response and metrics in this repository reproduce the values in the manuscript.
- The real-data result is a normalized STPGS response, not a segmented landslide inventory. Landslide boundaries in the manuscript figures are expert interpretations.
- The code uses row 1 as the northern edge for display and for the geographic output; the GeoTIFF is written north-up.
- The entry point is `run_stpgs.m`.
