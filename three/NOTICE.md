# 三核工程来源与改动

本目录使用 Felix Dongting Fei 的 [A Coulombic Disproof of the Hartree–Fock Kinetic-Energy Conjecture](https://doi.org/10.5281/zenodo.24751095)。软件版本 1.0.1 来自[归档引用文件](../vendor/fei/CITATION.cff)。原始代码按 [Apache 2.0](LICENSE-Fei) 使用。详见[上游许可](../vendor/fei/LICENSE)与[原始文件比对](../results/external-fei-check.json)。

* [vendor/fei](../vendor/fei) 保存归档中 132 个 Lean 源文件、3 份工程配置、许可证和引用文件。127 个研究模块包含全空间谱、正则性、变分、局部坐标和能量展开等证明。上游论文、运行日志目录、归档内辅助 Python 程序及本机缓存不作为此源码副本的一部分发布。
* Geometry、Resonance、Detuned、Drop、Margin、Physical、Restricted、Result 处理本轮三核几何和量词。Resonance、Drop、Physical 改写了 Fei 的平衡、试探态连续搬移、缩放和对称性证明。具体出处见文件头。
* [Geometry.lean](Triad/Geometry.lean) 导入 `Research.HFFullCounterexample`。四核反例结论未进入三核主定理的证明依赖，相关检查见[复核报告](../AUDIT_REPORT_GPT-6.md) §3.3。[FourCentre.lean](Triad/FourCentre.lean) 是单独的四核推论，与 [external/CLB.lean](../external/CLB.lean) 相同。
* 两套本地审计器均改写自 Fei 的 [BatchAxiomAudit.lean](../vendor/fei/BatchAxiomAudit.lean)，改动为选择本工程模块。4.19 的数学证明不依赖 Fei 研究库。
* [Xiuzhi Yang](https://doi.org/10.5281/zenodo.25061617) 已给出三核 $3:2:2$ 的任意绝对差额构造，允许形状随放大倍数变化。本轮整数电荷比与共同有理形状的限定见 [TRIAD.md](../TRIAD.md)。
