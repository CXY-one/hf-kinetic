# Hartree–Fock 动能能否超过精确基态动能？

[English](README.en.md) · [完整复现](REPRODUCE.md) · [形式化边界](FORMAL.md) · [审计与修订](REVISION.md)

**可以。** 对固定核位置的三维两电子裸库仑体系，即使全局 Hartree–Fock 极小态是无破缺的闭壳层，动能也能严格超过精确基态动能。普适不等式 $T_C^{\rm HF}[v]\ge 0$ 已被证伪。

[Fei 的四核反例](https://doi.org/10.5281/zenodo.24751095)和 [Yang 的三核手稿](https://doi.org/10.5281/zenodo.25061617)已有公开记录。本轮复建了 Fei 的证明，在其连续分析库上完成了一般许可整数电荷比的三核 Lean 证明。Yang §5 已可对每个充分大 $M$ 选择有理形状，允许形状随 $M$ 变化。本仓库给出对所有充分大 $M$ 共同的有理形状。**不主张首次证伪。** 截至 2026-12-15 的[查重记录](LITERATURE.md)列出了可核实的文献、仓库和检索缺口。OpenAlex 正向列表受限，未能逐一核实所有后续引用。

## 最重要的结果

对满足 $\max(b,c)<a<b+c$ 的任意正整数 $a,b,c$ 和任意 $K>0$，可先选正有理数 $A,B$ 及整数阈值 $M_0$。对每个整数 $M\ge M_0$，取电荷 $(aM,bM,cM)$，位置为
$$
(-A,0,0)/M,\quad (A,-B,0)/M,\quad (A,B,0)/M .
$$
在同一外势下，所有精确基态与全局 HF 极小态都满足
$$
T^{\rm HF}[v]-T[v]>K\quad\text{（Hartree）}.
$$

精确基态是孤立单态。全复自旋行列式类的最低能量由闭壳层达到，占据投影唯一。由变分类包含关系，RHF 和 UHF 全局解同样满足此界。证明覆盖全空间弱 $H^1$ 形式域。形状可以依赖电荷比和目标差额，随后只作共同缩放。**定理没有给出具体的 $A,B,M_0$，也没有要求电中性或共同平衡。** 例如 $4:3:2$ 的一 Hartree 特例不保证 $M=1$ 可行。

物理机制是调节原子与双核簇的相对能量，使一个单电子激发隙趋近零，同时保留非零的库仑双激发耦合。改变动能系数会使两簇失谐。由相关能二阶系数的下降、受控余项和坐标缩放，得到真实动能的反转。[三核证明导读](TRIAD.md)给出每一步对应的源码，最终命题在 [Result.lean](three/Triad/Result.lean)。

## 比较的量

固定 $v$，$T[v]=\langle\Psi_v,\hat T\Psi_v\rangle$。对 $X=\mathrm{RHF,UHF,GHF}$，取使**总能量**在相应行列式类中全局最小的 $\Phi_v^X$，定义 $T^X[v]=\langle\Phi_v^X,\hat T\Phi_v^X\rangle$ 和 $T_C^X[v]=T[v]-T^X[v]$。负号表示 HF 动能更大。若极小态不唯一，需要说明选取范围。

RHF 双占据一个空间轨道，UHF 允许不同的共线自旋轨道，GHF 允许一般复自旋轨道。两电子单态在精确密度 $n_v$ 上有 $T[v]\ge T_s[n_v]$。这里 $T_s$ 是 Kohn–Sham 同密度非相互作用动能。HF 自洽密度一般不同，这个同密度界不能决定 $T_C^X[v]$ 的符号。

## 其他成果和证据等级

| 问题 | 本轮结果与边界 |
|---|---|
| [非对称 Hubbard 二聚体](DISCRETE.md) | Lean 从复振幅与全局变分定义给出精确跃迁差 $-66032/990089$。离散跃迁与连续梯度动能分别处理。 |
| [Hooke 原子 RHF](HOOKE.md) | 书面推导给出所有 $\omega>0$ 时 $T-T^{\rm RHF}>0$。两套有理算术检查及 Lean 代数证明支持区间比较，连续算子部分仍需人工审阅。 |
| [Hooke 低频破缺](HOOKE_UHF.md) | 书面推导给出低频 UHF、GHF 反号。对称性破缺超出原猜想的限定。 |
| [两核近共振](COUNTEREXAMPLE.md)、[劈裂](SPLITTING.md)、[显式估计](EXPLICIT.md) | 书面研究稿及部分有限维证书。两核全空间 Lean 证明未完成。 |
| [相对差额](RELATIVE.md)、[光滑势](SMOOTH.md)、[球对称势](RADIAL.md) | 书面研究稿。相关比例界不由三核绝对差额定理推出。 |
| [数值实验](NUMERICS.md) | 两核 $(5,4)$、间距 $17/16$ bohr 的两套大基组给出约 $-0.0158$ 和 $-0.0157$ Hartree，RHF 与按容差选出的 UHF 一致。具体低电荷几何尚无全空间认证。 |

## 快速复核

普通检出只需 Python 3.10 或更高版本，即可只读检查 SHA-256 清单、历史构建与公理日志、数值记录，并运行回归测试。

```bash
python -B run.py --check
python -B -m unittest discover -s tests -v
```

重算证书、严格重建及重跑数值扫描的依赖和命令见 [REPRODUCE.md](REPRODUCE.md)。[4.19 构建日志](results/lean-build.txt)和 [4.24 构建日志](results/three-build.txt)包含公开定理的公理输出。[验证记录](results/verification.json)列出本地重放统计。

[原始独立复核](AUDIT_REPORT_GPT-6.md)给出 7 项小修。[修订对照](REVISION.md)逐项列出改动与复验范围。研究来源、上游复用和许可见 [LICENSES.md](LICENSES.md) 与 [三核工程声明](three/NOTICE.md)。

## 联系方式与 AI 辅助声明

* **联系方式**：`CAOXIANYUE2020@gmail.com`
* **AI 辅助声明**：本仓库中的解析推导、数值验证脚本、Lean 4 形式化扩展与独立复核流程均在 AI 助手协作下完成，各项结论的机器核验与书面审阅边界已详列于 [FORMAL.md](FORMAL.md)。
