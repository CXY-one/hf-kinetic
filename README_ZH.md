# 固定外势下的 Hartree–Fock 动能

[English](README.md) · [证明等级](FORMAL.md) · [复现指南](REPRODUCE.md) · [审计修订](REVISION.md)

## 研究问题

**Hartree–Fock 动能能否超过精确基态动能？** 可以。即使全局 Hartree–Fock 极小态保持对称性，两个点核也足以使动能反转。对于 Hooke 原子，限制性 Hartree–Fock 动能则在**所有正频率**下都严格低于精确值。

我们在同一外势 $v$ 下比较两个电子的基态与各变分类中使**总能量**全局最小的态。对限制性（RHF）、非限制性（UHF）和一般复自旋轨道（GHF）三种 Hartree–Fock 方法，记 $T_C^X[v]=T_{\rm exact}[v]-T_X[v]$。**反转**指 $T_C^X<0$。Kohn–Sham 界 $T_{\rm exact}\ge T_s[n_v]$ 固定精确密度，而 HF 自洽密度通常与它不同。

## 核心成果总览

| 研究成果与原文 | 核心结论 | 证明等级 |
|---|---|---|
| [Hooke 原子全频率定理](HOOKE.md) | 任意 $\omega>0$ 均有 $T_{\rm exact}>T_{\rm RHF}$ | 解析证明、精确算术及 Lean 代数验证 |
| [两核最小反例](COUNTEREXAMPLE.md) | 两个整数电荷点核足以产生无破缺反例 | 解析证明及部分 Lean 验证 |
| [一般电荷比三核反例](TRIAD.md) | 一般许可电荷比、共同有理形状、任意绝对反转幅度 | **端到端 Lean 4** |
| [不消失的相对反转](RELATIVE.md) | 三核超过 3%，固定有限核数超过 10% | 解析证明 |
| [Hooke 低频对称性破缺](HOOKE_UHF.md) | UHF、GHF 与 RHF 符号相反，并给出精确渐近系数 | 解析证明 |
| [光滑球对称反例](RADIAL.md) | 一个完全指定的光滑吸引势给出超过 7.5% 的反转 | 定量解析证明 |
| [光滑双阱反例](SMOOTH.md) | 库仑、接触、软库仑及高斯排斥下均可构造超过 10% 的反转 | 解析证明 |
| [完全显式的两核反例](EXPLICIT.md) | 给出有限且完全指定的电荷、核间距和误差界 | 定量解析证明 |
| [Hubbard 二聚体](DISCRETE.md) | 在全体复 Slater 行列式的全局极小态处，跃迁动能差为 $-66032/990089$ | **端到端 Lean 4** |
| [低电荷数值候选](NUMERICS.md) | 两核 $(5,4)$ 在两套大基组中均出现负动能差 | 有限基组数值证据 |

所有反转百分比均以 $T_{\rm HF}$ 为分母。

## 四条主要定理

### 定理 I　Hooke 原子在所有正频率下的严格正性

$$
\boxed{T_{\rm exact}(\omega)>T_{\rm RHF}(\omega)\qquad\forall\,\omega>0}
$$

对三维谐振势 $v(r)=\omega^2r^2/2$ 和裸库仑排斥，上式对全局闭壳层极小态成立。[解析证明](HOOKE.md)在整个耦合范围内证明精确动能的下界高于 RHF 动能的上界。[FLINT](scripts/hooke_certificate.py) 和 [Python Fraction](scripts/hooke_independent.py) 独立复核多项式不等式。[Lean](lean/HFKinetic/Hooke.lean) 验证由解析估计推出严格正号的代数步骤。

### 定理 II　两核达到库仑反例的最少核数

$$
\boxed{N_{\rm nuclei}^{\min}=2}
$$

考虑三维非相对论两电子体系，核为正整数电荷点核，电子间为裸库仑排斥，并要求全局 HF 极小态保持对称性。单核时，维里定理给出 $T_{\rm exact}-T_{\rm HF}=E_{\rm HF}-E_{\rm exact}\ge0$，排除了反转。

[两核证明](COUNTEREXAMPLE.md)取电荷 $(M+1,M)$，核间距为 $(\log M)/M$ 量级。对每个充分大的整数 $M$，HF 占据空间唯一且为闭壳层，并有 $T_{\rm HF}-T_{\rm exact}>0.013\,M\log M$（原子单位）。连续证明用到[单电子劈裂估计](SPLITTING.md)。Lean 验证了[有限维和标量步骤](lean/HFKinetic/Transfer.lean)。

### 定理 III　大电荷极限下不消失的相对反转

$$
\boxed{T_{\rm exact}<0.90\,T_{\rm HF}}
$$

[解析构造](RELATIVE.md)先固定一个有限核数及整数电荷比。对**每个充分大的整数放大倍数**，均可选择有理核坐标，使反转超过 10%。只用三个核就能达到 $T_{\rm exact}<0.97\,T_{\rm HF}$。两族的 HF 占据空间均唯一且为闭壳层，核几何允许随放大倍数调整。

### 定理 IV　经 Lean 验证的一般电荷比三核反例

$$
\boxed{\max(b,c)<a<b+c\quad\Longrightarrow\quad T_{\rm HF}-T_{\rm exact}>K}
$$

对**任意**满足上述条件的正整数 $(a,b,c)$ 和**任意**预设差额 $K>0$ Hartree，存在正有理数 $A,B$ 和正整数 $M_0$，使**每个整数** $M\ge M_0$ 都成立。核电荷为 $(aM,bM,cM)$，核坐标为

