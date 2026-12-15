# 三个整数点核的全空间定理与 Lean 入口

## 1　已由 Lean 核验的结论

设 $a,b,c$ 是满足
$$
 \max(b,c)<a<b+c,\qquad b,c>0
$$
的整数。任给 $K>0$（Hartree），有正有理数 $A,B$、实数 $d>K$ 和正整数 $M_0$，使得对**每一个**整数 $M\ge M_0$，取三个互异点核
$$
 \begin{array}{c|ccc}
 \text{核电荷}&aM&bM&cM\\
 \text{核坐标}&(-A,0,0)/M&(A,-B,0)/M&(A,B,0)/M
 \end{array}
$$
及标准非相对论两电子哈密顿量
$$
 H=\sum_{i=1}^2\left(-\tfrac12\Delta_i-\sum_{j=1}^3
       \frac{Z_j}{|x_i-R_j|}\right)+\frac1{|x_1-x_2|}.
$$
则有以下结论。

* 精确基态存在，是孤立单重的自旋单态。标准全自旋 HF 全局极小存在，极小占据空间唯一，且可用一个归一化空间轨道和相反自旋实现。精确态与 HF 占据空间保持哈密顿量的空间对称性。
* **同一组核下每一对**精确和 HF 全局极小态 $u,v$ 满足
$$
  T[u]-T[v]\le-d<-K .
$$
  从而 RHF、UHF、一般复非共线 HF 的全局解在这里能量相同，动能也相同。Lean 直接构造闭壳层可行代表并给所有全自旋极小态统一界。由子类包含关系得到 RHF 和 UHF 的表述，轨道标架的共同酉自由不改变占据投影。

形状可以依赖 $a,b,c,K$。一经选定，在 $M$ 变化时只作共同缩放。定理给出存在性，没有从 Lean 提取数值 $A,B,M_0$。例如 $4,3,2$ 的实例证明差额大于 1 Hartree，不能解读为已认证核电荷恰好为 4、3、2 时的某个数值几何。$3,2,2$ 也是直接实例。**没有**把这个绝对界换算为固定比例；[3% 与 10% 的结论](RELATIVE.md) 采用不同的同步极限，只有书面证明。

入口与最终命题如下。

| 位置 | 在 Lean 中核验的内容 |
|---|---|
| [Geometry.lean](three/Triad/Geometry.lean) 的 <code>Ratio</code> | 所有输入仅为三个正整数电荷的严格不等式 |
| [Physical.lean](three/Triad/Physical.lean) 的 <code>Ratio.three_centres</code> | 任意目标、固定有理形状、正整数核、坐标互异与有理、完整同一系统证书和全部极小态统一界 |
| [Result.lean](three/Triad/Result.lean) 的 <code>any_ratio</code> | 使用显式三个自然数参数和实际动能积分的严格不等式 |
| 同文件 <code>counterexample_432</code> | 没有待证分析前提的特例 |
| 同文件 <code>not_fixedFieldLaw</code> | 对“标准闭壳层也达到全自旋全局最低能量时，HF 动能总不超过真实动能”的直接否定 |
| [严格构建记录](results/three-build.txt) | 主定理 <code>#print axioms</code>，仅标准公理 |

## 2　形式化的物理含义

