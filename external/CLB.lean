import Research.HFFullCounterexample

/-!
This file is a corollary of Felix Dongting Fei's four-centre Lean development
(10.5281/zenodo.24751095). It does not prove the two-centre result.
We extract an actual normalized restricted frame at the global unrestricted
energy, keep the spinor classification, and quantify over all minimizing pairs.
-/
noncomputable section
set_option maxHeartbeats 2000000
set_option synthInstance.maxHeartbeats 200000
set_option synthInstance.maxSize 512
namespace CLB
open Research.HFDilationVariational Research.HFFullCounterexample
  Research.HFScaledPaperGeometry Research.HFClusterLowMode
  Research.HFNonlinear.CoulombModel Research.HFVirtualSpace.GroundReference
  Research.HFClosedShell Research.HFSobolev Research.HFCoulombOperator
open scoped ComplexConjugate Matrix

abbrev Point := Research.HFDilation.Position
abbrev Frame := Research.HFCoulombInteraction.SpinFrame
abbrev Orb := Research.HFFormExtension.Domain
local instance : InnerProductSpace ℝ Orb := InnerProductSpace.rclikeToReal ℂ Orb
local instance : NormedSpace ℝ Orb := inferInstance

theorem orbitalScale (Z : Nucleus → ℝ) (A : Nucleus → Point) (w : Orb) (c : ℂ) :
    coulombForm 1 Z A (c • w) (c • w) = ‖c‖^2 * coulombForm 1 Z A w w := by
  simp only [coulombForm, ContinuousLinearMap.sub_apply, ContinuousLinearMap.smul_apply,
    ContinuousLinearMap.sum_apply, smul_eq_mul, gradientForm, nuclearForm,
    pullbackInner_diagonal, map_smul, norm_smul, mul_pow]
  simp only [mul_sub, Finset.mul_sum]
  congr 1
  · apply Finset.sum_congr rfl
    intro i _
    ring
  · apply Finset.sum_congr rfl
    intro i _
    ring

