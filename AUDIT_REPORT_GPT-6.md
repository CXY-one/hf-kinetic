# 固定外势下的 Hartree–Fock 动能比较独立审计

匿名审稿意见 · GPT-6 · 2026-12-15（新加坡）  
审计对象为 `hf_kinetic` 的本地快照。行号从 1 起算。下文的“通过”只针对表中给定的数学命题。原创优先权、低电荷实验可实现性和期刊录用均须另行判断。

## 1. 总体结论

| 核心命题 | 评级 | 决定评级的核验结果 |
|---|---|---|
| Hooke 原子全正频率、全局闭壳层 RHF，定理 B | **通过** | 半直线边界力符号、Temple 的算子域和两侧谱隙成立。独立重建多项式，以第三种有理区间判据验证全部有限段。无界段的 11 个分子系数逐个吻合。 |
| 三核连续反例，`Triad.Ratio.three_centres` 及三个用户指定入口 | **通过** | 非空的同场全局变分问题。允许任意复二分量占据轨道。约束是 $b,c>0,\ \max(b,c)<a<b+c$。给定目标后可先固定有理形状，再覆盖所有充分大整数倍。三核结论的传递证明未调用四核反例定理。 |
| 两核连续反例，定理 A | **小修后通过** | 主证明的渐近阶、系数和全局性可闭合。建议明确变动空间的统一估计，修正 §8 独立核验的引用和微分论证。该处不参与 (A) 的直接证明。 |
| Hubbard 二聚体，`HFKinetic.rational_dimer` | **通过** | 对全部六个复振幅及全部可分解外积取全局最小。重算归一化跃迁差为 $-66032/990089$。一般斜率判据与特定斜率 Lean 定理的范围应分清。 |

**审稿判断。** 在指定的四个命题中，我没有得到能推翻结论的反例，也没有发现必须新增研究假设才能跨越的步骤。最重要的三处分界是全局闭壳层与允许破缺的极小化、统一差额与动能相等、绝对反转与相对反转。三核的固定形状证明没有给出有限小电荷阈值。两核的 $M\log M$ 反转相对 $M^2$ 仍趋于零。相对差额的证明另行调节几何。

## 2. 逐项缺陷清单

### [Fatal]

未检出。尤其未见以错误自旋扇区、空的极小态集合、异场比较、漏掉的耦合区间或未获许可的额外公理完成主结论的情形。

### [Major]

未检出未闭合的核心步骤。以下小修均有局部修补办法。没有把有限基数值结果用作任何连续结论的证明。

### [Minor]

1. **两核图坐标的一致性可补成显式估计。** `COUNTEREXAMPLE.md` L118–137。L120 的高分量属于正交标架，L124 的高分量属于归一化前的图，复用 $Y$ 掩盖了右乘逆矩阵的步骤。仅有逐个 $M$ 的隐函数定理一般不给统一半径。建议写出 $C=\Phi^*U,\ X=\Psi^*UC^{-1},\ Y=(1-P)UC^{-1}$。定位蕴含 $C^*C\to I$，故 $\|C^{-1}\|\le2$。在固定小球内，第一项的 $YY$ Hessian 与 $2I$ 之差为 $O(\|X\|^2+\|Y\|_A^2)$。见 §3.4。原有估计足以推出这两句。

2. **端点复核的引用和正则性。** `COUNTEREXAMPLE.md` L164–170。“第 4.2 节以后的重叠首项公式”应明确指向 `SPLITTING.md` §4.2 式 (5)。本文件 §4.2 处理 HF 全局性。若只用单侧斜率，不能直接套处处可微的拉格朗日中值定理。简洁修法是用凹函数局部绝对连续和几乎处处导数积分，见 §3.4。端点法仍用到了劈裂主项，故它对动能矩阵元是独立检查，对整个一电子引理只具部分独立性。

3. **三核“导入”和“实际依赖”混写。** `three/Triad/Resonance.lean` L1–9 的 “Only ... are imported” 若按 Lean 模块导入理解过窄。`Geometry.lean` L1 导入整个 `Research.HFFullCounterexample`。建议改成“此处使用一般分簇、轮廓和低模引理，四核反例定理未进入证明依赖”。实测见 §3.3。`three/NOTICE.md` L5–9 的大体归属成立。

4. **文献限定和量词可更精确。** `LITERATURE.md` L7–9、15–19 及 `TRIAD.md` L45。CLB 引言还明确限定无自旋极化。2023 年综述是 Crisostomo 等九人合著。Yang §5 已可对每个充分大的 $M$ 选择有理 $\widehat d(1/M)$，仅说“存在性”会低估前作。建议把新增范围写成“一般许可电荷比及对所有充分大 $M$ 共同的有理形状，附 Lean 证明”。Fei 的软件版本 1.0.1 见归档 `CITATION.cff`，12 月 2 日记录的版本字段为空。hyperammonemia 日期按 UTC 是 11 月 25 日，按新加坡时间已是 26 日，建议标明时区。详见 §3.7。

5. **数值诊断量在未破缺和破缺分支的定义不一致。** `scripts/coulomb3d.py` L102、109–117、139–144、212，`NUMERICS.md` L32–41。初始 `ures=residual` 是单轨道 $\|Ff-\mu f\|$，发生更新才用两列的 $\|\nabla E\|$。在 $a=b=f$、单位范数时后者应为前者的 $2\sqrt2$ 倍，舍入另计。实例如 `results/coulomb3d_check.json` 第 3 行数据 HeHH Yang，所存 `UHF_selected_gradient` 为 $2.466469973856274\times10^{-12}$，对应首个起点的梯度为 $6.976414100618502\times10^{-12}$。初始化时也调用 `prod` 取同一梯度范数。L143 的更新门槛为缩放单位 $5\times10^{-11}$，故“最低”宜写成按该容差选取。此问题影响诊断字段，未改变本次核查的严格证明。

6. **迭代收敛与全局证据要分列。** `scripts/coulomb3d.py` L32–50、148–198、219–238。`low_davidson` 读取 `conv` 后没有返回或核对，依赖重算残差。对角矩阵 $\mathrm{diag}(0,1)$ 用第二个基向量启动即可得到零残差和错误的最低值。建议记录 `conv`、各初值对称扇区及独立下界，保留现有小规模稠密对照。原文已提示 Ritz 值的限制，故按复现实务小修处理。

7. **保存日志检查容易被误读。** `run.py` L37–56、88–104、137–149。`--check` 用名称集合与历史日志核对，若只把同名定理的命题改弱，原日志仍可能通过。建议对本地两个工程的源码、工具链和日志附一份共同哈希清单。当前文档已区分只读与重建。本次额外做了源码重验、内存合并核验和公理遍历。

## 3. 独立核验记录

### 3.1 Hooke 连续算子与全部解析常数

#### 3.1.1 量纲、存在性、维里与割线

核查 `HOOKE.md` L11–27。取 $\Psi_{\rm phys}(r_1,r_2)=\omega^{3/2}\Psi(\sqrt\omega r_1,\sqrt\omega r_2)$，六维 Jacobian 抵消振幅平方。物理动能和振子势各乘 $\omega$，排斥乘 $\sqrt\omega$。除以 $\omega$ 后 $g=\omega^{-1/2}$。正交相对坐标 $z=(y_1-y_2)/\sqrt2$ 给 $g/r_{12}=x/|z|$，故 $x=g/\sqrt2$。$w=\pi^{-1/2}$ 来自 $\int_0^\infty r^2e^{-r^2}dr=\sqrt\pi/4$。

取 $H^1$ 加有限二阶位置矩。截断到半径 $R$ 外的质量不超过二阶矩除以 $R^2$，球内用 Rellich，故有强 $L^2$ 子列。弱下半连续与库仑正项 Fatou 足够。Hardy 对相对变量控制奇点。标量基态正性改善可由实局部势的热核表示得到，三维相对布朗运动的 $1/r$ 在有限时间的积分几乎处处有限，其期望在短时受 $C\sqrt t$ 控制。正基态的唯一性给交换对称，配反对称单态达到费米基态。RHF 轨道取模降低或保持动能。密度混合下 $|\nabla\rho|^2/\rho$ 凸，库仑形式在质量相同的不同密度间严格凸，因差密度的 Fourier 能量严格正。故极小密度唯一而径向。任意复极小轨道也必须在取模不等式取等，动能相同。以下只需可取非负代表。

