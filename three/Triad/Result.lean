import Triad.Physical

/-!
# Disproof with three nuclei, including unequal charges

The scalar inequalities are written directly in terms of the true
six-dimensional kinetic integral on arbitrary global minimizers.
No gap, spectral existence, shape or stability premise is assumed.
-/
noncomputable section
set_option maxHeartbeats 1000000
set_option synthInstance.maxHeartbeats 200000
set_option synthInstance.maxSize 512
namespace Triad
open Research Research.HFDilationVariational Research.HFFullCounterexample
open ExplicitShell

theorem site_count : Fintype.card Site = 3 := by decide

def ratio322 : Ratio := ⟨3,2,2,by decide,by decide,by decide,by decide,by decide⟩
def ratio432 : Ratio := ⟨4,3,2,by decide,by decide,by decide,by decide,by decide⟩

def sameFieldReversal (Z : Site → ℝ) (A : Site → Point) (K : ℝ) : Prop :=
    (∃ u : CorrelatedState, IsGlobalMinimum (correlatedEnergy Z A 1 1) u) ∧
    (∃ w : Orb, ∃ h : HFFormExtension.massSquared w = 1,
      IsGlobalMinimum (hfEnergy Z A 1 1) (closedState w h)) ∧
    ∀ u : CorrelatedState, ∀ v : HFState,
      IsGlobalMinimum (correlatedEnergy Z A 1 1) u →
      IsGlobalMinimum (hfEnergy Z A 1 1) v →
      HFDilation.kinetic u.val.2 + K < HFDilation.kinetic v.val.2

theorem project_statement (Z : Site → ℝ) (A : Site → Point) (K d : ℝ) (h : K<d)
    (H : conclusion Z A d) : sameFieldReversal Z A K := by
  obtain ⟨⟨C,hShell⟩,hk⟩ := H
  refine ⟨⟨C.protectedMinimum.state,fun q =>
    C.protectedMinimum.value.trans_le (C.protectedMinimum.lower q)⟩,
    ⟨C.orbital,C.orbitalNormalized,hShell⟩,?_⟩
  intro u v hu hv
  linarith only [hk u v hu hv,h]

theorem any_ratio (a b c : ℕ) (hb : 0<b) (hc : 0<c) (h₁ : b<a) (h₂ : c<a)
    (h₃ : a<b+c) (K : ℝ) (hK : 0<K) :
    ∃ R r : ℚ, 0<R ∧ 0<r ∧ ∃ M₀ : ℕ, 0<M₀ ∧ ∀ M : ℕ, M₀≤M →
      let Z : Site → ℝ := Sum.elim (fun _ => (M*a:ℕ))
          (Sum.elim (fun _ => (M*b:ℕ)) (fun _ => (M*c:ℕ)))
      let A := Ratio.physical R r M
      Function.Injective A ∧ sameFieldReversal Z A K := by
  let z : Ratio := ⟨a,b,c,hb,hc,h₁,h₂,h₃⟩
  obtain ⟨R,r,hR,hr,d,hd,M₀,h₀,hfam⟩ := z.three_centres K hK
  refine ⟨R,r,hR,hr,M₀,h₀,?_⟩
  intro M hM
  obtain ⟨_,hinj,_,H⟩ := hfam M hM
  have hZ : (fun j => (z.integers M j:ℝ)) =
      (Sum.elim (fun _ : Atom => ((M*a:ℕ):ℝ))
       (Sum.elim (fun _ : Atom => ((M*b:ℕ):ℝ)) (fun _ : Atom => ((M*c:ℕ):ℝ)))) := by
    funext j
    rcases j with i|i|i <;> rfl
  rw [hZ] at H
  exact ⟨hinj,project_statement _ _ _ _ hd H⟩

def fixedFieldLaw : Prop :=
  ∀ (Z : Site → ℕ) (A : Site → Point),
    (∀ j, 0<Z j) → Function.Injective A →
    (∀ j i, ∃ r : ℚ, A j i=(r:ℝ)) →
    ∀ (e : CorrelatedState) (w : Orb) (h : HFFormExtension.massSquared w = 1),
      IsGlobalMinimum (correlatedEnergy (fun j => Z j) A 1 1) e →
      IsGlobalMinimum (hfEnergy (fun j => Z j) A 1 1) (closedState w h) →
      HFDilation.kinetic (closedState w h).val.2 ≤ HFDilation.kinetic e.val.2

theorem counterexample_432 :
    ∃ R r : ℚ, 0<R ∧ 0<r ∧ ∃ M₀ : ℕ, 0<M₀ ∧ ∀ M : ℕ, M₀≤M →
      Function.Injective (Ratio.physical R r M) ∧
      sameFieldReversal (fun j => (ratio432.integers M j:ℝ)) (Ratio.physical R r M) 1 := by
  obtain ⟨R,r,hR,hr,d,hd,M₀,h₀,hfam⟩ := ratio432.three_centres 1 one_pos
  refine ⟨R,r,hR,hr,M₀,h₀,?_⟩
  intro M hM
  obtain ⟨_,hi,_,H⟩ := hfam M hM
  exact ⟨hi,project_statement _ _ _ _ hd H⟩

theorem not_fixedFieldLaw : ¬fixedFieldLaw := by
  obtain ⟨R,r,_,_,d,hd,M₀,_,hfam⟩ := ratio322.three_centres 1 one_pos
  obtain ⟨hz,hi,hr,H⟩ := hfam M₀ le_rfl
  obtain ⟨⟨u,hu⟩,⟨w,h,hv⟩,hneg⟩ := project_statement _ _ _ _ hd H
  intro hclaim
  have hbad := hclaim _ _ hz hi hr u w h hu hv
  linarith only [hbad,hneg _ _ hu hv]
end Triad
