import Research.HFFullCounterexample

/-!
# Atom-dimer resonance for arbitrary strictly triangular nuclear charges

Uses F. D. Fei's distributional Coulomb operators and cluster comparison
(10.5281/zenodo.24751095, Apache 2.0). The three-centre geometry, charge
parameters and the two-atom estimates here replace the four-centre seed.
-/
noncomputable section
set_option maxHeartbeats 1000000
set_option synthInstance.maxHeartbeats 200000
set_option synthInstance.maxSize 512
namespace Triad
open Research
open MeasureTheory Filter Set
open Research.HFSobolev Research.HFFormExtension Research.HFCoulombOperator
open Research.HFClusterSeparation Research.HFGroundGeometry Research.HFOneBodyDilation
open scoped Topology BigOperators

abbrev Point := Research.HFFormExtension.Position
abbrev Atom := Fin 1
abbrev Duo := Atom ⊕ Atom
abbrev Site := Atom ⊕ Duo
abbrev Org : Atom → Point := fun _ => 0

structure Ratio where
  a : ℕ
  b : ℕ
  c : ℕ
  hb : 0 < b
  hc : 0 < c
  haB : b < a
  haC : c < a
  habc : a < b+c

namespace Ratio
variable (z : Ratio)
theorem ha : 0 < z.a := z.hb.trans z.haB
def leftZ : Atom → ℝ := fun _ => z.a
def rightZ : Duo → ℝ := charges (fun _ => z.b) (fun _ => z.c)
def Z : Site → ℝ := charges z.leftZ z.rightZ
def integers (M : ℕ) : Site → ℕ := Sum.elim (fun _ => M*z.a) (Sum.elim (fun _ => M*z.b) (fun _ => M*z.c))
theorem leftNN : ∀ j, 0 ≤ z.leftZ j := fun _ => Nat.cast_nonneg _
theorem leftPos : ∃ j, 0 < z.leftZ j := ⟨0,Nat.cast_pos.mpr z.ha⟩
theorem rightNN : ∀ j, 0 ≤ z.rightZ j := charges_nonneg _ _
  (fun _ => Nat.cast_nonneg _) (fun _ => Nat.cast_nonneg _)
theorem rightPos : ∃ j, 0 < z.rightZ j := ⟨Sum.inl 0,Nat.cast_pos.mpr z.hb⟩
theorem nonneg : ∀ j, 0 ≤ z.Z j := charges_nonneg _ _ z.leftNN z.rightNN
theorem somePos : ∃ j, 0 < z.Z j := charges_pos _ _ z.leftPos

theorem positive {M : ℕ} (hM : 0 < M) : ∀ j, 0 < z.integers M j := by
  rintro (i|i|i)
  · exact Nat.mul_pos hM z.ha
  · exact Nat.mul_pos hM z.hb
  · exact Nat.mul_pos hM z.hc

theorem cast_charges (M : ℕ) :
    (fun j => z.Z j/(1/(M:ℝ))) = (fun j => (z.integers M j:ℝ)) := by
  funext j
  rcases j with i|i|i <;> simp [integers,Z,leftZ,rightZ,charges,mul_comm]

end Ratio

def cluster (r : ℝ) : Duo → Point :=
  fun j => HFCoordinateSymmetry.swap (positions r Org Org j)
def geometry (R r : ℝ) : Site → Point := positions R Org (cluster r)
theorem cluster_left (r : ℝ) (i : Atom) :
    cluster r (.inl i) = -(r • coordinate (Fin 3) 1) := by
  have h : HFCoordinateSymmetry.swap axis = coordinate (Fin 3) 1 := by
    simpa only [axis,HFCoordinateSymmetry.coordinateSwap,Equiv.swap_apply_left]
      using HFCoordinateSymmetry.swap_coordinate 0
  simp [cluster,positions,Org,h]
