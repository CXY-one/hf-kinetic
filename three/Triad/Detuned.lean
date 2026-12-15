import Triad.Resonance

/-!
# Uniform spectral control away from resonance

Uses F. D. Fei's HFDetunedGap and HFDetunedResponse (Zenodo 24751095,
Apache 2.0). The fragment charge difference is derived for all admissible
ratios, without a numerical one-electron spectral hypothesis.
-/
noncomputable section
set_option maxHeartbeats 1600000
set_option synthInstance.maxHeartbeats 200000
set_option synthInstance.maxSize 512
namespace Triad.Ratio
open Research MeasureTheory Filter Set
open Research.HFSobolev Research.HFFormExtension Research.HFCoulombOperator
open Research.HFClusterSeparation Research.HFGroundGeometry Research.HFOneBodyDilation
open Research.HFBalancedProfiles Research.HFVirtualSpace Research.HFDetunedGap
open scoped Topology BigOperators InnerProductSpace
variable (z : Ratio)

theorem isolated_margin :
    ∃ C : ℝ, 0<C ∧ ∀ (s : ℝ) (hs : 0<s),
    z.leftE s hs + C/s ≤ min (atomicEnergy s hs z.b (Nat.cast_pos.mpr z.hb))
      (atomicEnergy s hs z.c (Nat.cast_pos.mpr z.hc)) := by
  let E := atomicEnergy 1 zero_lt_one 1 zero_lt_one
  let B : ℝ := ((z.b:ℝ)^2-z.a^2)*E
  let C : ℝ := ((z.c:ℝ)^2-z.a^2)*E
  have hn : E<0 := atomicEnergy_negative 1 zero_lt_one 1 zero_lt_one
  have hb : 0 < B := mul_pos_of_neg_of_neg
    (sub_neg.mpr (by exact_mod_cast Nat.pow_lt_pow_left z.haB (by decide : (2:ℕ)≠0))) hn
  have hc : 0 < C := mul_pos_of_neg_of_neg
    (sub_neg.mpr (by exact_mod_cast Nat.pow_lt_pow_left z.haC (by decide : (2:ℕ)≠0))) hn
  refine ⟨min B C,lt_min hb hc,?_⟩
  intro s hs
  unfold leftE
  rw [atomicEnergy_charge_kinetic_scaling s hs z.a,atomicEnergy_charge_kinetic_scaling s hs z.b,
      atomicEnergy_charge_kinetic_scaling s hs z.c]
  apply le_min
  · calc
      _ ≤ ((z.a:ℝ)^2/s)*E+B/s := add_le_add le_rfl
        (div_le_div_of_nonneg_right (min_le_left B C) hs.le)
      _ = _ := by unfold B E; ring
  · calc
      _ ≤ ((z.a:ℝ)^2/s)*E+C/s := add_le_add le_rfl
        (div_le_div_of_nonneg_right (min_le_right B C) hs.le)
      _ = _ := by unfold C E; ring

theorem detune (a : ℝ) (ha : 0<a) :
    ∃ (s : ℝ) (hs : 0<s), s<1 ∧ ∀ r : ℝ, a≤r → z.leftE s hs+1 ≤ z.rightE s hs r := by
  obtain ⟨C,hC,hmargin⟩ := z.isolated_margin
  let D := HFClusterSeparation.derivativeBound
  have hD : 0 < D := HFClusterSeparation.derivativeBound_pos
  let K : ℝ := (4/a)*(z.b+z.c:ℝ)+3*(D/a)^2
  have hK : 0≤K := by unfold K; positivity
  let s := C/(C+K+1)
  have hd : 0<C+K+1 := by positivity
  have hs : 0<s := div_pos hC hd
  have hs1 : s<1 := (div_lt_one hd).2 (by linarith)
  have hCs : C/s=C+K+1 := by unfold s; field_simp
  refine ⟨s,hs,hs1,?_⟩
  intro r hr
  have hr0 := ha.trans_le hr
  have h4 := mul_le_mul_of_nonneg_right
    (div_le_div_of_nonneg_left (by norm_num : (0:ℝ)≤4) ha hr)
    (by positivity : (0:ℝ)≤(z.b+z.c:ℝ))
  have hd1 := pow_le_pow_left₀ (div_pos hD hr0).le (div_le_div_of_nonneg_left hD.le ha hr) 2
  have hd2 := mul_le_mul_of_nonneg_right hs1.le (sq_nonneg (D/r))
  have err : (4/r)*(z.b+z.c:ℝ)+3*s*(D/r)^2 ≤ K := by
    unfold K
    linarith only [h4,hd1,hd2]
  have h := hmargin s hs
  rw [hCs] at h
  unfold D at err
  linarith only [h,hC,err,z.right_lower s hs r hr0]

