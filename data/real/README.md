# Real-data folder

Chinese version: [README_zh.md](README_zh.md).

The Sentinel-1 real-data experiment is not included in this repository because the GAMMA products are large and are not redistributed here.

## Required data

- `diff_dir2/*.adf.diff` — GAMMA wrapped differential interferograms. The reader accepts float32 real or complex data, depending on file size.
- `diff_dir2/*.adf.cc` — optional coherence files, used only when the coherence mask is enabled.
- `MLI/20220809.mli.par` — GAMMA MLI parameter file for the radar grid.
- `DEM/20220809.lt_fine` — GAMMA range/azimuth lookup table for the same radar geometry.
- `DEM/seg_SRTM.dem.par` — GAMMA DEM parameter file for the geographic frame.

## File structure

```text
data/real/
├── diff_dir2/
│   ├── *.adf.diff
│   └── *.adf.cc          % optional, coherence mask
├── MLI/
│   └── 20220809.mli.par
└── DEM/
    ├── 20220809.lt_fine
    └── seg_SRTM.dem.par
```

Real-data paths are configured in `src/config/stpgs_config.m`; the names above are the defaults.

With the default configuration, `run_stpgs('real')` writes to `results/real/`:

- `STPGS_normalized.tif`
- `STPGS_response.png`
- `STPGS_real.mat`

The response is not a segmented landslide inventory; black outlines in the manuscript figures are expert interpretations, not output of this code.