theorem closedMix (Z : Nucleus → ℝ) (A : Nucleus → Point) (w : Orb)
    (S : Matrix (Fin 2) (Fin 2) ℂ) (hS : S.conjTranspose*S=1) :
    frameEnergy (s:=1) (Z:=Z) (A:=A) 1 (mixedFrame (closedFrame w) S) =
    frameEnergy (s:=1) (Z:=Z) (A:=A) 1 (closedFrame w) := by
  have d := congrArg Matrix.det hS
  simp only [Matrix.det_mul, Matrix.det_conjTranspose, Matrix.det_one] at d
  have hd : Complex.normSq S.det = 1 := by
    apply Complex.ofReal_injective
    rw [← Complex.mul_conj,Complex.ofReal_one,mul_comm]; exact d
  have col (i : Fin 2) : ‖S 0 i‖^2+‖S 1 i‖^2=(1:ℝ) := by
    have h := congrArg (fun M : Matrix (Fin 2) (Fin 2) ℂ => M i i) hS
    simp only [Matrix.mul_apply, Matrix.conjTranspose_apply, Matrix.one_apply_eq, Fin.sum_univ_two] at h
    apply Complex.ofReal_injective
    rw [← Complex.normSq_eq_norm_sq,← Complex.normSq_eq_norm_sq,Complex.ofReal_add,
        ← Complex.mul_conj,← Complex.mul_conj,Complex.ofReal_one,mul_comm (S 0 i),mul_comm (S 1 i)]
    exact h
  have hbody (i : Fin 2) :
      (∑ σ : Fin 2, coulombForm 1 Z A (mixedFrame (closedFrame w) S (i, σ))
          (mixedFrame (closedFrame w) S (i, σ))) = coulombForm 1 Z A w w := by
    have hm (k : Fin 2) : mixedFrame (closedFrame w) S (i,k) = S k i • w := by
      fin_cases k <;> simp [mixedFrame,closedFrame,Matrix.one_apply]
    rw [Fin.sum_univ_two,hm,hm,orbitalScale,orbitalScale,← add_mul,col,one_mul]
  have hbody' (i : Fin 2) :
      (∑ σ : Fin 2, coulombForm 1 Z A (closedFrame w (i, σ))
          (closedFrame w (i, σ))) = coulombForm 1 Z A w w := by
    fin_cases i <;> simp [closedFrame,Matrix.one_apply,Fin.sum_univ_two]
  have sm (r : ℝ) : Complex.normSq S.det * r = r :=
    (congrArg (fun a : ℝ => a*r) hd).trans (one_mul r)
  have hquartic := (physicalQuartic_mixedFrame (closedFrame w) S).trans (sm _)
  unfold frameEnergy
  exact congrArg₂ (fun a b : ℝ => a + 1*b)
    (Finset.sum_congr rfl (fun i _ => (hbody i).trans (hbody' i).symm)) hquartic

def closedState (w : Orb) (h : Research.HFFormExtension.massSquared w = 1) : HFState :=
  Research.HFFrameDilation.frameState _ (occupiedGram_closedFrame w h)

theorem restrictedAttains {Z : Nucleus → ℝ} {A : Nucleus → Point} {d : ℝ}
    (C : CertifiedSystem Z A d) :
    IsGlobalMinimum (hfEnergy Z A 1 1) (closedState C.orbital C.orbitalNormalized) := by
  obtain ⟨F,hF,e⟩ := HFState_energy_frame (s:=1) (Z:=Z) (A:=A) 1 C.hfState
  obtain ⟨S,hS,h⟩ := C.hfClosedShell F hF e.symm
  rw [h,closedMix Z A C.orbital S hS] at e
  intro q
  unfold closedState
  rw [Research.HFFrameDilation.frameState_energy,← e]
  exact C.hfMinimum q

def AllPairs (Z : Nucleus → ℝ) (A : Nucleus → Point) (c : ℝ) : Prop :=
  ∀ u : CorrelatedState, ∀ v : HFState,
    IsGlobalMinimum (correlatedEnergy Z A 1 1) u →
    IsGlobalMinimum (hfEnergy Z A 1 1) v →
    Research.HFDilation.kinetic u.val.2 - Research.HFDilation.kinetic v.val.2 ≤ -c

def Law : Prop :=
  ∀ (Z : Nucleus → ℕ) (A : Nucleus → Point), (∀ i, 0 < Z i) →
    ∀ u : CorrelatedState, ∀ (w : Orb) (h : Research.HFFormExtension.massSquared w = 1),
    IsGlobalMinimum (correlatedEnergy (fun i => Z i) A 1 1) u →
    IsGlobalMinimum (hfEnergy (fun i => Z i) A 1 1) (closedState w h) →
    Research.HFDilation.kinetic (closedState w h).val.2 ≤ Research.HFDilation.kinetic u.val.2

theorem uniform_all_pairs :
    ∃ a b : ℚ, 0<a ∧ 0<b ∧ ∃ c : ℝ, 0<c ∧ ∃ m : ℕ, 0<m ∧ ∀ M : ℕ, m≤M →
      let Z : Nucleus → ℝ := fun j => integerCharges M j
      let A : Nucleus → Point := fun j => (1/(M:ℝ)) • paperGeometry a b j
      Nonempty (CertifiedSystem Z A c) ∧ AllPairs Z A c := by
  obtain ⟨F⟩ := exists_paperFamily
  obtain ⟨cap,hcap,haux⟩ := exists_auxiliary_certificate_radius F
  obtain ⟨m,hm,hchoice⟩ := F.scaled_minima_with_cap cap hcap
  have hq : 0 < (F.q : ℝ) := by exact_mod_cast F.q_pos
  refine ⟨F.horizontal,F.vertical,F.horizontal_pos,F.vertical_pos,
    (F.q:ℝ)^2*F.margin,mul_pos (pow_pos hq 2) F.margin_pos,m,hm,?_⟩
  intro M hM
  obtain ⟨hl,_,hcapM,_⟩ := hchoice M hM
  obtain ⟨C⟩ := haux _ hl hcapM
  dsimp only
  rw [← physical_paper_charges M,← physical_paper_positions F M]
  exact ⟨⟨scale_certificate F hl C⟩,
    Research.HFMinimizerBound.scaled_bound_for_all_minima (F.q:ℝ) hq
       paperCharges (paperGeometry F.R F.r) F.margin _ hl C.kineticForAll⟩

theorem not_law : ¬ Law := by
  obtain ⟨a,b,_,_,c,hc,m,hm,hfam⟩ := uniform_all_pairs
  obtain ⟨⟨C⟩,hbound⟩ := hfam m le_rfl
  have hu : IsGlobalMinimum (correlatedEnergy (fun j => (integerCharges m j:ℝ))
      (fun j => (1/(m:ℝ)) • paperGeometry a b j) 1 1) C.protectedMinimum.state :=
    fun q => C.protectedMinimum.value.trans_le (C.protectedMinimum.lower q)
  have hv := restrictedAttains C
  have neg := hbound _ _ hu hv
  intro yes
  have bad := yes (integerCharges m) _ (integerCharges_positive hm)
    C.protectedMinimum.state C.orbital C.orbitalNormalized hu hv
  exact (not_lt_of_ge (sub_nonneg.mpr bad)) (neg.trans_lt (neg_neg_of_pos hc))

#print axioms orbitalScale
#print axioms closedMix
#print axioms restrictedAttains
#print axioms uniform_all_pairs
#print axioms not_law
end CLB
