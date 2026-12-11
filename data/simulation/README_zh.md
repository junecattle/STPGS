# 模拟数据

`run_stpgs('sim')` 使用以下文件：

- `sim_interferograms.mat`：288 幅缠绕干涉图及模拟元数据。
- `truth_reference.mat`：评价所用的真值掩膜、真值边界和真值场。
- `sim_config.mat`：模拟配置。
- `network_selection.mat`：选取的干涉网络。
- `noise_diagnostics.mat`：噪声诊断信息。
- `pair_network.csv`：288 个干涉对。
- `acquisition_network.csv`：121 个观测时刻及基线信息。
- `component_statistics.csv`：模拟形变、大气和噪声分量的统计结果。
- `sim_overview.png`：模拟数据总览，包括一幅缠绕干涉图及模拟的相位分量、LOS 形变速率和 DEM。

![模拟数据总览](sim_overview.png)

图中依次展示一个干涉对的缠绕相位、形变相位、地形残差、大气相位、噪声相位、LOS 形变速率和模拟所用真实 DEM。代码运行必需的文件是 `sim_interferograms.mat` 和 `truth_reference.mat`；其余文件用于说明模拟数据的生成过程。

`sim_interferograms.mat` 使用 Git LFS 存储。克隆仓库前请先运行 `git lfs install`。

英文版见 [README.md](README.md)。
