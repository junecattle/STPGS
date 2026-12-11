# Simulation data

Chinese version: [README_zh.md](README_zh.md).

Files used by `run_stpgs('sim')`:

- `sim_interferograms.mat`: 288 wrapped interferograms and the simulation metadata.
- `truth_reference.mat`: truth mask, truth boundary, and truth fields used by the evaluation.
- `sim_config.mat`: simulation configuration.
- `network_selection.mat`: selected interferometric network.
- `noise_diagnostics.mat`: noise diagnostics.
- `pair_network.csv`: 288 interferogram pairs.
- `acquisition_network.csv`: 121 acquisition dates and baseline information.
- `component_statistics.csv`: statistics of the simulated deformation, atmosphere, and noise components.
- `sim_overview.png`: visual overview of one wrapped interferogram and the simulated phase components, LOS rate, and DEM.

![Simulation data overview](sim_overview.png)

The overview shows the wrapped phase of one pair, the deformation phase, the topographic residual, the atmospheric phase, the noise phase, the LOS deformation rate, and the real DEM used in the simulation. The two files required by the code are `sim_interferograms.mat` and `truth_reference.mat`; the other files document how the simulation was generated.

`sim_interferograms.mat` is stored with Git LFS. Run `git lfs install` before cloning.
