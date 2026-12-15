import Mathlib.Data.Complex.Norm
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Ring
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.Positivity
import Mathlib.Tactic.GCongr
import Mathlib.Tactic.LinearCombination

/-! Unnormalized two-fermion amplitudes. The two parallel-spin sectors
    are included; the model energies are quadratic form numerators. -/
noncomputable section
open Complex
open scoped ComplexConjugate
namespace HFKinetic

structure Pair where
  a : ℂ
  x : ℂ
  y : ℂ
  b : ℂ
  c : ℂ
  e : ℂ

structure Orbital where
  lu : ℂ
  ru : ℂ
  ld : ℂ
  rd : ℂ

noncomputable def wedge (u v : Orbital) : Pair :=
  ⟨u.lu*v.ld-v.lu*u.ld, u.lu*v.rd-v.lu*u.rd, u.ru*v.ld-v.ru*u.ld,
   u.ru*v.rd-v.ru*u.rd, u.lu*v.ru-v.lu*u.ru, u.ld*v.rd-v.ld*u.rd⟩

noncomputable def Slater (z : Pair) : Prop := ∃ u v, z = wedge u v
noncomputable def Plucker (z : Pair) : Prop := z.a*z.b=z.x*z.y+z.c*z.e

theorem slater_plucker (z : Pair) (h : Slater z) : Plucker z := by
  obtain ⟨u,v,rfl⟩ := h
  unfold Plucker wedge
  dsimp
  ring

noncomputable def singles (z : Pair) : ℝ := normSq z.x+normSq z.y+normSq z.c+normSq z.e
noncomputable def mass (z : Pair) : ℝ := normSq z.a+singles z+normSq z.b
noncomputable def leftN (z : Pair) : ℝ := 2*normSq z.a+singles z
noncomputable def hop (t : ℝ) (z : Pair) : ℝ := -2*t*(conj (z.a+z.b)*(z.x+z.y)).re
noncomputable def ham (t U d : ℝ) (z : Pair) : ℝ :=
  (U-d)*normSq z.a+(U+d)*normSq z.b+hop t z
noncomputable def lowest (t U d : ℝ) (z : Pair) : Prop :=
  0 < mass z ∧ ∀ y : Pair, ham t U d z * mass y ≤ ham t U d y * mass z
noncomputable def globalHF (t U d : ℝ) (z : Pair) : Prop :=
  Slater z ∧ 0 < mass z ∧ ∀ y : Pair, Slater y →
    ham t U d z * mass y ≤ ham t U d y * mass z

noncomputable def singlet (a b : ℝ) : Pair := ⟨a,1,1,b,0,0⟩
noncomputable def shell (r : ℝ) : Pair := ⟨1,r,r,↑r*↑r,0,0⟩

theorem shell_slater (r : ℝ) : Slater (shell r) := by
  refine ⟨⟨1,r,0,0⟩,⟨0,0,1,r⟩,?_⟩
  simp [shell,wedge]

theorem singlet_values (a b t : ℝ) :
    mass (singlet a b) = a^2+2+b^2 ∧
    hop t (singlet a b) = -4*t*(a+b) ∧
    leftN (singlet a b) = 2*(a^2+1) := by
  simp [singlet,mass,singles,hop,leftN,normSq_apply,mul_re]
  refine ⟨?_,?_,?_⟩ <;> ring

theorem shell_values (r t : ℝ) :
    mass (shell r) = (1+r^2)^2 ∧ hop t (shell r) = -4*t*r*(1+r^2) ∧
    leftN (shell r) = 2*(1+r^2) := by
  simp [shell,mass,hop,singles,leftN,normSq_apply,mul_re,mul_im]
  refine ⟨?_,?_,?_⟩ <;> ring

theorem plucker_bound (z : Pair) (h : Plucker z) :
    - singles z ≤ 2*(conj z.a*z.b).re := by
  have bd := (abs_le.mp (Complex.abs_re_le_norm (conj z.a*z.b))).1
  have tri := norm_add_le (z.x*z.y) (z.c*z.e)
  unfold Plucker at h
  rw [← h] at tri
  rw [Complex.norm_mul, Complex.norm_conj] at bd
  simp only [Complex.norm_mul] at tri
  simp only [singles, normSq_eq_norm_sq]
  linarith [sq_nonneg (‖z.x‖-‖z.y‖),sq_nonneg (‖z.c‖-‖z.e‖)]

