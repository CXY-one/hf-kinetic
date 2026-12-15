import Triad.Detuned

/-!
# Unbounded drops at fixed detuning

The open-set trial transport proof is adapted from F. D. Fei,
HFRationalResonance.lean (Zenodo 24751095, Apache 2.0).
Subsequent quantifiers keep one detuning and allow any requested drop.
-/
noncomputable section
set_option maxHeartbeats 1500000
set_option synthInstance.maxHeartbeats 200000
set_option synthInstance.maxSize 512
namespace Triad.Ratio
open Research MeasureTheory Filter Set
open Research.HFSobolev Research.HFFormExtension Research.HFBalancedProfiles
open Research.HFTrialGeometry Research.HFIntrinsicCoefficient Research.HFCorrelationBounds
open Research.HFClusterLowMode (excess)
open Research.HFVirtualSpace (massOverlap)
open scoped Topology BigOperators InnerProductSpace
abbrev TrialSpace := Research.HFFormExtension.Domain
local instance : InnerProductSpace ℝ TrialSpace := InnerProductSpace.rclikeToReal ℂ TrialSpace
local instance : NormedSpace ℝ TrialSpace := inferInstance
variable (z : Ratio)

private theorem coupling_continuousAt_of {X : Type*} [TopologicalSpace X]
    {u v : X → TrialSpace} {x : X} (hu : ContinuousAt u x) (hv : ContinuousAt v x) :
    ContinuousAt (fun y => HFCoulombMixing.coupling (u y) (v y)) x := by
  let Q := HFCoulombInteraction.realInteractionCurried 0
  change ContinuousAt (fun y => Q (u y) (v y) (u y) (v y)) x
  have hQ : ContinuousAt (fun y => Q (u y)) x := Q.continuous.continuousAt.comp hu
  exact ((hQ.clm_apply hv).clm_apply hu).clm_apply hv

