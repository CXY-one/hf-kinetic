import HFKinetic.Transfer

/-! Radial Gaussian-polynomial trial data. All energies are divided by omega;
    x = 1/sqrt(2 omega). The analytic interpretation is in HOOKE.md. -/
noncomputable section
namespace HFKinetic.Hooke

noncomputable def wl : ℝ := 56418958354775/100000000000000
noncomputable def wh : ℝ := 56418958354776/100000000000000
noncomputable def wpi : ℝ := 1 / Real.sqrt Real.pi

theorem pi_window : wl ≤ wpi ∧ wpi ≤ wh := by
  have hp := Real.pi_pos
  have h : 0 < Real.sqrt Real.pi := Real.sqrt_pos.mpr hp
  have hh := Real.sq_sqrt hp.le
  unfold wpi wl wh
  constructor
  · rw [le_div_iff₀ h]
    nlinarith [Real.pi_lt_d20]
  · rw [div_le_iff₀ h]
    nlinarith [Real.pi_gt_d20]

-- <p,q> with weights 2,2w,1,2w,3/2,4w,15/4,12w,105/8
-- coefficients p,q in order r^(-1),1,r,r²,r³, times a Gaussian.
structure Radial where
  m : ℝ
  a : ℝ
  b : ℝ
  c : ℝ
  d : ℝ

noncomputable def bracket (w : ℝ) (p q : Radial) : ℝ :=
  2*p.m*q.m + 2*w*(p.m*q.a+p.a*q.m) +
  (p.m*q.b+p.a*q.a+p.b*q.m) +
  2*w*(p.m*q.c+p.a*q.b+p.b*q.a+p.c*q.m) +
  3/2*(p.m*q.d+p.a*q.c+p.b*q.b+p.c*q.a+p.d*q.m) +
  4*w*(p.a*q.d+p.b*q.c+p.c*q.b+p.d*q.a) +
  15/4*(p.b*q.d+p.c*q.c+p.d*q.b) +
  12*w*(p.c*q.d+p.d*q.c) + 105/8*p.d*q.d

noncomputable def trial (second : Bool) (x : ℝ) : Radial :=
  if second then ⟨0,1,x,x*(x-1)/3,x*(x-1)*(x-2)/15⟩
  else ⟨0,1,x*(92+11*x-3*x^2)/100,x*(x-1)*(224+70*x)/1000,29*x*(1-x)/1000⟩

noncomputable def acted (x : ℝ) (p : Radial) : Radial :=
  ⟨x*p.a-p.b,x*p.b-3*p.c,p.b+x*p.c-6*p.d,2*p.c+x*p.d,3*p.d⟩

noncomputable def normP (u : Bool) (x w : ℝ) := bracket w (trial u x) (trial u x)
noncomputable def firstP (u : Bool) (x w : ℝ) := bracket w (trial u x) (acted x (trial u x))
noncomputable def secondP (u : Bool) (x w : ℝ) := bracket w (acted x (trial u x)) (acted x (trial u x))
noncomputable def gapP (u : Bool) (x w : ℝ) := (2+9/20*x)*normP u x w-firstP u x w
noncomputable def numP (u : Bool) (x w : ℝ) :=
  3*gapP u x w+(2+9/20*x)*firstP u x w-secondP u x w
noncomputable def upP (u : Bool) (x w : ℝ) := 3*normP u x w+firstP u x w
noncomputable def left (x : ℝ) := 9/10*x
noncomputable def right (x : ℝ) := 13/10*x
noncomputable def bden (u : Bool) (x w : ℝ) := gapP u x w*normP u x w*gapP u (left x) w
noncomputable def bnum (u : Bool) (x w : ℝ) :=
  (1/2*numP u x w*normP u x w-15/2*upP u x w*gapP u x w)*gapP u (left x) w+
  15/2*numP u (left x) w*(gapP u x w*normP u x w)

noncomputable def cGauss (x : ℝ) := 1+x/20
noncomputable def dGauss (x : ℝ) := 1+18/125*x
noncomputable def hden (x : ℝ) := (cGauss x)^2 * (dGauss x)^2
noncomputable def hcoul (x w : ℝ) := 2*x*w*(cGauss x)^3*(dGauss x)
noncomputable def hmu (x w : ℝ) := 3/4*((cGauss x)^4+(dGauss x)^4)+hcoul x w
noncomputable def hnum (x w : ℝ) := 2*hmu x w-hcoul x w
noncomputable def hgap (x w : ℝ) := 7/2*hden x-hmu x w
noncomputable def hvar (x w : ℝ) :=
  3/8*((cGauss x)^4-(dGauss x)^4)^2 + 4*x^2*(1/3-w^2)*(cGauss x)^6*(dGauss x)^2+
  hcoul x w*((cGauss x)^4-(dGauss x)^4)/4
