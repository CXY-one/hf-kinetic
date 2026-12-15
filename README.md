# Hartree–Fock Kinetic Energy at Fixed External Potential

[中文主页](README_ZH.md) · [Proof status](FORMAL.md) · [Reproduction guide](REPRODUCE.md) · [Audit responses](REVISION.md)

## Overview

**Can Hartree–Fock kinetic energy exceed the exact ground-state kinetic energy?** Yes. Two point nuclei suffice even when the global Hartree–Fock minimum preserves symmetry. For Hooke’s atom, the opposite ordering holds for restricted Hartree–Fock at **every positive frequency**.

We compare two electrons in the same external potential $v$. Each state minimizes **total energy** in its own class. We write $T_C^X[v]=T_{\rm exact}[v]-T_X[v]$ for restricted (RHF), unrestricted (UHF) or general spinor (GHF) Hartree–Fock. A **reversal** means $T_C^X<0$. The Kohn–Sham bound $T_{\rm exact}\ge T_s[n_v]$ uses the exact density, whereas HF generally optimizes a different density.

## Main Results at a Glance

| Result and proof | Main finding | Proof status |
|---|---|---|
| [Hooke’s atom](HOOKE.md) | $T_{\rm exact}>T_{\rm RHF}$ for every $\omega>0$ | Analysis, exact arithmetic and Lean algebra |
| [Two nuclei suffice](COUNTEREXAMPLE.md) | Two integer point nuclei suffice without symmetry breaking | Analysis and partial Lean verification |
| [Three Coulomb centres](TRIAD.md) | General admissible charge ratios, a common rational shape for any prescribed absolute margin | **End-to-end Lean 4** |
| [Non-vanishing relative reversal](RELATIVE.md) | Over 3% with three nuclei and over 10% with a fixed finite number | Analytical proof |
| [Low-frequency symmetry breaking](HOOKE_UHF.md) | UHF and GHF reverse the RHF ordering, with exact leading coefficients | Analytical proof |
| [Spherical potential](RADIAL.md) | Over 7.5% for one specified smooth attractive potential | Quantitative analytical proof |
| [Smooth double wells](SMOOTH.md) | Over 10% for constructions with Coulomb, contact, soft-Coulomb or Gaussian repulsion | Analytical proof |
| [Explicit two-centre example](EXPLICIT.md) | Fully specified finite charges, separation and error bounds | Quantitative analytical proof |
| [Hubbard dimer](DISCRETE.md) | Hopping difference $-66032/990089$ at a global complex Slater minimum | **End-to-end Lean 4** |
| [Low-charge candidate](NUMERICS.md) | Negative kinetic difference for charges $(5,4)$ in two large basis sets | Finite-basis evidence |

All percentages use $T_{\rm HF}$ as the denominator. The linked research notes are in Chinese.

## Principal Theorems

### Theorem I — Hooke’s atom at all positive frequencies

$$
\boxed{T_{\rm exact}(\omega)>T_{\rm RHF}(\omega)\qquad\forall\,\omega>0}
$$

For the three-dimensional harmonic trap $v(r)=\omega^2r^2/2$ with bare Coulomb repulsion, the inequality holds for the global closed-shell minimum. The [analytical proof](HOOKE.md) bounds the exact kinetic energy from below and the RHF value from above. The bounds stay strictly apart across the entire coupling range. Independent [FLINT](scripts/hooke_certificate.py) and [Python Fraction](scripts/hooke_independent.py) calculations certify polynomial inequalities. [Lean](lean/HFKinetic/Hooke.lean) verifies the algebraic comparison given the analytical bounds.

### Theorem II — Minimal two-centre Coulomb counterexamples

$$
\boxed{N_{\rm nuclei}^{\min}=2}
$$

Consider two nonrelativistic electrons in three dimensions, positive integer point nuclei, bare Coulomb repulsion and a symmetry-preserving global HF minimum. For one nucleus the virial theorem gives $T_{\rm exact}-T_{\rm HF}=E_{\rm HF}-E_{\rm exact}\ge0$.

The [two-centre proof](COUNTEREXAMPLE.md) takes charges $(M+1,M)$ and a separation of order $(\log M)/M$. For every sufficiently large integer $M$, the unique HF occupied space is closed-shell and $T_{\rm HF}-T_{\rm exact}>0.013\,M\log M$ in atomic units. The continuum argument uses [one-electron splitting estimates](SPLITTING.md). Lean checks [finite-dimensional and scalar steps](lean/HFKinetic/Transfer.lean).

### Theorem III — Non-vanishing relative reversals

$$
\boxed{T_{\rm exact}<0.90\,T_{\rm HF}}
$$

The [analytical construction](RELATIVE.md) fixes a finite number of nuclei and an integer charge ratio. For **every sufficiently large integer multiplier**, one can choose rational nuclear positions giving a reversal above 10%. A three-nucleus construction already gives $T_{\rm exact}<0.97\,T_{\rm HF}$. Both families retain a unique closed-shell HF occupied space. Their geometries may vary with the multiplier.

### Theorem IV — Machine-verified three-centre counterexamples

$$
\boxed{\max(b,c)<a<b+c\quad\Longrightarrow\quad T_{\rm HF}-T_{\rm exact}>K}
$$

For **every** admissible positive integer triple $(a,b,c)$ and **every** prescribed $K>0$ Hartree, there exist positive rationals $A,B$ and a positive integer $M_0$ such that **all integers** $M\ge M_0$ work. The charges are $(aM,bM,cM)$ and the positions are

