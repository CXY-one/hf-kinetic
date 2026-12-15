# 复现计算与形式化证明

所有命令均以仓库根目录为起点。仓库含最终结果、上游证明源码和两个工程的依赖锁。初次构建需要可用的 Lean 工具链、Git 以及下载 Mathlib 等依赖的网络条件。日常查看数据无需编译。

## 1　无需安装第三方库

Python 3.10 或更高版本，保持断言开启。读取结果时使用以下命令。

```bash
python -B run.py --check
python -B -m unittest discover -s tests -v
```

第一条核对 [Lean 证据清单](results/lean-evidence.json)、公理输出、记录数量、能量顺序、残差和所选 UHF 梯度。第二条包括同名定理的改弱模拟、梯度误用、收敛标志与谱下界分离、文档链接四项回归测试。模拟在内存中完成。

[GitHub Actions](.github/workflows/check.yml) 运行这些检查，另用标准库重算二聚体及一套 Hooke 有理数证书。该工作流不启动 Lake 或 PySCF。历史日志的证据边界见 [FORMAL.md](FORMAL.md)。

## 2　重新计算短时证书

建议在单独的 Python 环境中执行。以下命令重写短时证书和 `results/verification.json`。

```bash
python -m pip install python-flint==0.9.0 mpmath==1.3.0
python -B run.py
```

其中 [Hubbard](scripts/hubbard_exact_certificate.py)、[两核常数](scripts/constants.py)、[Hooke 独立检查](scripts/hooke_independent.py) 可以单独用标准库运行。[Hooke FLINT 检查](scripts/hooke_certificate.py) 和[径向积分](scripts/radial_constants.py) 分别需要上述两个库。[原审计 §3.9](AUDIT_REPORT_GPT-6.md)另附第三套 Hooke 有理验算脚本。

## 3　Lean 重建

[lean](lean/lean-toolchain) 固定 Lean 4.19.0，[three](three/lean-toolchain) 固定 Lean 4.24.0。两者分别锁定自己的 Mathlib 修订版。`three` 通过本地相对路径引用 [vendor/fei](vendor/fei)。已安装 elan 且两套工具链可用时，完成上节的 Python 安装后运行

```bash
python -B run.py --lean
```

脚本在各自目录调用 Lake，生成 `work/replay-lean-build.txt`、`work/replay-three-build.txt` 和对应的 `*-audit.txt`，保留发布版日志和清单。如本机已有 `work/fei/toolchain/bin/lake.exe`，三核工程优先使用该本地程序。源码包默认用 PATH 中的 Lake 和各自的 `lean-toolchain`。原研究机使用了仓库内部的依赖缓存和本地包路径覆盖，均未打包。

仅验证 Lean 时无需 Python 依赖，可直接执行下列命令。首次获取缓存的 `lake exe cache get` 为可选加速步骤，缓存不可用时可从源码构建。

```bash
cd lean
lake exe cache get
lake --wfail build
lake env lean -DwarningAsError=true Audit.lean
cd ../three
lake exe cache get
lake --wfail build
lake env lean -DwarningAsError=true Audit.lean
cd ..
```

如需单独复建 Fei 原库，在 `vendor/fei` 目录运行 `lake --wfail build` 和 `lake env lean -DwarningAsError=true BatchAxiomAudit.lean`。原始归档文件校验值见[比对记录](results/external-fei-check.json)。仓库没有附带原始压缩包，独立比对可从 [Zenodo](https://doi.org/10.5281/zenodo.24751095) 取得 Lean 源码归档，保存为 `work/feizip.zip` 后执行只读检查。

## 4　大规模数值重跑

[requirements.txt](requirements.txt) 记录研究环境的版本。完整重跑依赖有可用原生库的 PySCF、NumPy、SciPy、h5py 等。请使用能安装这些版本的平台。全量拟合与迭代耗时较长，并会覆盖对应的 JSON，保留原始证据时可在另一份检出中操作。

```bash
python -m pip install -r requirements.txt
python -B run.py --full
```

单独运行小规模三维稠密交叉检查可用 `python -B scripts/coulomb3d.py check`。浮点结果随平台和线程数可能在末位变化。各批次名、单位、截断范围和数值证据边界见 [NUMERICS.md](NUMERICS.md)。`--full` 重算数据，`--lean` 重建形式化工程，二者可合用。`--check` 单独只读运行。
