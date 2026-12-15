# 形式化范围与复核记录

**三核全空间反例和有限二聚体反例已端到端核验。** Hooke 原子的 Lean 结论以实数不等式为入口。连续算子的变分估计由书面证明提供。所有项目均须按实际定义和量词理解。

## 可直接查验的命题

| 证据 | 源码入口 | 所得结论及边界 |
|---|---|---|
| 三核，端到端 | [Physical.lean](three/Triad/Physical.lean) 的 `Triad.Ratio.three_centres` | 固定有理形状、充分大的每个整数倍、三颗互异整数核。含全空间精确态、全复自旋 HF 极小态的存在证书、闭壳层达到全局最低能及所有极小态的统一动能界。 |
| 三核，端到端 | [Result.lean](three/Triad/Result.lean) 的 `Triad.any_ratio`、`Triad.counterexample_432`、`Triad.not_fixedFieldLaw` | 分别给出通用电荷比、$4:3:2$ 放大族和固定外势普适律的否定。输入只有整数关系和目标正性，特例与否定定理没有外加分析假设。[定义及量词](TRIAD.md)可逐层回查。 |
| 四核，既有证明和本地推论 | [原证书](vendor/fei/Research/HFFullCounterexample.lean)、[本地推论](three/Triad/FourCentre.lean) | Fei 既有四核证明已复建。`CLB.restrictedAttains`、`CLB.uniform_all_pairs`、`CLB.not_law` 将全自旋证书用于闭壳层和所有极小态。[单独副本](external/CLB.lean)与工程内推论逐字节一致。 |
| 二聚体，端到端 | [Fermion](lean/HFKinetic/Fermion.lean)、[Global](lean/HFKinetic/Global.lean)、[Witness](lean/HFKinetic/Witness.lean) 的 `HFKinetic.rational_dimer` | 六个复振幅含平行自旋扇区。由外积的 Plücker 关系与平方和得到全局变分界，给出精确态和全局 HF 态，跃迁差为 $-66032/990089$。模型是有限 Hubbard 二聚体。 |
| 有限模型和实数推论 | [Witness](lean/HFKinetic/Witness.lean) 的 `two_centre_limit`、`concentration_dimer` 及 [Transfer](lean/HFKinetic/Transfer.lean) | 有限模型的根隔离、占据界、标量投影误差与动能传递。两核连续模型如何满足这些界仍依赖书面分析。 |
| Hooke，代数部分 | [HookeForms](lean/HFKinetic/HookeForms.lean)、[Hooke](lean/HFKinetic/Hooke.lean) | `envelope_separation` 证明正参数范围的包络分离。`from_analytic_bounds` 明列精确侧与 RHF 侧所需界并推出严格正号。它没有定义或求解连续 Hooke 算子。 |

三核工程使用 [Fei 归档](https://doi.org/10.5281/zenodo.24751095)的连续分析库。导入的谱理论、变分极小、正则性、耦合展开和余项结论由库中定理提供。改写范围见 [NOTICE](three/NOTICE.md)。从全自旋极小性与闭壳层代表推及 RHF、UHF 的子类包含论证见 [TRIAD.md](TRIAD.md)，没有另设两套同名算子定理。形式化本身不验证研究优先权，也不保证有限小电荷达到了存在定理的阈值。

## 书面与数值部分

* [Hooke 全频率 RHF](HOOKE.md) 使用连续变分、径向分离、Temple 不等式和矩估计。两套 Python 精确算术分别复核 13 个比较项和 2,509 个系数，见 [FLINT](results/hooke_certificate.json) 与 [Fraction](results/hooke_independent.json)。Lean 使用 12 个有限区间证书和强耦合尾部证明，部分比较裕量与 Python 不同，未声称两者逐式相同。
* [Hooke 低频破缺](HOOKE_UHF.md)、[两核](COUNTEREXAMPLE.md)、[劈裂](SPLITTING.md)、[显式估计](EXPLICIT.md)、[相对界](RELATIVE.md)、[光滑势](SMOOTH.md)和[球对称势](RADIAL.md)的连续结论均为书面推导，尚未端到端形式化。主三核定理不依赖这些文档。
* [数值报告](NUMERICS.md)中的网格、基组、部分波、多初值优化和高精度积分均为计算证据，不提供全空间截断误差证书。

## 构建和公理

| 工程 | Lean | 分别打印公理的不同名称 | 审计声明数 | 其中定理条目 | 原始记录 |
|---|---|---:|---:|---:|---|
| [HFKinetic](lean/HFKinetic.lean) | 4.19.0 | 72 | 1,512 | 1,226 | [构建](results/lean-build.txt) · [审计](results/lean-audit.txt) |
| [Triad](three/Triad.lean) | 4.24.0 | 53 | 156 | 99 | [构建](results/three-build.txt) · [审计](results/three-audit.txt) |
| [Fei 原库](vendor/fei/Research.lean) | 4.24.0 | 另行批量审计 | 5,746 | 4,427 | [构建](results/external-fei-build.txt) · [审计](results/external-fei-axioms.txt) · [比对](results/external-fei-check.json) |

本地两工程的 `lake --wfail build` 和 `lake env lean -DwarningAsError=true Audit.lean` 均已通过，最终构建零警告，未发现 `sorry`、自设公理或非标准传递公理。公开定理的 `#print axioms` 位于各工程的顶层入口文件，输出在构建日志内。四核推论有 5 个重复输出，按名称去重。两个 [4.19 审计器](lean/Audit.lean)和 [4.24 审计器](three/Audit.lean)分别遍历对应模块前缀下的全部声明，包括私有证明和编译器生成项。上表的定理条目含内部辅助定理，不能当作独立研究成果数。传递公理并集仅为 `propext`、`Classical.choice` 和 `Quot.sound`。

原库共 127 个研究模块，重建通过 2,958 个任务。压缩包 SHA-256、132 个 Lean 文件及 3 个配置文件的比对见[记录](results/external-fei-check.json)。早期 4.19 审计曾检出编译器辅助声明的额外依赖，现将相关纯数学定义及其生成器显式设为 `noncomputable`，保留全声明审计。

## 重现与审计边界

[两套工程的源码、工具链版本文件、Lake 配置、依赖锁和证据日志](results/lean-evidence.json)以原始字节的 SHA-256 共同登记。清单含上游 Lean 源码。`python -B run.py --check` 在解析历史日志前比较文件集合与摘要，可发现保留定理名却改动命题的情况。清单没有数字签名，若源文件与清单同时被替换，单靠此检查不能保证来源真实。它也不验证本机编译器二进制文件。

`python -B run.py --lean` 对两套本地工程分别执行严格构建和全声明审计，允许测试修改后的源码，不自动改写已发布的 Lean 清单与构建日志。重放日志写到本地 `work/replay-*.txt`。上游原库的独立全构建和审计记录随仓库保存，三核重建会编译所需的上游模块。若本机另有 `work/feizip.zip`，程序也校验归档 SHA-256 并逐一比对 135 个文件。普通源码包直接通过清单验证已随附的上游副本。

详见[复现说明](REPRODUCE.md)、[审计修订](REVISION.md)与[验证记录](results/verification.json)。[原始审计报告](AUDIT_REPORT_GPT-6.md)中的行号、临时目录和统计对应修订前的快照。