theorem uniform_response (a b : ℝ) (ha : 0<a) :
    ∃ (s : ℝ) (hs : 0<s) (K : ℝ), s<1 ∧ 0<K ∧
    ∀ᶠ R : ℝ in atTop, ∀ r : ℝ, r ∈ Icc a b →
      ∃ G : (z.ref s hs R r).OrthogonalGap,
        ‖HFExactMinimum.forcing (z.ref s hs R r) hs z.nonneg G‖ ≤ K := by
  obtain ⟨s,hs,hs1,hdet⟩ := z.detune a ha
  let u := positiveReference s hs z.leftZ z.leftNN Org z.leftPos
  let G := u.gapOfSimple hs z.leftNN z.leftPos
    (HFActualGround.groundReference_isSimple hs z.leftNN u)
  let δ := min G.value 1 / 2
  have hδ : 0<δ := half_pos (lt_min G.positive zero_lt_one)
  obtain ⟨K,hK,hforce⟩ := HFDetunedResponse.uniform_exact_forcing s hs z.Z z.nonneg δ hδ
  let q := (∑ i, z.leftZ i)+(∑ i, z.rightZ i)
  have hi := (tendsto_inv_atTop_zero : Tendsto (fun R : ℝ => R⁻¹) atTop (𝓝 0))
  have he : Tendsto (fun R : ℝ => (4/R)*q+
      3*s*(HFClusterSeparation.derivativeBound/R)^2) atTop (𝓝 0) := by
    have h := ((hi.const_mul 4).mul_const q).add
      (((hi.const_mul HFClusterSeparation.derivativeBound).pow 2).const_mul (3*s))
    simpa only [div_eq_mul_inv,mul_zero,zero_mul,zero_pow (by decide : (2:ℕ)≠0),add_zero] using h
  refine ⟨s,hs,K,hs1,hK,?_⟩
  filter_upwards [eventually_gt_atTop (0:ℝ),eventually_ge_atTop (4*b),
    he.eventually (eventually_lt_nhds hδ)] with R hR hRb hRδ
  intro r hr
  have hA : ∀ j, ‖Org j‖≤R/4 := fun _ => by simp [Org]; positivity
  have hB : ∀ j, ‖cluster r j‖≤R/4 := by
    intro j
    rw [cluster_size (ha.le.trans hr.1)]
    linarith only [hr.2,hRb]
  have hd : u.energy+1 ≤ z.rightE s hs r := by
    rw [reference_energy_eq s hs z.leftZ z.leftNN Org z.leftPos u]
    exact hdet r hr.1
  let G' : (z.ref s hs R r).OrthogonalGap :=
    { value := δ
      positive := hδ
      bound := separated_orthogonal_gap s hs z.leftZ z.rightZ z.leftNN z.rightNN
        Org (cluster r) z.leftPos z.rightPos u G 1 zero_lt_one hd R hR hA hB hRδ.le (z.ref s hs R r) }
  exact ⟨G',hforce _ _ G' le_rfl⟩

end Triad.Ratio