noncomputable def lowHNum (x w : ℝ) := hnum x w*hgap x w-2*hvar x w
noncomputable def lowHDen (x w : ℝ) := hden x*hgap x w

noncomputable def weakL (x w : ℝ) := bnum false x w - bden false x w*(3/2-w*x/2+113/1000*x^2)
noncomputable def weakU (x w : ℝ) :=
  ((3/2-w*x/2+107/1000*x^2)*hden x-3*hnum x w)*lowHDen (right x) w+
  5/2*lowHNum (right x) w*hden x
noncomputable def midLA (x w : ℝ) := bnum false x w-bden false x w*(291/200-7/50*x)
noncomputable def midLB (x w : ℝ) := bnum true x w*(20*x+37)-bden true x w*(20*x+55)
noncomputable def momentGap (x w a b : ℝ) :=
  729/250*x^2*(hden x*b)^3-(hnum x w*b/2-a*hden x)^2*(hnum x w*b+a*hden x)

theorem gap_slope (x : ℝ) (hx : x ≤ 9/2) :
    (9/20+7/32)^3 < (3/2)^3*(1/8-x/256) := by linarith

theorem virial (T V gW E : ℝ) (hs : 2*T-2*V+gW=0) (he : E=T+V+gW) :
    T=E/2-3*gW/4 ∧ V=(E+T)/3 := by constructor <;> linarith

theorem exact_secant (T E El L U Ll gW : ℝ) (hT : T=E/2-3*gW/4)
    (hE : L ≤ E) (hu : E ≤ U) (hl : Ll ≤ El) (hs : El ≤ E-gW/10) :
    L/2-15/2*(U-Ll) ≤ T := by linarith

theorem hf_secant (K F Fr H Hr gW : ℝ) (hK : K=F/2-3*gW/4)
    (hu : F≤H) (hr : Hr≤Fr) (hs : Fr≤F+3*gW/10) :
    K ≤ 3*H-5/2*Hr := by linarith

theorem radial_uncertainty (T V : ℝ) (h : V ≤ 2*T)
    (hc : 1/4 ≤ 2*T*V) (ht : 0≤T) : 1 ≤ 3/4+T := by
  by_contra! hn
  nlinarith [mul_le_mul_of_nonneg_left h ht]

theorem moment_comparison (K H B x : ℝ) (hk : 0 ≤ K) (hh : 2*K ≤ H)
    (hC : 729/250*x^2 ≤ (H/2-K)^2*(H+K))
    (hB : 0 < B) (hG : (H/2-B)^2*(H+B)<729/250*x^2) : K<B := by
  by_contra! hn
  have tr : 0 ≤ (3/4*H^2-(K^2+K*B+B^2)) := by
    nlinarith [mul_nonneg (show 0≤H-2*K by linarith) (show 0≤H+2*K by linarith),
      mul_nonneg (sub_nonneg.mpr hn) hB.le,mul_nonneg (sub_nonneg.mpr hn) hk]
  have phi : (H/2-K)^2*(H+K) - (H/2-B)^2*(H+B) =
      -(K-B)*(3/4*H^2-(K^2+K*B+B^2)) := by ring
  linarith [mul_nonneg (sub_nonneg.mpr hn) tr]

noncomputable def tailP (p : ℝ) :=
  695089332+2968815624*p+4379587651*p^2+3417973702*p^3+1642359942*p^4+
  519392280*p^5+110855871*p^6+15887946*p^7+1470596*p^8+79640*p^9+1920*p^10

noncomputable def tailTrial (p : ℝ) :=
  let A := (p+3)*(2*p+3)
  let L := p*(2*p+5)/(2*p+2)
  3*A/(2*(2*p+1))/L^2+3*A/(5*(p+5)*(2*p+5))*L^2+
    p^3*(6*A*(12*p^2+89*p+124)/(5*(p+5)*(2*p+5)*(3*p+5)*(4*p+5)))/L

set_option maxHeartbeats 1200000 in
theorem strong_tail (p : ℝ) (hp : 3 ≤ p) :
    tailTrial p-9/5*p^2 < 1 := by
  have h : 0 < p := by linarith
  have h3 := sub_nonneg.mpr hp
  have he : 1+9/5*p^2-tailTrial p = tailP (p-3)/
      (20*p^2*(p+1)^2*(p+5)*(2*p+1)*(2*p+5)^2*(3*p+5)*(4*p+5)) := by
    unfold tailTrial tailP
    dsimp
    field_simp
    ring
  have hpos : 0 < 1+9/5*p^2-tailTrial p := by
    rw [he]; unfold tailP; positivity
  linarith
end HFKinetic.Hooke