本工程是对 [Felix Dongting Fei 的公开库](https://doi.org/10.5281/zenodo.24751095) 的工程内扩展。四核原结果已经[独立重建](results/external-fei-build.txt)，[原文件比对](results/external-fei-check.json)和[公理审计](results/external-fei-axioms.txt)可复查。[Xiuzhi Yang](https://doi.org/10.5281/zenodo.25061617) 已提出三核 $3,2,2$ 及任意绝对幅度的书面定理。其 §5 已允许对每个充分大 $M$ 选择有理 $\widehat d(1/M)$，该参数可以随 $M$ 改变。本轮以 Lean 证明对一般许可整数电荷比和任意给定裕量，可取对所有充分大 $M$ 共同的有理形状，不声称首次解决原猜想。复用和修改情况见 [NOTICE](three/NOTICE.md)。

底层定义均可在引入的归档源码内检查。下表所列文件在 <code>vendor/fei/Research/</code> 中。

| 源码 | 与物理量的对应 |
|---|---|
| [HFDilation](vendor/fei/Research/HFDilation.lean) | <code>Configuration</code> 为两组三坐标，<code>WeakH1</code> 用所有紧支撑光滑测试函数定义弱梯度，<code>kinetic</code> 为半倍梯度平方积分和，<code>coulombEnergy</code> 为动能、负核吸引、正电子排斥之和。点奇集的零测约定不改积分 |
| [HFPhysicalClass](vendor/fei/Research/HFPhysicalClass.lean) | 四个复自旋分量、电子坐标及自旋同时交换，<code>IsSlater</code> 要求正交归一二分量轨道，外积含 $1/\sqrt2$ |
| [HFDilationVariational](vendor/fei/Research/HFDilationVariational.lean) | <code>CorrelatedState</code>、<code>HFState</code> 的全域、对所有竞争者的 <code>IsGlobalMinimum</code>，各能量积分有限性和缩放双射 |
| [HFSlaterEnergy](vendor/fei/Research/HFSlaterEnergy.lean) 和 [HFWedgeDomain](vendor/fei/Research/HFWedgeDomain.lean) | 从有限动能行列式重建完整 $H^1$ 轨道，行列式与轨道能量对应，不固定任何空间基组 |
| [HFExactProtection](vendor/fei/Research/HFExactProtection.lean) 及 [HFExactIsolation](vendor/fei/Research/HFExactIsolation.lean) | 全体态的下界、单态、相位唯一性、谱隙、自伴算子、基态下方及紧邻上方的预解式 |
| [HFFullCounterexample](vendor/fei/Research/HFFullCounterexample.lean) 的 <code>CertifiedSystem</code> | 核电荷、核位置、动能系数和作用系数固定为同一个系统，HF 判据含任意复轨道标架，动能取自证书中的两个真实态 |

<code>Fin 1 ⊕ (Fin 1 ⊕ Fin 1)</code> 是三个核的编号。<code>Fin 2</code> 用于电子、自旋与占据轨道编号，绝不限制空间虚轨道数。<code>groundEnergy</code> 是连续一电子算子最低能，<code>correlationCoefficient</code> 定义为两个实际变分下确界之差除以耦合平方的右极限。仅给极限对象起名不保证极限存在，所用库在 <code>HFIntrinsicCoefficient</code>、<code>HFIntrinsicRegularity</code> 和 <code>HFCorrelationKinetic</code> 中由共同的局部能量展开证明极限、光滑性和动能余项。

## 3　证明结构

**穿越与平衡。** 先考虑孤立的左原子和右双核。右间距从零到无穷，其最低能在两端分别为电荷 $b+c$ 的原子能和电荷 $b,c$ 的较低原子能。原子能按电荷平方缩放且为负，所以两端跨过电荷 $a$ 的左原子能。这里不要求双核最低能单调。对足够大的两簇间距，左右定位的单电子基态质量在这两个有限端点分别接近零和一，连续性给左侧质量恰为一半的参数。抽取右半间距收敛到正常数的子列，应用实际 $H^1$ 定位和强收敛得到等质量的局域极限。见 [Geometry](three/Triad/Geometry.lean) 与 [Resonance](three/Triad/Resonance.lean)。

**小分母与另一端。** 从两个局域分量之差剔除基态分量并归一，得到严格正激发能趋零、库仑双激发耦合趋于正数的物理虚轨道。对单电子动能系数 $s$ 取足够小的固定正数，孤立原子的能量差按 $1/s$ 增长。右核间距有正下界时，双核相对解离能的额外降低有统一上界。故小 $s$ 处左侧严格占优，正交补有一致隙。由 [Detuned](three/Triad/Detuned.lean) 得到完整关联响应的一致界。

**任意深的系数下降。** 记 $C(\sigma)$ 为真实总能减 HF 总能的二阶系数，$\sigma$ 是动能乘子。固定上一步的 $0<s<1$，对任意 $D>0$，[Drop](three/Triad/Drop.lean) 取得同一组有理几何，使 $C(1)+D<C(s)$。共振端的上界只需一个双激发试探态，失谐端的下界覆盖所有激发和连续谱。严格不等式在连续移动后的投影归一试探态上仍成立，因此可同时把两个几何量取成正有理数。

**真实动能余量。** 固定目标 $K>0$，选 $D=K/s^2$。中值定理和导数连续性给某个有理 $q\in(s,1)$ 使 $C'(q)<-D$。库中已经证明实际全局最小态的无量纲动能差为
$$
 \lambda^2 C'(q)+\lambda^3 R(\lambda),\qquad R\ \text{在零点连续}.
$$
因而小正耦合下该差不大于 $-D\lambda^2$。这不是在未控制余项时对渐近式求导。见 [Margin](three/Triad/Margin.lean)。

**整数缩放与代表态。** 取 $\lambda=1/M$，坐标乘 $\lambda/q$，核电荷乘 $M$，标准物理动能差乘 $(q/\lambda)^2$，故界为 $-q^2D<-K$。几何在取 $M$ 之前已经固定。通过弱耦合全空间极小性、单重性和动力学系数微分的刚性，结论对所有极小态成立。[Restricted](three/Triad/Restricted.lean) 另证标准闭壳层标架在任意占据酉混合下能量不变，由最低标架的分类推出未混合的双占据轨道直接达到全自旋下确界。见 [Physical](three/Triad/Physical.lean) 与 [Result](three/Triad/Result.lean)。

## 4　怎样核对命题没有被弱化

从最后的 <code>Triad.Ratio.three_centres</code> 往回看，实际构造的 <code>conclusion</code> 由完整的 <code>CertifiedSystem</code>、一个经过证明达到全局下界的标准闭壳层、以及 <code>allBounds</code> 三者组成。<code>allBounds</code> 不单独用作存在性结论，证书同时保证两个全局极小态存在。<code>fixedFieldLaw</code> 刻意要求核互异、坐标有理且指定闭壳层本身达到全体复自旋行列式的最低能量；即使在这个较窄类上，普适不等式仍为假。更一般的猜想随之为假。若进一步要求电中性或共同平衡，这个反例族不适用。