/-- Every strict actual trial inequality survives a rational nuclear
perturbation inside an arbitrary specified open geometric neighborhood. -/
theorem rational_trial_in_open_set (s : ℝ) (hs : 0 < s) (R t L : ℝ)
    (U : Set (ℝ × ℝ)) (hU : IsOpen U) (hpU : (R, t) ∈ U) (v : TrialSpace)
    (hm : massSquared v = 1)
    (ho : massOverlap (z.ref s hs R t).orbital v = 0)
    (he : 0 < excess (z.ref s hs R t) v)
    (hj : 0 < HFCoulombMixing.coupling (z.ref s hs R t).orbital v)
    (hl : L * excess (z.ref s hs R t) v <
      (HFCoulombMixing.coupling (z.ref s hs R t).orbital v) ^ 2) :
    ∃ (a b : ℚ) (w : TrialSpace), ((a : ℝ), (b : ℝ)) ∈ U ∧
      massSquared w = 1 ∧ massOverlap (z.ref s hs a b).orbital w = 0 ∧
      0 < excess (z.ref s hs a b) w ∧
      0 < HFCoulombMixing.coupling (z.ref s hs a b).orbital w ∧
      L * excess (z.ref s hs a b) w <
        (HFCoulombMixing.coupling (z.ref s hs a b).orbital w) ^ 2 := by
  let A := geometry R t
  let T : (ℝ × ℝ) → TrialSpace := fun p =>
    transportedTrial s hs z.Z z.nonneg z.somePos v
      (geometry p.1 p.2)
  have hn : ‖physical (Fin 3) (transportedProjection s hs z.Z
      z.nonneg z.somePos v A)‖ ≠ 0 := by
    rw [transportedProjection_eq s hs z.Z z.nonneg z.somePos v A ho]
    intro hz
    change ‖physical (Fin 3) v‖ ^ 2 = 1 at hm
    rw [hz, zero_pow (by norm_num : (2 : ℕ) ≠ 0)] at hm
    norm_num at hm
  have hT : ContinuousAt T (R, t) := by
    change ContinuousAt (fun p : ℝ × ℝ => transportedTrial s hs z.Z
      z.nonneg z.somePos v (geometry p.1 p.2)) (R, t)
    exact (transportedTrial_continuousAt s hs z.Z z.nonneg z.somePos
      v (geometry R t) hn).comp_of_eq
        (continuous_geometry.continuousAt (x := (R, t))) rfl
  have hT0 : T (R, t) = v :=
    transportedTrial_eq s hs z.Z z.nonneg z.somePos v A hm ho
  have hφ : Continuous (fun p : ℝ × ℝ => (z.ref s hs p.1 p.2).orbital) :=
    (positive_ground_continuous s hs z.Z z.nonneg z.somePos).comp
      continuous_geometry
  have hE : ContinuousAt (fun p : ℝ × ℝ => excess (z.ref s hs p.1 p.2) (T p)) (R, t) :=
    (trial_excess_continuousAt s hs z.Z z.nonneg z.somePos
      v A hn).comp_of_eq
        (continuous_geometry.continuousAt (x := (R, t))) rfl
  have hJ : ContinuousAt (fun p : ℝ × ℝ =>
      HFCoulombMixing.coupling (z.ref s hs p.1 p.2).orbital (T p)) (R, t) :=
    coupling_continuousAt_of (hφ.continuousAt (x := (R, t))) hT
  have hN : Continuous (fun p : ℝ × ℝ => ‖physical (Fin 3)
      (transportedProjection s hs z.Z z.nonneg z.somePos v
        (geometry p.1 p.2))‖) :=
    ((physical (Fin 3)).continuous.comp
      ((transportedProjection_continuous s hs z.Z z.nonneg
        z.somePos v).comp continuous_geometry)).norm
  have he' : 0 < excess (z.ref s hs R t) (T (R, t)) := hT0 ▸ he
  have hj' : 0 < HFCoulombMixing.coupling (z.ref s hs R t).orbital (T (R, t)) := hT0 ▸ hj
  have hl' : L * excess (z.ref s hs R t) (T (R, t)) -
      (HFCoulombMixing.coupling (z.ref s hs R t).orbital (T (R, t))) ^ 2 < 0 := by
    rw [hT0]
    exact sub_neg.mpr hl
  have hev := hE.tendsto.eventually (Ioi_mem_nhds he')
  have hjv := hJ.tendsto.eventually (Ioi_mem_nhds hj')
  have hlv := ((hE.tendsto.const_mul L).sub (hJ.tendsto.pow 2)).eventually (Iio_mem_nhds hl')
  have hnv := (hN.continuousAt (x := (R, t))).eventually_ne hn
  have hgood : {p : ℝ × ℝ | p ∈ U ∧
      ‖physical (Fin 3) (transportedProjection s hs z.Z z.nonneg
        z.somePos v (geometry p.1 p.2))‖ ≠ 0 ∧
      0 < excess (z.ref s hs p.1 p.2) (T p) ∧
      0 < HFCoulombMixing.coupling (z.ref s hs p.1 p.2).orbital (T p) ∧
      L * excess (z.ref s hs p.1 p.2) (T p) <
        (HFCoulombMixing.coupling (z.ref s hs p.1 p.2).orbital (T p)) ^ 2} ∈ 𝓝 (R, t) := by
    filter_upwards [hU.mem_nhds hpU, hnv, hev, hjv, hlv] with p hp hn' he' hj' hl'
    exact ⟨hp, hn', he', hj', sub_neg.mp hl'⟩
  have hd : DenseRange (Prod.map (fun a : ℚ => (a : ℝ)) (fun b : ℚ => (b : ℝ))) :=
    Rat.denseRange_cast.prodMap Rat.denseRange_cast
  obtain ⟨⟨a, b⟩, hp, hn', he', hj', hl'⟩ := hd.mem_nhds hgood
  refine ⟨a, b, T (a, b), hp, ?_, ?_, he', hj', hl'⟩
  · exact transportedTrial_mass s hs z.Z z.nonneg z.somePos
      v (geometry a b) hn'
  · exact transportedTrial_orthogonal s hs z.Z z.nonneg z.somePos
      v (geometry a b)

/-- One fixed detuned kinetic coefficient is sufficient for every target drop. -/
theorem arbitrary_drop :
    ∃ s : ℝ, 0<s ∧ s<1 ∧ ∀ D : ℝ, 0<D →
    ∃ a b : ℚ, 0<a ∧ 0<b ∧
      correlationCoefficient z.Z (geometry a b) 1 + D <
        correlationCoefficient z.Z (geometry a b) s := by
  obtain ⟨R,r,u,J,hR,hRt,hu,hrt,hJ,htrial,he,hj⟩ := z.resonant
  let lo := u/2
  let hi := 2*u
  have hlo : 0<lo := half_pos hu
  have hlu : lo<u := half_lt_self hu
  have huh : u<hi := by unfold hi; linarith
  obtain ⟨s,hs,K,hs1,_,hresp⟩ := z.uniform_response lo hi hlo
  obtain ⟨R₀,hR₀⟩ := eventually_atTop.mp (hresp.and (eventually_gt_atTop (0:ℝ)))
  refine ⟨s,hs,hs1,?_⟩
  intro D _hD
  let L := 2*(K^2+D)
  have hsmall := ((he.const_mul L).sub (hj.pow 2)).eventually
    (Iio_mem_nhds (show L*0-J^2<0 by nlinarith))
  have hU := isOpen_Ioi (a:=R₀) |>.prod (isOpen_Ioo (a:=lo) (b:=hi))
  have hlarge := hRt.eventually (eventually_gt_atTop R₀)
  have hrad := hrt.eventually (Ioo_mem_nhds hlu huh)
  have hpos := hj.eventually (Ioi_mem_nhds hJ)
  obtain ⟨n,hn,hnr,hnj,hnt,hni⟩ :=
    (hlarge.and (hrad.and (hpos.and (htrial.and hsmall)))).exists
  obtain ⟨a,b,v,hp,hm,ho,hv,_,hc⟩ :=
    z.rational_trial_in_open_set 1 zero_lt_one (R n) (r n) L _ hU ⟨hn,hnr⟩
      (z.mode (R n) (r n) (hR n)) hnt.1 hnt.2.1 hnt.2.2 hnj (sub_neg.mp hni)
  obtain ⟨hbound,ha⟩ := hR₀ a hp.1.le
  have hb : 0 < (b:ℝ) := hlo.trans hp.2.1
  refine ⟨a,b,by exact_mod_cast ha,by exact_mod_cast hb,?_⟩
  obtain ⟨gl,hsq⟩ := hbound b ⟨hp.2.1.le,hp.2.2.le⟩
  let g := z.ref 1 zero_lt_one a b
  let gh := g.gapOfSimple zero_lt_one z.nonneg z.somePos
    (HFActualGround.groundReference_isSimple zero_lt_one z.nonneg g)
  have hh : correlationCoefficient z.Z (geometry a b) 1 ≤
      -(HFCoulombMixing.coupling g.orbital v ^ 2 / (2 * excess g v)) := by
    have h := correlationCoefficient_upper g zero_lt_one z.nonneg gh v hm ho
    simpa only [excess,hm,mul_one] using h
  have hl := correlationCoefficient_lower (z.ref s hs a b) hs z.nonneg gl
  have hquot : K^2 + D < HFCoulombMixing.coupling g.orbital v ^ 2 / (2*excess g v) := by
    apply (lt_div_iff₀ (mul_pos (by norm_num) hv)).mpr
    dsimp only [L] at hc
    change (K^2+D)*(2*excess (z.ref 1 zero_lt_one a b) v) < _
    linarith only [hc]
  have sq := pow_le_pow_left₀ (norm_nonneg _) hsq 2
  linarith only [hh,hl,hquot,sq]

end Triad.Ratio
