# 原命题、既有反例与查重范围

截至 2026-12-15（新加坡时间）。**已有公开的三维实空间、裸库仑、无自旋破缺反例。** 其中 Fei 的四中心形式化在本机复建通过。本轮不主张最先证伪。文献检索与程序验证对应不同证据，未作穷尽性或同行评审结论。

## 原文如何界定问题

* Crisostomo、Levy、Burke，[J. Chem. Phys. 157, 154106 (2022)](https://doi.org/10.1063/5.0105684)，核对了 [arXiv:2206.11372v4](https://arxiv.org/abs/2206.11372) 与 [作者存档](https://dft.uci.edu/pubs/CLB22.pdf)。引言限于无磁场、非相对论、无自旋极化且无对称性破缺的情形。式 (7) 明确比较固定外势下两个极小态的动能。式 (8) 给出密度差的维里项，结论段限定连续实空间和库仑电子排斥，尤其关注纯核库仑吸引。Hooke 原子与近核合并至近平衡的氢分子是数值检验。
* Crisostomo 等九人合著的 [Seven useful questions in density functional theory](https://doi.org/10.1007/s11005-023-01665-z)，另见 [arXiv:2207.05794](https://arxiv.org/abs/2207.05794)。本地指定 PDF 的第 10–11 页已读。式 (48)–(49) 是同一密度的受限搜索，式 (52)–(55) 是固定外势问题。第 11 页图 2 的横轴仅到 1 Å。不能据此推断任意长键或破缺态。
* 单中心 $v=-Z/r$ 时 $T_C^{\rm HF}=E_{\rm HF}-E\ge0$。固定分子几何时，共同伸缩参数 $R$ 下 $T_C^{\rm HF}=C+RC'$，$C=E_{\rm HF}-E$。经典核间能相消。若两条能量曲线在同一几何的伸缩方向均驻定，结论成立。仅一条曲线驻定不保证另一条驻定。见原文式 (25)。

## 2026 年公开反例及其核验

| 来源与可定位版本 | 实际范围 | 本轮检查 |
|---|---|---|
| [hyperammonemia 公开仓库](https://github.com/hyperammonemia/hartree-fock-kinetic-witness/tree/72cdb9d4ffee96e9950abc108c72ac92d5817945)，11 月 25 日 20:33:42 UTC（新加坡 26 日） | 径向限域、远尾高频调制、逆构造轨道，目标为全自旋唯一闭壳层 | 读了 [解析推导](https://github.com/hyperammonemia/hartree-fock-kinetic-witness/blob/72cdb9d4ffee96e9950abc108c72ac92d5817945/continuum-witness.md)、审阅和范围说明。作者明确完整的连续形式化尚未闭合 |
| Felix Dongting Fei，[11 月 28 日首个 Zenodo 记录](https://doi.org/10.5281/zenodo.24629774)，[12 月 2 日归档](https://doi.org/10.5281/zenodo.24751095)，[GitHub](https://github.com/felixfei-research/hartree-fock-kinetic-energy/tree/bf9a8fdc7e2da840493507e7551129034e34aa7f) | 四中心 $(2M,M,M,M)$，有理形状，所有充分大整数 $M$，全空间、自旋单态、唯一闭壳层、严格负动能差。低电荷 He/H/H/H 是另外的有限基组结果 | 核对正文定理 2.1、附录、补充 S1 和物理定义。软件版本 1.0.1 见归档 [CITATION.cff](vendor/fei/CITATION.cff)，12 月 2 日记录的版本字段为空。归档 132 份 Lean 文件、3 份配置逐字节相同，127 个研究模块在本机重新编译。见 [审计](results/external-fei-check.json) 与 [最终命题](results/external-fei-statement.txt) |
| Xiuzhi Yang，[12 月 1 日 v1.0](https://doi.org/10.5281/zenodo.24720823)，[12 月 10 日 v1.1](https://doi.org/10.5281/zenodo.25061617)，[GitHub](https://github.com/HandsomeSteven666/hartree-fock-kinetic-energy-counterexample/tree/fe8dcb528a3a4959706dd4ad8aac9df32611b3a0) | 三核 $(3M,2M,2M)$，原子与双核簇近共振，二阶相关系数结合几何导数得到任意绝对差。§5 式 (5.4)–(5.8) 和 Remark 5.1 对每个充分大的 $M$ 可取有理 $\widehat d(1/M)$，允许形状随 $M$ 变化。另有固定平滑限域势、球对称构造、分拆为单位电荷及解离氢分子的破缺分支 | 读了正文定理 1.1、§2–5、附录及仓库补充材料。两版三核论文与 GitHub PDF 的 MD5 均为 3c92a63ce457857080e9d97bc6dc210e。He/H/H 数值候选已[复算](results/coulomb3d_controls.json)。原稿说明其存在定理不提供经认证的具体小电荷几何 |

同一问题的不同版本不能重复记作独立发现。单靠预印本题名无法判定正确性。四中心所核对的是 Lean 中的具体定义及依赖。三核的本轮扩展采用 Fei 的连续分析库，对一般许可电荷比及任意给定的绝对裕量，证明存在对所有充分大 $M$ 共同的有理形状，见 [来源声明](three/NOTICE.md)。在本次已看材料中未找到与本轮两核渐近族、一般三核量词、固定相对裕量或 Hooke 全正频率 RHF 定理完全相同的证明。此句不构成优先权认定。

## 可识别的直接引用

以出版 DOI 和 arXiv 两个标识交叉查。下面合并了 [Semantic Scholar](sources/s2.json) 的六条与 [OpenCitations](sources/oc.json) 的五条，后五条均可按 DOI 匹配到六条之中。年份优先用正式出版年份。

| 年份 | 引用文献 | 与目标的关系 |
|---|---|---|
| 2023 | [Seven useful questions](https://doi.org/10.1007/s11005-023-01665-z) | 问题 6，引用 [122]，重新提出问题。预印本始于 2022 |
| 2023 | [Contactium](https://doi.org/10.1063/5.0150523) | 接触模型的自然轨道、非相互作用动能，文中的真实动能发散，不给出本题的裸库仑界 |
| 2023 | [Graf 与 Thom](https://doi.org/10.1021/acs.jctc.3c00441) | 密度校正 DFT 的动能指标，正文引文 77 讨论未找到现实反例 |
| 2024 | [Scott 等](https://doi.org/10.1103/PhysRevB.109.195120) | 系综 DFT 条件，引用 [50]、[55] 讨论传统与固定密度比较及格点异常 |
| 2024 | [Leveraging Machine Learning to Overcome Limitations in Quantum Algorithms](https://arxiv.org/abs/2412.11405) | 正文 [26] 为 HF 方法背景 |
| 2025 | [Er:YAG laser parameters](https://doi.org/10.2351/7.0001777) | 出版商 [Crossref 元数据](sources/laser.json) 的第 36 条参考文献含本 DOI。主题无关，只核对元数据 |

**覆盖缺口。** [Crossref](sources/cr.json) 返回被引数 6，[OpenAIRE](sources/openAIREold.json) 计 5，[Europe PMC](sources/eup.json) 计 1。[OpenAlex W4297879066](https://openalex.org/W4297879066) 的[条目快照](sources/oa.json)计 8，按年为 2022 年 1、2023 年 3、2024 年 2、2025 年 1、2026 年 1。正向列表接口多次返回 HTTP 429，收尾时复查仍限额。没有将差数直接指认为特定文章，尤其未确认其 2026 年条目的身份。两份 Zenodo 反例由题名与仓库另链查得。另查了 [Question 6 所在综述的引文](sources/open30.json)、[二聚体后续](sources/gp-citing.json) 和 [MP 工作后续](sources/opgp.json)。未能逐一全文核验所有后续引用。

## 离散先例和符号

Giarrusso、Pribram-Jones，[JCP 157, 054102 (2022)](https://doi.org/10.1063/5.0097095)，[原文](https://arxiv.org/abs/2204.11952) 式 (11)、图 3 及正文明确用 RHF。跃迁只体现离域，非对称偏置与排斥竞争。精确态在向双占过渡时可以比平均场更离域。相同站点密度的最小跃迁与此处的固定偏置不同。大偏置过渡区已有负值报告。该文讨论 UHF 的必要性，不能把图 3 直接解读为全部行列式的证书。作者 [2023 年 MP 及固定密度连接研究](https://doi.org/10.1021/acs.jctc.3c00529) 讨论不同连接路径。[Loos 与 Giarrusso 的激发态工作](https://arxiv.org/abs/2412.14945) 也有不同的极小化问题。四站点开放链用本地 [扫描](DISCRETE.md) 作对照，未确认一项文献中的全参数链定理。

Fei 引用 [Baerends 与 Gritsenko (1997)](https://doi.org/10.1021/jp9703768) 的金属羰基化合物不完全 CI 结果。本轮只核实书目信息及二手引述，未取得可靠全文逐表确认，未列为严格反例。双中心一电子劈裂是经典结果，可对照 [Čížek 等](https://doi.org/10.1103/PhysRevA.33.12) 和 [Gniewek–Jeziorski 式 (2)](https://arxiv.org/abs/1406.1905)，后者的交换劈裂符号与本文正半隙相反。闭壳层高电荷唯一性另有[原子先例](https://arxiv.org/abs/1012.5179)。

## 检索可复查性

GitHub REST 仓库查询用名称、描述和 README，保存[首轮 9 组](sources/gh-queries.json)与[追加 8 组](sources/gh-followup.json)，包括完整题名片段、作者组合、DOI、arXiv、Hooke、Hubbard 和反例相关词。仅搜 DOI 和 arXiv 号均为零，改用题名和作者找到了上述三库。追加查询中一条无关仓库描述包含本地路径，发布副本已作遮蔽。宽泛查询只取首批，未遍历未索引源码和私有库。另有 [DataCite](sources/datacite-extended.json)、[归档版本信息](sources/dcname.json)、[固定提交下载记录](sources/primary_fetch.json)。后者保留了一项失败的 Zenodo 关键词请求，单独按编号读取的版本与文件检验均已完成。
