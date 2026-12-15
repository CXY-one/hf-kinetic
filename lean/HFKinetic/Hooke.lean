import HFKinetic.CertnormA
import HFKinetic.CertnormB
import HFKinetic.CertgapA
import HFKinetic.CertgapB
import HFKinetic.CertgapH
import HFKinetic.CertweakL
import HFKinetic.CertweakU
import HFKinetic.CertmidLA
import HFKinetic.CertmidLB
import HFKinetic.CertmidUA
import HFKinetic.CertmidUB
import HFKinetic.CertmidUC

/-! Assembly of the rational certificates and the scalar variational argument.
    This file contains no definition of a continuum Hamiltonian.
    The explicit analytical inputs are named below. -/
noncomputable section
namespace HFKinetic.Hooke

noncomputable def lower (s : Bool) (x : ℝ) := numP s x wpi / gapP s x wpi
noncomputable def upper (s : Bool) (x : ℝ) := upP s x wpi / normP s x wpi
noncomputable def secant (s : Bool) (x : ℝ) :=
  lower s x/2-15/2*(upper s x-lower s (left x))
noncomputable def gauss (x : ℝ) := hnum x wpi / hden x
noncomputable def tangent (x : ℝ) := lowHNum x wpi / lowHDen x wpi
noncomputable def secantH (x : ℝ) := 3*gauss x-5/2*tangent (right x)

theorem hden_pos {x : ℝ} (hx : 0≤x) : 0<hden x := by
  unfold hden cGauss dGauss; positivity

theorem valid_A {x : ℝ} (hx : 0 ≤ x) (hu : x ≤ 1) :
    0 < normP false x wpi ∧ 0 < gapP false x wpi := by
  exact ⟨CertnormA.checkPoly _ _ hx hu pi_window.1 pi_window.2,
    CertgapA.checkPoly _ _ hx hu pi_window.1 pi_window.2⟩

theorem valid_B {x : ℝ} (hx : 9/10 ≤ x) (hu : x ≤ 9/2) :
    0 < normP true x wpi ∧ 0 < gapP true x wpi := by
  exact ⟨CertnormB.checkPoly _ _ hx hu pi_window.1,
    CertgapB.checkPoly _ _ hx hu pi_window.1 pi_window.2⟩

theorem valid_H {x : ℝ} (hx : 0 ≤ x) (hu : x ≤ 2/3) :
    0 < hgap (right x) wpi ∧ 0 < lowHDen (right x) wpi := by
  have h := CertgapH.checkPoly _ _ hx hu pi_window.1 pi_window.2
  exact ⟨h,mul_pos (hden_pos (by unfold right; positivity)) h⟩

theorem secant_clear {x : ℝ} {s : Bool}
    (h : 0<normP s x wpi ∧ 0<gapP s x wpi)
    (hp : 0 < gapP s (left x) wpi) :
    0 < bden s x wpi ∧ secant s x = bnum s x wpi/bden s x wpi := by
  obtain ⟨n,g⟩ := h
  unfold bden bnum secant lower upper
  constructor
  · exact mul_pos (mul_pos g n) hp
  · field_simp
    ring

theorem weak_window (x : ℝ) (hx : 0 < x) (hr : x ≤ 2/3) :
    secantH x + 3/500*x^2 < secant false x := by
  have h := valid_A hx.le (by linarith)
  have j := valid_A (x:=left x) (by unfold left; positivity) (by unfold left; linarith)
  obtain ⟨bp,be⟩ := secant_clear h j.2
  have gl : 3/2-wpi*x/2+113/1000*x^2 < secant false x := by
    rw [be]
    apply (lt_div_iff₀ bp).2
    have a := CertweakL.checkPoly x wpi hr pi_window.1 pi_window.2 hx
    unfold weakL at a
    linarith
  have gh : secantH x < 3/2-wpi*x/2+107/1000*x^2 := by
    have a := CertweakU.checkPoly x wpi hr pi_window.1 pi_window.2 hx
    have dp := (valid_H hx.le hr).2
    have hp := hden_pos hx.le
    unfold secantH gauss tangent
    unfold weakU at a
    field_simp
    apply (div_lt_div_iff₀ (by positivity) (by positivity)).2
    linarith
  linarith

theorem moment_clear (x A B : ℝ) (hx : 0≤x) (hB : 0<B)
    (h : 0<momentGap x wpi A B) :
    (gauss x/2-A/B)^2*(gauss x+A/B)<729/250*x^2 := by
  have hd := hden_pos hx
  unfold gauss
  unfold momentGap at h
  field_simp
  apply (div_lt_div_iff₀ (by positivity) (by positivity)).2
  linarith

