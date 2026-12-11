# STPGS：结构张量相位梯度堆叠

**Structure-Tensor Phase-Gradient Stacking（STPGS）** 的 MATLAB 实现，用于 InSAR 数据中的活跃滑坡检测。

STPGS 仅使用东—西、南—北两个正交方向的对称缠绕相位差，经过圆周堆叠、结构张量构建、特征值分解、方向一致性、空间惩罚、加权融合、中值滤波和 P1/P99 归一化，得到连续的相位梯度响应。该方法不使用相位解缠、训练样本或深度学习检测器。

本仓库只保留 STPGS 本身的代码。

英文版说明见 [README.md](README.md)。

## 运行环境

- MATLAB R2020b 或更高版本
- Image Processing Toolbox（`fspecial`、`imfilter`、`medfilt2`、`stdfilt`）
- Mapping Toolbox（`georefcells`、`geotiffwrite`），用于真实实验的 GeoTIFF 输出

模拟实验还需要 `data/simulation/` 下的数据文件，这些文件使用 Git LFS 管理。

## 快速开始

```matlab
cd STPGS_github
run_stpgs          % 默认运行模拟实验
run_stpgs('sim')   % 模拟实验
run_stpgs('real')  % 真实 Sentinel-1 实验
```

`run_stpgs` 会自动把 `src/` 加入 MATLAB 路径，读取 `src/config/stpgs_config.m`，然后调用模拟或真实实验入口。

## 目录结构

```text
STPGS_github/
├── run_stpgs.m
├── README.md
├── README_zh.md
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
└── results/
    ├── simulation/
    └── real/
```

## 模拟实验

输入文件：

![模拟数据总览](data/simulation/sim_overview.png)

图中展示一幅缠绕干涉图以及模拟的形变、地形残差、大气、噪声、LOS 形变速率和 DEM 分量。

- `data/simulation/sim_interferograms.mat`：500 × 500 网格上的 288 幅缠绕干涉图，以及 `meta`、`deformation_phase_ts` 等字段。
- `data/simulation/truth_reference.mat`：真值掩膜、真值边界及相关真值场。

模拟实验执行以下步骤：

1. 对缠绕干涉图应用 STPGS；
2. 对仅含形变的纯相位时间序列应用同一算子，得到 NRMSE 的参考响应；
3. 结合真值掩膜计算 CNR、NRMSE、AP 和 RecallAtFPR；
4. 输出 `results/simulation/STPGS_simulation.mat`、`STPGS_simulation_metrics.csv` 和 `STPGS_simulation_response_norm.png`。

使用仓库自带数据和默认参数时，预期结果为：

```text
CNR         9.0491
NRMSE       0.0585
AP          0.9326
RecallAtFPR 0.6937
```

默认参数为 `step_size = 3`、`tensor_window = 5`、`coherence_power = 0.8`，并使用 3 × 3 中值滤波。

## 真实实验

真实 Sentinel-1 数据未放入本仓库。

真实实验读取论文使用的同一批缠绕干涉图，在 1000 × 1000 雷达网格上计算 STPGS 响应，再通过 GAMMA 查找表进行地理编码，输出：

- `results/real/STPGS_normalized.tif`
- `results/real/STPGS_response.png`
- `results/real/STPGS_real.mat`

默认关闭相干性掩膜，与原始真实实验设置一致。如需启用，在 `src/config/stpgs_config.m` 中设置：

```matlab
cfg.real.coherence_mask_enable = true;
```

阈值为 0.50，最小观测数为 5。掩膜只作用于响应输出，不修改输入相位，也不改变 STPGS 核心计算。

## 已包含结果

`results/` 中包含一次默认运行的结果：

- `results/simulation/STPGS_simulation.mat`
- `results/simulation/STPGS_simulation_metrics.csv`
- `results/simulation/STPGS_simulation_response_norm.png`
- `results/real/STPGS_normalized.tif`
- `results/real/STPGS_response.png`
- `results/real/STPGS_real.mat`

真实实验结果由 `data/real/` 中说明的 Sentinel-1 输入生成，但这些输入数据本身未放入仓库。

## 参数配置

所有路径和参数集中在 `src/config/stpgs_config.m`，默认路径均相对于仓库根目录：

- `cfg.data_dir`：`data/`
- `cfg.sim_data_file`：`data/simulation/sim_interferograms.mat`
- `cfg.truth_file`：`data/simulation/truth_reference.mat`
- `cfg.real_data_dir`：`data/real/`
- `cfg.output_dir`：默认为空，结果写入 `results/simulation` 或 `results/real`

如果真实数据放在其他位置，只需把 `cfg.real_data_dir` 指向该目录。

## 模拟数据与 Git LFS

`data/simulation/sim_interferograms.mat` 约 447 MB。仓库中的 `.gitattributes` 已将 `*.mat`、`*.tif`、`*.tiff`、`*.png`、`*.jpg` 交给 Git LFS 管理。

首次提交前执行：

```bash
git lfs install
git add .gitattributes
git add data src run_stpgs.m README.md README_zh.md
git commit -m "Initial STPGS release"
```

如果无法使用 Git LFS，不要把大 `.mat` 文件直接提交到普通 Git 仓库；建议改用 GitHub Release 附件或外部数据仓库，并相应修改 `cfg.sim_data_file`。

## 说明

- 本仓库的模拟响应和指标可复现论文中的对应数值。
- 真实数据结果是归一化 STPGS 响应，不是分割后的滑坡编目。论文图中的滑坡边界为专家解译结果，不是本代码的输出。
- 显示和地理编码输出均以第 1 行为北边，GeoTIFF 为北向上。
- 统一入口为 `run_stpgs.m`。
