# Hartree–Fock kinetic energy at fixed external potential

[中文主页](README_ZH.md) · [Formal scope](FORMAL.md) · [Reproduction](REPRODUCE.md) · [Audit responses](REVISION.md)

**Hartree–Fock kinetic energy can exceed the exact ground-state kinetic energy.** This repository studies two electrons in the same fixed external potential, with the convention $T_C^X=T_{\rm exact}-T_X$. Each state minimizes total energy in its own variational class. The Kohn–Sham bound at the exact density does not determine the sign of this difference.

## Three Coulomb centres

For positive integers $\max(b,c)<a<b+c$ and any prescribed $K>0$ Hartree, there exist positive rationals $A,B$ and an integer $M_0>0$ such that **every** integer $M\ge M_0$ gives a counterexample with charges $(aM,bM,cM)$ at
$$
(-A,0,0)/M,\qquad(A,-B,0)/M,\qquad(A,B,0)/M.
$$
Every exact and global HF minimizing pair satisfies $T_{\rm HF}-T_{\rm exact}>K$. The proof uses the full weak $H^1$ domain and the bare Coulomb repulsion. A closed shell attains the global spinor HF minimum, so the comparison also applies to the restricted and unrestricted classes. The proof supplies no explicit small-charge geometry or threshold.

Start with [the theorem statements](three/Triad/Result.lean), [the physical certificate](three/Triad/Physical.lean) and the [proof guide in Chinese](TRIAD.md). The project builds on [Felix Dongting Fei’s four-centre Lean development](https://doi.org/10.5281/zenodo.24751095). [Xiuzhi Yang’s manuscript](https://doi.org/10.5281/zenodo.25061617) already treats the $3:2:2$ family and arbitrary absolute margins, allowing the rational shape to depend on $M$. Here the ratio varies over the stated range and the same rational shape works for all sufficiently large $M$. No priority claim is made. See [literature](LITERATURE.md) and [attribution](three/NOTICE.md).

## Other results and limits

| Subject | Evidence |
|---|---|
| [Hubbard dimer](lean/HFKinetic/Witness.lean) | Lean proves a rational hopping difference of $-66032/990089$ with a global complex Slater minimum. |
| [Hooke atom](HOOKE.md) | Written proof of strict RHF positivity at all positive frequencies. Lean verifies scalar comparison bounds. The operator estimates require human review. |
| [Two nuclei](COUNTEREXAMPLE.md) | Written argument with [one-electron splitting estimates](SPLITTING.md) and finite-dimensional Lean results. |
| [Computations](NUMERICS.md) | Finite grids, partial waves and basis sets. Solver diagnostics alone cannot certify continuum global minima. |

## Quick checks

Use Python 3.10 or later at the repository root. Both commands below use only the standard library.

```bash
python -B run.py --check
python -B -m unittest discover -s tests -v
```

The first command checks the [SHA-256 manifest](results/lean-evidence.json), saved logs and numerical records. For fresh builds, install `python-flint==0.9.0` and `mpmath==1.3.0`, put Lake and Git on PATH and make Lean 4.19.0 and 4.24.0 available through elan. Run `python -B run.py --lean`. Initial dependency downloads and compilation may take time. [Build and data notes](REPRODUCE.md) give separate commands for each project. See [licensing](LICENSES.md) before redistribution.

## Contact & AI Assistance Disclosure

* **Contact**: `CAOXIANYUE2020@gmail.com`
* **AI Assistance Disclosure**: The analytical derivations, numerical verification scripts, Lean 4 extensions, and independent audit workflow in this repository were developed with AI assistance. Exact boundaries between machine-checked and written results are documented in [FORMAL.md](FORMAL.md).