$$
(-A,0,0)/M,\qquad (A,-B,0)/M,\qquad (A,B,0)/M.
$$

电荷比和目标差额给定后，形状**只选一次**。[Lean 主定理](three/Triad/Result.lean)涵盖完整弱 $H^1$ 形式域中的每一对全局极小态。[物理证书](three/Triad/Physical.lean)给出孤立的精确单态与唯一的闭壳层 HF 占据空间，因此 RHF、UHF 和 GHF 的动能一致。详见[三核证明导读](TRIAD.md)。

## 物理机制

近共振时，两个局域轨道的能量可以几乎相同，动能却相差很大。电子关联降低了高动能轨道的占据数。[相对反转构造](RELATIVE.md)同时调节能量偏置与隧穿强度，使这种占据差在大电荷极限下仍然存在。

[固定形状的三核证明](TRIAD.md)改变动能系数，使两簇偏离共振，再由相关能二阶系数的下降和受控余项得到绝对动能差。[Hooke 原子](HOOKE.md)则借助维里恒等式和变分界确定 RHF 动能的次序。

## 其他结果

- 当 $\omega\downarrow0$，[Hooke 原子的低频极限](HOOKE_UHF.md)给出 $T/\omega$ 对精确态趋于 $(3+\sqrt3)/4$，对 RHF 趋于 $0$，对 UHF 和 GHF 均趋于 $\sqrt2$。后两类极小态破坏对称性，超出原猜想的适用范围。
- [显式两核界](EXPLICIT.md)允许直接取 $M=10^{10^{500}}$。该阈值有限，但远超实际物理尺度。
- [光滑双阱](SMOOTH.md)覆盖三维裸库仑、一维接触以及一维或三维软库仑和高斯排斥。[固定球对称势](RADIAL.md)在裸库仑排斥下也能产生反转。

## 与已有工作的关系

| 工作 | 体系 | 主要贡献 |
|---|---|---|
| [Crisostomo、Levy 与 Burke（2022）](https://doi.org/10.1063/5.0105684) | 连续实空间 | 提出猜想并开展数值检验 |
| [Giarrusso 与 Pribram-Jones（2022）](https://doi.org/10.1063/5.0097095) | Hubbard 二聚体 | RHF 跃迁动能反转先例 |
| [hyperammonemia](https://github.com/hyperammonemia/hartree-fock-kinetic-witness/tree/72cdb9d4ffee96e9950abc108c72ac92d5817945) | 径向限域势 | 解析反例构造 |
| [Felix Dongting Fei](https://doi.org/10.5281/zenodo.24751095) | 四个点核 | 连续反例与 Lean 形式化 |
| [Xiuzhi Yang](https://doi.org/10.5281/zenodo.25061617) | 三个点核 | $3:2:2$ 电荷比及任意绝对差额，允许形状随 $M$ 变化 |
| **本工作** | [两个点核](COUNTEREXAMPLE.md) | 最少核数与显式渐近反转 |
| **本工作** | [三个点核](TRIAD.md) | 一般许可电荷比及对所有充分大 $M$ 共同的有理形状，附 Lean 证明 |
| **本工作** | [固定有限核数](RELATIVE.md) | 相对反转保持严格正下界 |
| **本工作** | [Hooke 原子](HOOKE.md) | 全频率 RHF 正性及[低频破缺反号](HOOKE_UHF.md) |

本工作**不主张首次证伪或其他优先权**。[文献查重记录](LITERATURE.md)列出了已有反例和引文检索的覆盖缺口。

## 形式化验证与证明等级

Lean 端到端核验了[三核定理](three/Triad/Result.lean)和 [Hubbard 二聚体](lean/HFKinetic/Witness.lean)。Hooke 原子与两核问题的连续分析部分仍为书面证明。[形式化清单](FORMAL.md)逐项说明核验边界并链接构建日志。[AI 辅助复核报告](AUDIT_REPORT_GPT-6.md)和[七项修订](REVISION.md)记录了审阅范围。

## 数值证据

两核 $(5,4)$ 在间距 $17/16$ bohr 处的 $T_{\rm CI}-T_{\rm RHF}$ 分别为 [et4 下的 −0.015776769 Hartree](results/coulomb3d_highL.json) 和 [unc-aug-cc-pV5Z 下的 −0.015669993 Hartree](results/coulomb3d_second_basis.json)。所选 UHF 解在所示精度内给出相同结果。[数值诊断](NUMERICS.md)尚不能认证该几何的全空间符号。

## 复现方法

在仓库根目录使用 Python 3.10 或更高版本，仅需标准库即可核对已保存的证据并运行回归测试。

```bash
python -B run.py --check
python -B -m unittest discover -s tests -v
```

如需用 Lean 4.19.0 和 4.24.0 重新构建，按[复现指南](REPRODUCE.md)准备环境后运行 `python -B run.py --lean`。[SHA-256 清单](results/lean-evidence.json)将构建日志与对应证明源码关联起来。

## 适用限制与开放问题

上述大电荷构造允许体系带电，核位置也可远离平衡构型。能否在全空间认证一个低电荷几何？若要求相对反转超过 10%，最少需要几个点核？三核 Lean 定理尚未给出具体的放大倍数阈值。

## 来源与 AI 辅助声明

三核证明使用了 Fei 的连续分析库，详见[上游归属](three/NOTICE.md)和[许可说明](LICENSES.md)。解析推导、数值脚本、Lean 扩展与审计流程均使用了 AI 辅助。

联系邮箱为 `CAOXIANYUE2020@gmail.com`。
