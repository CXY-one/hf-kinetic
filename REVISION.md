# 独立复核后的七项修订

[审计报告原文](AUDIT_REPORT_GPT-6.md)保留了修订前的行号与检查结果。该文件的 SHA-256 为 `2fbc7342e234e025ca1a24028848f4469e571782536a21b04b32ef473d6ee22d`。以下说明由本仓库整理，原报告作者未对修订版另行评级。

| 编号 | 修订 | 核验位置 |
|---|---|---|
| 1 | 区分正交标架高分量 $Y_0$ 与图坐标 $Y$。由 $C^*C\to I$ 给出逆矩阵一致界。显式控制高空间 Hessian 与 $2I$ 的距离，说明小球半径与 $M$ 无关。 | [两核证明 §6](COUNTEREXAMPLE.md) |
| 2 | 更正重叠公式出处，说明仍需劈裂主项。用凹函数绝对连续性和几乎处处导数积分证明端点比较，避免对极小态处处可微的要求。 | [两核证明 §8](COUNTEREXAMPLE.md) · [劈裂 §4.2 式 (5)](SPLITTING.md) |
| 3 | 注释区分模块导入与证明项传递依赖。修改限于注释，三核命题和证明项未改。 | [Resonance.lean](three/Triad/Resonance.lean) · [上游说明](three/NOTICE.md) |
| 4 | 补充无自旋极化限定、综述作者、归档版本来源及提交时间。明确 Yang 已允许每个充分大 $M$ 选择有理形状，说明共同形状的量词。 | [查重](LITERATURE.md) · [三核导读](TRIAD.md) |
| 5 | 统一从同一候选的两轨道梯度记录选取诊断量。保留起点编号、缩放能量容差和各起点数据。 | [求解程序](scripts/coulomb3d.py) · [五个对照点](results/coulomb3d_check.json) |
| 6 | 分别保存 Davidson 的实际收敛标志、启动向量与交换扇区、Ritz 残差和独立浮点下界。保留小矩阵直接对角化。 | [数值说明](NUMERICS.md) · [结果核查](run.py) |
| 7 | 加入源码、工具链版本、工程配置与构建和审计日志的联合 SHA-256 清单。另用同名弱化模拟检验只读命令能检出修改。 | [清单](results/lean-evidence.json) · [验证器](scripts/lean_evidence.py) · [回归测试](tests/test_release.py) |

此次重新计算了 613 行三维数据，RHF 与所选 UHF 动能差逐行均未变号。其余高成本扫描使用原有记录。三核与二聚体的 Lean 验证范围、Hooke 的算子分析前提以及两核手稿的书面性质均保持不变。详见 [FORMAL.md](FORMAL.md)。
