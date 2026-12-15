import HFKinetic.Witness
import Mathlib.Data.Real.Pi.Bounds

/-! Algebraic transfer bounds. Analytical inputs remain external. -/
noncomputable section
namespace HFKinetic

theorem spinMargin (z : ℝ) (hz : 0 < z) :
    7 / 20 ≤ 1/z - 5/4 + 5/8 * z^2 := by
  have h : 1/z - 5/4 + 5/8 * z^2 =
      7/20 + 5/8*(z-4/5)^2 + (z-1)^2/z := by
    field_simp
    ring
  rw [h]
  linarith [sq_nonneg (z-4/5), div_nonneg (sq_nonneg (z-1)) hz.le]

theorem occupation_bounds (e ξ : ℝ) (he : e < 193/125) :
    (ξ ≤ 17/25 → e+(2-e)*ξ < 97/100*(50/29+(2-50/29)*ξ)) ∧
    (ξ ≤ 1/100 → e+(2-e)*ξ < 9/10*(50/29+(2-50/29)*ξ)) := by
  constructor
  · intro h
    nlinarith [mul_pos (sub_pos.mpr he) (show 0<1-ξ by linarith)]
  · intro h
    nlinarith [mul_pos (sub_pos.mpr he) (show 0<1-ξ by linarith)]

theorem relative_dimer :
    ∃ e f : Pair, lowest 1 (152/25) (9429/1450) e ∧
    globalHF 1 (152/25) (9429/1450) f ∧ ∀ ξ : ℝ,
    (ξ ≤ 17/25 → occupation e+(2-occupation e)*ξ <
        97/100*(occupation f+(2-occupation f)*ξ)) ∧
    (ξ ≤ 1/100 → occupation e+(2-occupation e)*ξ <
        9/10*(occupation f+(2-occupation f)*ξ)) := by
  obtain ⟨e,f,he,hf,oe,of',_⟩ := concentration_dimer
  refine ⟨e,f,he,hf,?_⟩
  intro ξ
  rw [of']
  exact occupation_bounds _ ξ oe

theorem cluster_endpoints (v : ℝ) (hv : 3678/10000 ≤ v) (hv' : v ≤ 368/1000) :
    -(9/8)+(3/4-3/2*(1-2*v^2)-3/2*v)/(1+7/3*v) < -(803/500) ∧
    (1/2 + 1/12 + 48/(12^4*(1/8))+5/12^2 : ℝ) = 275/432 ∧
    ((803/500)/(275/432) : ℝ)^25 > 18^8 ∧ Real.pi^2 < 10 := by
  refine ⟨?_,by norm_num,by norm_num,?_⟩
  · rw [add_comm,← lt_sub_iff_add_lt]
    apply (div_lt_iff₀ (by linarith : 0<1+7/3*v)).2
    nlinarith [pow_le_pow_left₀ (by linarith : 0≤v) hv' 2]
  · nlinarith [Real.pi_lt_d4, Real.pi_pos]

theorem envelope_constants :
    (0:ℝ)<9/10*(3/2)-1-(3/2+(3/2)^2)/(2*100) ∧
    (6*2/10^2*(55/100)*(45/100)*(1/3)*(1/10) : ℝ)>1/10^4 := by
  norm_num

theorem high_projection_bound (y l : ℝ) (hl : 0 < l)
    (hs : l < 1/10^8) (h : (1/10^4-4*l)*y^2 ≤ 200*l*y) :
    y < 3*10^6*l := by
  by_contra! hn
  have hp : 0 < y := by linarith
  have H : (1/10^4-4*l)*y ≤ 200*l := by
    apply le_of_mul_le_mul_right _ hp
    linarith
  nlinarith [mul_pos hp (sub_pos.mpr hs)]

theorem global_transfer (l Z Y difference : ℝ) (hl : 0<l) (hc : l≤1/10^12)
    (h : 59/100*l*Z^2+4/10^5*Y^2-l*(161/1000*Z^2+240*Z*Y) ≤ difference) :
    3/10*l*Z^2 ≤ difference := by
  have hs := mul_nonneg hl.le (sq_nonneg (Z-1200*Y))
  have ht := mul_nonneg (sub_nonneg.mpr hc) (sq_nonneg Y)
  linarith [sq_nonneg Y, mul_nonneg hl.le (sq_nonneg Z)]

theorem kinetic_transfer (R M l beta tdiff err : ℝ) (hm : 0<M)
    (hl : M*l=1) (hR : 10^20 ≤ R) (hb : beta>1/10^5*l*R)
    (hd : tdiff< -(4/100)) (he : err≤10^9*l) :
    M^2*(beta*tdiff+err) < -(1/10^7)*M*R := by
  have hp : 0<l := pos_of_mul_pos_right (by rw [hl]; norm_num : 0<M*l) hm.le
  have hR' : 0<R := by linarith
  have bp : 0<beta := lt_trans (by positivity) hb
  have h : beta*tdiff+err < -(1/10^7)*l*R := by
    linarith [mul_lt_mul_of_pos_left hd bp,mul_le_mul_of_nonneg_left hR hp.le]
  have hx : M^2 * (-(1/10^7)*l*R)=-(1/10^7)*M*R := by
    linear_combination -(M*R/10^7)*hl
  rw [← hx]
  exact mul_lt_mul_of_pos_left h (by positivity)

theorem trial_improvement :
    (((2*(1/16)*(1/5)-(203/120+101/120)*(1/16)^2)/(1+(1/16)^2) : ℝ)
       =58/3855) ∧ ((3/200:ℝ)<58/3855) := by norm_num
end HFKinetic