$$
(-A,0,0)/M,\qquad (A,-B,0)/M,\qquad (A,B,0)/M.
$$

The shape is chosen **once** for the ratio and margin. The [Lean theorem](three/Triad/Result.lean) covers every pair of global minimizers on the full weak $H^1$ domain. The [physical certificate](three/Triad/Physical.lean) gives an isolated singlet and a unique closed-shell HF occupied space. RHF, UHF and GHF therefore agree. See the [proof guide](TRIAD.md).

## Physical Mechanisms

Near resonance, two localized orbitals can have nearly equal energies yet very different kinetic energies. Correlation shifts the occupation away from the orbital with higher kinetic energy. In [the relative construction](RELATIVE.md), tuning both the energy offset and tunnelling makes this shift survive at large charge.

The [fixed-shape proof](TRIAD.md) varies the kinetic coefficient to move two clusters out of resonance. A drop in the second-order correlation energy coefficient, together with a controlled remainder, yields the absolute kinetic difference. For [Hooke’s atom](HOOKE.md), virial identities and variational bounds enforce the RHF ordering.

## Further Results

- As $\omega\downarrow0$, [Hooke’s low-frequency limits](HOOKE_UHF.md) for $T/\omega$ are $(3+\sqrt3)/4$ for the exact state, $0$ for RHF and $\sqrt2$ for UHF and GHF. The UHF and GHF minima break symmetry and fall outside the original conjecture.
- The [explicit two-centre bound](EXPLICIT.md) permits $M=10^{10^{500}}$. This finite threshold is far beyond physically realistic charges.
- [Smooth double wells](SMOOTH.md) cover 3D Coulomb, 1D contact, and 1D or 3D soft-Coulomb and Gaussian interactions. A [fixed spherical potential](RADIAL.md) also gives a reversal with bare Coulomb repulsion.

## Relation to Previous Work

| Work | System | Contribution |
|---|---|---|
| [Crisostomo, Levy & Burke (2022)](https://doi.org/10.1063/5.0105684) | Continuum | Conjecture and numerical tests |
| [Giarrusso & Pribram-Jones (2022)](https://doi.org/10.1063/5.0097095) | Hubbard dimer | RHF hopping reversal |
| [hyperammonemia](https://github.com/hyperammonemia/hartree-fock-kinetic-witness/tree/72cdb9d4ffee96e9950abc108c72ac92d5817945) | Radial confinement | Analytical counterexample construction |
| [Felix Dongting Fei](https://doi.org/10.5281/zenodo.24751095) | Four point nuclei | Continuum counterexample and Lean proof |
| [Xiuzhi Yang](https://doi.org/10.5281/zenodo.25061617) | Three point nuclei | $3:2:2$ and any absolute margin, allowing the shape to vary with $M$ |
| **This work** | [Two point nuclei](COUNTEREXAMPLE.md) | Minimal nuclear count and explicit asymptotic reversal |
| **This work** | [Three point nuclei](TRIAD.md) | General admissible ratios and a common rational shape for all large $M$, verified in Lean |
| **This work** | [Fixed finite nuclear count](RELATIVE.md) | Relative reversal bounded away from zero |
| **This work** | [Hooke’s atom](HOOKE.md) | All-frequency RHF positivity and [low-frequency symmetry breaking](HOOKE_UHF.md) |

We make **no claim of priority**. The [literature review](LITERATURE.md) records earlier counterexamples and gaps in the citation search.

## Formal Verification and Proof Status

Lean checks the [three-centre theorem](three/Triad/Result.lean) and [Hubbard dimer](lean/HFKinetic/Witness.lean) end to end. The Hooke and two-centre continuum arguments retain written analytical steps. The [formal inventory](FORMAL.md) identifies each boundary and links the build logs. The [AI-assisted audit](AUDIT_REPORT_GPT-6.md) and [seven revisions](REVISION.md) document the review scope.

## Numerical Evidence

For charges $(5,4)$ at $17/16$ bohr, the finite-basis values of $T_{\rm CI}-T_{\rm RHF}$ are [−0.015776769 Hartree in et4](results/coulomb3d_highL.json) and [−0.015669993 Hartree in unc-aug-cc-pV5Z](results/coulomb3d_second_basis.json). The selected UHF solutions agree at the displayed precision. [Numerical diagnostics](NUMERICS.md) leave the continuum sign at this geometry open.

## Reproducibility

From the repository root, Python 3.10+ and its standard library suffice to check saved evidence and run the regression tests.

```bash
python -B run.py --check
python -B -m unittest discover -s tests -v
```

For fresh builds with Lean 4.19.0 and 4.24.0, follow the [setup instructions](REPRODUCE.md) and run `python -B run.py --lean`. The [SHA-256 manifest](results/lean-evidence.json) ties the saved logs to the proof sources.

## Limitations and Open Questions

The large-charge families allow charged systems and clamped nuclei away from equilibrium. Can one certify a small-charge geometry in the continuum? What is the smallest number of point nuclei that permits a reversal above 10%? The three-centre Lean theorem supplies no numerical threshold.

## Attribution and AI Assistance Disclosure

The three-centre proof builds on Fei’s continuum library. See the [upstream attribution](three/NOTICE.md) and [licensing notes](LICENSES.md). AI assisted with the analytical derivations, numerical scripts, Lean extensions and audit workflow.

Contact the maintainer at `CAOXIANYUE2020@gmail.com`.