写 $I=xW$，$\gamma$ 伸缩给 $\gamma^2T+\gamma^{-2}V+\gamma I$。驻点条件 $2T-2V+I=0$ 给 $V=T+I/2,\ E=2T+3I/2$，从而 $T=E/2-3I/4$，$V=(E+T)/3$。换为 $F,K$ 同理。固定 $x$ 的极小态作试探得到
$$
 E(bx)\le E(x)-(1-b)xW_E,\qquad
 F(kx)\le F(x)+(k-1)xW_F.
$$
前式给排斥上界，后式给下界。系数分别是 $3/[4(1-b)]=15/2$ 和 $3/[4(k-1)]=5/2$。第一式中正项换下界、被减项换上界、左移能量换下界，确得 $B=L/2-(15/2)(U-L_{\rm left})$。第二式合并 $F(x)$ 系数为 $1/2+5/2=3$，故 $K\le3H-(5/2)H_{-,{\rm right}}$。只对伸缩变量取导。

#### 3.1.2 半直线原点和无穷远

核查 L31–47。径向幺正变换为 $u=\sqrt{4\pi}\,r\psi$。取 Friedrichs 形式域 $H^1_0(0,\infty)\cap\{ru\in L^2\}$。质心独立贡献 $3/4$ 动能。对归一化实相对基态，$\|u/r\|_2\le2\|u'\|_2$，因此每个有限 $R$ 上 $u''=2(V_x-\epsilon)u\in L^2(0,R)$。一维 Sobolev 迹给 $u'(0)$ 和 $u(r)=u'(0)r+O(r^{3/2})$。没有要求仅凭形式域就有全局 $H^2$。