theorem cluster_right (r : ℝ) (i : Atom) :
    cluster r (.inr i) = r • coordinate (Fin 3) 1 := by
  have h : HFCoordinateSymmetry.swap axis = coordinate (Fin 3) 1 := by
    simpa only [axis,HFCoordinateSymmetry.coordinateSwap,Equiv.swap_apply_left]
      using HFCoordinateSymmetry.swap_coordinate 0
  simp [cluster,positions,Org,h]

theorem continuous_cluster : Continuous cluster := by
  apply continuous_pi
  rintro (j|j) <;> simp only [cluster_left,cluster_right] <;> fun_prop

theorem continuous_geometry : Continuous (fun p : ℝ × ℝ => geometry p.1 p.2) := by
  apply continuous_pi
  rintro (j|j|j) <;> simp only [geometry,positions,Sum.elim_inl,Sum.elim_inr,
    cluster_left,cluster_right,Org] <;> fun_prop

theorem cluster_size {r : ℝ} (hr : 0 ≤ r) (j : Duo) : ‖cluster r j‖ = r := by
  rcases j with j|j <;> simp [cluster_left,cluster_right,norm_smul,coordinate,Real.norm_of_nonneg hr]

theorem geometry_hom (t R r : ℝ) (j : Site) :
    geometry (t*R) (t*r) j = t • geometry R r j := by
  rcases j with i|i|i <;> simp [geometry,positions,Org,cluster_left,cluster_right,smul_add,
    smul_neg,smul_smul]

theorem geometry_rational (R r : ℚ) (j : Site) (i : Fin 3) :
    ∃ p : ℚ, geometry R r j i = (p:ℝ) := by
  rcases j with j|j|j <;> fin_cases i <;>
    simp [geometry,positions,Org,cluster_left,cluster_right,axis,coordinate,← Rat.cast_neg] <;>
    exact ⟨0,by simp⟩

theorem geometry_distinct (R r : ℝ) (hR : 0 < R) (hr : 0 < r) :
    Function.Injective (geometry R r) := by
  rintro (i|i|i) (j|j|j) h
  all_goals first | exact congrArg _ (Subsingleton.elim i j) | skip
  all_goals
    have h0 := congrFun (congrArg (fun a : Point => (fun k : Fin 3 => a k)) h) 0
    have h1 := congrFun (congrArg (fun a : Point => (fun k : Fin 3 => a k)) h) 1
    simp [geometry,positions,Org,cluster_left,cluster_right,axis,coordinate] at h0 h1
    first | linarith | simp [Subsingleton.elim i j]

namespace Ratio
variable (z : Ratio)

def leftE (s : ℝ) (hs : 0<s) := atomicEnergy s hs z.a (Nat.cast_pos.mpr z.ha)
def rightE (s : ℝ) (hs : 0<s) (r : ℝ) :=
  groundEnergy s hs z.rightZ z.rightNN (cluster r) z.rightPos

theorem right_eq (s : ℝ) (hs : 0<s) (r : ℝ) :
    z.rightE s hs r = separatedEnergy s hs (fun _ : Atom => z.b) (fun _ : Atom => z.c)
      (fun _ => Nat.cast_nonneg _) (fun _ => Nat.cast_nonneg _)
      Org Org ⟨0,Nat.cast_pos.mpr z.hb⟩ r :=
  HFCoordinateSymmetry.groundEnergy_swap s hs z.rightZ z.rightNN (positions r Org Org) z.rightPos

theorem right_zero (s : ℝ) (hs : 0<s) :
    z.rightE s hs 0 = atomicEnergy s hs ((z.b : ℝ)+z.c) (add_pos (Nat.cast_pos.mpr z.hb)
       (Nat.cast_pos.mpr z.hc)) := by
  rw [z.right_eq]
  unfold separatedEnergy atomicEnergy
  apply HFGroundContinuity.groundEnergy_eq_of_form_eq
  intro u
  simp [coulombForm_diagonal,positions,Org,charges,Fintype.sum_sum_type]
  ring

theorem right_continuous (s : ℝ) (hs : 0<s) : Continuous (z.rightE s hs) :=
  (HFGroundContinuity.groundEnergy_continuous s hs z.rightZ z.rightNN z.rightPos).comp continuous_cluster

