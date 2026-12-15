# 数值结果与误差边界

全篇采用 $T_C^X=T_{\rm CI}-T_X$。数值 CI 只在选定的网格或轨道空间内近似精确基态。负值表示相应 HF 动能更大。下列计算不能给出连续全空间的误差界。三核全空间定理另见 [TRIAD.md](TRIAD.md)。

## 三维点核与裸库仑

[求解脚本](scripts/coulomb3d.py) 使用 PySCF 的原子轨道积分与双电子 Davidson 求解，不冻结轨道。物理能量单位为 Hartree，距离单位为 bohr，电子总能不含对比较双方相同的核间排斥。JSON 的 `scaled_nuclear_positions` 除以 `scale` 才是实际坐标。移去共同能量后，能量残差和补空间本征值使用缩放单位。

| 体系 | 基组 | 空间轨道数 | $T_C^{\rm RHF}$ | $T_C^{\rm UHF}$，按容差选取的解 |
|---|---|---:|---:|---:|
| $(5,4)$，$R=17/16$ | et4 | 218 | −0.015776769 | −0.015776769 |
| 同一几何 | unc-aug-cc-pV5Z | 166 | −0.015669993 | −0.015669993 |
| Yang 的 He/H/H | cc-pVQZ | 90 | −0.012548603 | −0.012548603 |
| 氢分子，$R=3$ | aug-cc-pVQZ | 92 | +0.157976015 | −0.054206104 |

两核样本的负号跨两组基函数保留，具体几何仍缺少全空间认证。He/H/H 使用 $(0,0,0),(4,\pm1.05,0)$，在 controls 中复算。氢分子的负号只出现在所列破缺 UHF 分支。

共 613 行，包含重复几何与不同基组。各行保留参数、动能、总能和诊断量。

| 数据 | 行数 | 检验内容 |
|---|---:|---|
| [check](results/coulomb3d_check.json) | 5 | 独立 Kronecker 积矩阵的直接对角化 |
| [controls](results/coulomb3d_controls.json) | 24 | 氢分子和 He/H/H |
| [scout](results/coulomb3d_scout.json) | 25 | 两核初探 |
| [tune](results/coulomb3d_tune.json) | 464 | 两核间距扫描 |
| [series](results/coulomb3d_series.json) | 16 | 电荷放大趋势 |
| [refine](results/coulomb3d_refine.json) | 18 | et2、et3 加密 |
| [lowZ](results/coulomb3d_lowZ.json) | 24 | 调整间距的低电荷两核 |
| [highL](results/coulomb3d_highL.json) | 9 | et4 增加角动量 |
| [second_basis](results/coulomb3d_second_basis.json) | 28 | 两核非收缩 cc-pV 和 aug-cc-pV 系列 |

**全局性如何检查。** 对归一化 RHF 轨道 $f$，令 $F_f=h+J_f$。比较任意归一化轨道 $u$ 与 $f$ 时，能量差等于 $2(\langle u,F_fu\rangle-\langle f,F_ff\rangle)$ 加上两密度之差的非负库仑自能。因此在同一个有限空间、精确算术下，
$$
0\le E_{\rm RHF}(f)-\inf E_{\rm RHF}
\le 2(\langle f,F_ff\rangle-\lambda_{\min}(F_f)).
$$
`RHF_dual_gap_fp` 是这个上界的浮点估值。接近零支持全局性判断，舍入会使其略负。UHF 在多初值候选间按总能择优。只有新候选比当前选择低超过 $5\times10^{-11}$ 个缩放能量单位时才更新。`UHF_selected_start` 是从 0 起算的序号。`UHF_starts` 每行依次给出相对 RHF 的缩放能量差、物理动能差、两轨道重叠模和双轨道梯度范数。所有分支的 `UHF_selected_gradient` 均取所选行末项，即 `prod` 对归一化两轨道的联合梯度范数。当 $a=b=f$ 时，其解析值为单轨道 `RHF_residual` 的 $2\sqrt2$ 倍，接近机器精度时两种算法有舍入差异。多初值搜索仍可能漏解。