在 $[\delta,R]$ 上乘 $u'$，我得到
$$
 \int_\delta^R V_x'u^2\,dr=
 \left[-\tfrac12 u'^2+(V_x-\epsilon)u^2\right]_\delta^R .
$$
$V_xu^2=O(r)$ 于零点。无穷远取 $R_n\in[n,n+1]$ 使 $|u'|^2+(1+r^2)u^2$ 不超过该段平均，后者趋零。$\int (r+x/r^2)u^2<\infty$，故左边收敛到全积分，所得边界力为 $+|u'(0)|^2/2$。同一序列消去 $(r-\langle r\rangle)u^2$ 的远端值。相对伸缩有 $2K_r=\langle r^2-x/r\rangle$，右边也绝对可积。

令 $R,S$ 独立同分布于 $u^2dr$。由于 $V_x''=1+2x/r^3$，
$$
 2K_r-\langle r\rangle |u'(0)|^2/2
 =\tfrac12\mathbb E[(R-S)(V_x'(R)-V_x'(S))]
 \ge\tfrac12\mathbb E(R-S)^2=\operatorname{Var}(r).
$$
分部积分给 $1=-2\int (r-\langle r\rangle)uu'$，于是 $1\le4\operatorname{Var}(r)\,2K_r\le4(2K_r)^2$。得 $K_r\ge1/4$，总动能 $\ge1$。对 $x>0$，非对角点的凸性比较还是严格的。这里无需在半直线上假定动量算子自伴。

#### 3.1.3 第二径向能级和 Temple 方差

核查 L49–75。径向半线振子对应奇全线振子，头两个能级为 $3\alpha/2,7\alpha/2$。对 $0\le x\le9/2$ 有 $23/32\le\alpha=1-x/16\le1$。当 $x>0$，最小化 $(1-\alpha^2)r^2/2+x/r$ 得 $r^3=x/(1-\alpha^2)$，最小值为 $(3/2)x(1/8-x/256)^{1/3}$。由极小极大，第二能级减去 $3/2$ 后至少为
$$
 2+x\left[\tfrac32(1/8-x/256)^{1/3}-7/32\right].
$$
最坏端点的立方差为 $259957/4096000>0$。$x=0$ 直接取原振子。故可用 $A=2+9x/20$。三维全空间的 $p$ 波不能用于这个径向序号。

设 $u=r e^{-r^2/2}P$。它在零点消失，$u''$、$r^2u$、$u/r$ 全在 $L^2$，试探函数的弱作用可由紧支撑测试经形式闭包推广到整个形式域，故 $u\in D(H)$。三维对应的尖点最多产生 $1/r$，小球通量为 $O(r^2)$，没有原点点源。无需额外强制 $P'(0)=xP(0)$，也无需 $u\in D(H^2)$。谱积分 $(\lambda-E_0)(\lambda-A)\ge0$ 给 Temple 界，二阶矩是 $\|Hu\|^2$。

直接共轭得到 $-P''/2+(r-1/r)P'+xP/r$。逐幂系数为 $j,\ x,\ -j(j+1)/2$，对应 L69。令 $P=1+ar+br^2+cr^3$，五项系数依次为 $(x-a,xa-3b,a+xb-6c,2b+xc,3c)$。矩从 $2,2w$ 开始，由 Gamma 递推为 $1,2w,3/2,4w,15/4,12w,105/8$。方差 $S/D-(N/D)^2$，化简下界为 $(AN-S)/(AD-N)$。恢复质心与相对移位共加 3。$x=1$ 两组均有 $P=1+r,\ Q=P$，方差为零，给 $E=4$，可检出错加一次零点能的问题。

#### 3.1.4 RHF 库仑约定和线性试探

核查 L79–98。这里 $D_C(\rho,\eta)=\iint\rho(x)\eta(y)/|x-y|\,dxdy$，两个反自旋电子的唯一电子对贡献 $gD_C(\rho,\rho)$，轨道质量为 1，总外势能 $V_F=\int r^2\rho$。令 $b=\sqrt a$。两独立高斯之差的密度为 $(a/(2\pi))^{3/2}e^{-ar^2/2}$，球积分得 $J=\sqrt{2a/\pi}$。Newton 公式给 $j_b=\operatorname{erf}(br)/r$。以 $u=br$ 再以 $s=\operatorname{erf}(u)$ 代换，
$$
 \langle j_b^2\rangle=\frac{4a}{\sqrt\pi}\int_0^\infty e^{-u^2}\operatorname{erf}^2(u)du
 =2a\int_0^1 s^2ds=2a/3 .
$$
$J'=J/(2a)=2\int(3/(2a)-r^2)\rho_bj_b$，两份密度同时求导，得到 $\operatorname{Cov}(r^2,j_b)=-J/(4a)$。高斯各分量方差 $1/(2a)$，故 $\operatorname{Var}(r^2)=3/(2a^2)$。对 $h\phi_b/\phi_b=3a/2+(1-a^2)r^2/2$ 加 $gj_b$ 取期望、方差，
$$
 \mu=\tfrac34(a+a^{-1})+2xwb,\qquad
 \sigma^2=\tfrac38(a-a^{-1})^2+4x^2b^2(1/3-w^2)
                 +\tfrac{2xwb}{4}(a-a^{-1}).
$$
交叉项是 $g(1-a^2)(-J/4a)$，在 $a<1$ 时为负，正好吻合 L91。$D_C(\rho-\rho_b,\rho-\rho_b)\ge0$ 给 $F\ge2\lambda_1(h+gj_b)-gJ$。$j_b$ 有界非负，线性算子保持振子域，最低态单重正且径向。由径向极小极大，第二径向值 $\ge7/2$ 可靠。若 $g>0$，在扰动后前两本征态张成的单位球上 $\langle j_b\rangle$ 有正最小值，实际严格大于 $7/2$，$g=0$ 取等。所需严格性是 $\mu<7/2$。代入 $2\mu-gJ=H$ 得 (6)。各式未混入通常静电自能前的半因子。

#### 3.1.5 球比较、单调性、无界尾部

核查 L102–136。球内势对球密度积分为 $(3R^2-3R^2/5)/(2R^3)=6/(5R)$。球外势减延拓二次式为 $(r-R)^2(r+2R)/(2rR^3)\ge0$。质量及二阶矩相同消去多项式交叉积分，余下交叉项和差密度自能都非负。故 $D_C\ge(6/5)\sqrt{3/(5V_F)}$。乘 $(3/4)g\sqrt{F+K}$ 并代入 $V_F=(F+K)/3$ 得
$$
 (F/2-K)\sqrt{F+K}\ge \tfrac9{10}\sqrt{18/5}\,x.
$$
左边非负，随 $F$ 增，换 $H\ge F$ 安全。其关于 $K$ 的导数为 $-3(H+2K)/(4\sqrt{H+K})$。右端平方系数 $81\cdot18/500=729/250$。若 $K\ge B$，则必有 $0<B\le K\le H/2$，在此区间平方并比较立即与 (7) 冲突。无需在 $B>H/2$ 延拓平方函数的单调性。

以 $V=3R^2/5$ 写经典下界为 $3R^2/5+6g/(5R)$，最小于 $R^3=g$，值 $9p^2/5$。对 $s=r/L$，$f=(1-s^p)_+$ 在边界的迹为零，弱一阶导数没有面测度。记
$$
 I_m=\int_0^1 s^m f^2ds=\frac{2p^2}{(m+1)(m+1+p)(m+1+2p)}.
$$
轨道的归一化因子为 $(4\pi L^3 I_2)^{-1/2}$。两电子动能系数为 $k_p=p^2/[(2p+1)I_2]$，外势系数 $v_p=I_4/I_2$。独立计算排斥时使用球内累计电荷 $Q(s)=\sum_{i=0}^2c_i s^{3+ip}/[(3+ip)I_2]$，其中 $c=(1,-2,1)$。由场能或分部积分，
$$
 j_p=1+\int_0^1 Q(s)^2s^{-2}ds
 =1+\frac1{I_2^2}\sum_{i,j=0}^2\frac{c_ic_j}{(3+ip)(3+jp)(5+(i+j)p)}.
$$
开头的 1 来自球外场。用 SymPy 1.14.0 有理函数约分，记 $D_p=(p+3)(2p+3)$，得到
$$
 (k_p,v_p,j_p)=\left(\frac{3D_p}{2(2p+1)},\frac{3D_p}{5(p+5)(2p+5)},
 \frac{6D_p(12p^2+89p+124)}{5(p+5)(2p+5)(3p+5)(4p+5)}\right).
$$
代 $L=p(2p+5)/(2p+2)$，对 $1+9p^2/5-k_p/L^2-v_pL^2-p^3j_p/L$ 用 `cancel` 和 `as_numer_denom`。分母为 $20p^2(p+1)^2(p+5)(2p+1)(2p+5)^2(3p+5)(4p+5)$。分子以 $p-3$ 升幂独立展开如下。

| 次数 | 0 | 1 | 2 | 3 | 4 | 5 |
|---|---:|---:|---:|---:|---:|---:|
| 系数 | 695089332 | 2968815624 | 4379587651 | 3417973702 | 1642359942 | 519392280 |
| 次数 | 6 | 7 | 8 | 9 | 10 | |
| 系数 | 110855871 | 15887946 | 1470596 | 79640 | 1920 | |

与 L136 全同。实数 $p=3$ 也为严格正。另算出 $p(E_{\rm trial}-9p^2/5)\to63/16$，供低频稿交叉验证。

### 3.2 有限区间的三路验算与形式化边界

**原脚本回放。** Python 3.10，`python-flint 0.9.0`。先审查写入点，再以 `python -X utf8 -B -u -` 运行下列方法。仅截取最终文本，计算和判断均按文件原逻辑执行。

```python
import runpy
from pathlib import Path
from unittest.mock import patch
for name in ("hooke_certificate", "hooke_independent"):
    with patch.object(Path, "write_text", autospec=True) as sink:
        runpy.run_path("scripts/" + name + ".py", run_name="__main__")
        assert sink.call_count == 1
        path, raw = sink.call_args.args
        assert raw == path.read_text(encoding="utf8")
```

两次逐字符比较均真。第一份有 13 个比较项，弱段提出 $x^2$ 后次数为 $(33,5)$，两条中段为 $(75,12)$，末段 $(15,3)$。第一程序按每个二元单项式的符号夹 $w^j$，在 $x\ge0$ 有效。变换后的常数项及最高次项分别对应左、右端点，程序同时检查次数和最小系数。第二程序对 $rP$ 连高斯求导两次，未移位的相对阈值是 $7/2+9x/20$。它的矩与第一程序相差归一化常数及 $r^2$ 移位，分子分母同倍缩放。其 Coulomb 比较展开用
$4(H/2-B)^2(H+B)=H^3-3H^2B+4B^3$，故系数是 $1458/125$。终端实测 `Independent Hooke tests: 13 positive coefficients 2509`。各项数为 $14,16,14,16,12,204,88,988,88,988,1,64,16$。两份脚本的尾部在约分前为 15 次，与 (8) 的约分结果一致。

**自行编写的第三路。** 只从试探多项式和物理能量式出发，未导入两份脚本或其 JSON。改用 $\pi/4=\arctan(1/2)+\arctan(1/3)$，每个交错级数取 120 项加下一项夹逼，以整数平方根得
$$
 w_0=56418958354775628694807945156077258584405062932899/10^{50},\qquad
 w_0<w<w_1=w_0+10^{-50}.
$$
以 $2e^{-r^2}dr/\sqrt\pi$ 为权，偶矩 $(2j)!/(4^j j!)$，奇矩 $j!w$。记 $P=1+ar+br^2+cr^3$，半线 $u$ 省去高斯后的系数为 $(0,1,a,b,c)$。含质心总算子作用所得系数为 $(x-a,3+xa-3b,4a+xb-6c,5b+xc,6c)$。另由梯度系数 $(1,2a,3b-1,4c-a,-b,-c)$ 独立算一阶矩，与上述作用内积作多项式恒等比较，全部相等。用总阈值 $5+9x/20$ 得下界，HF 方差采用中心化 $ar^2$ 的矩计算。为复核表中数值，完整的独立有限段脚本附于 §3.9。

我对每项 $P=\sum c_{ij}x^iw^j$ 先精确剥离已知零因子，再以
$\varepsilon=\sum |c_{ij}|r^i(w_1^j-w_0^j)$ 控制 $x\in[l,r]$ 的系数误差。展开 $P(l+(r-l)t,w_0)=\sum d_i t^i$，令 $S_i=\sum_{k=0}^i d_k$。因为
$$
 \sum d_i t^i=(1-t)\sum_{i=0}^{n-1}S_i t^i+S_n t^n,
$$
全闭区间的下界为 $\min S_i-\varepsilon$。这是幂基前缀和检验。所有项一次通过，不需要细分。下表为清分母后该下界乘 $10^8$ 向下取整，数值非物理能量。

| 检查项 | 区间 | 次数 | 整数下界 |
|---|---|---:|---:|
| 第一支范数、Temple 分母 | $[0,1]$ | 6、7 | 49999999、99999999 |
| 第二支范数、Temple 分母 | $[9/10,9/2]$ | 6、7 | 205491122、307278404 |
| HF 右移谱隙 | $[0,2/3]$ | 5 | 148174298 |
| 弱段差减 $x^2/200$ 后除 $x^2$ | $[0,2/3]$ | 33 | 8084657 |
| 第一支 $B$ 分子与矩比较 | $[2/3,1]$ | 21、75 | 1831449498、7046903146 |
| 第二支 $B$ 分子与矩比较 | $[1,9/2]$ | 21、75 | 6664986429、5129905586665 |
| $B=1$ 的矩比较 | $[9/2,20]$ | 15 | 1622038570 |

**拼接。** $x=0$ 只验证除零因子后的延拓，结论要求 $x>0$。第一支 $0.9x$ 落在 $[0,1]$。第二支左移端点为 $0.9$ 与 $4.05$，均在证书内。弱段右移最大为 $13/15$。$2/3,1,9/2$ 都有双重覆盖。无界段始于 $x=27/\sqrt2<20$，因为 $729<800$。弱段乘回 $\omega$ 后有 $\omega x^2/200=1/400$，适用 $\omega\ge9/8$。

**Lean 对应。** `lean/HFKinetic/HookeForms.lean` L23–73 的 `acted` 只在 `trial` 的 $r^{-1}$ 系数为零时按该解释使用。L75–112、114–137 分别给分段比较及强端。`Hooke.lean` L31–77、89–142 中弱段分开用 $0.113$、$0.107$，故差为 $3x^2/500$，比 Python 的要求略强。中段替代下界是 $291/200-7x/50$ 与 $(20x+55)/(20x+37)$。L146–161 明列 $T\ge1$、两条割线下界及 RHF 界等输入，$p^6=2x^2,\ p\ge0$ 对应 $p=g^{1/3}$。该定理验证实数推论，§3.1 承担连续物理入口。

### 3.3 三核的物理含义、量词及依赖

以下 `HF*.lean` 的路径前缀是 `work/fei/Research/`，本地三核文件的前缀是 `three/Triad/`。

**从物理量反向检查。**

| 源码 | 我的核查 |
|---|---|
| `HFDilation.lean` L30–49、117、130–175、190–191、250–261、278–281 | 自变量为 $\mathbb R^{\mathrm{Fin}\,2\times\mathrm{Fin}\,3}$，用 Lebesgue 体积。逐方向测试所有实 $C_c^\infty$，向量值等式同时测试实虚和全部自旋分量。$u,Du_i\in L^2$，弱导数几乎处处唯一。动能为 $\frac12\sum_{i=1}^6\int\Vert Du_i\Vert ^2$。两个电子的核吸引取负号，排斥只计一次。距离零处 Lean 的逆元取零仅涉及零测奇集。 |
| `HFPhysicalClass.lean` L19–29、52、74–77、103–106 | 交换同时对调两组三坐标和两个自旋指标，等式带负号且按几乎处处解释。自旋值域为 $\mathbb C^2,\mathbb C^4$，允许同自旋分量。重叠用复内积，外积为两项之差除以 $\sqrt2$。没有预设共线、实值或闭壳层。 |
| `HFDilationVariational.lean` L20–28、52–81、84–103、120–151 | 相关态恰需弱 $H^1$、质量 1、反对称。HF 再交 `IsSlater`。两个能量都调 `stateEnergy Z A s lam`，全局极小为对所有竞争态的非严格比较。L92 的可积定理涵盖梯度、每个核项和排斥，排除了不可积时积分默认值造成的漏洞。 |
| `HFSlaterDomain.lean` L289–352、404 起，`HFWedgeDomain.lean` L434–450、479–509，`HFSlaterEnergy.lean` L409–443、460 起 | 以第二坐标一个占据自旋轨道收缩外积，正交性给另一个轨道乘 $\pm1/\sqrt2$，收缩在余下变量弱 $H^1$ 上有界。反向由张量积求导得到楔积的有限动能。L409 还给出与原两轨道逐分量几乎处处相同的 $H^1$ 代表及能量等式。因此仅要求因子先在 $L^2$ 没有缩小或放宽物理变分类。 |
| `HFExactProtection.lean` L460 起，`HFExactSpinSymmetry.lean` L118–119，`HFExactIsolation.lean` L341–360 | 同一个证书中有达到值、对所有竞争者的下界、正交补隙和相位唯一性。单态定义为两个平行分量为零、混合分量互为负。孤立性另含正隙、自伴性、归一化本征矢、单重性、底下和隙内实预解式。 |
| `HFFullCounterexample.lean` L40–62，`HFClosedShell.lean` L24–25，`HFVirtualSpace.lean` L874 起，`HFFrameDilation.lean` L161 起 | 证书固定 $Z,A,1,1$。任一正交且同最低能的标架都是同一闭壳层标架右乘 $S$，$S^*S=I$。闭壳层两列正是 $w\uparrow,w\downarrow$。任意 HF 态均可转为正交标架，反向构造也保持能量。 |

**检查“全体”的逻辑。** `Restricted.lean` L26–85 对一体项提出 $|c|^2$，列单位性使自旋求和系数为 1，四次项因外积变换只乘 $|\det S|^2=1$。取证书的最优标架，分类后撤去酉混合得到 `closedState` 自身全局最优。设集合 $R\subset U\subset G$，若 $w\in R$ 达到 $G$ 的下确界，则 $\inf G\le\inf U\le\inf R\le E(w)=\inf G$。所以任一 $R,U$ 极小态都是 $G$ 极小态。即便允许平行自旋的 UHF 扩大到所有共线行列式，夹逼仍成立。

`Physical.lean` L23–32 的 `allBounds` 给的是每对极小态的差额上界，单独它既不给存在，也不能推出 HF 动能相等。例如一个精确动能 1、两个 HF 动能 3 和 4 都满足 $d=1$。存在来自 `conclusion` 的证书和闭壳层代表。相等来自所有最低标架共同的占据投影，也可直接用 `HFMinimizerKinetic.lean` L20–31 及末段的两侧支撑斜率刚性。`HFMinimizerBound.lean` L17–37、43 至末尾先将一对证据转为任意对，再以缩放双射的满射性覆盖物理极小态。没有使用“能量相等故动能相等”这个错误推论。

**从几何到真实系数。**

1. `Geometry.lean` L21–43、65–112、121–182。三个标签各只含一个元素。左核在 $-Re_1$，右两核在 $Re_1\pm re_2$，$R,r>0$ 排除重合。右簇合并端能量为 $-(b+c)^2/(2s)$，远端趋于 $-\max(b,c)^2/(2s)$，严格跨越 $-a^2/(2s)$。无需单调性。$a=b$ 或 $a=b+c$ 不在结论内。
2. `Resonance.lean` L36–59、70–140。有限端点的左质量分别趋 0 和 1，先取半质量点再在正紧区间抽子列。实局域轮廓的和差态给归一正交虚模，正激发余能趋 0，双激发耦合趋 $(J_L+J_R)/4>0$。`Detuned.lean` L22–77 用两种原子能差的最小值 $C>0$，固定右半距下限后误差至多 $K$，选 $s=C/(C+K+1)$，则 $C/s-K= C+1>1$。这个 $s$ 在指定下降量之前固定。
3. `Drop.lean` L36–112、114–160。令失谐响应界为 $K_0$，选 $2(K_0^2+D)\,\mathrm{excess}<J^2$，正分母给共振侧 $C(1)<-K_0^2-D$，失谐侧 $C(s)\ge-K_0^2$。在开集移动并重新正交归一，故可选同时有理的两参数。`HFIntrinsicCoefficient.lean` L28–35 的顺序是精确减 HF，右极限以 $\lambda^2$ 作分母。L141 起与 `HFIntrinsicRegularity.lean`、`HFCorrelationKinetic.lean` 提供展开和动能响应。没有仅从 `limUnder` 的命名推出可导性。
4. `Margin.lean` L22–88 用 $C(1)-C(s)<-D$ 得割线斜率 $<-D/(1-s)<-D$，导数连续可取有理 $q$。因 $R(\lambda)$ 在零连续，$\lambda^2(C'(q)+\lambda R(\lambda))\le-D\lambda^2$ 对一整个小正区间成立。取 $D=K/s^2$ 有 $q^2D>K$。物理缩放是 $Z\mapsto Z/\lambda,\ A\mapsto(\lambda/q)A$，动能乘 $(q/\lambda)^2$，总能乘 $q/\lambda^2$。两种缩放因子不同。
5. `Physical.lean` L37–83 取多个正半径的最小值，使保护态、HF 分类、对称性和全体界同时成立。L85–134 置 $\lambda=1/M$，最终形状为原有理形状除以 $q$。量词是 $\forall(a,b,c,K)\ \exists(A,B,d,M_0)\ \forall M\ge M_0$，其中 $d>K$。物理位置随 $M$ 除以 $M$，每一个 $M$ 内两种极小化严格同场。

**最终定理的准确强度。** `Result.lean` L23–39 的 `sameFieldReversal` 同时断言相关极小存在、闭壳层达到全 HF 极小、每对动能满足 $T_e+K<T_f$。L41–59 直接显式给出三个自然数乘积，L70–78 的 $4:3:2$ 指 $K=1$ 的放大族，L80–86 用 $3:2:2$ 在 $M_0$ 处否定 L61–68 的窄普适律。该律要求闭壳层本身达到全 HF 最低，故反例自动反驳包含这些系统的广泛版本。投影后的 `any_ratio` 不单列唯一性、隔离和空间对称性，这些要引用 `three_centres` 的完整证书。三核工程未额外定义独立 UHF 泛函，子类推论属于前述数学解释。

### 3.4 两核书面证明的压力测试

**真实劈裂。** `SPLITTING.md` L24–39。IMS 局域化是到更大直和空间的等距嵌入，故第三极小极大值从下方由 $-1/8-O(1/R)$ 控制。偶奇各一试探态在 $-1/2+o(1)$，排除第三个近简并态。截平势范数 $\le0.01$，氢隙 $3/8$ 足够。用 $|q-1/R|\le2r/R^2$ 和氢尾，残差 $O(R^{-2})$。投影与 Hardy 插值给同阶 $H^2$，确保固定内球的一致误差。这个幂次估计单独不足以决定隧穿符号。

L41–77。令 $m=\max(100,|R-r|)$。上屏障的对数导数为 $\nu/m$，二阶比值至多 $(\nu+\nu^2)/m^2$，所以 $0.9\nu-1-(\nu+\nu^2)/200=0.33125>0$。拼接处一阶连续，无奇异面项。外区 $-1/r-q-E>0$，可用差的正部测试。内区输运因子给 $\partial_r F=(1/s-1/R)F$，恰消去一阶势误差。剩余 $O(e^{-r}/R^2)$，取 $Ce^{-r+Kr/R}/R$ 吸收它，常数屏障 $C'e^{-c'R}$ 在 $r\le cR$ 比 $e^{-r}/R$ 还小。放宽 $c$ 后再作单位球梯度估计合法。轴上积分直接给 $e^{-\xi}/(1-\xi)$。

L81–110。在右半空间的外法向为 $-e_1$，镜像法导数相反，故 $-\tfrac12\int(b\partial_n f-f\partial_n b)=\int f\partial_1f$。以 $x_\perp=\sqrt R z$，中面系数为 $-4/(\pi e)$ 乘 $\int_{\mathbb R^2}e^{-2|z|^2}dz=\pi/2$，给 $X\sim-(2/e)Re^{-R}$。另以 $v=r+s-R,\xi=r/(R+v)$，Jacobian 为 $2\pi(R+v)^3\xi(1-\xi)/R$。轴上两因子积的极限为 $e^{-1}/[\xi(1-\xi)]$。若 $R-r\ge100$，$s/(R-r)\le1+v/100$。否则 $s\le100+v$ 且 $(r-R)_+\le v$。结合镜像得到可积控制 $C e^{-v}(1+v)^9[\xi(1-\xi)]^{-1/2}$。因此 $S\sim (2/e)R^2 e^{-R}$。势加权时先剔两单位球，各球内贡献 $O(R^{3/2}e^{-R})=o(S)$，球外可用同一控制。

L112–125。残差 $\eta=R^{3/2}e^{-R}$。固定奇偶扇区的余谱隙给 $H^1$ 态误差 $O(\eta)$，Rayleigh 误差 $O(\eta^2)$。由两商相减得
$$
 \tau=\frac{YS-X}{1-S^2}+O(\eta^2),\qquad
 \langle L,kD\rangle=-\tau+
 \frac{\langle f,Vb\rangle-S\langle f,Vf\rangle}{1-S^2}+O(\eta).
$$
$\eta^2/(Re^{-R})\to0$，$\eta/S=O(R^{-1/2})$，恰好分别够用。故 $\beta\sim S$，没有把 $O(\eta)$ 当作 $o(\tau)$。若忽略正交化项，动能主项会失去依据。

**从谱压缩到全局。** `COUNTEREXAMPLE.md` L28–59。$M^{-2}H_{\rm phys}$ 在放大坐标为 $h_1+h_2+\lambda(W-m/r_1-m/r_2)$。低空间去 $2\bar e$ 再除 $\lambda$，多出的左核给 $-mn_L$，加 $m$ 后即 $-m(n_L-1)$。同中心积分用内积分 $(s/2+1/4)e^{-2s}$ 得 $32\int_0^\infty(s^3/2+s^2/4)e^{-4s}ds=5/8$。异中心项先定截断半径再令 $R\to\infty$，Hardy 控制去截断误差。$R e^{-R}=\lambda e^{-c}R/\log M$ 使 $\tau/\lambda,\ \beta/(\lambda R)$ 均趋 $t$。

L65–105。四点连通图的正向量恒等式给唯一基态线，两个平行态能量 0。任意两列经右酉旋转同时对角化 $F^*F,I-F^*F$，对站间跃迁作列 Cauchy–Schwarz 的等号要求成对同向。$(x-p)^2=g(x)(\sqrt{qx}+\sqrt{p(1-x)})^2$，后因子中括号在 $x\ge p\ge1/2$ 时不超过 $2\sqrt{pq}$。负交叉项只需给较大占据套此界。于是 $z(\Delta-2U\sqrt{pq})=m-Uz-Uz\sqrt{1-z^2}\ge1/16$。等号能量只能在 $x=y=p$，列同向即同一占据平面。复图的一阶变化为 $Z=-\sqrt{pq}(X+X^*)$，二次余项 $2U\det Z\ge-4Upq\|X\|_F^2$。独立展开 (6) 两侧差为零，故全复方向都有统一正曲率。

L109–139。至少一个高轨道的代价为常数，另一个至多损失 $\tau$，由此及椭圆界合成 $H^1$ 正隙。六维低试探和余空间下界在同一阈值两侧，低谱维数恰为六。高投影方程用自身测试，吸收 $O(\lambda)\|q'\|_{H^1}^2$ 得 $O(\lambda)$ 态误差。两个正交基态若沿子列共存，其低投影极限必同线而正交，矛盾。

HF 先定位所有不高于参考能的投影。高代价加 Hardy 下界给 $O(\sqrt\lambda)$，低列重正交化代价 $O(\lambda)$，对压缩能除以 $\lambda$ 后产生 $o(1)$ 误差。有限维紧性与唯一极小迫使全部竞争者进图。按缺陷 1 变换，令 $G=I+X^*X+Y^*Y$，则高项为 $\operatorname{tr}(Y^*A_0Y G^{-1})$。由 $D(G^{-1})=-G^{-1}(DG)G^{-1}$ 及 $L^2$ 范数受 $A$ 范数统一控制，其 $YY$ Hessian 是 $2I+O(\|X\|^2+\|Y\|_A^2)$。扰动至四阶有界且带 $\lambda$，因此在固定小球中一致强凸。闭球弱紧、凸连续函数弱下半连续、边界代价固定，得到唯一高极小。混合导数 $F_{YX},F_{YXX}$ 在解处均 $O(\lambda)$，由逆 Hessian 界一、二次求导得 $Y_M=O_{C^2}(\lambda)$。归约后除 $\lambda$ 只损失 $O_{C^2}(\lambda)$。低图上 (6) 保持强凸，定位排除边界，给真实全局唯一投影。由自旋旋转不变，秩二投影为秩一空间投影张量自旋恒等。取模不增动能和椭圆正性给正轨道。全程未用迭代稳定性代替极小性。

**符号与端点。** L143–160。$2\kappa$ 的对角常数对归一化低态相消，高块和交叉项总误差 $O(\lambda)$。物理放大并除 $M\log M$ 后该误差为 $O(1/\log M)$。取 $t=635/2436$，$\rho=2/5$ 确解 (4)。对 $s(s+U-m)(s+U+m)-4t^2(s+U)$ 用 Fraction 在 0.618557 和 0.618558 代入，分子分别为 $-5134776333472309,\ 43617173983811959$，分母均正。由左端得 $a<2.14056,\ b<0.23238$，故上界
$$
 -111339720550/8371310944647<-0.01330<-0.013 .
$$
另用 (D2) 得稳定余量 $64807/141288$。L164 的双激发能量改善重算为 $[(2/5)/16-(304/120)/256]/(1+1/256)=58/3855$。若要完全避开分支微分，固定 $M$ 后令 $f_i(d)=d^2E_i(d)=\inf(T+dV)$。各 $f_i$ 在 $d>0$ 有限凹，故在所取闭区间局部绝对连续且几乎处处可导。可导点的每一极小态均有 $T_i=(f_i-df_i')/d^2$。从而 $(dC)'=T_E-T_H$ 几乎处处，积分即给所需负点，足以完成备选论证。

### 3.5 附加研究稿抽检

**相对差额。** `RELATIVE.md` L15–36。固定形状后 $d^2e(d)$ 对 $d$ 的导数为缩放势期望，因而 $d e'=-e-k$。移动核二次型估计也可直接由 $|1/r-1/s|\le |u-v|/(rs)$ 配两次 Hardy 得到。对簇态截断，远簇势 $O(1/R)$，截断对易子含 $O(1/R)$ 的一阶项，固定余隙足以控制投影误差。这里只需低空间整体连续，不能分别要求两个近交叉的本征向量一致连续。

L40–72 的矩形映射在两侧将 $d$ 推向内部，在底边、顶边分别把 $R$ 向上、下推。夹紧后若有边界不动点，与严格方向相矛盾。底边以 $F_1^2$ 增补的办法在共同零点不改变方程。若解的 $R$ 有有限聚点，则出现最低二维矩阵为标量，违背正基态单重性。$D_1-\epsilon=t_1d_*$ 的符号正确，因为双占投影之差在两电子空间等于 $n_A-1$。按每个 $M$ 选足够近的有理坐标，要求 $o(\lambda)$ 比一般的 $o(1)$ 强，文稿已写到这一点。

L74–111。近端试探对 $e^{-1}$ 用 $[0.3678,0.368]$ 反向取最坏分子、分母，得 $-2239821/1394000<-803/500$。远端的交叉项平方代价 $48/(12^4/8)$ 加 $5/12^2$ 后总数为 $275/432$。实算 $[(803/500)/(275/432)]^{25}/18^8\approx1.0121265>1$，严格比较用有理数。对数中值给 $k_B/|e_B|<17/25$。球壳端用 $\pi^2<10$ 有 $k/|e|<1/399<1/200$，由形式误差和孤立隙取固定有限分割即可。$q$ 可在严格上穿的小开区间内取有理。将 $n_H=50/29,n_E<193/125$ 代入 (R4)，最坏边界分别给
$$
 2612/86625=0.03015295\ldots,\qquad 64647/626000=0.10326996\ldots .
$$
均以 HF 动能为分母。未见比例、偏置或量词硬伤。该论证要求随 $M$ 调几何。

**低频破缺。** `HOOKE_UHF.md` L15–44。$D^3=2g$，展开 (U1) 正好恢复 $(|x|^2+|y|^2)/2+g/r-3D^2/4$。径向平移后势下界 $z^2/2$ 控制紧性，局部极限 $3z^2/2$，半线零延拓无跃变。精确零点修正 $(3+\sqrt3)\sqrt\alpha/2$。RHF 试探的经典超额由 §3.1.5 得 $63/(16p)+o(1/p)$，夹住非负 $K$。

L48–90。楔积上一体坐标和分成原行列式的迹与两个正交单激发。对坐标只需 $X_ju_i\in L^2$，交换两个坐标的内积给 $[A_j,A_k]=B_k^*B_j-B_j^*B_k$。迹有界而平方迹总和为 $D^2/2+O(D)$，所以至少一个二阶矩阵有 $\gtrsim D$ 的本征差，其他矩阵在其基中非对角为 $O(D^{-1})$。这一步对复自旋同样有效。反序轨道在错误中心固定球内的质量 $O(D^{-2})$，局部势有界，外部由 $V_g-m\ge0$ 舍去，不能在全空间对奇核直接作一致展开。中心化后每列势为 $\xi_\parallel^2+|\xi_\perp|^2/4$，两列零点能和 $2\sqrt{2\alpha}$。先令 $g\to\infty$ 再对固定割线宽度取零极限得到动能，常数差 $(3+\sqrt3)/4-\sqrt2=-0.23120086048\ldots$。核心论证成立，未推得破缺临界频率。

**其他书面稿的抽查边界。**

- `EXPLICIT.md` L19–25、71–105、116–139、159–197。$Re^{-R}/\lambda=(et/2)R/\log M$。$Q$ 块凸组合的质量余量 $199/800-33/200>0$，梯度系数 $1/800$。$200\lambda\|y\|$ 的 Young 代价为 $2\cdot10^8\lambda^2$。$K=125/841$，$\Delta-K>0.60$，末段 $0.59-0.161-0.1=0.329>0.30$，$0.04\cdot10^{-5}>10^{-7}$。抽查支持这些显式余量。未把全部局部 PDE 常数作独立形式化认证。
- `SMOOTH.md` L24–35、46–74。先投影再正交化作用于已移位矩阵，避免把 $o(1)$ 当 $o(\tau)$。软核有 $b\alpha^{2+\nu}R^\nu=U_*\tau$，异阱减常数后为 $-U_*\tau$。紧支撑阱的指数尾控制高低耦合，纯高块只需 $o(1)$。接触相互作用用形式对偶足够。
- `RADIAL.md` L49–81、85–127。半线奇延拓去掉全线偶能级 $-2$。令 $u=\tanh r$，中心势期望 $9\int_0^1u^2(1-u^2)du=6/5$，故动能 $7/10$。全线壳动能 $1/6$，两者比 $5/21$。非对角主项积分 $\int_{\mathbb R}e^{-t}\operatorname{sech}^3t\,dt=2$。角动量界 $1/(80\cdot256^2)>10^{-7}$。$69/8410-0.0003-0.001>0.006$，比例剩余 $131/43500$ 一致。以上为抽查，未逐一认证 (F2)–(F4) 的每个误差预算。

### 3.6 六维二聚体的全局性

`lean/HFKinetic/Fermion.lean` L16–53。以 $1=L\uparrow,2=D\uparrow,3=L\downarrow,4=D\downarrow$ 排序，实际振幅次序为 $(13,14,23,24,12,34)$。六个二阶子式对应 $\wedge^2\mathbb C^4$ 的正交归一基。前四个的对角为 $(U-d,0,0,U+d)$，跃迁边为 $(13,14),(13,23),(24,14),(24,23)$，各系数 $-t$。后两态因 Pauli 禁戒无跃迁，两站一体能相消。故全二次型正是代码 `ham`。把 $12,34$ 漏出范数会给错误极小化，实查两者在 `singles`、`mass` 和 `ground_form` 中均在。`lowest` 和 `globalHF` 都要求证人质量正，用交叉相乘比较所有竞争者。外积允许非正交及零列，零竞争者只给 $0\le0$，非零者正交归一后仅改总复倍数。

L75–156 的精确侧分解展开后 $|A|^2$ 系数为 $2t/a=s+U-d$，$|B|^2$ 系数 $2t/b=s+U+d$，两个混合项对角 $t(a+b)=s$，两平行态惩罚为 $s$。零余量即 $\mathbb C(a,1,1,b,0,0)$。Slater 的必要条件由 $p_{12}p_{34}-p_{13}p_{24}+p_{14}p_{23}=0$ 给出，证明只用必要方向，取等态另有真实双列构造。

**独立重算 (D1)。** 对 `DISCRETE.md` L14–39 的一般 $\rho$，将四个旋转后的站点振幅代入，SymPy 有理恒等化简得范数差、行列式约束差、(D1) 差均为 0。该步可分实部、虚部做同一实对称二次型验证。由 $2|ab|\le2|xy|+2|ce|\le S$，得 (D2)。严格余量排除所有非参考方向。$\Delta<4Upq$ 时选上下两列分别旋转 $\pm\epsilon$，二阶项为 $2(\Delta-4Upq)\epsilon^2$，方向与文稿相符。

`Global.lean` L10–34、37–99 固定 $\rho=2/5$，旋转的 $(p,l,q)=(25,10,4)/29$，$\Delta=29t/10,\ K=200U/841$。`undo` 和 `rotate_constraint` 保障任一原振幅均可用 `hf_form`，再用 `hf_coercivity`、`shell_minimum`、`shell_unique`。没有把待比较的行列式限为此斜率。斜率只限制这套闭壳层证书能直接覆盖的参数。

| 自行以 Fraction 复算 | 第一组 | 第二组 |
|---|---:|---:|
| $\Delta-2K$ | $779/510$ | $593/390$ |
| 精确能量 | $-116/51$ | $-28/15$ |
| HF 能量 | $-1129/510$ | $-719/390$ |
| 归一化跃迁差 | $-66032/990089$ | $48/5941$ |
| 左占据差 | $-55993/990089$ | $-101/5941$ |

`Witness.lean` L15–41 的存在证人是第一组。结合 `exact_line` 和 `shell_unique` 可得任一极小对的相同动能，单独 `rational_dimer` 的字面量词为存在。第二组 $\rho=2/3$ 由一般书面恒等式核验。L43–117 的另外两项仍是有限模型。强占据差点的世俗多项式在 1.70263、1.70265 的值分别为 $-464598332339073/841000000000000000$、$1771334984357/6728000000000000$，从而 $a<1.5627,\ b>0.14$，$N_E<193/125$，$\Delta-2K=69/8410$。这里没有把占据差直接当作连续动能差。

### 3.7 来源、量词和原创性边界

对照本地 PDF 正文及线上固定版本，抽取正文用 `pypdf`，对外部记录只读请求，响应和校验均在内存处理。

- [CLB 原文](https://dft.uci.edu/pubs/CLB22.pdf) 第 1、2、5、6 页和 [arXiv 版](https://arxiv.org/abs/2206.11372) 的式 (7)、(8)、(25) 确实区分固定外势和固定密度。令 $C=E_{\rm HF}-E$，从原文的负相关能约定得到 $T-T_{\rm HF}=C+RC'$。共同驻点足够，只有一条曲线驻定时不能删导数。核排斥公共项相消。原文限于无自旋极化、无破缺、非相对论、无磁场情形，强调连续裸库仑问题。Hooke 数值支持无法覆盖全频率。
- [2023 年综述](https://doi.org/10.1007/s11005-023-01665-z) 的[预印本](https://arxiv.org/abs/2207.05794) 第 10–11 页，第 6 问中 (48)–(49) 固定密度，(52)–(55) 固定外势，图 2 横轴止于 1 Å。列为同一问题的再提问恰当。该文没有 Levy 署名。
- [Fei 早期记录](https://zenodo.org/records/24629774) 与[后续记录](https://zenodo.org/records/24751095) 返回日期为 2026-11-28 和 12-02。两份 Lean ZIP 的 MD5 同为 `ae3b834d42bf09c3a2fe1bcda014652a`。后者正文、补充与[固定提交](https://github.com/felixfei-research/hartree-fock-kinetic-energy/tree/bf9a8fdc7e2da840493507e7551129034e34aa7f)下载结果和本地相同，MD5 分别为 `410f750059e799fafda4b0d5b921c755`、`04adb07672f5c30ec5903067da7e3acf`。第 3 页定理 2.1 取 $(2M,M,M,M)$，固定有理形状、每个充分大整数倍及某个正裕量。补充材料 S3、末段明确低电荷数值的全局性和连续误差限制。不能把四核原结论列成本工程原创。
- [Yang 1.0](https://zenodo.org/records/24720823) 和 [1.1](https://zenodo.org/records/25061617) 的出版日为 12-01 和 12-10。主 PDF 的 MD5 均为 `3c92a63ce457857080e9d97bc6dc210e`，与[固定提交](https://github.com/HandsomeSteven666/hartree-fock-kinetic-energy-counterexample/tree/fe8dcb528a3a4959706dd4ad8aac9df32611b3a0)和本地相同。定理 1.1 已有 $(3M,2M,2M)$ 和任意绝对差。第 10 页 (5.4)–(5.8) 及 Remark 5.1 允许 $\widehat d$ 随 $M$ 变化。局部稿所用原子与双核簇共振机制有明确先例。一般电荷比和固定形状量词是可以具体比对的增量，其学术新颖性还应评估由前作方法直接推广的难度。
- [hyperammonemia 的解析稿](https://github.com/hyperammonemia/hartree-fock-kinetic-witness/blob/72cdb9d4ffee96e9950abc108c72ac92d5817945/continuum-witness.md) 与[形式化说明](https://github.com/hyperammonemia/hartree-fock-kinetic-witness/blob/72cdb9d4ffee96e9950abc108c72ac92d5817945/VERIFICATION.md)重新取回，MD5 与本地 `work/radial.txt`、`work/radformal.txt` 一致。其构造是逆造径向限域势和高频尾部，已有解析论证及部分 Lean 结果，完整物理命题仍列有待证前提。该提交时间是 2026-11-25 20:33:42 UTC。
- [Giarrusso 与 Pribram-Jones](https://arxiv.org/abs/2204.11952) 的式 (11)、RHF 约定及图 3 已给固定偏置下负跃迁差先例。这里可单列的是有理见证和全复 Slater 极小证明。双中心半劈裂与 [Gniewek–Jeziorski](https://arxiv.org/abs/1406.1905) 的交换能约定应注意相反符号。

**检索边界。** 按题名、作者、Hooke 全频率、两核反例和 Hubbard 负差检索，并查询 GitHub API 与 DataCite。OpenAlex 的 `cites:W4297879066` 两次请求均返回 HTTP 429。不能据此断言已核尽引用或某结果全球首创。已核实的前作归属总体诚实，尤其是区分复建、扩展和数值候选。此审计没有认证每篇预印本的全部证明。

### 3.8 机器核验的实际范围与输出

**只读执行。** 使用本地 4.24.0（提交 797c613e）与 4.19.0（提交 6caaee84）编译器。将相应工程及其各依赖的 `.lake/build/lib/lean` 绝对路径加入进程内 `LEAN_PATH`，4.24 另加 `work/fei/.lake/build/lib/lean`。在各工程根目录执行下列命令形式，不传 `-o`，未调用会刷新构建产物的 Lake。这里的 `lean.exe` 表示该工程所用版本的绝对路径。

```text
lean.exe -j2 -DwarningAsError=true Audit.lean
lean.exe -j2 -DwarningAsError=true Triad.lean
lean.exe -j2 -DwarningAsError=true HFKinetic.lean
lean.exe -j2 -DwarningAsError=true BatchAxiomAudit.lean
lean.exe -j2 -DwarningAsError=true --stdin
python -B -X utf8 run.py --check
```

实测三个批量公理遍历均返回 0。以下列为声明数、其中定理条目数、传递公理并集。

| 入口 | 声明 | 定理 | 传递公理 |
|---|---:|---:|---|
| `three/Audit.lean` | 156 | 99 | propext, Classical.choice, Quot.sound |
| `lean/Audit.lean` | 1512 | 1226 | propext, Classical.choice, Quot.sound |
| `work/fei/BatchAxiomAudit.lean` | 5746 | 4427 | propext, Classical.choice, Quot.sound |

核对 `FORMAL.md` L24–38 以及 `results/` 下两份构建、两份审计及 Fei 审计记录。本次重新执行顶层 `#print axioms`，Triad 53 个不同名称中 51 个为标准三项，`Triad.Ratio.ha` 和 `Triad.Ratio.positive` 无公理。HFKinetic 72 个均为标准三项。特查的每个入口均打印 `[propext, Classical.choice, Quot.sound]`。对本地数学模块和 Fei 的 Research 源码扫描未见用 `sorry`、`admit`、`native_decide` 或新增公理完成证明。早期日志不作现版本依据。

**源码重验。** 逐文件直接送编译器复验 `three/Triad/` 全 9 个和 `lean/HFKinetic/` 全 19 个模块，均返回 0。Fei 另逐文件重验以下 14 个模块，均返回 0。

```text
HFDilation HFPhysicalClass HFDilationVariational HFFullCounterexample
HFWedgeDomain HFMinimizerBound HFMinimizerKinetic HFClosedShell
HFExactProtection HFExactIsolation HFSlaterEnergy HFIntrinsicCoefficient
HFIntrinsicRegularity HFCorrelationKinetic
```

每个单独文件的导入仍使用现存编译件。为防同名旧对象掩盖本地核心源码问题，另在内存中收集外部导入、删除本地互相导入行、逐文件结束匿名 section，以 `--stdin` 串联源码并由编译器重新生成证明项。二聚体按 Fermion、Global、Witness，外部仅 Mathlib。三核按 Geometry、Resonance、Detuned、Drop、Margin、Restricted、Physical、Result，外部只导入 `Research.HFFullCounterexample`。两次退出码 0。前者复打 `rational_dimer`、`two_centre_limit`、`concentration_dimer`、`shell_unique`、`exact_line`，后者复打 `three_centres`、`any_ratio`、`counterexample_432`、`not_fixedFieldLaw`，均只见标准三项。

**附加内核重放。** 我把源文件导入的非项目模块另建为基础环境，使用 `Lean.Environment.replay` 将项目 `ConstantInfo` 按依赖顺序重新送入内核。4.19 以 12 个直接 Mathlib 导入为基础，4.24 合并 Research 和 Triad，以 103 个直接 Mathlib 导入为基础。首次 4.24 合并时内核报 `constant has already been declared 'ContinuousMultilinearMap.instSub.congr_simp'`。查明是在 `Research.HFCoulombInteraction` 中也产生的同名辅助项。我对两个环境的类型和证明值表达式作相等检查，均为真，故仅在本次内存重放集合删去该重复副本，保留基础环境中的同一声明。结果如下。

```text
4.19   kernel replay total 1512 skipped 0 base duplicates 0
       replay completed missing 0
4.24   duplicate ContinuousMultilinearMap.instSub.congr_simp typeEq=true valueEq=true
       kernel replay total 5901 skipped 4 base duplicates 1
       replay completed missing 4
```

4.24 原集合 $5746+156=5902$。一个基础重复项，5897 项实际重放，另四个是 `Research.InstrumentTree` 下 `historyFintype`、`amplitude`、`History` 及 `Research.HaarChoiCore.recordCount` 的 `._unsafe_rec`，重放器按实现跳过 unsafe/partial。对四个三核入口另行以 `Lean.CollectAxioms.collect` 遍历类型和证明体并检查 `visited`，四个跳过项和重复辅助引理全部不在依赖中。下列为实际查询节选。

```text
Fei modules 103, declarations 3829, axioms [propext, Classical.choice, Quot.sound]
Research.HFFullCounterexample.exists_full_coulomb_counterexample false
Research.HFMinimizerKinetic.exists_kinetic_rigidity true
Research.HFDilation.kinetic true
Research.HFCorrelationKinetic.exists_actual_kinetic_difference_expansion true
Triad.Ratio.resonant true
Triad.ExplicitShell.restrictedAttains true
CLB.not_law false
```

从 `HFFullCounterexample` 进入依赖的是 `CertifiedSystem` 的构造、投影及类型别名。上述 103 个 Fei 模块与重放环境的 103 个直接 Mathlib 导入是两次不同统计。内核重放覆盖编译件的证明项，不等于从空缓存重建每个依赖。本次没有逐行人工审核全部 127 个上游模块，也没有改动其构建目录。

**来源一致性与数值抽检。** 重新读 ZIP，SHA-256 为 `8efbf5a9365f8bac50db24374b4d5a8185c22902ae506f93ace8423722b8a44c`。132 个 Lean 文件及三个配置直接比字节，135 项零差异，Research 下 127 项。`external/CLB.lean` 与 `three/Triad/FourCentre.lean` 逐字节相同。只读 `run.py --check` 返回 `PASS`，模式 `saved_logs`。另在内存重跑 `constants.py`、`hubbard_exact_certificate.py`，JSON 对象与存档相等。

对 613 条三维记录重算两种动能差，直接相减与存档差的最大绝对值均约 $9.16\times10^{-8}$ Hartree，最大发生在 $M=10000$。脚本用两向量之差与和组成双线性式减小相消。五条小样本的稠密对照字段最大绝对差 $4.594\times10^{-10}$。两核 $(5,4)$ 两条大基组记录的 RHF 差分别为 $-0.01577676849,-0.01566999318$，HeHH 控制值 $-0.01254860262$，氢分子 $R=3$ 的 RHF 与 UHF 值为 $+0.15797601482,-0.05420610355$。这只是数据和脚本的一致性核查，未重新求解全组 CI 和自洽方程。数值证据不参与四项评级。

### 3.9 可直接复验的独立有限区间脚本

本段是审稿时实际运行的另一套计算，依赖 Python 和 `python-flint`，在内存生成多项式。输出中的整数是 §3.2 的下界。代码含必要时的二分后备路径，实测每项区间数都是 1，深度都是 0。以默认断言开启的 Python 运行。

```python
from flint import fmpq as R, fmpq_mpoly_ctx,fmpq_poly
from math import factorial, isqrt
from itertools import accumulate
def atan(k):
 l=sum(R((-1)**i,k**(2*i+1)*(2*i+1)) for i in range(120))
 return l,l+R(1,241*k**241)
a,b=atan(2); c,d=atan(3)
L=4*(a+c);U=4*(b+d)
m=10**50
lo=R(isqrt(m*m*int(U.denominator)//int(U.numerator)),m);hi=lo+R(1,m)
assert hi**2*L>1>lo**2*U
print('w',lo)
x,w=fmpq_mpoly_ctx.get(['x','w']).gens()
def pos(name,f,a,b,cut=0):
 a,b=R(a),R(b)
 deg=int(f.degrees()[0])-cut
 c=[R(0)]*(deg+1);err=0
 for (i,j),v in f.to_dict().items():
  i=int(i)-cut;j=int(j)
  assert i>=0
  c[i]+=v*lo**j
  err+=abs(v)*b**i*(hi**j-lo**j)
 def lower(l,r,level=0):
  t=fmpq_poly(c)(fmpq_poly([l,r-l]))
  g=min(accumulate(t.coeffs()))
  if g>err:return 1,g-err,level
  assert level<=15
  mid=(l+r)/2
  nl,gl,dl=lower(l,mid,level+1);nr,gr,dr=lower(mid,r,level+1)
  return nl+nr,min(gl,gr),max(dl,dr)
 n,g,dep=lower(a,b)
 print(name,deg,n,dep,'floor(min*10^8)',int(g.numerator*10**8//g.denominator),'err<1e-10',err<R(1,10**10))
def mom(i):
 if i%2:return factorial((i-1)//2)*w
 j=i//2
 return R(factorial(2*j),4**j*factorial(j))
def ip(f,g):return sum(a*b*mom(i+j) for i,a in enumerate(f) for j,b in enumerate(g))
def rel(q,right,check=False):
 a,b,c=(q,q*(q-1)/3,q*(q-1)*(q-2)/15) if right else (q*(92+11*q-3*q*q)/100,q*(q-1)*(224+70*q)/1000,29*q*(1-q)/1000)
 u=[0,1,a,b,c]; du=[1,2*a,3*b-1,4*c-a,-b,-c]
 h=[q-a,3+q*a-3*b,4*a+q*b-6*c,5*b+q*c,6*c]
 n=ip(u,u);e=(ip(du,du)+ip([0]+u,[0]+u)+3*n)/2+q*ip(u,u[1:])
 assert ip(h,u)==e
 A=5+9*q/20; gap=A*n-e
 if check:
  l,r=(R(9,10),R(9,2)) if right else (0,1)
  pos('N',n,l,r);pos('gap',gap,l,r)
 return e,n,A*e-ip(h,h),gap
def assemble(right):
 e,n,h,g=rel(x,right,True)
 _,_,b,d=rel(9*x/10,right)
 return h*n*d-15*e*g*d+15*b*g*n,2*g*n*d
def rhf(q,need=False):
 u,v=1+q/20,1+18*q/125
 D=u**2*v**2
 # R^2 minus its mean, scaled by a, and erf(r)/r minus its mean, divided by b
 c=(v**4-u**4)/2
 J=2*q*w*u**3*v
 N=3*(u**4+v**4)/2+J
 if not need:return N,D
 G=7*D/2-(N+J)/2
 S=3*c*c/2-c*J/2+4*q*q*u**6*v**2/3-J**2
 pos('G',G,0,R(2,3))
 return N*G-2*S,D*G
A,B=assemble(False);E,F=assemble(True)
N,D=rhf(x);P,Q=rhf(13*x/10,True)
pos('weak',A*D*Q-3*N*B*Q+5*P*B*D/2-x*x*B*D*Q/200,0,R(2,3),2)
for a,b,l,r in [(A,B,R(2,3),1),(E,F,1,R(9,2)),(1,1,R(9,2),20)]:
 if a!=1:pos('lower',a,l,r)
 pos('M',729*x*x*(D*b)**3/250-(N*b/2-a*D)**2*(N*b+a*D),l,r)
```