theorem ground_form (t U d a b s : ℝ)
    (ha : 0 < a) (hb : 0 < b)
    (h₁ : (s+U-d)*a=2*t) (h₂ : (s+U+d)*b=2*t) (h₃ : s=t*(a+b))
    (z : Pair) :
    ham t U d z + s*mass z =
    (t/a)*(normSq (z.a-a*z.x)+normSq (z.a-a*z.y))+
    (t/b)*(normSq (z.b-b*z.x)+normSq (z.b-b*z.y))+
    s*(normSq z.c+normSq z.e) := by
  have h1 : 2*t/a=s+U-d := (div_eq_iff ha.ne').2 h₁.symm
  have h2 : 2*t/b=s+U+d := (div_eq_iff hb.ne').2 h₂.symm
  simp only [ham,mass,singles,hop,normSq_apply,sub_re,sub_im,add_re,add_im,conj_re,
    conj_im,mul_re,mul_im,ofReal_re,ofReal_im]
  have he₁ : U-d=2*t/a-s := by linarith
  have he₂ : U+d=2*t/b-s := by linarith
  rw [he₁,he₂,h₃]
  field_simp
  ring


theorem exact_ground (t U d a b s : ℝ)
    (ht : 0 < t) (ha : 0 < a) (hb : 0 < b)
    (h₁ : (s+U-d)*a=2*t) (h₂ : (s+U+d)*b=2*t) (h₃ : s=t*(a+b)) :
    lowest t U d (singlet a b) ∧
    ham t U d (singlet a b) = -s * mass (singlet a b) := by
  have hs : 0 < s := h₃.symm ▸ mul_pos ht (add_pos ha hb)
  have form := ground_form t U d a b s ha hb h₁ h₂ h₃
  have eq := form (singlet a b)
  have ez : ham t U d (singlet a b) = -s*mass (singlet a b) := by
    have h0 : ham t U d (singlet a b) + s * mass (singlet a b) = 0 := by
      rw [eq]; simp [singlet]
    linarith
  have m : 0 < mass (singlet a b) := by
    rw [(singlet_values a b t).1]
    positivity
  refine ⟨⟨m,?_⟩,ez⟩
  intro y
  have g : 0 ≤ ham t U d y + s * mass y := by
    rw [form]
    exact add_nonneg (add_nonneg (mul_nonneg (div_pos ht ha).le
      (add_nonneg (normSq_nonneg _) (normSq_nonneg _))) (mul_nonneg (div_pos ht hb).le
      (add_nonneg (normSq_nonneg _) (normSq_nonneg _)))) (mul_nonneg hs.le
      (add_nonneg (normSq_nonneg _) (normSq_nonneg _)))
  rw [ez]
  linarith [mul_nonneg g m.le]

theorem exact_line (t U d a b s : ℝ)
    (ht : 0 < t) (ha : 0 < a) (hb : 0 < b)
    (h₁ : (s+U-d)*a=2*t) (h₂ : (s+U+d)*b=2*t) (h₃ : s=t*(a+b))
    (z : Pair) (hz : ham t U d z = -s * mass z) :
    z.a=a*z.x ∧ z.y=z.x ∧ z.b=b*z.x ∧ z.c=0 ∧ z.e=0 := by
  have hs : 0 < s := by rw [h₃]; positivity
  have H := ground_form t U d a b s ha hb h₁ h₂ h₃ z
  have zero (c u v f : ℝ) (hc : 0 < c) (hu : 0 ≤ u) (hv : 0 ≤ v)
      (hf : 0 ≤ f) (h : c*(u+v)+f=0) : u=0 ∧ v=0 := by
    have non : u+v ≤ 0 := le_of_mul_le_mul_left (by nlinarith : c*(u+v) ≤ c*0) hc
    constructor <;> linarith
  have za := mul_nonneg (div_pos ht ha).le (add_nonneg (normSq_nonneg (z.a-a*z.x))
    (normSq_nonneg (z.a-a*z.y)))
  have zb := mul_nonneg (div_pos ht hb).le (add_nonneg (normSq_nonneg (z.b-b*z.x))
    (normSq_nonneg (z.b-b*z.y)))
  have zc := mul_nonneg hs.le (add_nonneg (normSq_nonneg z.c) (normSq_nonneg z.e))
  have ax := zero _ _ _ _ (div_pos ht ha) (normSq_nonneg (z.a-a*z.x))
    (normSq_nonneg (z.a-a*z.y)) (add_nonneg zb zc) (by linarith)
  have bx := zero _ _ _ _ (div_pos ht hb) (normSq_nonneg (z.b-b*z.x))
    (normSq_nonneg (z.b-b*z.y)) (add_nonneg za zc) (by linarith)
  have ce := zero _ _ _ _ hs (normSq_nonneg z.c) (normSq_nonneg z.e)
    (add_nonneg za zb) (by linarith)
  have la := sub_eq_zero.mp (normSq_eq_zero.mp ax.1)
  have lb := sub_eq_zero.mp (normSq_eq_zero.mp ax.2)
  exact ⟨la,mul_left_cancel₀ (Complex.ofReal_ne_zero.mpr ha.ne') (lb.symm.trans la),
    sub_eq_zero.mp (normSq_eq_zero.mp bx.1),normSq_eq_zero.mp ce.1,normSq_eq_zero.mp ce.2⟩
end HFKinetic