**一般自旋诊断。** 对一个 Slater 外积，参考双占据振幅乘双激发振幅由两项单激发振幅的二阶子式给出。将这个 Plücker 关系代入参考态与双激发的交叉项，在半正定交换矩阵 $X$ 的本征基逐项用 $2|ab|\le |a|^2+|b|^2$，可用单激发的交换二次型控制负贡献。脚本在参考态正交补上从 $H-E_{\rm RHF}$ 的单激发块减去投影交换矩阵 $QXQ$，$Q=1-|f\rangle\langle f|$，分别计算交换对称与反对称分支的最低 Ritz 值。`GHF_complement` 仅在启用该检查时提供。Ritz 值和小残差不能认证严格谱下界。

**收敛和独立下界。** 每个 `Davidson` 项分别记录 PySCF 的 `conv`、实际启动向量、交换对称扇区、Ritz 值、重算残差、收敛阈值和独立下界估值 `lower_bound_fp`。令 $\epsilon_0=0,\epsilon_1$ 为移位并缩放后最低两个单电子本征值。因库仑排斥非负，单态与三重态的能量下界分别为 $2\epsilon_0$ 和 $\epsilon_0+\epsilon_1$。若三重态下界高于单态估值且超过预留容差，可跳过三重态迭代。该下界和是否求解分别保存在 `triplet_lower_bound_fp` 与 `triplet_solved`。

补空间两项交换修正分别作用在相互正交的单激发子空间，合算的算子范数至多为 $\|QXQ\|$。故对应扇区的保守下界可由上面的非相互作用下界再减 $E_{\rm RHF}+\|QXQ\|$ 得到，全部使用同一移位与缩放。独立界往往偏松。这些浮点比较均未向外舍入。即使 `conv=true` 且残差为零，也可能只命中某个激发态。

**交叉核验。** 五个小样本直接组装积分矩阵，物理动能与迭代结果的最大绝对差约 $4.59\times10^{-10}$ Hartree，两个氢分子点均小于 $10^{-12}$ Hartree。[复核脚本](run.py)另查能量排序、单态残差、RHF 对偶隙与动能差回算。两种实现共用有限基积分。

## 其余实验

* [格点扫描](results/hubbard_scan.json)覆盖 21,720 个二聚体参数点和 144 个四站点样本。全局复行列式的[有理数反例](results/hubbard_exact_certificate.json)另有 [Lean 证明](lean/HFKinetic/Witness.lean)。
* 一维使用 [Dirichlet 网格](scripts/continuum_1d_probe.py)，[初扫](results/continuum_1d_scan.json) 630 行，[加密](results/continuum_1d_probe.json) 36 行。下表取 $[-9,9]$、575 内点，保留全部 575 个网格轨道。参数为脚本中 `pair` 的 $(W,w,d,\mathrm{bias},\mathrm{bar})$，软化参数或高斯宽度为 0.65。所列三点的 UHF 最低候选与 RHF 的动能差在显示精度内一致。

| 相互作用 | 势参数 | 耦合 $g$ | $T_C^{\rm RHF}$ |
|---|---|---:|---:|
| 软库仑 | $(4,1,1.2,0.8,0)$ | 1 | −0.07430475 |
| 高斯 | $(4,1,1.2,1.1,0)$ | 1.5 | −0.07926201 |
| 接触 | $(4,1,1.6,0.15,0)$ | 0.25 | −0.03830265 |

* [径向三维](results/radial3d.json)共 12 行，耦合部分波最高 $\ell=8$，全部呈 RHF 负号。UHF 仅优化径向轨道并作角向诊断，未作一般非径向 UHF 全局优化。[独立径向常数积分](results/radial_constants.json)在 44 与 76 位精度下最大相对变化约 $8.1\times10^{-44}$，精度比较不构成严格误差界。
* [Hooke 探针](results/hooke_probe.json)包括 57 个径向网格和 17 个分离高斯试探。径向样本的 RHF 差均为正。高斯试探只用于寻找破缺线索。

审计修订时重跑三维 613 行，共 890 次 Davidson 调用，`conv=false` 为 0 次。各行 RHF 和所选 UHF 动能差与修订前符号一致。按相同参数逐行比较，动能差的最大绝对变化约 $3.18\times10^{-5}$ Hartree，对应 $M=5000$ 的 et4 行。另有 1D、格点和径向数据沿用此前计算。命令见 [README](README.md)。