theorem moment_window (x : ℝ) (hl : 2/3≤x) (hr : x≤20) :
    ∃ b : ℝ, 0 < b ∧ (gauss x/2-b)^2*(gauss x+b)<729/250*x^2 ∧
      ((x ≤ 1 ∧ b < secant false x) ∨ (1 ≤ x ∧ x ≤ 9/2 ∧ b < secant true x) ∨
       (9/2 ≤ x ∧ b = 1)) := by
  have hx : 0<x := by linarith
  by_cases hc : x ≤ 1
  · have h := valid_A hx.le hc
    have pl := valid_A (x:=left x) (by unfold left; positivity) (by unfold left; linarith)
    obtain ⟨bp,be⟩ := secant_clear h pl.2
    have hc1 := CertmidUA.checkPoly x wpi hl hc pi_window.1 pi_window.2
    have hm := moment_clear _ _ _ hx.le (by norm_num : (0:ℝ)<1) hc1
    rw [div_one] at hm
    refine ⟨_,by linarith,hm,Or.inl ⟨hc,?_⟩⟩
    rw [be]
    apply (lt_div_iff₀ bp).2
    have ht := CertmidLA.checkPoly x wpi hl hc pi_window.1 pi_window.2
    unfold midLA at ht
    linarith
  have he : 1≤x := by linarith
  by_cases h4 : x ≤ 9/2
  · have h := valid_B (by linarith : 9/10≤x) h4
    have pl := valid_B (x:=left x) (by unfold left; linarith) (by unfold left; linarith)
    obtain ⟨bp,be⟩ := secant_clear h pl.2
    have hm := moment_clear _ _ _ hx.le (by positivity : 0<20*x+37)
      (CertmidUB.checkPoly x wpi he h4 pi_window.1 pi_window.2)
    refine ⟨_,by positivity,hm,Or.inr (Or.inl ⟨he,h4,?_⟩)⟩
    rw [be]
    apply (div_lt_div_iff₀ (by positivity) bp).2
    have ht := CertmidLB.checkPoly x wpi he h4 pi_window.1 pi_window.2
    unfold midLB at ht
    linarith
  · have hg : 9/2≤x := by linarith
    have hm := moment_clear _ _ _ hx.le (by norm_num : (0:ℝ)<1)
      (CertmidUC.checkPoly x wpi hg hr pi_window.1 pi_window.2)
    rw [div_one] at hm
    exact ⟨1,by norm_num,hm,Or.inr (Or.inr ⟨hg,rfl⟩)⟩

/-- Scalar envelope separation for all x. No estimate about a physical state
    is a premise of this result. -/
theorem envelope_separation (x p : ℝ) (hx : 0<x) (hp : p^6=2*x^2) (hp0 : 0≤p) :
    (x≤2/3 ∧ secantH x + 3/500*x^2 < secant false x) ∨
    (2/3≤x ∧ x≤20 ∧ ∃ b : ℝ, 0 < b ∧ (gauss x/2-b)^2*(gauss x+b)<729/250*x^2 ∧
      ((x ≤ 1 ∧ b < secant false x) ∨ (1 ≤ x ∧ x ≤ 9/2 ∧ b < secant true x) ∨
       (9/2 ≤ x ∧ b = 1))) ∨ (3≤p ∧ tailTrial p - 9/5*p^2<1) := by
  by_cases h : x≤2/3
  · exact Or.inl ⟨h,weak_window x hx h⟩
  by_cases hr : x≤20
  · have hl : 2/3≤x := by linarith
    exact Or.inr (Or.inl ⟨hl,hr,moment_window x hl hr⟩)
  · have hc : 3 ≤ p := by
      by_contra! hn
      have hb := pow_le_pow_left₀ hp0 hn.le 6
      nlinarith
    exact Or.inr (Or.inr ⟨hc,strong_tail p hc⟩)

/-- Precise external variational inputs. No continuum operators are defined
    here. This implication is deliberately separated from envelope_separation. -/
theorem from_analytic_bounds (x p T K : ℝ) (hx : 0<x) (hp : p^6=2*x^2) (hp0 : 0≤p)
    (ht : 1≤T)
    (ha : x≤1 → secant false x ≤ T)
    (hb : 1≤x → x≤9/2 → secant true x ≤ T)
    (hk : 0≤K) (hg : 2*K≤gauss x)
    (hm : 729/250*x^2 ≤ (gauss x/2-K)^2*(gauss x+K))
    (hw : x≤2/3 → K ≤ secantH x)
    (hs : 3≤p → K≤tailTrial p-9/5*p^2) : K<T := by
  rcases envelope_separation x p hx hp hp0 with ⟨hu,hl⟩ | ⟨_,_,b,hbp,hc,hb'⟩ | ⟨hp3,hll⟩
  · linarith [hw hu,ha (by linarith),sq_nonneg x]
  · have hkb := moment_comparison K (gauss x) b x hk hg hm hbp hc
    rcases hb' with ⟨hu,hl⟩|⟨hu,hr,hl⟩|⟨_,hl⟩
    · linarith [ha hu]
    · linarith [hb hu hr]
    · linarith
  · linarith [hs hp3]
end HFKinetic.Hooke
