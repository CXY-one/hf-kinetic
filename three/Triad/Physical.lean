import Triad.Margin
import Triad.Restricted

/-!
# Three genuine point nuclei and arbitrary absolute kinetic reversal

Dilation and symmetry assembly adapted from F. D. Fei's
HFFullCounterexample (Zenodo 24751095, Apache 2.0). The shape, three
charges, uniform margin and explicit restricted representative are proved
in this extension. All results here use the actual weak-H¹ state classes.
-/
noncomputable section
set_option maxHeartbeats 1800000
set_option synthInstance.maxHeartbeats 200000
set_option synthInstance.maxSize 512
namespace Triad
open Research Research.HFDilationVariational Research.HFFullCounterexample
open Research.HFExactPhysicalSpace Research.HFExactProtection
open Research.HFVirtualSpace.GroundReference Research.HFSpatialCoulomb
open Research.HFNonlinear.CoulombModel
open scoped Topology InnerProductSpace

def allBounds (Z : Site → ℝ) (A : Site → Point) (d : ℝ) : Prop :=
  ∀ u : CorrelatedState, ∀ v : HFState,
    IsGlobalMinimum (correlatedEnergy Z A 1 1) u →
    IsGlobalMinimum (hfEnergy Z A 1 1) v →
    HFDilation.kinetic u.val.2 - HFDilation.kinetic v.val.2 ≤ -d

def conclusion (Z : Site → ℝ) (A : Site → Point) (d : ℝ) : Prop :=
  (∃ C : CertifiedSystem Z A d,
    IsGlobalMinimum (hfEnergy Z A 1 1)
      (ExplicitShell.closedState C.orbital C.orbitalNormalized)) ∧ allBounds Z A d

namespace Ratio
variable (z : Ratio)

theorem physical_cap (A : Site → Point) (s D cap : ℝ) (hs : 0<s) (hc : 0<cap)
    (hbound : ∀ l : ℝ, 0<l → l≤cap → z.boundAt A s D l) :
    ∃ x : ℝ, 0<x ∧ ∀ l : ℝ, 0<l → l≤x →
      conclusion (fun j => z.Z j /l) (fun j => (l/s) • A j) (s^2*D) := by
  obtain ⟨k,hk,_,hkin⟩ := HFMinimizerBound.exists_all_minima_radius
    s hs z.Z z.nonneg A z.somePos D cap hc hbound
  obtain ⟨_,_,gap,hgap,p,hp,E,_,_,hprotected⟩ :=
    HFExactProtection.exists_analytic_protected_exact_minimum s hs z.Z z.nonneg A z.somePos
  obtain ⟨b,hb,hclosed⟩ :=
    HFClosedShell.exists_closedShell_global_HF_minimum s hs z.Z z.nonneg A z.somePos
  obtain ⟨e,he,hexact⟩ := HFSpatialSymmetry.exists_exact_symmetry_cap s hs z.Z z.nonneg A z.somePos
  obtain ⟨f,hf,hhf⟩ := HFSpatialSymmetry.exists_HF_symmetry_cap s hs z.Z z.nonneg A z.somePos
  refine ⟨min k (min p (min b (min e f))),lt_min hk (lt_min hp (lt_min hb (lt_min he hf))),?_⟩
  intro l hl hu
  obtain ⟨hkl,hu⟩ := le_min_iff.mp hu
  obtain ⟨hpl,hu⟩ := le_min_iff.mp hu
  obtain ⟨hbl,hu⟩ := le_min_iff.mp hu
  obtain ⟨hel,hfl⟩ := le_min_iff.mp hu
  obtain ⟨P⟩ := hprotected l hl.le hpl
  obtain ⟨v,ψ,hψ,hv,hclass⟩ := hclosed l hl.le hbl
  have hSP := hexact l hl.le hel P.state (fun u => P.value.trans_le (P.lower u))
  have hSF := hhf l hl.le hfl v hv
  let Z' := fun j => z.Z j /l
  let A' := fun j => (l/s) • A j
  have hn : ∀ j, 0 ≤ Z' j := fun j => div_nonneg (z.nonneg j) hl.le
  let P' := HFProtectedDilation.dilate P hs hl
  let v' := hfDilation (s/l) (div_pos hs hl) v
  have hv' : IsGlobalMinimum (hfEnergy Z' A' 1 1) v' :=
    (hf_minimum_scaling z.Z A hs hl v).mp hv
  have hstrict : allBounds Z' A' (s^2*D) :=
    HFMinimizerBound.scaled_bound_for_all_minima s hs z.Z A D l hl (hkin l hl hkl)
  let C : CertifiedSystem Z' A' (s^2*D) :=
    { charges_nonnegative := hn
      energy := (s/l^2)*E l
      gap := (s/l^2)*gap
      protectedMinimum := P'
      isolatedGround := HFExactIsolation.isolated_simple_ground zero_lt_one zero_le_one hn P'
        (HFProtectedDilation.dilate_gap_positive hs hl hgap)
      hfState := v'
      hfMinimum := hv'
      orbital := HFFrameDilation.oneDilation (s/l) (div_pos hs hl) ψ
      orbitalNormalized := (HFFrameDilation.oneDilation_mass (s/l) (div_pos hs hl) ψ).trans hψ
      hfClosedShell := HFFrameDilation.closedShell_classification_scaling hs hl z.Z A v ψ hclass
      exactSpatial := HFSpatialDilation.exact_symmetry_scaling hs hl z.Z A P.state hSP
      hfSpatial := HFSpatialDilation.HF_symmetry_scaling hs hl z.Z A v hSF
      kineticBound := hstrict P'.state v' (fun u => P'.value.trans_le (P'.lower u)) hv' }
  exact ⟨⟨C,ExplicitShell.restrictedAttains C⟩,hstrict⟩

