import Triad.Drop

/-!
# Arbitrary physical kinetic margins at a fixed rational shape

Uses F. D. Fei's full-space differentiable remainder theorem (Zenodo
24751095, Apache 2.0). The lower bound on the kinetic parameter is fixed
*before* requesting a large drop. This preserves any prescribed absolute
margin after dilation.
-/
noncomputable section
set_option maxHeartbeats 1600000
set_option synthInstance.maxHeartbeats 200000
set_option synthInstance.maxSize 512
namespace Triad.Ratio
open Research Filter Set
open Research.HFIntrinsicCoefficient Research.HFIntrinsicRegularity
open Research.HFCorrelationKinetic Research.HFDilationVariational
open scoped Topology
variable (z : Ratio)

theorem steep (A : Site → Point) (s D : ℝ) (hs : 0<s) (hs1 : s<1)
    (hD : 0<D) (hdrop : correlationCoefficient z.Z A 1 + D < correlationCoefficient z.Z A s) :
    ∃ q : ℚ, (q:ℝ) ∈ Ioo s 1 ∧ deriv (correlationCoefficient z.Z A) (q:ℝ)< -D := by
  let f := correlationCoefficient z.Z A
  have hcont : ContinuousOn f (Icc s 1) := fun t ht =>
    (correlationCoefficient_analytic t (hs.trans_le ht.1) z.Z z.nonneg A z.somePos).continuousAt.continuousWithinAt
  have hdiff : DifferentiableOn ℝ f (Ioo s 1) := fun t ht =>
    ((correlationCoefficient_analytic t (hs.trans ht.1) z.Z z.nonneg A z.somePos).differentiableAt
      (by norm_num)).differentiableWithinAt
  obtain ⟨u,hu,he⟩ := exists_deriv_eq_slope f hs1 hcont hdiff
  have hd : deriv f u < -D := by
    rw [he]
    apply (div_lt_iff₀ (sub_pos.mpr hs1)).2
    unfold f
    linarith [mul_pos hD hs]
  have h' := correlationCoefficient_analytic u (hs.trans hu.1) z.Z z.nonneg A z.somePos
  have hc : ContinuousAt (deriv f) u :=
    ((h'.fderiv_right (m:=⊤) le_top).clm_apply contDiffAt_const).continuousAt
  have hn : Ioo s 1 ∩ deriv f ⁻¹' Iio (-D) ∈ 𝓝 u :=
    inter_mem (Ioo_mem_nhds hu.1 hu.2) (hc.preimage_mem_nhds (Iio_mem_nhds hd))
  obtain ⟨q,hq⟩ := (Rat.denseRange_cast (𝕜:=ℝ)).mem_nhds hn
  exact ⟨q,hq.1,hq.2⟩

def boundAt (A : Site → Point) (q d lam : ℝ) : Prop :=
  ∃ u : CorrelatedState, ∃ v : HFState,
    IsGlobalMinimum (correlatedEnergy z.Z A q lam) u ∧
    IsGlobalMinimum (hfEnergy z.Z A q lam) v ∧
    Research.HFDilation.kinetic u.val.2 - Research.HFDilation.kinetic v.val.2 ≤ -d*lam^2

theorem small_repulsion (A : Site → Point) (q D : ℝ) (hq : 0<q)
    (hd : deriv (correlationCoefficient z.Z A) q < -D) :
    ∃ cap : ℝ, 0<cap ∧ ∀ lam : ℝ, 0<lam → lam≤cap → z.boundAt A q D lam := by
  obtain ⟨δ,hδ,R,hR,hmin⟩ :=
    exists_actual_kinetic_difference_expansion q hq z.Z z.nonneg A z.somePos
  let f := deriv (correlationCoefficient z.Z A) q
  have hcont : ContinuousAt (fun lam : ℝ => f+lam*R lam) 0 :=
    continuousAt_const.add (continuousAt_id.mul hR.continuousAt)
  have h0 : f+0*R 0 < -D := by simpa only [zero_mul,add_zero] using hd
  have hev : ∀ᶠ lam : ℝ in 𝓝 (0:ℝ), f+lam*R lam < -D :=
    hcont.eventually (gt_mem_nhds h0)
  obtain ⟨ε,hε,hb⟩ := Metric.eventually_nhds_iff.mp hev
  refine ⟨min (δ/2) (ε/2),lt_min (half_pos hδ) (half_pos hε),?_⟩
  intro lam hl hu
  have hlδ : lam<δ := (hu.trans (min_le_left _ _)).trans_lt (half_lt_self hδ)
  have hlε : lam<ε := (hu.trans (min_le_right _ _)).trans_lt (half_lt_self hε)
  have hnear : f+lam*R lam < -D := hb (by simpa [Real.dist_eq,abs_of_pos hl] using hlε)
  obtain ⟨u,v,hU,hV,he⟩ := hmin lam hl.le hlδ
  refine ⟨u,v,hU,hV,?_⟩
  rw [he]
  dsimp only [f] at hnear
  linarith only [mul_le_mul_of_nonneg_right hnear.le (sq_nonneg lam)]

theorem chosen_shape (K : ℝ) (hK : 0<K) :
    ∃ a b q : ℚ, 0<a ∧ 0<b ∧ 0<(q:ℝ) ∧ ∃ D cap : ℝ, K<(q:ℝ)^2*D ∧
      0<cap ∧ ∀ lam : ℝ, 0<lam → lam≤cap → z.boundAt (geometry a b) q D lam := by
  obtain ⟨s,hs,hs1,hdrop⟩ := z.arbitrary_drop
  let D := K/s^2
  have hD : 0<D := by unfold D; positivity
  obtain ⟨a,b,ha,hb,hd⟩ := hdrop D hD
  obtain ⟨q,hq,hder⟩ := z.steep (geometry a b) s D hs hs1 hD hd
  have hq0 := hs.trans hq.1
  obtain ⟨cap,hc,hbound⟩ := z.small_repulsion (geometry a b) _ D hq0 hder
  refine ⟨a,b,q,ha,hb,hq0,D,cap,?_,hc,hbound⟩
  calc
    K = s^2*D := by unfold D; field_simp
    _ < (q:ℝ)^2*D := mul_lt_mul_of_pos_right (by nlinarith [hq.1]) hD

end Triad.Ratio
