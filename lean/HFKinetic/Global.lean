import HFKinetic.Fermion

/-! Global HF certificates valid for all complex Slater determinants in the
    two-site model. The rotation has slope 2/5. -/
noncomputable section
open Complex
open scoped ComplexConjugate
namespace HFKinetic

noncomputable def toSite (z : Pair) : Pair :=
  ⟨(25*z.a-10*(z.x+z.y)+4*z.b)/29,
   (10*(z.a-z.b)+25*z.x-4*z.y)/29,
   (10*(z.a-z.b)-4*z.x+25*z.y)/29,
   (4*z.a+10*(z.x+z.y)+25*z.b)/29,z.c,z.e⟩
noncomputable def toOrb (z : Pair) : Pair :=
  ⟨(25*z.a+10*(z.x+z.y)+4*z.b)/29,
   (-10*(z.a-z.b)+25*z.x-4*z.y)/29,
   (-10*(z.a-z.b)-4*z.x+25*z.y)/29,
   (4*z.a-10*(z.x+z.y)+25*z.b)/29,z.c,z.e⟩

theorem undo (z : Pair) : toSite (toOrb z)=z := by
  cases z
  simp only [toOrb,toSite,Pair.mk.injEq]
  refine ⟨?_,?_,?_,?_,trivial,trivial⟩ <;> ring

theorem rotate_constraint (z : Pair) (h : Plucker z) : Plucker (toOrb z) := by
  simp only [Plucker,toOrb] at *
  linear_combination h

noncomputable def detune (t U : ℝ) : ℝ := (21/10)*t+(21/29)*U
noncomputable def delta (t : ℝ) : ℝ := 29/10*t
noncomputable def exch (U : ℝ) : ℝ := 200/841*U
noncomputable def shellE (t U : ℝ) : ℝ := -delta t+exch U
noncomputable def remAmp (z : Pair) : ℂ := 10*(z.x+z.y)+21*z.b

set_option maxHeartbeats 2000000 in
theorem hf_form (t U : ℝ) (z : Pair) :
    ham t U (detune t U) (toSite z) - shellE t U * mass (toSite z) =
    (delta t-exch U)*singles z+2*delta t*normSq z.b+
    2*U/841*normSq (remAmp z)+2*exch U*(conj z.a*z.b).re := by
  simp only [ham,hop,detune,shellE,delta,exch,mass,singles,toSite,remAmp,
    normSq_apply,add_re,add_im,sub_re,sub_im,conj_re,conj_im,mul_re,mul_im,
    div_re,div_im,re_ofNat,im_ofNat,zero_mul,mul_zero,zero_div,sub_zero,add_zero]
  ring

theorem hf_coercivity (t U : ℝ) (hU : 0 ≤ U) (z : Pair) (h : Plucker z) :
    (delta t-2*exch U)*singles (toOrb z)+2*delta t*normSq (toOrb z).b ≤
    ham t U (detune t U) z - shellE t U * mass z := by
  have form := hf_form t U (toOrb z)
  rw [undo] at form
  have hk : 0 ≤ exch U := by unfold exch; positivity
  have hc := mul_le_mul_of_nonneg_left (plucker_bound (toOrb z) (rotate_constraint z h)) hk
  linarith [mul_nonneg (by positivity : 0 ≤ 2*U/841) (normSq_nonneg (remAmp (toOrb z)))]

theorem singles_nonneg (z : Pair) : 0 ≤ singles z :=
  add_nonneg (add_nonneg (add_nonneg (normSq_nonneg _) (normSq_nonneg _))
    (normSq_nonneg _)) (normSq_nonneg _)

theorem shell_minimum (t U : ℝ) (ht : 0 < t) (hU : 0 ≤ U) (hg : 2*exch U < delta t) :
    globalHF t U (detune t U) (shell (2/5)) ∧
    ham t U (detune t U) (shell (2/5)) = shellE t U*mass (shell (2/5)) := by
  have m : 0 < mass (shell (2/5)) := by rw [(shell_values _ t).1]; norm_num
  have he : ham t U (detune t U) (shell (2/5)) = shellE t U*mass (shell (2/5)) := by
    rw [(shell_values _ t).1]
    unfold ham
    rw [(shell_values _ t).2.1]
    simp only [shell,normSq_mul,normSq_ofReal,map_one,detune,shellE,delta,exch]
    ring
  refine ⟨⟨shell_slater _,m,?_⟩,he⟩
  intro y hy
  have g : 0 ≤ ham t U (detune t U) y - shellE t U * mass y := by
    apply le_trans _ (hf_coercivity t U hU y (slater_plucker y hy))
    exact add_nonneg (mul_nonneg (sub_pos.mpr hg).le (singles_nonneg _))
      (mul_nonneg (by unfold delta; positivity) (normSq_nonneg _))
  rw [he]
  linarith [mul_nonneg m.le g]

theorem shell_unique (t U : ℝ) (ht : 0 < t) (hU : 0 ≤ U) (hg : 2*exch U < delta t)
    (z : Pair) (hz : Plucker z) (he : ham t U (detune t U) z ≤ shellE t U*mass z) :
    (toOrb z).x=0 ∧ (toOrb z).y=0 ∧ (toOrb z).b=0 ∧
    (toOrb z).c=0 ∧ (toOrb z).e=0 := by
  have h := hf_coercivity t U hU z hz
  have h₁ : 0 < delta t - 2*exch U := sub_pos.mpr hg
  have h₂ : 0 < 2*delta t := by unfold delta; positivity
  have hb := normSq_nonneg (toOrb z).b
  have hs := singles_nonneg (toOrb z)
  have sz : singles (toOrb z) ≤ 0 := by
    apply le_of_mul_le_mul_left _ h₁
    linarith [mul_nonneg h₂.le hb]
  have bz : normSq (toOrb z).b ≤ 0 := by
    apply le_of_mul_le_mul_left _ h₂
    linarith [mul_nonneg h₁.le hs]
  have nx := normSq_nonneg (toOrb z).x
  have ny := normSq_nonneg (toOrb z).y
  have nc := normSq_nonneg (toOrb z).c
  have ne := normSq_nonneg (toOrb z).e
  unfold singles at sz
  simp only [← normSq_eq_zero]
  refine ⟨?_,?_,?_,?_,?_⟩ <;> linarith

end HFKinetic
