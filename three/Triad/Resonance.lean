import Triad.Geometry

/-!
# A three-centre resonant family

Adapted to triangular charge ratios from F. D. Fei, Zenodo 24751095
(HFBalancedCluster, HFBalancedProfiles, HFClusterLowMode, Apache 2.0).
Triad.Geometry imports Research.HFFullCounterexample. This proof uses general
cluster, profile and low-mode results. Its proof dependencies do not include
the four-centre counterexample theorem.
The bracket for this geometry is supplied by Triad.Geometry.
-/
noncomputable section
set_option maxHeartbeats 1600000
set_option synthInstance.maxHeartbeats 200000
set_option synthInstance.maxSize 512
namespace Triad.Ratio
open Research MeasureTheory Filter Set
open Research.HFSobolev Research.HFFormExtension Research.HFCoulombOperator
open Research.HFClusterSeparation Research.HFGroundGeometry Research.HFBalancedCluster
open Research.HFBalancedProfiles Research.HFVirtualSpace Research.HFCoulombSimplicity
open Research.HFClusterReconstruction
open Research.HFClusterLowMode (normalizedMode excess normalized_low_mode_limits
  translated_half_sum translated_half_difference)
open scoped Topology BigOperators InnerProductSpace

variable (z : Ratio)

def leftMass (R r : ℝ) : ℝ :=
  separatedLocalMass 1 zero_lt_one z.leftZ z.rightZ z.leftNN z.rightNN
    Org (cluster r) z.leftPos R 0

theorem continuous_mass (R : ℝ) : Continuous (z.leftMass R) := by
  have h : Continuous (fun t : ℝ => geometry R t) :=
    continuous_geometry.comp (continuous_const.prodMk continuous_id)
  exact (groundLocalMass_continuous 1 zero_lt_one z.Z z.nonneg z.somePos R 0).comp h

theorem half_mass_sequence :
    ∃ (R r : ℕ → ℝ) (u : ℝ), (∀ n, 0<R n) ∧ Tendsto R atTop atTop ∧
      0<u ∧ Tendsto r atTop (𝓝 u) ∧ ∀ n, z.leftMass (R n) (r n)=1/2 := by
  obtain ⟨a,b,ha,hab,hl,hr⟩ := z.bracket 1 zero_lt_one
  have tl : Tendsto (fun R => z.leftMass R a) atTop (𝓝 0) :=
    separatedLocalMass_tendsto_zero_of_lower_right 1 zero_lt_one z.leftZ z.rightZ z.leftNN
      z.rightNN Org (cluster a) z.leftPos z.rightPos hl
  have tr : Tendsto (fun R => z.leftMass R b) atTop (𝓝 1) :=
    separatedLocalMass_tendsto_one_of_lower_left 1 zero_lt_one z.leftZ z.rightZ z.leftNN
      z.rightNN Org (cluster b) z.leftPos z.rightPos hr
  obtain ⟨R₀,h₀⟩ := eventually_atTop.mp ((eventually_gt_atTop (0:ℝ)).and
    ((tl.eventually (eventually_lt_nhds (by norm_num : (0:ℝ)<1/2))).and
     (tr.eventually (eventually_gt_nhds (by norm_num : (1:ℝ)/2<1)))))
  have hpos := (h₀ R₀ le_rfl).1
  have hseq (n : ℕ) : ∃ t ∈ Icc a b, z.leftMass (n+R₀) t=1/2 := by
    have h := h₀ (n+R₀) (le_add_of_nonneg_left (Nat.cast_nonneg _))
    exact intermediate_value_Icc hab.le (z.continuous_mass (n+R₀)).continuousOn
      ⟨h.2.1.le,h.2.2.le⟩
  choose r hrI hh using hseq
  obtain ⟨u,hu,k,hk,hu'⟩ := isCompact_Icc.tendsto_subseq hrI
  exact ⟨fun n => (k n:ℝ)+R₀,fun n => r (k n),u,
    fun n => add_pos_of_nonneg_of_pos (Nat.cast_nonneg _) hpos,
    (tendsto_atTop_add_const_right _ _ tendsto_natCast_atTop_atTop).comp hk.tendsto_atTop,
    ha.trans_le hu.1,hu',fun n => hh (k n)⟩

def ref (s : ℝ) (hs : 0<s) (R r : ℝ) : GroundReference s z.Z (geometry R r) :=
  positiveReference s hs z.Z z.nonneg (geometry R r) z.somePos

def fLeft := (positiveReference 1 zero_lt_one z.leftZ z.leftNN Org z.leftPos).orbital
def fRight (r : ℝ) :=
  (positiveReference 1 zero_lt_one z.rightZ z.rightNN (cluster r) z.rightPos).orbital

def mode (R r : ℝ) (h : 0<R) := normalizedMode (z.ref 1 zero_lt_one R r) R h