def physical (a b : ℚ) (M : ℕ) : Site → Point :=
  fun j => (1/(M:ℝ)) • geometry a b j

theorem physical_shape (a b q : ℚ) (M : ℕ) :
    (fun j => ((1/(M:ℝ))/(q:ℝ)) • geometry a b j) = physical (a/q) (b/q) M := by
  funext i
  unfold physical
  have h : geometry ((a/q:ℚ):ℝ) ((b/q:ℚ):ℝ) i = (q:ℝ)⁻¹ • geometry a b i := by
    push_cast
    simpa only [div_eq_mul_inv,mul_comm] using geometry_hom (q:ℝ)⁻¹ (a:ℝ) (b:ℝ) i
  rw [h,smul_smul,div_eq_mul_inv _ (q:ℝ)]

theorem physical_distinct (a b : ℚ) (ha : 0<a) (hb : 0<b) (M : ℕ) (hm : 0<M) :
    Function.Injective (physical a b M) := by
  intro i j heq
  have h : (1/(M:ℝ)) ≠ 0 := by positivity
  have e := smul_right_injective Point h heq
  exact geometry_distinct a b (by exact_mod_cast ha) (by exact_mod_cast hb) e

theorem physical_rational (a b : ℚ) (M : ℕ) (j : Site) (i : Fin 3) :
    ∃ c : ℚ, physical a b M j i = (c:ℝ) := by
  obtain ⟨v,hv⟩ := geometry_rational a b j i
  refine ⟨(1/(M:ℚ))*v,?_⟩
  change 1/(M:ℝ)*geometry a b j i=_
  rw [hv]
  simp only [Rat.cast_mul,Rat.cast_div,Rat.cast_one,Rat.cast_natCast]

/-- For every admissible triple of base charges and every positive target K,
    a single rational shape works for all sufficiently large multipliers.
    The exact, RHF and spinor assertions refer to one physical Hamiltonian. -/
theorem three_centres (K : ℝ) (hk : 0<K) :
    ∃ a b : ℚ, 0<a ∧ 0<b ∧ ∃ d : ℝ, K<d ∧ ∃ M₀ : ℕ, 0<M₀ ∧
    ∀ M : ℕ, M₀≤M →
      (∀ j, 0<z.integers M j) ∧ Function.Injective (physical a b M) ∧
      (∀ j i, ∃ c : ℚ, physical a b M j i=(c:ℝ)) ∧
      conclusion (fun j => (z.integers M j:ℝ)) (physical a b M) d := by
  obtain ⟨a,b,q,ha,hb,hq,D,cap,hd,hc,hbound⟩ := z.chosen_shape K hk
  have hq' : 0<q := by exact_mod_cast hq
  obtain ⟨x,hx,hs⟩ := z.physical_cap (geometry a b) q D cap hq hc hbound
  obtain ⟨M₀,h₀,hfam⟩ := HFIntegerScaling.exists_scaled_minima_with_cap q hq z.Z
    (geometry a b) D cap hc hbound x hx
  have ha' := div_pos ha hq'
  have hb' := div_pos hb hq'
  refine ⟨a/q,b/q,ha',hb',_,hd,M₀,h₀,?_⟩
  intro M hM
  have hm := h₀.trans_le hM
  obtain ⟨hl,_,hu,_⟩ := hfam M hM
  have H := hs _ hl hu
  rw [z.cast_charges, physical_shape] at H
  exact ⟨z.positive hm,physical_distinct _ _ ha' hb' M hm,physical_rational _ _ M,H⟩

end Ratio
end Triad