theorem right_far (s : ℝ) (hs : 0<s) :
    Tendsto (z.rightE s hs) atTop (𝓝 (min (atomicEnergy s hs z.b (Nat.cast_pos.mpr z.hb))
      (atomicEnergy s hs z.c (Nat.cast_pos.mpr z.hc)))) := by
  simp_rw [show z.rightE s hs = _ from funext (z.right_eq s hs)]
  exact separatedEnergy_tendsto s hs (fun _ : Atom => z.b) (fun _ : Atom => z.c)
    (fun _ => Nat.cast_nonneg _) (fun _ => Nat.cast_nonneg _) Org Org
    ⟨0,Nat.cast_pos.mpr z.hb⟩ ⟨0,Nat.cast_pos.mpr z.hc⟩

theorem right_lower (s : ℝ) (hs : 0<s) (r : ℝ) (hr : 0<r) :
    min (atomicEnergy s hs z.b (Nat.cast_pos.mpr z.hb))
      (atomicEnergy s hs z.c (Nat.cast_pos.mpr z.hc)) -
      (4/r)*(z.b+z.c:ℝ) - 3*s*(HFClusterSeparation.derivativeBound/r)^2 ≤ z.rightE s hs r := by
  rw [z.right_eq]
  have h0 : ∀ j, ‖Org j‖ ≤ r/4 := fun _ => by simp [Org]; positivity
  have h := (separatedEnergy_bounds s hs (fun _ : Atom => z.b) (fun _ : Atom => z.c)
    (fun _ => Nat.cast_nonneg _) (fun _ => Nat.cast_nonneg _) Org Org
    ⟨0,Nat.cast_pos.mpr z.hb⟩ ⟨0,Nat.cast_pos.mpr z.hc⟩ hr h0 h0).1
  simp only [Fin.sum_univ_one] at h
  exact h

theorem atomic_strict (s : ℝ) (hs : 0<s) (x y : ℝ) (hx : 0<x) (hy : 0<y) (hxy : x<y) :
    atomicEnergy s hs y hy < atomicEnergy s hs x hx := by
  rw [atomicEnergy_charge_kinetic_scaling s hs y,atomicEnergy_charge_kinetic_scaling s hs x]
  exact mul_lt_mul_of_neg_right ((div_lt_div_iff_of_pos_right hs).mpr (by nlinarith))
    (atomicEnergy_negative 1 (by norm_num) 1 (by norm_num))

theorem bracket (s : ℝ) (hs : 0<s) :
    ∃ a b : ℝ, 0<a ∧ a<b ∧ z.rightE s hs a < z.leftE s hs ∧ z.leftE s hs < z.rightE s hs b := by
  have h0 : z.rightE s hs 0 < z.leftE s hs := by
    rw [z.right_zero]
    exact atomic_strict s hs _ _ _ _ (by exact_mod_cast z.habc)
  have hf : z.leftE s hs < min (atomicEnergy s hs z.b (Nat.cast_pos.mpr z.hb))
      (atomicEnergy s hs z.c (Nat.cast_pos.mpr z.hc)) :=
    lt_min (atomic_strict s hs _ _ _ _ (by exact_mod_cast z.haB))
      (atomic_strict s hs _ _ _ _ (by exact_mod_cast z.haC))
  have near0 := (z.right_continuous s hs).continuousAt.eventually (eventually_lt_nhds h0)
  obtain ⟨δ,hδ,hball⟩ := Metric.eventually_nhds_iff.mp near0
  have hsmall : z.rightE s hs (δ/2) < z.leftE s hs := by
    apply hball
    simpa only [Real.dist_eq,sub_zero,abs_of_pos (half_pos hδ)] using half_lt_self hδ
  obtain ⟨b,hb,he⟩ := ((eventually_gt_atTop (δ/2)).and
    ((z.right_far s hs).eventually (eventually_gt_nhds hf))).exists
  exact ⟨δ/2,b,half_pos hδ,hb,hsmall,he⟩

end Ratio
end Triad