theorem resonant :
    ∃ (R r : ℕ → ℝ) (u J : ℝ) (hR : ∀ n, 0<R n), Tendsto R atTop atTop ∧
      0<u ∧ Tendsto r atTop (𝓝 u) ∧ 0<J ∧
      (∀ᶠ n in atTop,
        massSquared (z.mode (R n) (r n) (hR n)) = 1 ∧
        massOverlap (z.ref 1 zero_lt_one (R n) (r n)).orbital
          (z.mode (R n) (r n) (hR n))=0 ∧
        0<excess (z.ref 1 zero_lt_one (R n) (r n)) (z.mode (R n) (r n) (hR n))) ∧
      Tendsto (fun n => excess (z.ref 1 zero_lt_one (R n) (r n))
        (z.mode (R n) (r n) (hR n))) atTop (𝓝 0) ∧
      Tendsto (fun n => HFCoulombMixing.coupling (z.ref 1 zero_lt_one (R n) (r n)).orbital
        (z.mode (R n) (r n) (hR n))) atTop (𝓝 J) := by
  obtain ⟨R,r,u,hR,hRt,hu,hrt,hh⟩ := z.half_mass_sequence
  let refn (n : ℕ) := z.ref 1 zero_lt_one (R n) (r n)
  obtain ⟨_,hla,hlb⟩ := balanced_local_profiles 1 zero_lt_one z.leftZ z.rightZ
    z.leftNN z.rightNN Org (cluster u) z.leftPos z.rightPos R hR hRt
    (fun n => cluster (r n)) (continuous_cluster.continuousAt.tendsto.comp hrt) hh
  have hrReal (n : ℕ) : IsReal (refn n).orbital :=
    (positiveReference_nonnegative 1 zero_lt_one z.Z z.nonneg (geometry (R n) (r n))
      z.somePos).mono (fun _ h => h.1)
  have hm0 (n : ℕ) : massSquared (localized (R n) (hR n) 0 (refn n).orbital) = 1/2 := by
    have h := positiveReference_local_mass 1 zero_lt_one z.Z z.nonneg
      (geometry (R n) (r n)) z.somePos (R n) (hR n) 0
    rw [localState_mass] at h
    exact h.trans (hh n)
  have hm1 (n : ℕ) : massSquared (localized (R n) (hR n) 1 (refn n).orbital) = 1/2 := by
    have h := localized_mass_sum (R n) (hR n) (refn n).orbital
    rw [Fin.sum_univ_two,(refn n).normalized,hm0 n] at h
    linarith only [h]
  obtain ⟨hunit,hexc,hminus⟩ := normalized_low_mode_limits 1 zero_lt_one z.Z z.nonneg z.somePos
    (fun n => geometry (R n) (r n)) refn R hR hRt hrReal hm0 hm1
    ((Real.sqrt (1/2):ℂ) • z.fLeft) ((Real.sqrt (1/2):ℂ) • z.fRight u) hla hlb
  have hplus := reconstruct_of_local_limits R hR hRt (fun n => (refn n).orbital)
    ((Real.sqrt (1/2):ℂ) • z.fLeft) ((Real.sqrt (1/2):ℂ) • z.fRight u) hla hlb
  have hp : Tendsto (fun n => ‖(refn n).orbital -
      HFCoulombMixing.mixedPlus (HFTranslation.translate (Fin 3) (R n • axis) z.fLeft)
        (HFTranslation.translate (Fin 3) (-(R n • axis)) (z.fRight u))‖) atTop (𝓝 0) := by
    exact hplus.congr' (.of_forall (fun n => congrArg (fun a : HFFormExtension.Domain =>
      ‖(refn n).orbital-a‖) (translated_half_sum _ _ _ _)))
  have hm : Tendsto (fun n => ‖z.mode (R n) (r n) (hR n) -
      HFCoulombMixing.mixedMinus (HFTranslation.translate (Fin 3) (R n • axis) z.fLeft)
        (HFTranslation.translate (Fin 3) (-(R n • axis)) (z.fRight u))‖) atTop (𝓝 0) := by
    exact hminus.congr' (.of_forall (fun n => congrArg (fun a : HFFormExtension.Domain =>
      ‖z.mode (R n) (r n) (hR n)-a‖) (translated_half_difference _ _ _ _)))
  have hsep : Tendsto (fun n => ‖R n • axis - (-(R n • axis))‖) atTop atTop := by
    apply (hRt.const_mul_atTop (by norm_num : (0:ℝ)<2)).congr'
    refine .of_forall (fun n => ?_)
    have he : R n • axis - (-(R n • axis)) = (2*R n) • axis := by module
    dsimp only
    rw [he,norm_smul,show ‖axis‖ = (1:ℝ) by simp [axis,coordinate],mul_one,
      Real.norm_of_nonneg (mul_nonneg (by norm_num) (hR n).le)]
  have hleft : IsReal z.fLeft :=
    (positiveReference_nonnegative 1 zero_lt_one z.leftZ z.leftNN Org z.leftPos).mono (fun _ h => h.1)
  have hright : IsReal (z.fRight u) :=
    (positiveReference_nonnegative 1 zero_lt_one z.rightZ z.rightNN (cluster u)
      z.rightPos).mono (fun _ h => h.1)
  have hc := HFCoulombMixing.actual_profile_coupling_tendsto z.fLeft (z.fRight u)
    hleft hright (fun n => R n • axis) (fun n => -(R n • axis)) hsep
    (fun n => (refn n).orbital) (fun n => z.mode (R n) (r n) (hR n)) hp hm
  have hj : 0 < (HFCoulombSeparation.selfEnergy z.fLeft+
      HFCoulombSeparation.selfEnergy (z.fRight u))/4 := by
    apply HFCoulombMixing.mixed_limit_positive
    · intro hz
      have h : massSquared z.fLeft = 1 :=
        (positiveReference 1 zero_lt_one z.leftZ z.leftNN Org z.leftPos).normalized
      simp [hz,massSquared] at h
    · intro hz
      have h : massSquared (z.fRight u) = 1 :=
        (positiveReference 1 zero_lt_one z.rightZ z.rightNN (cluster u) z.rightPos).normalized
      simp [hz,massSquared] at h
  exact ⟨R,r,u,_,hR,hRt,hu,hrt,hj,hunit,hexc,hc⟩

end Triad.Ratio
